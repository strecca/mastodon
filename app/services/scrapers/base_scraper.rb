# frozen_string_literal: true

module Scrapers
  class BaseScraper
    TIMEOUT      = 15
    USER_AGENT   = 'Mozilla/5.0 (compatible; MiacivezzaBot/1.0; +https://miacivezza.com)'
    MAX_RETRIES  = 2
    RETRY_DELAY  = 2 # seconds
    RETRYABLE_STATUSES = [429, 500, 502, 503, 504].freeze

    ITALIAN_MONTHS = {
      'gennaio' => 1, 'febbraio' => 2, 'marzo' => 3, 'aprile' => 4,
      'maggio' => 5, 'giugno' => 6, 'luglio' => 7, 'agosto' => 8,
      'settembre' => 9, 'ottobre' => 10, 'novembre' => 11, 'dicembre' => 12
    }.freeze

    # Returns Array<Hash>. Each hash:
    #   :title, :event_date (Date), :end_date (Date|nil),
    #   :location, :description, :source_url, :source_name,
    #   :website (optional), :contact (optional)
    def fetch_events
      raise NotImplementedError
    end

    # Why the source could not be read, or nil. Lets the callers log "failed"
    # instead of "empty": Riviera24 refused every connection from 2026-12-08
    # and it went unnoticed for three weeks because both looked like "empty".
    attr_reader :fetch_error

    protected

    # retries counts down from MAX_RETRIES -- retried on transient network
    # errors (timeout, connection refused, etc.) and on retryable HTTP
    # statuses (429/5xx), never on a permanent failure like 404 where
    # trying again would just waste time and get the same answer.
    def fetch_html(url, max_redirects: 5, retries: MAX_RETRIES)
      uri = URI.parse(url)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (uri.scheme == 'https')
      http.open_timeout = TIMEOUT
      http.read_timeout = TIMEOUT

      request = Net::HTTP::Get.new(uri.request_uri)
      request['User-Agent'] = USER_AGENT
      request['Accept']     = 'text/html,application/xhtml+xml;q=0.9,*/*;q=0.8'

      response = http.request(request)
      status   = response.code.to_i

      case status
      when 200
        encoding = response.type_params['charset'] || 'UTF-8'
        body = response.body.force_encoding(encoding).encode('UTF-8', invalid: :replace, undef: :replace)
        Nokogiri::HTML(body)
      when 301, 302, 303, 307, 308
        return nil if max_redirects.zero?

        location = response['location']
        location = URI.join(url, location).to_s if location && !location.start_with?('http')
        fetch_html(location, max_redirects: max_redirects - 1, retries: retries) if location
      when *RETRYABLE_STATUSES
        if retries.positive?
          Rails.logger.warn("[#{self.class.name}] HTTP #{status} for #{url}, retrying (#{retries} left)")
          sleep RETRY_DELAY
          fetch_html(url, max_redirects: max_redirects, retries: retries - 1)
        else
          Rails.logger.warn("[#{self.class.name}] HTTP #{status} for #{url}, out of retries")
          fetch_failed("HTTP #{status}")
        end
      else
        Rails.logger.warn("[#{self.class.name}] HTTP #{status} for #{url}")
        fetch_failed("HTTP #{status}")
      end
    rescue => e
      if retries.positive?
        Rails.logger.warn("[#{self.class.name}] Fetch error #{url}: #{e.message}, retrying (#{retries} left)")
        sleep RETRY_DELAY
        fetch_html(url, max_redirects: max_redirects, retries: retries - 1)
      else
        Rails.logger.error("[#{self.class.name}] Fetch error #{url}: #{e.message}, out of retries")
        fetch_failed(e.message)
      end
    end

    # Returns a Nokogiri::XML::Document of the RSS feed, or nil on failure.
    # Follows up to max_redirects 3xx responses (e.g. www → CDN redirects).
    # Callers access items via doc.css('item'). Same retry reasoning as
    # fetch_html above.
    def fetch_rss(url, max_redirects: 5, retries: MAX_RETRIES)
      uri = URI.parse(url)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl      = (uri.scheme == 'https')
      http.open_timeout = TIMEOUT
      http.read_timeout = TIMEOUT
      response = http.get(uri.request_uri, 'User-Agent' => USER_AGENT)
      status   = response.code.to_i

      case status
      when 200
        Nokogiri::XML(response.body)
      when 301, 302, 303, 307, 308
        return nil if max_redirects.zero?

        location = response['location']
        location = URI.join(url, location).to_s if location && !location.start_with?('http')
        fetch_rss(location, max_redirects: max_redirects - 1, retries: retries) if location
      when *RETRYABLE_STATUSES
        if retries.positive?
          Rails.logger.warn("[#{self.class.name}] RSS HTTP #{status} for #{url}, retrying (#{retries} left)")
          sleep RETRY_DELAY
          fetch_rss(url, max_redirects: max_redirects, retries: retries - 1)
        else
          Rails.logger.warn("[#{self.class.name}] RSS HTTP #{status} for #{url}, out of retries")
          fetch_failed("HTTP #{status}")
        end
      else
        Rails.logger.warn("[#{self.class.name}] RSS HTTP #{status} for #{url}")
        fetch_failed("HTTP #{status}")
      end
    rescue => e
      if retries.positive?
        Rails.logger.warn("[#{self.class.name}] RSS error #{url}: #{e.message}, retrying (#{retries} left)")
        sleep RETRY_DELAY
        fetch_rss(url, max_redirects: max_redirects, retries: retries - 1)
      else
        Rails.logger.error("[#{self.class.name}] RSS error #{url}: #{e.message}, out of retries")
        fetch_failed(e.message)
      end
    end

    # "Dal 29 Maggio al 31 Maggio 2026", "29 Maggio - 1 Giugno 2026",
    # "29 Maggio 2026", "sabato 29 maggio 2026"
    # reference: the date a year-less date is judged against. News scrapers
    # pass the article's publication date; without it, an article read more
    # than 7 days after the event it describes got that event bumped to NEXT
    # year (10 public events misdated into 2027, found 2026-12-23).
    def parse_italian_date_range(text, reference: Date.today)
      return nil if text.blank?

      t = text.downcase.strip.gsub(/\s+/, ' ')

      # Range: "dal 29 maggio al 31 maggio 2026" or "29 maggio - 1 giugno 2026"
      # Tagged source: :range -- both ends are explicitly stated by the site
      # itself, so a start date far in the past is legitimate (a long-running
      # exhibition/market) rather than a sign the regex grabbed the wrong
      # date. Callers should skip any "start too old" guard for this source.
      range_re = /(?:dal?\s+)?(?:\w+\s+)?(\d{1,2})\s+(\w+)(?:\s+(\d{4}))?\s+(?:al?|-|–)\s+(?:\w+\s+)?(\d{1,2})\s+(\w+)\s+(\d{4})/
      if (m = t.match(range_re))
        year    = m[6].to_i
        s_month = ITALIAN_MONTHS[m[2]] or return nil
        e_month = ITALIAN_MONTHS[m[5]] or return nil
        s_year  = m[3].present? ? m[3].to_i : year
        return { start: Date.new(s_year, s_month, m[1].to_i),
                 end: Date.new(year, e_month, m[4].to_i),
                 source: :range }
      end

      # Single day with year: "29 maggio 2026" (optional weekday prefix)
      single_re = /(?:\w+\s+)?(\d{1,2})\s+(\w+)\s+(\d{4})/
      if (m = t.match(single_re))
        month = ITALIAN_MONTHS[m[2]] or return nil
        d = Date.new(m[3].to_i, month, m[1].to_i)
        return { start: d, end: d, source: :single }
      end

      # Single day without year: "domenica 12 luglio", "12 luglio"
      # Assume the reference date's year; roll to the next year only if the
      # date is more than 7 days before the reference (a December article
      # announcing "9 maggio" means next May). A date that is then in the past
      # is left in the past, so callers' past-event guards drop it.
      # No source: :range here -- ambiguous, could be the regex latching onto
      # an unrelated date elsewhere on the page, so callers should still
      # guard against an implausibly old start.
      month_names = ITALIAN_MONTHS.keys.join('|')
      yearless_re = /(?:\w+\s+)?(\d{1,2})\s+(#{month_names})\b/
      if (m = t.match(yearless_re))
        month = ITALIAN_MONTHS[m[2]] or return nil
        candidate = begin
          Date.new(reference.year, month, m[1].to_i)
        rescue ArgumentError
          return nil
        end
        candidate = Date.new(reference.year + 1, month, m[1].to_i) if candidate < reference - 7
        return { start: candidate, end: candidate, source: :single }
      end

      nil
    rescue ArgumentError
      nil
    end

    # "04/04/2026" or "04/04/2026 - 06/04/2026"
    def parse_slash_date_range(text)
      return nil if text.blank?

      if (m = text.match(%r{(\d{1,2})/(\d{1,2})/(\d{4})\s*[-–]\s*(\d{1,2})/(\d{1,2})/(\d{4})}))
        { start: Date.new(m[3].to_i, m[2].to_i, m[1].to_i),
          end: Date.new(m[6].to_i, m[5].to_i, m[4].to_i) }
      elsif (m = text.match(%r{(\d{1,2})/(\d{1,2})/(\d{4})}))
        d = Date.new(m[3].to_i, m[2].to_i, m[1].to_i)
        { start: d, end: d }
      end
    rescue ArgumentError
      nil
    end

    # Records why a source could not be read; returns nil for the caller.
    def fetch_failed(reason)
      @fetch_error = reason
      nil
    end

    # Saturday and Sunday meant by "weekend" / "fine settimana" in an article
    # published on pub_date. On a Saturday or Sunday that is the weekend under
    # way, unless the text says "prossimo" (a Saturday 26 December article was
    # filed under 2-3 January, found 2026-12-29).
    def weekend_for(text, pub_date)
      saturday = if pub_date.sunday?
                   pub_date - 1
                 else
                   pub_date + ((6 - pub_date.wday) % 7)
                 end
      saturday += 7 if (pub_date.saturday? || pub_date.sunday?) && text.match?(/prossimo\s+(?:fine\s+settimana|week-?end)/i)
      { start: saturday, end: saturday + 1 }
    end

    def clean_text(str)
      return nil if str.nil?

      str.gsub(/[[:space:]]+/, ' ').strip.presence
    end
  end
end
