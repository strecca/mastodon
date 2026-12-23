# frozen_string_literal: true

# Files scraped events (imported as CommunityEvent::UNCATEGORIZED) under the
# same categories members choose from in the events form (config.json), so
# the calendar's category filter and the Daily Digest treat both kinds of
# event alike. Added 2026-12-23: until then all ~390 scraped events carried
# 'community', which is not one of the form's categories.
#
# Runs after each nightly import (Scheduler::EventImportScheduler). Anything
# it can't file stays uncategorized and is retried the next night.
class CommunityEventCategorizer
  BATCH_SIZE = 25
  MAX_PER_ITEM = 3
  MAX_TOKENS = 4096

  CONFIG_PATH = Rails.root.join('app', 'javascript', 'flavours', 'glitch', 'features', 'community_events', 'config.json')

  def self.categories
    @categories ||= JSON.parse(File.read(CONFIG_PATH))
      .fetch('fields')
      .find { |f| f['db_name'] == 'category' }
      .fetch('options')
      .freeze
  end

  # Returns the number of events filed.
  def categorize_uncategorized(limit: 100)
    events = CommunityEvent.where(auto_imported: true)
      .where('category = ?::jsonb', CommunityEvent::UNCATEGORIZED.to_json)
      .where.not(status: :rejected)
      .order(event_date: :desc)
      .limit(limit)
      .to_a
    return 0 if events.empty?

    filed = events.each_slice(BATCH_SIZE).sum { |batch| categorize(batch) }
    Rails.cache.increment('community:events:list:v') if filed.positive?
    filed
  end

  def categorize(events)
    by_id = events.index_by(&:id)
    results = call_claude(prompt_for(events))

    results.sum do |item|
      event = by_id[item['id'].to_i]
      cats = Array(item['categories']).select { |c| self.class.categories.include?(c) }.uniq.first(MAX_PER_ITEM)
      next 0 if event.nil? || cats.empty?

      # update_column: category only, and no live-refresh push per row.
      event.update_column(:category, cats)
      1
    end
  rescue => e
    Rails.logger.error("[EventCategorizer] batch of #{events.size} failed: #{e.class}: #{e.message.truncate(200)}")
    0
  end

  private

  def prompt_for(events)
    lines = events.map do |e|
      desc = e.event_description.to_s.squish.truncate(300)
      "id #{e.id} | #{e.event_name} | #{e.location_town_city} | #{desc}"
    end

    <<~PROMPT # rubocop:disable I18n/RailsI18n/DecorateString -- a prompt for Claude, not user-facing
      Assign each local event from the Imperia area of Liguria to 1-#{MAX_PER_ITEM} categories, chosen only from this list:
      #{self.class.categories.map { |c| "- #{c}" }.join("\n")}

      Use "Sagra / Food & Wine" for sagre, food festivals and wine/oil tastings; "Religious & Traditional" for processions, patron saint feasts and folk traditions; "Children & Family" when the event is aimed at children or families; "Market" for markets and fairs selling goods. Pick the most specific categories that fit; use "Community Gathering" only when nothing more specific does.

      Events:
      #{lines.join("\n")}
    PROMPT
  end

  def schema
    {
      type: 'object',
      additionalProperties: false,
      required: %w(items),
      properties: {
        items: {
          type: 'array',
          items: {
            type: 'object',
            additionalProperties: false,
            required: %w(id categories),
            properties: {
              id: { type: 'integer' },
              categories: { type: 'array', items: { type: 'string', enum: self.class.categories } },
            },
          },
        },
      },
    }
  end

  def call_claude(prompt)
    config = Rails.configuration.x.daily_digest.anthropic
    raise 'ANTHROPIC_API_KEY not configured' if config[:api_key].blank?

    response = Anthropic::Client.new(api_key: config[:api_key]).messages.create(
      model: config[:digest_model].presence || DailyDigestService::DEFAULT_MODEL,
      max_tokens: MAX_TOKENS,
      messages: [{ role: 'user', content: prompt }],
      output_config: { format: { type: 'json_schema', schema: schema } }
    )
    # Pick the text block by type: Sonnet 5.x puts a thinking block first.
    text = response.content.find { |block| block.type.to_s == 'text' }&.text.to_s
    JSON.parse(text).fetch('items')
  end
end
