class Api::V1::CommunityEventsController < Api::BaseController
  CATEGORY_KEY = 'events'
  MODEL = CommunityEvent

  include CommunityCategoryController

  before_action :require_user!, only: [:poster_access, :read_poster]
  before_action :require_poster_access!, only: [:read_poster]

  # GET /api/v1/community_events/poster_access -- whether to show the
  # "Read a poster" button (each read is a paid Claude call).
  def poster_access
    render json: { allowed: poster_access? }
  end

  # POST /api/v1/community_events/read_poster { media_id } -- reads a photo
  # the member just uploaded and returns suggested fields; saves nothing.
  def read_poster
    media = MediaAttachment.find_by(id: params[:media_id], account: current_account)
    return render json: { error: I18n.t('community_events.poster_not_found') }, status: 404 if media.nil?

    render json: CommunityEventPosterReader.new.read(media)
  rescue CommunityEventPosterReader::Error => e
    Rails.logger.warn("[PosterReader] #{e.message}")
    render json: { error: I18n.t('community_events.poster_unreadable') }, status: 422
  end

  private

  # Admins, moderators (Barbara) and trusted members.
  def poster_access?
    current_user&.can?(:administrator) || current_user&.can?(:manage_reports) || trusted?
  end

  def require_poster_access!
    render json: { error: 'Forbidden' }, status: 403 unless poster_access?
  end

  def sort_for(sort)
    case sort
    when 'past'   then [:event_date, :desc]
    when 'newest' then [:created_at, :desc]
    when 'az'     then [:event_name, :asc]
    else               [:event_date, :asc]
    end
  end

  # Capped at 2, not the usual 3 -- Events intentionally allows fewer photos
  # per entry than other categories.
  def max_media_ids
    2
  end

  def entry_params
    params.require(:entry).permit(:event_name, :event_description, :event_date, :end_date, :event_time,
                                  :parent_event_id, :location_town_city, :contact_info_1, :contact_info_2,
                                  :website, :telephone, category: [])
  end

  # ?from=YYYY-MM-DD keeps events still running on or after that day (the
  # calendar asks for a window instead of the oldest N events: with ~400
  # events it showed nothing after 2026-09-20 until 2026-12-23).
  # ?main_only=1 leaves out sub-events (the "Part of" picker).
  def index_scope(scope)
    from = begin
      Date.iso8601(params[:from].to_s)
    rescue Date::Error
      nil
    end
    scope = scope.where('COALESCE(community_events.end_date, community_events.event_date) >= ?', from.beginning_of_day) if from
    scope = scope.where(parent_event_id: nil) if ActiveModel::Type::Boolean.new.cast(params[:main_only])
    scope
  end

  # Only the main event's owner, an admin, or a trusted member/steward may
  # attach a sub-event to it, so nobody can hang their own listing off, say,
  # the Comune's festival.
  def entry_extra_error(entry)
    return nil unless entry.parent_event_id_changed? && entry.parent_event_id.present?

    parent = CommunityEvent.find_by(id: entry.parent_event_id)
    return nil if parent.nil? # the model validation reports it
    return nil if parent.account_id == current_account.id
    return nil if current_user&.can?(:administrator) || trusted? || steward?

    I18n.t('community_events.sub_event_not_owner')
  end

  def serialize(e, detail: true)
    base = base_entry_fields(e).merge(
      category: e.category,
      event_name: e.event_name,
      event_date: e.event_date&.iso8601,
      event_time: e.event_time,
      end_date: e.end_date&.iso8601,
      location_town_city: e.location_town_city
    )

    return base unless detail

    base.merge(
      event_description: e.event_description,
      parent_event_id: e.parent_event_id&.to_s,
      parent_event: e.parent_event&.approved? ? event_link(e.parent_event) : nil,
      sub_events: e.sub_events.approved.order(:event_date, :event_time).map { |sub| event_link(sub) },
      contact_info_1: e.contact_info_1,
      contact_info_2: e.contact_info_2,
      website: e.website,
      telephone: e.telephone,
      source_url: e.source_url,
      source_name: e.source_name,
      auto_imported: e.auto_imported,
      translations: translations_for(e)
    )
  end

  def event_link(event)
    { id: event.id.to_s, event_name: event.event_name, event_date: event.event_date&.iso8601,
      event_time: event.event_time, end_date: event.end_date&.iso8601 }
  end
end
