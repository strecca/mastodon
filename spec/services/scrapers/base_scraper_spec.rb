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
end
