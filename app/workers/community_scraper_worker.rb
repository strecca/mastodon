# frozen_string_literal: true

class CommunityScraperWorker
  include Sidekiq::Worker

  sidekiq_options retry: 0, queue: 'default'

  SCRAPER_MAP = {
    'CentroItaliaEventsScraper' => Scrapers::CentroItaliaEventsScraper,
    'ComuneSanLorenzoScraper' => Scrapers::ComuneSanLorenzoScraper,
    'LaVoceDiImperiaScraper' => Scrapers::LaVoceDiImperiaScraper,
    'Riviera24EventsScraper' => Scrapers::Riviera24EventsScraper,
  }.freeze

  def perform(scraper_name)
    klass = SCRAPER_MAP[scraper_name]
    return Rails.logger.error("[CommunityScraperWorker] Unknown scraper: #{scraper_name}") unless klass

    source_name = klass::SOURCE_NAME
    began_at    = Time.current

    begin
      scraper = klass.new
      events = scraper.fetch_events
      raise scraper.fetch_error if events.empty? && scraper.fetch_error

      result = CommunityEventImportService.new.import(events)

      ScraperRunLog.create!(
        source_name: source_name,
        ran_at: began_at,
        fetched: events.size,
        imported: result[:imported],
        skipped: result[:skipped],
        error_count: result[:errors],
        status: events.empty? ? 'empty' : 'ok'
      )
    rescue => e
      ScraperRunLog.create!(
        source_name: source_name,
        ran_at: began_at,
        fetched: 0,
        imported: 0,
        skipped: 0,
        error_count: 1,
        status: 'failed',
        error_message: e.message.truncate(500)
      )
    end
  end
end
