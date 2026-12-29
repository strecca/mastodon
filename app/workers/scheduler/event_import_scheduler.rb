# frozen_string_literal: true

# Runs nightly (02:00 local server time) via sidekiq-scheduler.
# Scrapes Imperia-area event sources and imports new public events.
# Each scraper is run individually so results are logged per source.
class Scheduler::EventImportScheduler
  include Sidekiq::Worker

  sidekiq_options retry: 0, lock: :until_executed, lock_ttl: 2.hours.to_i, queue: 'scheduler'

  SCRAPERS = [
    Scrapers::CentroItaliaEventsScraper,
    Scrapers::ComuneSanLorenzoScraper,
    Scrapers::LaVoceDiImperiaScraper,
    Scrapers::Riviera24EventsScraper,
  ].freeze

  def perform
    Rails.logger.info('[EventImport] Starting nightly event import')

    total_imported = 0
    total_skipped  = 0

    SCRAPERS.each do |klass|
      source_name = klass::SOURCE_NAME
      began_at    = Time.current

      begin
        scraper = klass.new
        events = scraper.fetch_events
        raise scraper.fetch_error if events.empty? && scraper.fetch_error

        Rails.logger.info("[EventImport] #{source_name}: fetched #{events.size} events")

        result = CommunityEventImportService.new.import(events)
        total_imported += result[:imported]
        total_skipped  += result[:skipped]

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
        Rails.logger.error("[EventImport] #{source_name} failed: #{e.message}")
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

    Rails.logger.info("[EventImport] Done — total imported: #{total_imported}, skipped: #{total_skipped}")

    # File new (and any previously unfiled) events under the form's categories.
    # A failure here must not undo the import, so it is contained.
    begin
      filed = CommunityEventCategorizer.new.categorize_uncategorized
      Rails.logger.info("[EventImport] Categorized #{filed} events")
    rescue => e
      Rails.logger.error("[EventImport] Categorizing failed: #{e.message}")
    end
  end
end
