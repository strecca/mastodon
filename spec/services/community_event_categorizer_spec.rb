# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CommunityEventCategorizer do
  subject(:categorizer) { described_class.new }

  let!(:sagra) { Fabricate(:community_event, auto_imported: true, category: ['community'], event_name: 'Sagra del pesce') }
  let!(:procession) { Fabricate(:community_event, auto_imported: true, category: ['community'], event_name: 'Processione di San Marco') }
  let!(:member_event) { Fabricate(:community_event, auto_imported: false, category: ['Workshop']) }
  let(:messages) { instance_double(Anthropic::Resources::Messages) }

  around do |example|
    original = Rails.configuration.x.daily_digest.anthropic
    Rails.configuration.x.daily_digest.anthropic = { api_key: 'test-key', digest_model: 'claude-test' }
    example.run
    Rails.configuration.x.daily_digest.anthropic = original
  end

  def reply_with(items, thinking_first: true)
    content = [instance_double(Anthropic::Models::TextBlock, type: :text, text: { items: items }.to_json)]
    content.unshift(instance_double(Anthropic::Models::ThinkingBlock, type: :thinking)) if thinking_first
    allow(messages).to receive(:create).and_return(instance_double(Anthropic::Models::Message, content: content))
    allow(Anthropic::Client).to receive(:new).and_return(instance_double(Anthropic::Client, messages: messages))
  end

  it 'reads its categories from the events form config, including the four added 2026-12-23' do
    expect(described_class.categories).to include('Music Concert', 'Sagra / Food & Wine', 'Market', 'Children & Family', 'Religious & Traditional')
  end

  it 'files uncategorized scraped events under the form categories' do
    reply_with([{ id: sagra.id, categories: ['Sagra / Food & Wine'] },
                { id: procession.id, categories: ['Religious & Traditional', 'Festival'] }])

    expect(categorizer.categorize_uncategorized).to eq(2)
    expect(sagra.reload.category).to eq(['Sagra / Food & Wine'])
    expect(procession.reload.category).to eq(['Religious & Traditional', 'Festival'])
  end

  it 'never sends member-submitted or already-categorized events' do
    reply_with([])

    categorizer.categorize_uncategorized

    expect(messages).to have_received(:create) do |args|
      prompt = args[:messages].first[:content]
      expect(prompt).to include('Sagra del pesce')
      expect(prompt).to_not include("id #{member_event.id} ")
    end
  end

  it 'drops categories that are not in the list and leaves an event unfiled if none remain' do
    reply_with([{ id: sagra.id, categories: ['Made Up', 'Market'] }, { id: procession.id, categories: ['Nonsense'] }])

    expect(categorizer.categorize_uncategorized).to eq(1)
    expect(sagra.reload.category).to eq(['Market'])
    expect(procession.reload.category).to eq(['community'])
  end

  it 'leaves events unfiled (to retry next night) when the API fails' do
    allow(Anthropic::Client).to receive(:new).and_raise(StandardError, 'boom')

    expect(categorizer.categorize_uncategorized).to eq(0)
    expect(sagra.reload.category).to eq(['community'])
  end
end
