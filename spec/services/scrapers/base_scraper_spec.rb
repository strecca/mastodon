# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Scrapers::BaseScraper do
  subject(:scraper) { described_class.new }

  before { travel_to(Date.new(2026, 7, 14)) }

  def parse(text, **)
    scraper.send(:parse_italian_date_range, text, **)
  end

  describe '#parse_italian_date_range with a year-less date' do
    it 'keeps the article year when the article came out just after the event' do
      expect(parse('Flash mob domenica 5 luglio', reference: Date.new(2026, 7, 6))[:start]).to eq(Date.new(2026, 7, 5))
    end

    it 'rolls to the next year when the date is well before the article' do
      expect(parse('Aromatica torna il 9 maggio', reference: Date.new(2026, 11, 5))[:start]).to eq(Date.new(2027, 5, 9))
    end

    it 'judges against today when no reference is given (event listing sites)' do
      expect(parse('sabato 25 luglio')[:start]).to eq(Date.new(2026, 7, 25))
      expect(parse('domenica 5 luglio')[:start]).to eq(Date.new(2027, 7, 5))
    end
  end

  it 'leaves a date with an explicit year untouched' do
    expect(parse('5 luglio 2026', reference: Date.new(2026, 12, 1))[:start]).to eq(Date.new(2026, 7, 5))
  end

  describe '#weekend_for' do
    def weekend(text, date)
      scraper.send(:weekend_for, text, date).values_at(:start, :end)
    end

    let(:this_weekend) { [Date.new(2026, 12, 26), Date.new(2026, 12, 27)] }
    let(:next_weekend) { [Date.new(2027, 1, 2), Date.new(2027, 1, 3)] }

    it 'means the coming weekend in a weekday article' do
      expect(weekend('cosa fare nel weekend', Date.new(2026, 12, 23))).to eq(this_weekend)
    end

    it 'means the weekend under way in a Saturday or Sunday article' do
      expect(weekend('Santo Stefano e weekend', Date.new(2026, 12, 26))).to eq(this_weekend)
      expect(weekend('gli eventi del fine settimana', Date.new(2026, 12, 27))).to eq(this_weekend)
    end

    it 'means the following one when a weekend article says "prossimo"' do
      expect(weekend('il prossimo fine settimana', Date.new(2026, 12, 26))).to eq(next_weekend)
      expect(weekend('nel prossimo weekend', Date.new(2026, 12, 27))).to eq(next_weekend)
    end
  end

  describe '#fetch_error' do
    it 'says why a feed could not be read' do
      stub_request(:get, 'https://example.com/feed').to_raise(Errno::ECONNRESET)

      expect(scraper.send(:fetch_rss, 'https://example.com/feed', retries: 0)).to be_nil
      expect(scraper.fetch_error).to include('Connection reset')
    end

    it 'stays empty when the feed was read' do
      stub_request(:get, 'https://example.com/feed').to_return(status: 200, body: '<rss/>')

      scraper.send(:fetch_rss, 'https://example.com/feed')
      expect(scraper.fetch_error).to be_nil
    end
  end
end
