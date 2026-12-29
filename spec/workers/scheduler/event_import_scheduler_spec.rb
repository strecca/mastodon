# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Scheduler::EventImportScheduler do
  subject(:worker) { described_class.new }

  before do
    described_class::SCRAPERS.each do |klass|
      allow(klass).to receive(:new).and_return(instance_double(klass, fetch_events: [], fetch_error: nil))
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

  it 'logs a source it could not reach as failed, not empty, and carries on with the others' do
    unreachable = Scrapers::Riviera24EventsScraper
    allow(unreachable).to receive(:new)
      .and_return(instance_double(unreachable, fetch_events: [], fetch_error: 'Connection reset by peer'))
    allow(CommunityEventCategorizer).to receive(:new)
      .and_return(instance_double(CommunityEventCategorizer, categorize_uncategorized: 0))

    worker.perform

    expect(ScraperRunLog.find_by(source_name: unreachable::SOURCE_NAME))
      .to have_attributes(status: 'failed', error_message: 'Connection reset by peer')
    expect(ScraperRunLog.where(status: 'empty').count).to eq(described_class::SCRAPERS.size - 1)
  end

  it 'can find an owner to attribute imports to when no account is named "admin"' do
    owner = Fabricate(:user, role: UserRole.find_by(name: 'Owner'))
    Fabricate(:user)

    expect(User.admins).to contain_exactly(owner)
  end
end
