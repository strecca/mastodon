# frozen_string_literal: true

# Reads a photographed event poster (an uploaded MediaAttachment) with Claude
# and returns suggested event fields for the Add Event form, where a person
# checks them before anything is saved. A programme poster comes back as
# several events plus a programme title.
#
# Model choice (2026-12-23 test on two Civezza posters): Sonnet 5.6 and Opus
# 5.6 both read every fact correctly; Opus also says what it had to assume
# (e.g. a year not printed), which the form shows as "please check" hints.
class CommunityEventPosterReader
  class Error < StandardError
  end

  MAX_TOKENS = 8192
  SUPPORTED_TYPES = %w(image/jpeg image/png image/webp image/gif).freeze
  MAX_BYTES = 5.megabytes # the API's per-image limit

  EVENT_SCHEMA = {
    type: 'object',
    additionalProperties: false,
    required: %w(event_name event_date event_time end_date location_town_city event_description categories),
    properties: {
      event_name: { type: 'string' },
      event_date: { type: 'string', description: 'YYYY-MM-DD' },
      event_time: { type: 'string', description: 'HH:MM 24h, or empty' },
      end_date: { type: 'string', description: 'YYYY-MM-DD for a multi-day event, or empty' },
      location_town_city: { type: 'string', description: 'venue and town, e.g. "Forum Ricca, Civezza"' },
      event_description: { type: 'string', description: '1-3 sentences in Italian, only facts printed on the poster' },
      categories: { type: 'array', items: { type: 'string' } },
    },
  }.freeze

  def initialize(reference_date: Date.current)
    @reference_date = reference_date
  end

  # Returns a Hash: is_event_poster, programme_title, organizer, contact,
  # telephone, website, events (Array of EVENT_SCHEMA hashes), uncertain.
  def read(media_attachment)
    raise Error, 'Only photos can be read' unless SUPPORTED_TYPES.include?(media_attachment.file_content_type)

    bytes = Paperclip.io_adapters.for(media_attachment.file).read
    raise Error, 'The photo is too large to read (over 5 MB)' if bytes.bytesize > MAX_BYTES

    result = call_claude(Base64.strict_encode64(bytes), media_attachment.file_content_type)
    clean(result)
  end

  private

  def categories
    CommunityEventCategorizer.categories
  end

  def schema
    event = EVENT_SCHEMA.deep_dup
    event[:properties][:categories][:items][:enum] = categories
    {
      type: 'object',
      additionalProperties: false,
      required: %w(is_event_poster programme_title organizer contact telephone website events uncertain),
      properties: {
        is_event_poster: { type: 'boolean' },
        programme_title: { type: 'string', description: 'overall title when the poster lists several events, else empty' },
        organizer: { type: 'string' },
        contact: { type: 'string', description: 'email or other contact printed on the poster, or empty' },
        telephone: { type: 'string' },
        website: { type: 'string' },
        events: { type: 'array', items: event },
        uncertain: { type: 'array', items: { type: 'string' }, description: 'in English: anything hard to read or assumed' },
      },
    }
  end

  def prompt
    <<~PROMPT # rubocop:disable I18n/RailsI18n/DecorateString -- a prompt for Claude, not user-facing
      This is a photo of a poster from the Imperia area of Liguria, Italy, taken on or shortly before #{@reference_date.iso8601}.
      Extract the event(s) it announces, using only what is printed. Never invent details.

      - One event: return it as the single item in "events" and leave programme_title empty.
      - A programme (several dated or timed items, e.g. a festival schedule): return each item as its own event, and put the overall title in programme_title.
      - If the poster has no year, choose the year that puts the date on or after #{(@reference_date - 7).iso8601}, check the printed weekday against that date, and say so in "uncertain".
      - Categories: choose 1-3 from the allowed list that fit each event.
      - Write "uncertain" notes in English, one short sentence each.
      - If it is not an event poster, set is_event_poster false and return no events.
    PROMPT
  end

  def call_claude(base64, media_type)
    config = Rails.configuration.x.daily_digest.anthropic
    raise Error, 'ANTHROPIC_API_KEY not configured' if config[:api_key].blank?

    response = Anthropic::Client.new(api_key: config[:api_key]).messages.create(
      model: config[:poster_model].presence || 'claude-opus-5-6',
      max_tokens: MAX_TOKENS,
      messages: [{ role: 'user', content: [
        { type: 'image', source: { type: 'base64', media_type: media_type, data: base64 } },
        { type: 'text', text: prompt },
      ] }],
      output_config: { format: { type: 'json_schema', schema: schema } }
    )
    # By type, not position: newer models put a thinking block first.
    JSON.parse(response.content.find { |block| block.type.to_s == 'text' }&.text.to_s)
  rescue Anthropic::Errors::APIStatusError, Anthropic::Errors::APIConnectionError => e
    raise Error, "Anthropic API error: #{e.message.truncate(200)}"
  rescue JSON::ParserError
    raise Error, 'The reply could not be read'
  end

  def clean(result)
    events = Array(result['events']).map do |e|
      e.merge(
        'event_date' => iso_date(e['event_date']),
        'end_date' => iso_date(e['end_date']),
        'event_time' => clock_time(e['event_time']),
        'categories' => Array(e['categories']).select { |c| categories.include?(c) }.uniq.first(3)
      )
    end
    result.merge('events' => events.select { |e| e['event_name'].present? && e['event_date'].present? })
  end

  def iso_date(value)
    Date.iso8601(value.to_s).iso8601
  rescue Date::Error
    ''
  end

  def clock_time(value)
    m = value.to_s.strip.match(/\A(\d{1,2})(?:[.:h](\d{2}))?\z/)
    return '' unless m && m[1].to_i < 24 && m[2].to_i < 60

    format('%<h>02d:%<m>02d', h: m[1].to_i, m: m[2].to_i)
  end
end
