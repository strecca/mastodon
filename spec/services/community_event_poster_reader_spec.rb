# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CommunityEventPosterReader do
  subject(:reader) { described_class.new(reference_date: Date.new(2026, 12, 23)) }

  let(:media) { Fabricate(:media_attachment) }
  let(:messages) { instance_double(Anthropic::Resources::Messages) }

  around do |example|
    original = Rails.configuration.x.daily_digest.anthropic
    Rails.configuration.x.daily_digest.anthropic = { api_key: 'test-key', poster_model: 'claude-test' }
    example.run
    Rails.configuration.x.daily_digest.anthropic = original
  end

  def reply_with(payload)
    content = [instance_double(Anthropic::Models::ThinkingBlock, type: :thinking),
               instance_double(Anthropic::Models::TextBlock, type: :text, text: payload.to_json)]
    allow(messages).to receive(:create).and_return(instance_double(Anthropic::Models::Message, content: content))
    allow(Anthropic::Client).to receive(:new).and_return(instance_double(Anthropic::Client, messages: messages))
  end

  def event(**overrides)
    { event_name: 'Festa di Natale per tutti i bambini', event_date: '2026-12-23', event_time: '15.30', end_date: '',
      location_town_city: 'Forum Gianmarco Ricca, Civezza', event_description: 'Spettacolo di magia e merenda.',
      categories: ['Children & Family'] }.merge(overrides)
  end

  def poster(events:, programme_title: '')
    { is_event_poster: true, programme_title: programme_title, organizer: 'Comune di Civezza', contact: '',
      telephone: '', website: '', events: events, uncertain: ['Year not printed: 2026 from the photo date and weekday.'] }
  end

  it 'sends the photo to the poster model and returns cleaned-up fields' do
    reply_with(poster(events: [event]))

    result = reader.read(media)

    expect(result['events'].first).to include('event_time' => '15:30', 'event_date' => '2026-12-23')
    expect(result['uncertain']).to be_present
    expect(messages).to have_received(:create) do |args|
      expect(args[:model]).to eq('claude-test')
      expect(args[:messages].first[:content].first).to include(type: 'image')
      expect(args[:messages].first[:content].last[:text]).to include('2026-12-23', 'on or after 2026-12-16')
    end
  end

  it 'returns every event of a programme poster with its title' do
    reply_with(poster(programme_title: 'Festa patronale',
                      events: [event(event_name: 'Concerto', event_time: '21:00'), event(event_name: 'Processione', event_time: '10')]))

    result = reader.read(media)

    expect(result['programme_title']).to eq('Festa patronale')
    expect(result['events'].map { |e| [e['event_name'], e['event_time']] }).to eq([%w(Concerto 21:00), %w(Processione 10:00)])
  end

  it 'drops invented categories, impossible times and events without a usable date' do
    reply_with(poster(events: [event(categories: ['Made Up', 'Market'], event_time: '27:00'), event(event_date: 'sabato')]))

    result = reader.read(media)

    expect(result['events'].size).to eq(1)
    expect(result['events'].first).to include('categories' => ['Market'], 'event_time' => '')
  end

  it 'refuses a file that is not a photo' do
    media.update_column(:file_content_type, 'video/mp4')

    expect { reader.read(media) }.to raise_error(described_class::Error)
  end

  it 'turns an unreadable reply into a reader error' do
    content = [instance_double(Anthropic::Models::TextBlock, type: :text, text: 'not json')]
    allow(messages).to receive(:create).and_return(instance_double(Anthropic::Models::Message, content: content))
    allow(Anthropic::Client).to receive(:new).and_return(instance_double(Anthropic::Client, messages: messages))

    expect { reader.read(media) }.to raise_error(described_class::Error)
  end
end
