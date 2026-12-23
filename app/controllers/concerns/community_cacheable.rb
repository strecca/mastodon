# frozen_string_literal: true

# Provides Redis list-response caching and slim column selection for
# community category controllers.
#
# Including controllers must define CATEGORY_KEY.
#
# How it works:
#  - index reads list_columns from config.json (show_in_list: true fields only)
#    and applies them as a SELECT so large text fields are never loaded for lists
#  - the serialized list response is cached in Redis for 5 minutes keyed by
#    category + sort + query + page
#  - cache is invalidated by incrementing a version counter any time an entry
#    is written (create/update/destroy) or when a moderation status change
#    happens via the model callback in CommunitySearchable
#
# To add a field to list output: set show_in_list: true in config.json and
# restart mastodon-web.
module CommunityCacheable
  extend ActiveSupport::Concern

  BASE_LIST_COLS = %w(id account_id status created_at updated_at).freeze
  LIST_CACHE_PARAMS = %i(sort q page per_page from main_only).freeze

  included do
    class_attribute :_cd_list_columns, :_cd_list_field_names, instance_accessor: false

    config_path = Rails.root.join(
      'app', 'javascript', 'flavours', 'glitch', 'features',
      "community_#{self::CATEGORY_KEY}", 'config.json'
    )

    if File.exist?(config_path)
      cfg_fields = JSON.parse(File.read(config_path)).fetch('fields', [])
      list_names = cfg_fields.select { |f| f['show_in_list'] }.map { |f| f['db_name'] }

      self._cd_list_columns     = (BASE_LIST_COLS + list_names).map(&:to_sym)
      self._cd_list_field_names = list_names
    end
  end

  private

  # Columns to SELECT for list queries — skips large text-only detail fields
  def list_columns
    self.class._cd_list_columns
  end

  # Field names that belong in a list-view JSON response
  def list_field_names
    self.class._cd_list_field_names || []
  end

  # Cache key includes a version counter so a single Redis INCREMENT
  # invalidates all pages/sorts/queries for this category at once.
  def list_cache_key
    v = Rails.cache.read("community:#{self.class::CATEGORY_KEY}:list:v", raw: true).to_i
    # Every param that changes the result must be in the key. per_page was
    # missing until 2026-12-23, so a 5-item widget request and the calendar's
    # 500-item request could be served each other's cached answer.
    "community:#{self.class::CATEGORY_KEY}:list:v#{v}:#{params.slice(*LIST_CACHE_PARAMS).to_unsafe_h}"
  end

  # Wraps the index action body — executes the block only on cache miss.
  def cached_list(&block)
    Rails.cache.fetch(list_cache_key, expires_in: 5.minutes, &block)
  end

  # Called after any write that changes what the list shows.
  def invalidate_list_cache
    Rails.cache.increment("community:#{self.class::CATEGORY_KEY}:list:v")
  end

  # Injects fresh translation data into a cached list result.
  # Called OUTSIDE cached_list so translations are always current even when
  # the entry data is served from cache.
  def inject_list_translations(result, translatable_type)
    entry_ids = result[:entries].map { |e| e[:id] }
    return if entry_ids.empty?

    translations_by_id = CommunityEntryTranslation
      .where(translatable_type: translatable_type, translatable_id: entry_ids)
      .each_with_object({}) do |t, h|
        (h[t.translatable_id] ||= {})[t.locale] ||= {}
        h[t.translatable_id][t.locale][t.field_name] = t.translated_text
      end

    result[:entries].each { |e| e[:translations] = translations_by_id[e[:id]] || {} }
  end
end
