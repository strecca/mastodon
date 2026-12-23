# frozen_string_literal: true

# Generates a daily AI newspaper digest from scraped community events.
# Calls the Anthropic API (Claude) to write a bilingual (IT/EN) digest
# in newspaper-column style, then stores it in community_daily_digests.
#
# Usage:
#   DailyDigestService.new.generate              # today
#   DailyDigestService.new.generate(date: Date.yesterday)

class DailyDigestService
  class Error < StandardError
  end

  MAX_TOKENS     = 4096
  LOOKAHEAD_DAYS = 60

  # Fallback when config/daily_digest.yml has no digest_model (see there).
  DEFAULT_MODEL = 'claude-sonnet-5-6'

  # Live evidence 2026-09-03: a rejected response (validate_output! failing)
  # is not reliably a token-budget problem -- reproducing a same-day failure
  # with identical input succeeded cleanly on the next call, using well under
  # half of MAX_TOKENS (stop_reason: end_turn, not max_tokens). This is
  # sampling variance in the model occasionally conflating the two language
  # fields, not something more tokens fixes. A same-request retry is the
  # right defense; MAX_ATTEMPTS bounds it so a persistent problem (bad API
  # key, systemic issue) still reaches the dead-job alert instead of retrying
  # forever.
  MAX_ATTEMPTS = 3

  # A genuine 250-400 word article is comfortably north of this even in a
  # terse style. Anything shorter is far more likely a truncated response
  # than an intentionally brief one.
  MIN_ARTICLE_CHARS = 500

  # Found live 2026-10-17: the old single-accented-character check
  # (ITALIAN_ACCENTED_CHARS) rejected every single attempt, every day,
  # whenever any event title/venue legitimately contained an accent that a
  # faithful translation correctly preserves (e.g. "liberta" in a quoted
  # Italian song-festival title, "si" in a quoted song title) -- a
  # deterministic false positive, not sampling variance, so retries could
  # never recover ("Scheduler::DailyDigestScheduler ... English article
  # contains Italian text"). Replaced with a sentence-level Italian-prose
  # detector below: it looks for a genuinely Italian *sentence* (several
  # Italian function words clustered together), not just one accented
  # character anywhere. Tuned and verified 2026-10-17 against all 84 real
  # stored digests (CommunityDailyDigest) plus constructed cases: zero
  # false positives on legitimate quoted Italian titles/venues (including a
  # bilingual book title with an English gloss in parentheses, the
  # trickiest real case found), while still catching the original
  # 2026-09-03 failure shape (an untranslated Italian sentence/paragraph
  # left in the "English" response) with or without a paragraph break
  # before it.
  ITALIAN_FUNCTION_WORDS = %w(
    che non sono e è era ho hanno anche ancora però perché quando con per
    del della dei delle degli nel nella sul sulla il lo gli la le un una uno
    questo questa molto di da in su
  ).to_set.freeze

  # A sentence shorter than this is too easily dominated by one quoted
  # Italian title/phrase (e.g. a 6-word sentence that's just an Italian
  # book title plus its English gloss) -- found live 2026-10-17 tuning
  # against real digests, see ITALIAN_FUNCTION_WORDS comment above.
  MIN_SENTENCE_WORDS = 10

  # Require this many actual function-word matches, not just a high ratio
  # on a tiny sample -- same reasoning as MIN_SENTENCE_WORDS, belt-and-suspenders.
  MIN_ITALIAN_MATCHES = 3

  MAX_ITALIAN_SHARE = 0.25

  # The mirror-image check for the Italian article. Found 2026-12-23 testing
  # Sonnet 5.6: in 3 of 4 tries it appended an "In English" summary to the
  # Italian article, which would publish inside the Italian edition (the
  # English edition is a separate translation call). Same sentence-level
  # method and thresholds as the Italian detector, so a quoted English event
  # title inside Italian prose doesn't trip it.
  ENGLISH_FUNCTION_WORDS = %w(
    the and of to is are was were with for this that these those you your
    we our from will would at on by it its be been has have can there here
    what which who when
  ).to_set.freeze

  ENGLISH_HEADING = /^[\s*#_>-]*(in english|english version|english summary)\b/i

  # Single-field schema, reused for both the Italian article and the English
  # translation -- two separate calls now, see #generate. 2026-09-03: the
  # combined {it, en} schema let the model conflate the two fields (dump
  # unfinished Italian into "en") often enough that 3 retries in a row still
  # failed, repeatedly, on multiple different days. Asking for one language
  # per call removes that failure mode structurally instead of hoping a
  # retry avoids it.
  TEXT_OUTPUT_SCHEMA = {
    type: 'object',
    properties: { text: { type: 'string' } },
    required: %w(text),
    additionalProperties: false,
  }.freeze

  SYSTEM_PROMPT = <<~SYSTEM
    You are the editorial voice of MiaCivezza.com - a private, members-only community
    platform for people with roots in, or deep ties to, the Imperia province and the
    Ligurian Riviera of northwestern Italy. "Mia Civezza" takes its name from the small
    hilltop village of Civezza, a few kilometres inland from San Lorenzo al Mare.

    The community includes:
    - Italian residents of the Imperia area (San Lorenzo al Mare, Civezza, Diano Marina,
      Imperia, Arma di Taggia, and surrounding towns)
    - Italians who have emigrated abroad but maintain strong ties to the region
    - Non-Italian partners, friends, and admirers of this corner of Liguria

    The site's character:
    - Warm, welcoming, and genuinely local - not a generic news aggregator
    - Bilingual (Italian primary, English secondary) because many members read both
    - Community-spirited: celebrates local culture, food, festivals, olive harvests,
      the sea, the hills, and the rhythms of Ligurian life
    - Non-commercial and non-political - focused on connection, not controversy
    - The tone of a knowledgeable local friend who loves the area deeply

    When writing the daily digest:
    - Write as if addressed to people who care about this specific place, not Italy in general
    - Reference local landmarks, traditions, and seasonal context naturally where relevant
    - The Italian version should feel like a local would write it - not translated Italian
    - The English version should help non-Italian-speaking members feel included
    - Never fabricate events, dates, or details beyond what is provided
  SYSTEM

  def generate(date: Date.today)
    events  = fetch_events(date)
    ongoing = fetch_ongoing_events(date)

    # Only skip the whole edition if there is truly nothing to say. Found
    # live 2026-09-30: bailing out purely on `events.empty?` meant a day
    # where every upcoming event already had digest_announced_at set (from
    # the previous day's coverage) produced NO digest at all, even though
    # events were still genuinely ongoing -- the scheduler "succeeded" in
    # 0.004s without ever calling Claude, and the site showed "not
    # available for this date" for a date that should have had an edition.
    return nil if events.empty? && ongoing.empty?

    if events.any?
      it_text = call_claude_with_retries(italian_prompt(date, events)) { |text| validate_article!(text, language: 'Italian') }
      en_text = call_claude_with_retries(translation_prompt(it_text)) { |text| validate_translation!(text, source_length: it_text.length) }
    else
      # Nothing new entered the lookahead window today -- skip the Claude
      # call entirely (nothing to narrate) and let a short deterministic
      # intro plus the Ongoing Events paragraph carry the whole edition.
      it_text = no_new_events_intro(date, locale: :it)
      en_text = no_new_events_intro(date, locale: :en)
    end

    it_text = "#{it_text}\n\n#{ongoing_paragraph(ongoing, locale: :it)}" if ongoing.any?
    en_text = "#{en_text}\n\n#{ongoing_paragraph(ongoing, locale: :en)}" if ongoing.any?

    digest = CommunityDailyDigest.find_or_initialize_by(digest_date: date)
    digest.content_it    = it_text
    digest.content_en    = en_text
    digest.article_count = events.size
    digest.generated_at  = Time.current
    digest.save!

    # Mark these events as covered so tomorrow's fetch_events excludes them --
    # a long-running event shouldn't get a fresh AI-narrated mention every
    # day it happens to still fall in the lookahead window. Once it's been
    # announced once, it either drops out entirely (single-day/no end_date)
    # or graduates to the terse "Ongoing Events" line via fetch_ongoing_events
    # below, which is independent of this flag.
    CommunityEvent.where(id: events.map(&:id)).update_all(digest_announced_at: Time.current) if events.any?

    digest
  end

  private

  # All approved events, scraped or member-submitted. Until 2026-12-23 this
  # read only auto_imported events, so no member-added event (or poster
  # event) ever reached the digest.
  def fetch_events(date)
    CommunityEvent
      .includes(:parent_event)
      .where(status: :approved)
      .where(event_date: date..LOOKAHEAD_DAYS.days.from_now(date))
      .where(digest_announced_at: nil)
      .order(event_date: :asc)
      .limit(30)
  end

  # Events already underway (started before today) that haven't ended yet.
  # Independent of digest_announced_at -- a long-running event whose start
  # date was already in the past when it was imported never qualifies for
  # fetch_events at all (event_date < date fails that range), so it needs
  # its own path onto the digest rather than depending on ever having been
  # "announced" there first.
  def fetch_ongoing_events(date)
    CommunityEvent
      .where(status: :approved)
      .where.not(end_date: nil)
      .where('event_date < ? AND end_date >= ?', date, date)
      .order(end_date: :asc)
      .limit(20)
  end

  def ongoing_paragraph(events, locale:)
    if locale == :it
      items = events.map { |e| "#{e.event_name} (ancora in corso fino al #{fmt_date(e.end_date, :it)})" }
      "**Eventi in corso:** #{items.join('; ')}."
    else
      items = events.map { |e| "#{e.event_name} (still running through #{fmt_date(e.end_date, :en)})" }
      "**Ongoing Events:** #{items.join('; ')}."
    end
  end

  def fmt_date(date, locale)
    I18n.l(date.to_date, format: :long, locale: locale)
  rescue I18n::ArgumentError, I18n::MissingTranslationData
    date.to_date.strftime(locale == :it ? '%-d %B %Y' : '%B %-d, %Y')
  end

  def no_new_events_intro(date, locale:)
    formatted = fmt_date(date, locale)
    if locale == :it
      "**#{formatted}** — Nessun nuovo evento in programma per oggi, ma la comunità continua a muoversi."
    else
      "**#{formatted}** — No new events on the calendar today, but the community keeps moving."
    end
  end

  def fetch_recent_newsletter(_date)
    CommunityNewsletter.for_digest.order(published_on: :desc).first
  end

  def italian_prompt(date, events)
    events_text = events.map do |e|
      lines = ["- #{e.event_name}"]
      lines << "  Data: #{e.event_date.strftime('%-d %B %Y')}"
      lines << "  Ora: #{e.event_time}" if e.event_time.present?
      lines << "  Fine: #{e.end_date.strftime('%-d %B %Y')}" if e.end_date.present? && e.end_date.to_date != e.event_date.to_date
      lines << "  Luogo: #{e.location_town_city}" if e.location_town_city.present?
      lines << "  Fonte: #{e.source_name}" if e.source_name.present?
      lines << "  Parte del programma: #{e.parent_event.event_name}" if e.parent_event&.approved?
      lines << "  Descrizione: #{e.event_description.truncate(300)}" if e.event_description.present?
      lines.join("\n")
    end.join("\n\n")

    newsletter      = fetch_recent_newsletter(date)
    newsletter_note = if newsletter
                        url = "https://#{Rails.configuration.x.web_domain}/newsletters/#{newsletter.slug}"
                        "NEWSLETTER DELLA COMUNITA': \"#{newsletter.title}\" di #{newsletter.author_name} (#{url})\nRiepilogo: #{newsletter.digest_summary}"
                      end

    newsletter_section = newsletter_note ? <<~NL : ''
      C'e' anche una newsletter recente della comunita':

      #{newsletter_note}

      Apri il testo del digest con un paragrafo breve e caloroso che invita i lettori a leggere la newsletter. Incorpora il link usando ESATTAMENTE il formato markdown: [Leggi la newsletter](#{url}) - non incollare l'URL come testo nudo. Poi prosegui con gli eventi.

    NL

    <<~PROMPT
      Sei il redattore di MiaCivezza.com, un sito di comunità dedicato alle persone con legami con la regione di Imperia e della Liguria nordoccidentale, e agli italiani che vivono all'estero.

      Oggi è #{begin
        I18n.l(date, format: :long, locale: :it)
      rescue
        date.strftime('%-d %B %Y')
      end}.

      Di seguito trovi gli eventi comunitari in arrivo, raccolti da fonti locali come Comune di San Lorenzo al Mare, CentroItalia e La Voce di Imperia.

      #{newsletter_section}EVENTI IN PROGRAMMA:
      #{events_text}

      Scrivi un caldo e coinvolgente notiziario quotidiano in stile giornale locale. Requisiti:
      - Scritto in italiano, 250-400 parole
      - Tono accogliente e spirito comunitario
      - Metti in risalto gli eventi più significativi
      - Raggruppa per tema o vicinanza di data se naturale; gli eventi con "Parte del programma" vanno presentati insieme, sotto il loro evento principale
      - Se un evento ha un orario ("Ora"), indicalo
      - Stile: la base del tono è la stagione e l'atmosfera dei luoghi (il mare d'inverno o d'estate, i caruggi, l'entroterra, le feste e i ritmi dell'anno ligure): parti da lì per dare colore, con immagini vivide e il tono di un amico del posto, non di un comunicato stampa
      - Arricchisci con i dettagli forniti per ogni evento, ma mai fatti nuovi: niente primati, classifiche, storia, nomi, orari o caratteristiche dei luoghi che non compaiono sopra. Nel dubbio, lascia fuori il dettaglio
      - Un titoletto per ogni sezione, aperto da una sola emoji adatta
      - Scrivi SOLO in italiano. Non aggiungere riassunti o sezioni in inglese: la traduzione inglese viene fatta separatamente
      - Concludi con un invito a visitare miacivezza.com per ulteriori dettagli
    PROMPT
  end

  def translation_prompt(italian_text)
    <<~PROMPT
      Translate the following Italian community newspaper article into English. This is a faithful translation, not a rewrite or summary -- keep the same warm, community-newspaper tone, the same content, the same length, and the same paragraph structure. Preserve any markdown links exactly as they appear (do not translate the URL, only the link text if appropriate).

      #{italian_text}
    PROMPT
  end

  def call_claude_with_retries(prompt, &validator)
    attempt = 0
    begin
      attempt += 1
      call_claude(prompt, &validator)
    rescue Error => e
      if attempt < MAX_ATTEMPTS
        Rails.logger.warn("[DailyDigest] Attempt #{attempt} failed (#{e.message}), retrying...")
        retry
      end
      raise
    end
  end

  def call_claude(prompt)
    config  = Rails.configuration.x.daily_digest.anthropic
    api_key = config[:api_key]
    model   = config[:digest_model].presence || DEFAULT_MODEL

    raise Error, 'ANTHROPIC_API_KEY not configured in .env.production' if api_key.blank?

    client = Anthropic::Client.new(api_key: api_key)

    response = client.messages.create(
      model: model,
      max_tokens: MAX_TOKENS,
      system: SYSTEM_PROMPT,
      messages: [{ role: 'user', content: prompt }],
      output_config: { format: { type: 'json_schema', schema: TEXT_OUTPUT_SCHEMA } }
    )

    text = parse_response(response)
    yield text
    text
  rescue Anthropic::Errors::APIStatusError, Anthropic::Errors::APIConnectionError => e
    raise Error, "Anthropic API error: #{e.message}"
  end

  # Sonnet 5.x replies with a ThinkingBlock before the TextBlock (found
  # 2026-12-23: reading content.first raised NoMethodError 'text' for
  # ThinkingBlock), so pick the text block by type, never by position.
  def parse_response(response)
    raw    = response.content.find { |block| block.type.to_s == 'text' }&.text.to_s
    result = JSON.parse(raw)
    result['text'].to_s.strip
  rescue JSON::ParserError => e
    raise Error, "JSON parse error: #{e.message}"
  end

  # Guards against a truncated response being saved as if it were a real
  # digest. Seen live 2026-08-22: MAX_TOKENS ran out mid-article, producing
  # a response that parses as valid JSON but is silently wrong.
  def validate_article!(text, language:)
    raise Error, "#{language} article too short (#{text.length} chars) - response likely truncated" if text.length < MIN_ARTICLE_CHARS
    return unless language == 'Italian'

    raise Error, 'Italian article contains an English section heading - the model added its own translation' if text.match?(ENGLISH_HEADING)

    sentence = language_sentence(text, ENGLISH_FUNCTION_WORDS)
    raise Error, "Italian article contains an English sentence - the model added its own translation: #{sentence.strip.truncate(120).inspect}" if sentence
  end

  # Live evidence 2026-09-03: a translation can clear MIN_ARTICLE_CHARS on
  # its own (555 chars) while still being cut off mid-sentence -- it was
  # only 23% the length of the Italian source it was translating. A real
  # translation should land in the same ballpark as its source, not just
  # above some absolute floor.
  MIN_TRANSLATION_RATIO = 0.6

  def validate_translation!(text, source_length:)
    raise Error, "English article too short (#{text.length} chars) - response likely truncated" if text.length < MIN_ARTICLE_CHARS

    if (sentence = language_sentence(text, ITALIAN_FUNCTION_WORDS))
      Rails.logger.warn("[DailyDigest] rejected translation, Italian sentence: #{sentence.strip.truncate(200)}")
      raise Error, "English article contains an Italian sentence - translation likely failed: #{sentence.strip.truncate(120).inspect}"
    end

    return unless text.length < source_length * MIN_TRANSLATION_RATIO

    raise Error, "English translation too short relative to its source (#{text.length} chars vs #{source_length} chars Italian) - response likely truncated"
  end

  # Finds a sentence that reads as genuinely written in the language whose
  # function words are given: enough of them, clustered densely enough, in
  # one sentence. Markdown link text is stripped first since event/newsletter
  # titles legitimately stay there (e.g. [Leggi la newsletter](url)) -- see
  # ITALIAN_FUNCTION_WORDS comment for the tuning story.
  def language_sentence(text, function_words)
    clean = text.gsub(/\[[^\]]*\]\([^)]*\)/, '')
    clean.split(/(?<=[.!?])\s+/).find do |sentence|
      words = sentence.downcase.scan(/\p{L}+/)
      next false if words.size < MIN_SENTENCE_WORDS

      matches = words.count { function_words.include?(_1) }
      next false if matches < MIN_ITALIAN_MATCHES

      matches.fdiv(words.size) > MAX_ITALIAN_SHARE
    end
  end
end
