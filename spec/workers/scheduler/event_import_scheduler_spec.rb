# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Scheduler::EventImportScheduler do
  subject(:worker) { described_class.new }

  before do
    described_class::SCRAPERS.each do |klass|
      allow(klass).to receive(:new).and_return(instance_double(klass, fetch_events: []))
    end
  end

  it 'categorizes events after importing' do
    categorizer = instance_double(CommunityEventCategorizer, categorize_uncategorized: 2)
    allow(CommunityEventCategorizer).to receive(:new).and_return(categorizer)

    worker.perform

    expect(categorizer).to have_received(:categorize_uncategorized)
    expect(ScraperRunLog.count).to eq(described_class::SCRAPERS.size)
  end

  it 'still finishes the import when categorizing fails' do
    allow(CommunityEventCategorizer).to receive(:new).and_raise(StandardError, 'boom')

    expect { worker.perform }.to_not raise_error
    expect(ScraperRunLog.count).to eq(described_class::SCRAPERS.size)
  end
end
