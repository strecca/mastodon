# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Scrapers::LaVoceDiImperiaScraper do
  subject(:scraper) { described_class.new }

  before { travel_to(Time.utc(2026, 7, 14, 12)) }

  def rss_item(title, published)
    Nokogiri::XML(<<~XML).at_xpath('//item')
      <rss><channel><item>
        <title>#{title}</title>
        <description>#{title}</description>
        <link>https://www.lavocediimperia.it/2026/07/articolo</link>
        <pubDate>#{published.httpdate}</pubDate>
      </item></channel></rss>
    XML
  end

  # Found live 2026-12-23: a 9-day-old article about "domenica 5 luglio"
  # was imported as 5 July of the NEXT year and shown on the public calendar.
  it 'drops an event that already happened before the article was read' do
    item = rss_item('Ventimiglia, flash mob degli Sbandieranti domenica 5 luglio', Time.utc(2026, 7, 5, 9))

    expect(scraper.send(:parse_item, item)).to be_nil
  end

  it 'still imports an upcoming event from a recent article' do
    item = rss_item('Imperia, concerto in piazza sabato 25 luglio', Time.utc(2026, 7, 13, 9))

    expect(scraper.send(:parse_item, item)).to include(event_date: Date.new(2026, 7, 25), location: 'Imperia')
  end
end
