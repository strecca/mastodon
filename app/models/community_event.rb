# == Schema Information
#
# Table name: community_events
#
#  id                 :bigint           not null, primary key
#  category           :jsonb            not null
#  contact_info_1     :string           not null
#  contact_info_2     :string
#  event_date         :datetime         not null
#  event_description  :text
#  event_name         :string           not null
#  location_town_city :string           not null
#  status             :integer          default("pending"), not null
#  telephone          :string
#  website            :string
#  image_media_ids    :bigint           default([]), is an Array
#  event_time         :string(5)
#  parent_event_id    :bigint
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  account_id         :bigint           not null
#
# Indexes
#
#  index_community_events_on_account_id          (account_id)
#  index_community_events_on_category            (category) USING gin
#  index_community_events_on_created_at          (created_at)
#  index_community_events_on_event_date          (event_date)
#  index_community_events_on_location_town_city  (location_town_city)
#  index_community_events_on_status              (status)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class CommunityEvent < ApplicationRecord
  CATEGORY_KEY = 'events'

  include CommunitySearchable

  belongs_to :account
  has_many :entry_translations, class_name: 'CommunityEntryTranslation',
                                as: :translatable, dependent: :destroy

  # One level only: a sub-event (one concert in a festival programme) points
  # at its main event; a main event can't itself be a sub-event.
  belongs_to :parent_event, class_name: 'CommunityEvent', optional: true, inverse_of: :sub_events
  has_many :sub_events, class_name: 'CommunityEvent', foreign_key: :parent_event_id,
                        inverse_of: :parent_event, dependent: :nullify

  # Scraped events start as ['community'] until CommunityEventCategorizer
  # files them under the real categories in config.json.
  UNCATEGORIZED = ['community'].freeze

  TIME_FORMAT = /\A([01]\d|2[0-3]):[0-5]\d\z/

  before_validation :normalize_event_time

  enum :status, { pending: 0, approved: 1, rejected: 2 }, default: :pending

  def image_media_attachments
    MediaAttachment.where(id: Array(image_media_ids))
  end

  validates :category, presence: true
  validates :event_name, presence: true
  validates :event_description, presence: true
  validates :location_town_city, presence: true
  validates :contact_info_1, presence: true, unless: :auto_imported?
  validates :event_date, presence: true
  validates :event_time, format: { with: TIME_FORMAT }, allow_blank: true
  validate :end_date_not_before_start
  validate :parent_event_is_valid

  private

  # Accepts "15", "15.30", "15:30", "9:05" (posters, older clients) and stores
  # "HH:MM"; anything else is left as typed so validation reports it.
  def normalize_event_time
    raw = event_time.to_s.strip
    return self.event_time = nil if raw.empty?

    m = raw.match(/\A(\d{1,2})(?:[.:h](\d{2}))?\z/)
    self.event_time = format('%<h>02d:%<m>02d', h: m[1].to_i, m: m[2].to_i) if m
  end

  def end_date_not_before_start
    return if end_date.blank? || event_date.blank?

    errors.add(:end_date, 'cannot be before the event date') if end_date.to_date < event_date.to_date
  end

  def parent_event_is_valid
    return if parent_event_id.blank?

    if parent_event_id == id
      errors.add(:parent_event, 'cannot be the event itself')
    elsif parent_event.nil?
      errors.add(:parent_event, 'does not exist')
    elsif parent_event.parent_event_id.present?
      errors.add(:parent_event, 'is itself part of another event')
    elsif persisted? && sub_events.exists?
      errors.add(:parent_event, 'cannot be set on an event that has its own sub-events')
    end
  end
end
