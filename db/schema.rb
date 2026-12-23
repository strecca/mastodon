# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_23_120000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pg_trgm"

  create_table "account_aliases", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "acct", default: "", null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "uri", default: "", null: false
    t.index ["account_id", "uri"], name: "index_account_aliases_on_account_id_and_uri", unique: true
  end

  create_table "account_conversations", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "conversation_id", null: false
    t.bigint "last_status_id"
    t.integer "lock_version", default: 0, null: false
    t.bigint "participant_account_ids", default: [], null: false, array: true
    t.bigint "status_ids", default: [], null: false, array: true
    t.boolean "unread", default: false, null: false
    t.index ["account_id", "conversation_id", "participant_account_ids"], name: "index_unique_conversations", unique: true
    t.index ["conversation_id"], name: "index_account_conversations_on_conversation_id"
  end

  create_table "account_deletion_requests", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id"], name: "index_account_deletion_requests_on_account_id"
  end

  create_table "account_domain_blocks", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.string "domain", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id", "domain"], name: "index_account_domain_blocks_on_account_id_and_domain", unique: true
  end

  create_table "account_migrations", force: :cascade do |t|
    t.bigint "account_id"
    t.string "acct", default: "", null: false
    t.datetime "created_at", precision: nil, null: false
    t.bigint "followers_count", default: 0, null: false
    t.bigint "target_account_id"
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id"], name: "index_account_migrations_on_account_id"
    t.index ["target_account_id"], name: "index_account_migrations_on_target_account_id", where: "(target_account_id IS NOT NULL)"
  end

  create_table "account_moderation_notes", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.text "content", null: false
    t.datetime "created_at", precision: nil, null: false
    t.bigint "target_account_id", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id"], name: "index_account_moderation_notes_on_account_id"
    t.index ["target_account_id"], name: "index_account_moderation_notes_on_target_account_id"
  end

  create_table "account_notes", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.text "comment", null: false
    t.datetime "created_at", precision: nil, null: false
    t.bigint "target_account_id", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id", "target_account_id"], name: "index_account_notes_on_account_id_and_target_account_id", unique: true
    t.index ["target_account_id"], name: "index_account_notes_on_target_account_id"
  end

  create_table "account_pins", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.bigint "target_account_id", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id", "target_account_id"], name: "index_account_pins_on_account_id_and_target_account_id", unique: true
    t.index ["target_account_id"], name: "index_account_pins_on_target_account_id"
  end

  create_table "account_relationship_severance_events", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.integer "followers_count", default: 0, null: false
    t.integer "following_count", default: 0, null: false
    t.bigint "relationship_severance_event_id", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "relationship_severance_event_id"], name: "idx_on_account_id_relationship_severance_event_id_7bd82bf20e", unique: true
    t.index ["relationship_severance_event_id"], name: "idx_on_relationship_severance_event_id_403f53e707"
  end

  create_table "account_stats", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.bigint "followers_count", default: 0, null: false
    t.bigint "following_count", default: 0, null: false
    t.datetime "last_status_at", precision: nil
    t.bigint "statuses_count", default: 0, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id"], name: "index_account_stats_on_account_id", unique: true
    t.index ["last_status_at", "account_id"], name: "index_account_stats_on_last_status_at_and_account_id", order: { last_status_at: "DESC NULLS LAST" }
  end

  create_table "account_statuses_cleanup_policies", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.boolean "enabled", default: true, null: false
    t.boolean "keep_direct", default: true, null: false
    t.boolean "keep_media", default: false, null: false
    t.boolean "keep_pinned", default: true, null: false
    t.boolean "keep_polls", default: false, null: false
    t.boolean "keep_self_bookmark", default: true, null: false
    t.boolean "keep_self_fav", default: true, null: false
    t.integer "min_favs"
    t.integer "min_reblogs"
    t.integer "min_status_age", default: 1209600, null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_account_statuses_cleanup_policies_on_account_id"
  end

  create_table "account_warning_presets", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.text "text", default: "", null: false
    t.string "title", default: "", null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "account_warnings", force: :cascade do |t|
    t.bigint "account_id"
    t.integer "action", default: 0, null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "overruled_at", precision: nil
    t.bigint "report_id"
    t.string "status_ids", array: true
    t.bigint "target_account_id"
    t.text "text", default: "", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id"], name: "index_account_warnings_on_account_id"
    t.index ["target_account_id"], name: "index_account_warnings_on_target_account_id"
  end

  create_table "accounts", id: :bigint, default: -> { "timestamp_id('accounts'::text)" }, force: :cascade do |t|
    t.string "actor_type"
    t.string "also_known_as", array: true
    t.string "attribution_domains", default: [], array: true
    t.string "avatar_content_type"
    t.string "avatar_description", default: "", null: false
    t.string "avatar_file_name"
    t.integer "avatar_file_size"
    t.string "avatar_remote_url"
    t.integer "avatar_storage_schema_version"
    t.datetime "avatar_updated_at", precision: nil
    t.string "collections_url"
    t.datetime "created_at", null: false
    t.boolean "discoverable"
    t.string "display_name", default: "", null: false
    t.string "domain"
    t.integer "feature_approval_policy", default: 0, null: false
    t.string "featured_collection_url"
    t.jsonb "fields"
    t.string "followers_url", default: "", null: false
    t.string "following_url", default: "", null: false
    t.string "header_content_type"
    t.string "header_description", default: "", null: false
    t.string "header_file_name"
    t.integer "header_file_size"
    t.string "header_remote_url", default: "", null: false
    t.integer "header_storage_schema_version"
    t.datetime "header_updated_at", precision: nil
    t.boolean "hide_collections"
    t.integer "id_scheme", default: 1
    t.string "inbox_url", default: "", null: false
    t.boolean "indexable", default: false, null: false
    t.datetime "last_webfingered_at", precision: nil
    t.boolean "locked", default: false, null: false
    t.boolean "memorial", default: false, null: false
    t.bigint "moved_to_account_id"
    t.text "note", default: "", null: false
    t.string "outbox_url", default: "", null: false
    t.text "private_key"
    t.integer "protocol", default: 0, null: false
    t.text "public_key", default: "", null: false
    t.datetime "requested_review_at", precision: nil
    t.datetime "reviewed_at", precision: nil
    t.datetime "sensitized_at", precision: nil
    t.string "shared_inbox_url", default: "", null: false
    t.boolean "show_featured", default: true, null: false
    t.boolean "show_media", default: true, null: false
    t.boolean "show_media_replies", default: true, null: false
    t.datetime "silenced_at", precision: nil
    t.datetime "suspended_at", precision: nil
    t.integer "suspension_origin"
    t.boolean "trendable"
    t.datetime "updated_at", null: false
    t.string "uri", default: "", null: false
    t.string "url"
    t.string "username", default: "", null: false
    t.index "(((setweight(to_tsvector('simple'::regconfig, (display_name)::text), 'A'::\"char\") || setweight(to_tsvector('simple'::regconfig, (username)::text), 'B'::\"char\")) || setweight(to_tsvector('simple'::regconfig, (COALESCE(domain, ''::character varying))::text), 'C'::\"char\")))", name: "search_index", using: :gin
    t.index "lower((username)::text), COALESCE(lower((domain)::text), ''::text)", name: "index_accounts_on_username_and_domain_lower", unique: true
    t.index ["domain", "id"], name: "index_accounts_on_domain_and_id"
    t.index ["moved_to_account_id"], name: "index_accounts_on_moved_to_account_id", where: "(moved_to_account_id IS NOT NULL)"
    t.index ["uri"], name: "index_accounts_on_uri"
    t.index ["url"], name: "index_accounts_on_url", opclass: :text_pattern_ops, where: "(url IS NOT NULL)"
  end

  create_table "accounts_tags", primary_key: ["tag_id", "account_id"], force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "tag_id", null: false
    t.index ["account_id", "tag_id"], name: "index_accounts_tags_on_account_id_and_tag_id"
  end

  create_table "admin_action_logs", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "action", default: "", null: false
    t.datetime "created_at", precision: nil, null: false
    t.string "human_identifier"
    t.string "permalink"
    t.string "route_param"
    t.bigint "target_id"
    t.string "target_type"
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id"], name: "index_admin_action_logs_on_account_id"
    t.index ["target_type", "target_id"], name: "index_admin_action_logs_on_target_type_and_target_id"
  end

  create_table "announcement_mutes", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "announcement_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id", "announcement_id"], name: "index_announcement_mutes_on_account_id_and_announcement_id", unique: true
    t.index ["announcement_id"], name: "index_announcement_mutes_on_announcement_id"
  end

  create_table "announcement_reactions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "announcement_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.bigint "custom_emoji_id"
    t.string "name", default: "", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id", "announcement_id", "name"], name: "index_announcement_reactions_on_account_id_and_announcement_id", unique: true
    t.index ["announcement_id"], name: "index_announcement_reactions_on_announcement_id"
    t.index ["custom_emoji_id"], name: "index_announcement_reactions_on_custom_emoji_id", where: "(custom_emoji_id IS NOT NULL)"
  end

  create_table "announcements", force: :cascade do |t|
    t.boolean "all_day", default: false, null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "ends_at", precision: nil
    t.datetime "notification_sent_at"
    t.boolean "published", default: false, null: false
    t.datetime "published_at", precision: nil
    t.datetime "scheduled_at", precision: nil
    t.datetime "starts_at", precision: nil
    t.bigint "status_ids", array: true
    t.text "text", default: "", null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "annual_report_statuses_per_account_counts", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "statuses_count", null: false
    t.integer "year", null: false
    t.index ["year", "account_id"], name: "idx_on_year_account_id_ff3e167cef", unique: true
  end

  create_table "appeals", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "account_warning_id", null: false
    t.datetime "approved_at", precision: nil
    t.bigint "approved_by_account_id"
    t.datetime "created_at", null: false
    t.datetime "rejected_at", precision: nil
    t.bigint "rejected_by_account_id"
    t.text "text", default: "", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_appeals_on_account_id"
    t.index ["account_warning_id"], name: "index_appeals_on_account_warning_id", unique: true
    t.index ["approved_by_account_id"], name: "index_appeals_on_approved_by_account_id", where: "(approved_by_account_id IS NOT NULL)"
    t.index ["rejected_by_account_id"], name: "index_appeals_on_rejected_by_account_id", where: "(rejected_by_account_id IS NOT NULL)"
  end

  create_table "backups", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.string "dump_content_type"
    t.string "dump_file_name"
    t.bigint "dump_file_size"
    t.datetime "dump_updated_at", precision: nil
    t.boolean "processed", default: false, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "user_id"
    t.index ["user_id"], name: "index_backups_on_user_id"
  end

  create_table "blocks", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.bigint "target_account_id", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "uri"
    t.index ["account_id", "target_account_id"], name: "index_blocks_on_account_id_and_target_account_id", unique: true
    t.index ["target_account_id"], name: "index_blocks_on_target_account_id"
  end

  create_table "bookmarks", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.bigint "status_id", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id", "status_id"], name: "index_bookmarks_on_account_id_and_status_id", unique: true
    t.index ["status_id"], name: "index_bookmarks_on_status_id"
  end

  create_table "bulk_import_rows", force: :cascade do |t|
    t.bigint "bulk_import_id", null: false
    t.datetime "created_at", null: false
    t.jsonb "data"
    t.datetime "updated_at", null: false
    t.index ["bulk_import_id"], name: "index_bulk_import_rows_on_bulk_import_id"
  end

  create_table "bulk_imports", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "finished_at", precision: nil
    t.integer "imported_items", default: 0, null: false
    t.boolean "likely_mismatched", default: false, null: false
    t.boolean "missing_status", default: false, null: false
    t.string "original_filename", default: "", null: false
    t.boolean "overwrite", default: false, null: false
    t.integer "processed_items", default: 0, null: false
    t.integer "state", null: false
    t.integer "total_items", default: 0, null: false
    t.integer "type", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_bulk_imports_on_account_id"
    t.index ["id"], name: "index_bulk_imports_unconfirmed", where: "(state = 0)"
  end

  create_table "canonical_email_blocks", force: :cascade do |t|
    t.string "canonical_email_hash", default: "", null: false
    t.datetime "created_at", null: false
    t.bigint "reference_account_id"
    t.datetime "updated_at", null: false
    t.index ["canonical_email_hash"], name: "index_canonical_email_blocks_on_canonical_email_hash", unique: true
    t.index ["reference_account_id"], name: "index_canonical_email_blocks_on_reference_account_id"
  end

  create_table "civezza_member_stories", force: :cascade do |t|
    t.text "about_me"
    t.bigint "account_id", null: false
    t.text "civezza_story"
    t.datetime "created_at", null: false
    t.bigint "image_media_ids", default: [], array: true
    t.boolean "published", default: false, null: false
    t.text "shaping_moment"
    t.datetime "updated_at", null: false
    t.text "why_i_joined"
    t.index ["account_id"], name: "index_civezza_member_stories_on_account_id", unique: true
  end

  create_table "collection_items", id: :bigint, default: -> { "timestamp_id('collection_items'::text)" }, force: :cascade do |t|
    t.bigint "account_id"
    t.string "activity_uri"
    t.datetime "approval_last_verified_at"
    t.string "approval_uri"
    t.bigint "collection_id", null: false
    t.datetime "created_at", null: false
    t.string "object_uri"
    t.integer "position", default: 1, null: false
    t.integer "state", default: 0, null: false
    t.datetime "updated_at", null: false
    t.string "uri"
    t.index ["account_id", "collection_id"], name: "index_collection_items_on_account_id_and_collection_id", unique: true
    t.index ["approval_uri"], name: "index_collection_items_on_approval_uri", unique: true, where: "(approval_uri IS NOT NULL)"
    t.index ["collection_id"], name: "index_collection_items_on_collection_id"
    t.index ["state"], name: "index_collection_items_on_state", where: "(state = ANY (ARRAY[2, 3]))"
    t.index ["uri"], name: "index_collection_items_on_uri", unique: true, where: "(uri IS NOT NULL)"
  end

  create_table "collection_reports", force: :cascade do |t|
    t.bigint "collection_id", null: false
    t.datetime "created_at", null: false
    t.bigint "report_id", null: false
    t.datetime "updated_at", null: false
    t.index ["collection_id"], name: "index_collection_reports_on_collection_id"
    t.index ["report_id"], name: "index_collection_reports_on_report_id"
  end

  create_table "collections", id: :bigint, default: -> { "timestamp_id('collections'::text)" }, force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.text "description_html"
    t.boolean "discoverable", null: false
    t.integer "item_count", default: 0, null: false
    t.string "language"
    t.boolean "local", null: false
    t.string "name", null: false
    t.integer "original_number_of_items"
    t.boolean "sensitive", null: false
    t.bigint "tag_id"
    t.datetime "updated_at", null: false
    t.string "uri"
    t.string "url"
    t.index ["account_id"], name: "index_collections_on_account_id"
    t.index ["tag_id"], name: "index_collections_on_tag_id"
    t.index ["uri"], name: "index_collections_on_uri", unique: true, where: "(uri IS NOT NULL)"
  end

  create_table "community_artists", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.text "artist_description"
    t.jsonb "category", default: [], null: false
    t.string "contact_info_1", null: false
    t.string "contact_info_2"
    t.datetime "created_at", null: false
    t.string "first_name", null: false
    t.string "hours_schedule"
    t.bigint "image_media_ids", default: [], array: true
    t.string "last_name", null: false
    t.string "location_town_city", null: false
    t.integer "status", default: 0, null: false
    t.string "telephone"
    t.datetime "updated_at", null: false
    t.string "website"
    t.index "lower((((((((COALESCE(first_name, ''::character varying))::text || ' '::text) || (COALESCE(last_name, ''::character varying))::text) || ' '::text) || (COALESCE(location_town_city, ''::character varying))::text) || ' '::text) || COALESCE(artist_description, ''::text))) gin_trgm_ops", name: "idx_community_artists_search_trgm", where: "(status = 1)", using: :gin
    t.index ["account_id"], name: "index_community_artists_on_account_id"
    t.index ["category"], name: "index_community_artists_on_category", using: :gin
    t.index ["created_at"], name: "idx_community_artists_approved_newest", order: :desc, where: "(status = 1)"
    t.index ["created_at"], name: "idx_community_artists_approved_oldest", where: "(status = 1)"
    t.index ["created_at"], name: "index_community_artists_on_created_at"
    t.index ["first_name"], name: "idx_community_artists_approved_az", where: "(status = 1)"
    t.index ["last_name"], name: "index_community_artists_on_last_name"
    t.index ["location_town_city"], name: "index_community_artists_on_location_town_city"
    t.index ["status"], name: "index_community_artists_on_status"
    t.index ["updated_at"], name: "idx_community_artists_approved_updated", order: :desc, where: "(status = 1)"
  end

  create_table "community_daily_digests", force: :cascade do |t|
    t.integer "article_count", default: 0, null: false
    t.text "content_en"
    t.text "content_it"
    t.datetime "created_at", null: false
    t.date "digest_date", null: false
    t.datetime "generated_at"
    t.datetime "updated_at", null: false
    t.index ["digest_date"], name: "index_community_daily_digests_on_digest_date", unique: true
  end

  create_table "community_directory_category_settings", force: :cascade do |t|
    t.string "category_key", null: false
    t.datetime "created_at", null: false
    t.integer "max_entries_per_account"
    t.integer "period_days"
    t.boolean "requires_approval", default: true, null: false
    t.integer "stale_reject_after_days"
    t.datetime "updated_at", null: false
    t.index ["category_key"], name: "index_community_directory_category_settings_on_category_key", unique: true
  end

  create_table "community_directory_permissions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "category_key"
    t.datetime "created_at", null: false
    t.boolean "is_steward", default: false, null: false
    t.text "notes"
    t.boolean "trusted", default: false, null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "category_key"], name: "idx_cd_permissions_account_category", unique: true
  end

  create_table "community_entry_notifications", force: :cascade do |t|
    t.datetime "browser_pushed_at"
    t.string "category_key", null: false
    t.datetime "created_at", null: false
    t.datetime "emailed_at"
    t.integer "kind", null: false
    t.bigint "notifiable_id", null: false
    t.string "notifiable_type", null: false
    t.datetime "read_at"
    t.bigint "recipient_account_id", null: false
    t.bigint "sender_account_id"
    t.datetime "updated_at", null: false
    t.index ["browser_pushed_at"], name: "idx_community_entry_notifs_needs_push"
    t.index ["emailed_at"], name: "idx_community_entry_notifs_needs_email"
    t.index ["notifiable_type", "notifiable_id"], name: "index_community_entry_notifications_on_notifiable"
    t.index ["recipient_account_id", "created_at"], name: "idx_community_entry_notifs_inbox"
    t.index ["recipient_account_id", "read_at"], name: "idx_community_entry_notifs_unread"
    t.index ["recipient_account_id"], name: "index_community_entry_notifications_on_recipient_account_id"
    t.index ["sender_account_id"], name: "index_community_entry_notifications_on_sender_account_id"
  end

  create_table "community_entry_translations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "field_name", null: false
    t.string "locale", null: false
    t.string "source_digest", null: false
    t.bigint "translatable_id", null: false
    t.string "translatable_type", null: false
    t.text "translated_text", null: false
    t.datetime "updated_at", null: false
    t.index ["translatable_type", "translatable_id", "locale", "field_name"], name: "idx_community_translations_unique", unique: true
  end

  create_table "community_entry_watches", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "watchable_id", null: false
    t.string "watchable_type", null: false
    t.index ["account_id", "watchable_type", "watchable_id"], name: "idx_community_entry_watches_unique", unique: true
    t.index ["account_id"], name: "index_community_entry_watches_on_account_id"
    t.index ["watchable_type", "watchable_id"], name: "index_community_entry_watches_on_watchable"
  end

  create_table "community_events", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.boolean "auto_imported", default: false, null: false
    t.jsonb "category", default: [], null: false
    t.string "contact_info_1"
    t.string "contact_info_2"
    t.datetime "created_at", null: false
    t.datetime "digest_announced_at"
    t.datetime "end_date"
    t.datetime "event_date", null: false
    t.text "event_description"
    t.string "event_name", null: false
    t.string "event_time", limit: 5
    t.bigint "image_media_ids", default: [], array: true
    t.string "location_town_city", null: false
    t.bigint "parent_event_id"
    t.string "source_name"
    t.string "source_url"
    t.integer "status", default: 0, null: false
    t.string "telephone"
    t.datetime "updated_at", null: false
    t.string "website"
    t.index "lower((((((COALESCE(event_name, ''::character varying))::text || ' '::text) || (COALESCE(location_town_city, ''::character varying))::text) || ' '::text) || COALESCE(event_description, ''::text))) gin_trgm_ops", name: "idx_community_events_search_trgm", where: "(status = 1)", using: :gin
    t.index ["account_id"], name: "index_community_events_on_account_id"
    t.index ["auto_imported"], name: "index_community_events_on_auto_imported"
    t.index ["category"], name: "index_community_events_on_category", using: :gin
    t.index ["created_at"], name: "idx_community_events_approved_newest", order: :desc, where: "(status = 1)"
    t.index ["created_at"], name: "index_community_events_on_created_at"
    t.index ["digest_announced_at"], name: "index_community_events_on_digest_announced_at"
    t.index ["end_date"], name: "index_community_events_on_end_date"
    t.index ["event_date"], name: "idx_community_events_approved_past", order: :desc, where: "(status = 1)"
    t.index ["event_date"], name: "idx_community_events_approved_upcoming", where: "(status = 1)"
    t.index ["event_date"], name: "index_community_events_on_event_date"
    t.index ["event_name"], name: "idx_community_events_approved_az", where: "(status = 1)"
    t.index ["location_town_city"], name: "index_community_events_on_location_town_city"
    t.index ["parent_event_id"], name: "index_community_events_on_parent_event_id"
    t.index ["source_url"], name: "index_community_events_on_source_url", unique: true, where: "(source_url IS NOT NULL)"
    t.index ["status"], name: "index_community_events_on_status"
  end

  create_table "community_landing_settings", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "join_body", default: "Mastodon is an open, decentralised social network. Your posts belong to you, not an algorithm. Sign up to post, interact and connect with your neighbours.", null: false
    t.text "join_heading", default: "Join the community", null: false
    t.string "site_name", default: "Centro Comunitario", null: false
    t.string "site_subtitle", default: "Mia Civezza al Mare", null: false
    t.text "tagline", default: "La nostra comunità online — eventi, scambi, artisti e molto altro.", null: false
    t.datetime "updated_at", null: false
  end

  create_table "community_listing_interests", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "community_listing_id", null: false
    t.datetime "created_at", null: false
    t.text "message"
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_community_listing_interests_on_account_id"
    t.index ["community_listing_id", "account_id"], name: "index_cli_on_listing_and_account", unique: true
    t.index ["community_listing_id"], name: "index_community_listing_interests_on_community_listing_id"
  end

  create_table "community_listings", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.jsonb "category", default: [], null: false
    t.integer "condition_value"
    t.datetime "created_at", null: false
    t.string "currency", default: "EUR"
    t.text "description"
    t.datetime "expires_at"
    t.bigint "image_media_ids", default: [], array: true
    t.integer "listing_type", default: 0, null: false
    t.string "location", default: "Civezza"
    t.decimal "price", precision: 10, scale: 2
    t.string "rental_period"
    t.integer "status", default: 0, null: false
    t.string "title", null: false
    t.text "trade_for"
    t.datetime "updated_at", null: false
    t.index "lower((((COALESCE(title, ''::character varying))::text || ' '::text) || COALESCE(description, ''::text))) gin_trgm_ops", name: "idx_community_listings_search_trgm", where: "(status = 0)", using: :gin
    t.index ["account_id", "status"], name: "index_community_listings_on_account_id_and_status"
    t.index ["account_id"], name: "index_community_listings_on_account_id"
    t.index ["category"], name: "index_community_listings_on_category", using: :gin
    t.index ["created_at"], name: "idx_community_listings_open_recent", order: :desc, where: "(status = 0)"
    t.index ["expires_at"], name: "index_community_listings_on_expires_at"
    t.index ["listing_type"], name: "index_community_listings_on_listing_type"
    t.index ["status"], name: "index_community_listings_on_status"
  end

  create_table "community_locations", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.integer "sort_order", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_community_locations_on_active"
    t.index ["name"], name: "index_community_locations_on_name", unique: true
    t.index ["sort_order"], name: "index_community_locations_on_sort_order"
  end

  create_table "community_my_people", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.bigint "member_account_id", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "member_account_id"], name: "idx_community_my_people_unique", unique: true
    t.index ["account_id"], name: "index_community_my_people_on_account_id"
    t.index ["member_account_id"], name: "index_community_my_people_on_member_account_id"
  end

  create_table "community_newsletters", force: :cascade do |t|
    t.string "author_name", default: "", null: false
    t.datetime "created_at", null: false
    t.jsonb "design_tokens"
    t.boolean "exclude_from_digest", default: false, null: false
    t.string "footer_attribution"
    t.string "layout_variant", default: "gazette", null: false
    t.text "left_column_en"
    t.text "left_column_it"
    t.string "masthead_location"
    t.string "mastodon_status_id"
    t.string "newsletter_template", default: "two_column", null: false
    t.string "original_pdf_path"
    t.date "published_on"
    t.text "right_column_en"
    t.text "right_column_it"
    t.string "slug", default: "", null: false
    t.text "source_text"
    t.integer "status", default: 0, null: false
    t.string "title", default: "", null: false
    t.datetime "updated_at", null: false
    t.index ["published_on"], name: "index_community_newsletters_on_published_on"
    t.index ["slug"], name: "index_community_newsletters_on_slug", unique: true
    t.index ["status"], name: "index_community_newsletters_on_status"
  end

  create_table "community_notification_preferences", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.boolean "browser_push", default: false, null: false
    t.datetime "created_at", null: false
    t.integer "email_frequency", default: 2, null: false
    t.boolean "on_friend_ping", default: true, null: false
    t.boolean "on_new_member", default: false, null: false
    t.boolean "on_visit_overlap", default: true, null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "idx_community_notif_prefs_account", unique: true
  end

  create_table "community_properties", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "agency_name"
    t.date "available_from"
    t.string "bathrooms"
    t.string "bedrooms"
    t.string "condition"
    t.datetime "created_at", null: false
    t.text "description", null: false
    t.string "email"
    t.jsonb "features", default: []
    t.string "floor"
    t.string "furnished"
    t.bigint "image_media_ids", default: [], array: true
    t.string "listing_type", null: false
    t.string "phone"
    t.string "price"
    t.string "price_period"
    t.string "property_type", null: false
    t.integer "size_sqm"
    t.integer "status", default: 0, null: false
    t.string "title", null: false
    t.string "town", null: false
    t.datetime "updated_at", null: false
    t.index "lower((((COALESCE(title, ''::character varying))::text || ' '::text) || COALESCE(description, ''::text))) gin_trgm_ops", name: "idx_community_properties_search_trgm", where: "(status = 1)", using: :gin
    t.index ["account_id"], name: "index_community_properties_on_account_id"
    t.index ["created_at"], name: "idx_community_properties_approved_newest", order: :desc, where: "(status = 1)"
    t.index ["created_at"], name: "idx_community_properties_approved_oldest", where: "(status = 1)"
    t.index ["features"], name: "index_community_properties_on_features", using: :gin
    t.index ["status"], name: "index_community_properties_on_status"
    t.index ["title"], name: "idx_community_properties_approved_az", where: "(status = 1)"
    t.index ["updated_at"], name: "idx_community_properties_approved_updated", order: :desc, where: "(status = 1)"
  end

  create_table "community_quick_shares", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.text "caption", default: "", null: false
    t.datetime "created_at", null: false
    t.string "mastodon_status_id"
    t.string "pdf_path", default: "", null: false
    t.string "slug", default: "", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_community_quick_shares_on_account_id"
    t.index ["slug"], name: "index_community_quick_shares_on_slug", unique: true
  end

  create_table "community_restaurants", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.jsonb "cuisine_type", default: [], null: false
    t.text "description"
    t.jsonb "features", default: []
    t.bigint "image_media_ids", default: [], array: true
    t.string "name", null: false
    t.string "opening_hours"
    t.string "phone"
    t.string "price_range"
    t.integer "status", default: 0, null: false
    t.string "town", null: false
    t.datetime "updated_at", null: false
    t.string "website"
    t.index "lower((((COALESCE(name, ''::character varying))::text || ' '::text) || COALESCE(description, ''::text))) gin_trgm_ops", name: "idx_community_restaurants_search_trgm", where: "(status = 1)", using: :gin
    t.index ["account_id"], name: "index_community_restaurants_on_account_id"
    t.index ["created_at"], name: "idx_community_restaurants_approved_newest", order: :desc, where: "(status = 1)"
    t.index ["created_at"], name: "idx_community_restaurants_approved_oldest", where: "(status = 1)"
    t.index ["cuisine_type"], name: "index_community_restaurants_on_cuisine_type", using: :gin
    t.index ["features"], name: "index_community_restaurants_on_features", using: :gin
    t.index ["name"], name: "idx_community_restaurants_approved_az", where: "(status = 1)"
    t.index ["status"], name: "index_community_restaurants_on_status"
    t.index ["updated_at"], name: "idx_community_restaurants_approved_updated", order: :desc, where: "(status = 1)"
  end

  create_table "community_services", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "business_hours"
    t.jsonb "category", default: [], null: false
    t.datetime "created_at", null: false
    t.text "description", null: false
    t.string "email"
    t.bigint "image_media_ids", default: [], array: true
    t.jsonb "languages_spoken", default: []
    t.string "name", null: false
    t.string "phone"
    t.string "price_range"
    t.integer "status", default: 0, null: false
    t.string "town", null: false
    t.datetime "updated_at", null: false
    t.string "website"
    t.index "lower((((COALESCE(name, ''::character varying))::text || ' '::text) || COALESCE(description, ''::text))) gin_trgm_ops", name: "idx_community_services_search_trgm", where: "(status = 1)", using: :gin
    t.index ["account_id"], name: "index_community_services_on_account_id"
    t.index ["category"], name: "index_community_services_on_category", using: :gin
    t.index ["created_at"], name: "idx_community_services_approved_newest", order: :desc, where: "(status = 1)"
    t.index ["created_at"], name: "idx_community_services_approved_oldest", where: "(status = 1)"
    t.index ["languages_spoken"], name: "index_community_services_on_languages_spoken", using: :gin
    t.index ["name"], name: "idx_community_services_approved_az", where: "(status = 1)"
    t.index ["status"], name: "index_community_services_on_status"
    t.index ["updated_at"], name: "idx_community_services_approved_updated", order: :desc, where: "(status = 1)"
  end

  create_table "community_visit_notifications", force: :cascade do |t|
    t.datetime "browser_pushed_at"
    t.bigint "community_visit_id"
    t.datetime "created_at", null: false
    t.datetime "emailed_at"
    t.integer "kind", null: false
    t.text "message"
    t.datetime "read_at"
    t.bigint "recipient_account_id", null: false
    t.bigint "sender_account_id"
    t.datetime "updated_at", null: false
    t.index ["community_visit_id"], name: "idx_community_visit_notifs_visit"
    t.index ["recipient_account_id", "created_at"], name: "idx_community_visit_notifs_inbox"
    t.index ["recipient_account_id", "read_at"], name: "idx_community_visit_notifs_unread"
    t.index ["sender_account_id"], name: "index_community_visit_notifications_on_sender_account_id"
  end

  create_table "community_visits", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.date "arrival_date", null: false
    t.bigint "community_profile_id"
    t.datetime "created_at", null: false
    t.date "departure_date", null: false
    t.text "note"
    t.datetime "updated_at", null: false
    t.integer "visibility", default: 0, null: false
    t.index ["account_id"], name: "index_community_visits_on_account_id"
    t.index ["arrival_date", "departure_date"], name: "idx_community_visits_date_range"
    t.index ["departure_date"], name: "idx_community_visits_departure"
    t.index ["visibility"], name: "idx_community_visits_visibility"
    t.check_constraint "departure_date >= arrival_date", name: "chk_community_visits_date_order"
  end

  create_table "conversation_mutes", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "conversation_id", null: false
    t.index ["account_id", "conversation_id"], name: "index_conversation_mutes_on_account_id_and_conversation_id", unique: true
  end

  create_table "conversations", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.bigint "parent_account_id"
    t.bigint "parent_status_id"
    t.datetime "updated_at", precision: nil, null: false
    t.string "uri"
    t.index ["parent_status_id"], name: "index_conversations_on_parent_status_id", unique: true, where: "(parent_status_id IS NOT NULL)"
    t.index ["uri"], name: "index_conversations_on_uri", unique: true, opclass: :text_pattern_ops, where: "(uri IS NOT NULL)"
  end

  create_table "custom_emoji_categories", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.bigint "featured_emoji_id"
    t.string "name"
    t.datetime "updated_at", precision: nil, null: false
    t.index ["name"], name: "index_custom_emoji_categories_on_name", unique: true
  end

  create_table "custom_emojis", force: :cascade do |t|
    t.bigint "category_id"
    t.datetime "created_at", precision: nil, null: false
    t.boolean "disabled", default: false, null: false
    t.string "domain"
    t.string "image_content_type"
    t.string "image_file_name"
    t.integer "image_file_size"
    t.string "image_remote_url"
    t.integer "image_storage_schema_version"
    t.datetime "image_updated_at", precision: nil
    t.string "shortcode", default: "", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "uri"
    t.boolean "visible_in_picker", default: true, null: false
    t.index ["shortcode", "domain"], name: "index_custom_emojis_on_shortcode_and_domain", unique: true
  end

  create_table "custom_filter_keywords", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "custom_filter_id", null: false
    t.text "keyword", default: "", null: false
    t.datetime "updated_at", null: false
    t.boolean "whole_word", default: true, null: false
    t.index ["custom_filter_id"], name: "index_custom_filter_keywords_on_custom_filter_id"
  end

  create_table "custom_filter_statuses", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "custom_filter_id", null: false
    t.bigint "status_id", null: false
    t.datetime "updated_at", null: false
    t.index ["custom_filter_id"], name: "index_custom_filter_statuses_on_custom_filter_id"
    t.index ["status_id", "custom_filter_id"], name: "index_custom_filter_statuses_on_status_id_and_custom_filter_id", unique: true
  end

  create_table "custom_filters", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.integer "action", default: 0, null: false
    t.string "context", default: [], null: false, array: true
    t.datetime "created_at", precision: nil, null: false
    t.datetime "expires_at", precision: nil
    t.text "phrase", default: "", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id"], name: "index_custom_filters_on_account_id"
  end

  create_table "domain_allows", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.string "domain", default: "", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["domain"], name: "index_domain_allows_on_domain", unique: true
  end

  create_table "domain_blocks", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.string "domain", default: "", null: false
    t.boolean "obfuscate", default: false, null: false
    t.text "private_comment"
    t.text "public_comment"
    t.boolean "reject_media", default: false, null: false
    t.boolean "reject_reports", default: false, null: false
    t.integer "severity", default: 0
    t.datetime "updated_at", precision: nil, null: false
    t.index ["domain"], name: "index_domain_blocks_on_domain", unique: true
  end

  create_table "email_domain_blocks", force: :cascade do |t|
    t.boolean "allow_with_approval", default: false, null: false
    t.datetime "created_at", precision: nil, null: false
    t.string "domain", default: "", null: false
    t.bigint "parent_id"
    t.datetime "updated_at", precision: nil, null: false
    t.index ["domain"], name: "index_email_domain_blocks_on_domain", unique: true
  end

  create_table "email_subscriptions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "locale", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "email"], name: "index_email_subscriptions_on_account_id_and_email", unique: true
    t.index ["confirmation_token"], name: "index_email_subscriptions_on_confirmation_token", unique: true, where: "(confirmation_token IS NOT NULL)"
  end

  create_table "fasp_backfill_requests", force: :cascade do |t|
    t.string "category", null: false
    t.datetime "created_at", null: false
    t.string "cursor"
    t.bigint "fasp_provider_id", null: false
    t.boolean "fulfilled", default: false, null: false
    t.integer "max_count", default: 100, null: false
    t.datetime "updated_at", null: false
    t.index ["fasp_provider_id"], name: "index_fasp_backfill_requests_on_fasp_provider_id"
  end

  create_table "fasp_debug_callbacks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "fasp_provider_id", null: false
    t.string "ip", null: false
    t.text "request_body", null: false
    t.datetime "updated_at", null: false
    t.index ["fasp_provider_id"], name: "index_fasp_debug_callbacks_on_fasp_provider_id"
  end

  create_table "fasp_follow_recommendations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "recommended_account_id", null: false
    t.bigint "requesting_account_id", null: false
    t.datetime "updated_at", null: false
    t.index ["recommended_account_id"], name: "index_fasp_follow_recommendations_on_recommended_account_id"
    t.index ["requesting_account_id"], name: "index_fasp_follow_recommendations_on_requesting_account_id"
  end

  create_table "fasp_providers", force: :cascade do |t|
    t.string "base_url", null: false
    t.jsonb "capabilities", default: [], null: false
    t.boolean "confirmed", default: false, null: false
    t.string "contact_email"
    t.datetime "created_at", null: false
    t.datetime "delivery_last_failed_at"
    t.string "fediverse_account"
    t.string "name", null: false
    t.jsonb "privacy_policy"
    t.string "provider_public_key_pem", null: false
    t.string "remote_identifier", null: false
    t.string "server_private_key_pem", null: false
    t.string "sign_in_url"
    t.datetime "updated_at", null: false
    t.index ["base_url"], name: "index_fasp_providers_on_base_url", unique: true
  end

  create_table "fasp_subscriptions", force: :cascade do |t|
    t.string "category", null: false
    t.datetime "created_at", null: false
    t.bigint "fasp_provider_id", null: false
    t.integer "max_batch_size", null: false
    t.string "subscription_type", null: false
    t.integer "threshold_likes"
    t.integer "threshold_replies"
    t.integer "threshold_shares"
    t.integer "threshold_timeframe"
    t.datetime "updated_at", null: false
    t.index ["fasp_provider_id"], name: "index_fasp_subscriptions_on_fasp_provider_id"
  end

  create_table "favourites", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.bigint "status_id", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id", "id"], name: "index_favourites_on_account_id_and_id"
    t.index ["account_id", "status_id"], name: "index_favourites_on_account_id_and_status_id", unique: true
    t.index ["status_id"], name: "index_favourites_on_status_id"
  end

  create_table "featured_tags", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "last_status_at", precision: nil
    t.string "name"
    t.bigint "statuses_count", default: 0, null: false
    t.bigint "tag_id", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id", "tag_id"], name: "index_featured_tags_on_account_id_and_tag_id", unique: true
    t.index ["tag_id"], name: "index_featured_tags_on_tag_id"
  end

  create_table "follow_recommendation_mutes", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.bigint "target_account_id", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "target_account_id"], name: "idx_on_account_id_target_account_id_a8c8ddf44e", unique: true
    t.index ["target_account_id"], name: "index_follow_recommendation_mutes_on_target_account_id"
  end

  create_table "follow_recommendation_suppressions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_follow_recommendation_suppressions_on_account_id", unique: true
  end

  create_table "follow_requests", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.string "languages", array: true
    t.boolean "notify", default: false, null: false
    t.boolean "show_reblogs", default: true, null: false
    t.bigint "target_account_id", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "uri"
    t.index ["account_id", "target_account_id"], name: "index_follow_requests_on_account_id_and_target_account_id", unique: true
  end

  create_table "follows", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.string "languages", array: true
    t.boolean "notify", default: false, null: false
    t.boolean "show_reblogs", default: true, null: false
    t.bigint "target_account_id", null: false
    t.datetime "updated_at", null: false
    t.string "uri"
    t.index ["account_id", "target_account_id"], name: "index_follows_on_account_id_and_target_account_id", unique: true
    t.index ["target_account_id", "account_id"], name: "index_follows_on_target_account_id_and_account_id"
  end

  create_table "generated_annual_reports", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.jsonb "data", null: false
    t.integer "schema_version", null: false
    t.string "share_key"
    t.datetime "updated_at", null: false
    t.datetime "viewed_at"
    t.integer "year", null: false
    t.index ["account_id", "year"], name: "index_generated_annual_reports_on_account_id_and_year", unique: true
  end

  create_table "identities", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.string "provider", default: "", null: false
    t.string "uid", default: "", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "user_id"
    t.index ["uid", "provider"], name: "index_identities_on_uid_and_provider", unique: true
    t.index ["user_id"], name: "index_identities_on_user_id"
  end

  create_table "instance_moderation_notes", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.text "content"
    t.datetime "created_at", null: false
    t.string "domain", null: false
    t.datetime "updated_at", null: false
    t.index ["domain"], name: "index_instance_moderation_notes_on_domain"
  end

  create_table "invites", force: :cascade do |t|
    t.boolean "autofollow", default: false, null: false
    t.string "code", default: "", null: false
    t.text "comment"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "expires_at", precision: nil
    t.integer "max_uses"
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "user_id", null: false
    t.integer "uses", default: 0, null: false
    t.index ["code"], name: "index_invites_on_code", unique: true
    t.index ["user_id"], name: "index_invites_on_user_id"
  end

  create_table "ip_blocks", force: :cascade do |t|
    t.text "comment", default: "", null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "expires_at", precision: nil
    t.inet "ip", default: "0.0.0.0", null: false
    t.integer "severity", default: 0, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["ip"], name: "index_ip_blocks_on_ip", unique: true
  end

  create_table "keypairs", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "expires_at"
    t.string "private_key"
    t.string "public_key", null: false
    t.boolean "revoked", default: false, null: false
    t.integer "type", null: false
    t.datetime "updated_at", null: false
    t.string "uri", null: false
    t.index ["account_id"], name: "index_keypairs_on_account_id"
    t.index ["uri"], name: "index_keypairs_on_uri", unique: true
  end

  create_table "list_accounts", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "follow_id"
    t.bigint "follow_request_id"
    t.bigint "list_id", null: false
    t.index ["account_id", "list_id"], name: "index_list_accounts_on_account_id_and_list_id", unique: true
    t.index ["follow_id"], name: "index_list_accounts_on_follow_id", where: "(follow_id IS NOT NULL)"
    t.index ["follow_request_id"], name: "index_list_accounts_on_follow_request_id", where: "(follow_request_id IS NOT NULL)"
    t.index ["list_id", "account_id"], name: "index_list_accounts_on_list_id_and_account_id"
  end

  create_table "lists", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.boolean "exclusive", default: false, null: false
    t.integer "replies_policy", default: 0, null: false
    t.string "title", default: "", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id"], name: "index_lists_on_account_id"
  end

  create_table "login_activities", force: :cascade do |t|
    t.string "authentication_method"
    t.datetime "created_at", precision: nil
    t.string "failure_reason"
    t.inet "ip"
    t.string "provider"
    t.boolean "success"
    t.string "user_agent"
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_login_activities_on_user_id"
  end

  create_table "markers", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.bigint "last_read_id", default: 0, null: false
    t.integer "lock_version", default: 0, null: false
    t.string "timeline", default: "", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "user_id", null: false
    t.index ["user_id", "timeline"], name: "index_markers_on_user_id_and_timeline", unique: true
  end

  create_table "media_attachments", id: :bigint, default: -> { "timestamp_id('media_attachments'::text)" }, force: :cascade do |t|
    t.bigint "account_id"
    t.string "blurhash"
    t.datetime "created_at", precision: nil, null: false
    t.text "description"
    t.string "file_content_type"
    t.string "file_file_name"
    t.integer "file_file_size"
    t.json "file_meta"
    t.integer "file_storage_schema_version"
    t.datetime "file_updated_at", precision: nil
    t.integer "processing"
    t.string "remote_url", default: "", null: false
    t.bigint "scheduled_status_id"
    t.string "shortcode"
    t.bigint "status_id"
    t.string "thumbnail_content_type"
    t.string "thumbnail_file_name"
    t.integer "thumbnail_file_size"
    t.string "thumbnail_remote_url"
    t.integer "thumbnail_storage_schema_version"
    t.datetime "thumbnail_updated_at", precision: nil
    t.integer "type", default: 0, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id", "status_id"], name: "index_media_attachments_on_account_id_and_status_id", order: { status_id: :desc }
    t.index ["scheduled_status_id"], name: "index_media_attachments_on_scheduled_status_id", where: "(scheduled_status_id IS NOT NULL)"
    t.index ["shortcode"], name: "index_media_attachments_on_shortcode", unique: true, opclass: :text_pattern_ops, where: "(shortcode IS NOT NULL)"
    t.index ["status_id"], name: "index_media_attachments_on_status_id"
  end

  create_table "member_notification_category_subscriptions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "category_key", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "category_key"], name: "idx_member_notif_category_subs_unique", unique: true
    t.index ["account_id"], name: "index_member_notification_category_subscriptions_on_account_id"
    t.index ["category_key"], name: "idx_member_notif_category_subs_by_category"
  end

  create_table "member_notification_preferences", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.integer "email_frequency", default: 2, null: false
    t.boolean "quiet_hours_enabled", default: false, null: false
    t.time "quiet_hours_end"
    t.time "quiet_hours_start"
    t.string "quiet_hours_timezone", default: "UTC", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_member_notification_preferences_on_account_id", unique: true
  end

  create_table "member_notification_targets", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.bigint "target_account_id", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "target_account_id"], name: "idx_member_notif_targets_unique", unique: true
    t.index ["account_id"], name: "index_member_notification_targets_on_account_id"
    t.index ["target_account_id"], name: "idx_member_notif_targets_by_target"
    t.index ["target_account_id"], name: "index_member_notification_targets_on_target_account_id"
  end

  create_table "member_welcome_digests", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.text "content"
    t.datetime "created_at", null: false
    t.date "digest_date", null: false
    t.datetime "updated_at", null: false
    t.datetime "viewed_at"
    t.index ["account_id", "digest_date"], name: "idx_member_welcome_digests_unique", unique: true
    t.index ["account_id"], name: "index_member_welcome_digests_on_account_id"
  end

  create_table "mentions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.boolean "silent", default: false, null: false
    t.bigint "status_id", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id", "status_id"], name: "index_mentions_on_account_id_and_status_id", unique: true
    t.index ["status_id"], name: "index_mentions_on_status_id"
  end

  create_table "mutes", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "expires_at", precision: nil
    t.boolean "hide_notifications", default: true, null: false
    t.bigint "target_account_id", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id", "target_account_id"], name: "index_mutes_on_account_id_and_target_account_id", unique: true
    t.index ["target_account_id"], name: "index_mutes_on_target_account_id"
  end

  create_table "newsletter_assets", force: :cascade do |t|
    t.string "alt_text"
    t.bigint "community_newsletter_id", null: false
    t.datetime "created_at", null: false
    t.integer "display_order", default: 0, null: false
    t.string "file_path"
    t.string "position", default: "", null: false
    t.string "role", default: "", null: false
    t.datetime "updated_at", null: false
    t.index ["community_newsletter_id", "role"], name: "index_newsletter_assets_on_community_newsletter_id_and_role"
    t.index ["community_newsletter_id"], name: "index_newsletter_assets_on_community_newsletter_id"
  end

  create_table "notification_permissions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.bigint "from_account_id", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_notification_permissions_on_account_id"
    t.index ["from_account_id"], name: "index_notification_permissions_on_from_account_id"
  end

  create_table "notification_policies", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.integer "for_bots", default: 0, null: false
    t.integer "for_limited_accounts", default: 1, null: false
    t.integer "for_new_accounts", default: 0, null: false
    t.integer "for_not_followers", default: 0, null: false
    t.integer "for_not_following", default: 0, null: false
    t.integer "for_private_mentions", default: 1, null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_notification_policies_on_account_id", unique: true
  end

  create_table "notification_requests", id: :bigint, default: -> { "timestamp_id('notification_requests'::text)" }, force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.bigint "from_account_id", null: false
    t.bigint "last_status_id"
    t.bigint "notifications_count", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "from_account_id"], name: "index_notification_requests_on_account_id_and_from_account_id", unique: true
    t.index ["from_account_id"], name: "index_notification_requests_on_from_account_id"
    t.index ["last_status_id"], name: "index_notification_requests_on_last_status_id"
  end

  create_table "notifications", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "activity_id", null: false
    t.string "activity_type", null: false
    t.datetime "created_at", precision: nil, null: false
    t.boolean "filtered", default: false, null: false
    t.bigint "from_account_id", null: false
    t.string "group_key"
    t.string "type"
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id", "group_key"], name: "index_notifications_on_account_id_and_group_key", where: "(group_key IS NOT NULL)"
    t.index ["account_id", "id", "type"], name: "index_notifications_on_account_id_and_id_and_type", order: { id: :desc }
    t.index ["account_id", "id", "type"], name: "index_notifications_on_filtered", order: { id: :desc }, where: "(filtered = false)"
    t.index ["activity_id", "activity_type"], name: "index_notifications_on_activity_id_and_activity_type"
    t.index ["from_account_id"], name: "index_notifications_on_from_account_id"
  end

  create_table "oauth_access_grants", force: :cascade do |t|
    t.bigint "application_id", null: false
    t.string "code_challenge"
    t.string "code_challenge_method"
    t.datetime "created_at", precision: nil, null: false
    t.integer "expires_in", null: false
    t.text "redirect_uri", null: false
    t.bigint "resource_owner_id", null: false
    t.datetime "revoked_at", precision: nil
    t.string "scopes"
    t.string "token", null: false
    t.index ["resource_owner_id"], name: "index_oauth_access_grants_on_resource_owner_id"
    t.index ["token"], name: "index_oauth_access_grants_on_token", unique: true
  end

  create_table "oauth_access_tokens", force: :cascade do |t|
    t.bigint "application_id"
    t.datetime "created_at", precision: nil, null: false
    t.integer "expires_in"
    t.datetime "last_used_at", precision: nil
    t.inet "last_used_ip"
    t.string "refresh_token"
    t.bigint "resource_owner_id"
    t.datetime "revoked_at", precision: nil
    t.string "scopes"
    t.string "token", null: false
    t.index ["refresh_token"], name: "index_oauth_access_tokens_on_refresh_token", unique: true, opclass: :text_pattern_ops, where: "(refresh_token IS NOT NULL)"
    t.index ["resource_owner_id"], name: "index_oauth_access_tokens_on_resource_owner_id", where: "(resource_owner_id IS NOT NULL)"
    t.index ["token"], name: "index_oauth_access_tokens_on_token", unique: true
  end

  create_table "oauth_applications", force: :cascade do |t|
    t.boolean "confidential", default: true, null: false
    t.datetime "created_at", precision: nil
    t.string "name", null: false
    t.bigint "owner_id"
    t.string "owner_type"
    t.text "redirect_uri", null: false
    t.string "scopes", default: "", null: false
    t.string "secret", null: false
    t.boolean "superapp", default: false, null: false
    t.string "uid", null: false
    t.datetime "updated_at", precision: nil
    t.string "website"
    t.index ["owner_id", "owner_type"], name: "index_oauth_applications_on_owner_id_and_owner_type"
    t.index ["superapp"], name: "index_oauth_applications_on_superapp", where: "(superapp = true)"
    t.index ["uid"], name: "index_oauth_applications_on_uid", unique: true
  end

  create_table "pghero_space_stats", force: :cascade do |t|
    t.datetime "captured_at", precision: nil
    t.text "database"
    t.text "relation"
    t.text "schema"
    t.bigint "size"
    t.index ["database", "captured_at"], name: "index_pghero_space_stats_on_database_and_captured_at"
  end

  create_table "poll_votes", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.integer "choice", default: 0, null: false
    t.datetime "created_at", precision: nil, null: false
    t.bigint "poll_id", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "uri"
    t.index ["account_id"], name: "index_poll_votes_on_account_id"
    t.index ["poll_id"], name: "index_poll_votes_on_poll_id"
  end

  create_table "polls", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "cached_tallies", default: [], null: false, array: true
    t.datetime "created_at", precision: nil, null: false
    t.datetime "expires_at", precision: nil
    t.boolean "hide_totals", default: false, null: false
    t.datetime "last_fetched_at", precision: nil
    t.integer "lock_version", default: 0, null: false
    t.boolean "multiple", default: false, null: false
    t.string "options", default: [], null: false, array: true
    t.bigint "status_id", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "voters_count"
    t.bigint "votes_count", default: 0, null: false
    t.index ["account_id"], name: "index_polls_on_account_id"
    t.index ["status_id"], name: "index_polls_on_status_id"
  end

  create_table "preview_card_providers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "domain", default: "", null: false
    t.string "icon_content_type"
    t.string "icon_file_name"
    t.bigint "icon_file_size"
    t.datetime "icon_updated_at", precision: nil
    t.datetime "requested_review_at", precision: nil
    t.datetime "reviewed_at", precision: nil
    t.boolean "trendable"
    t.datetime "updated_at", null: false
    t.index ["domain"], name: "index_preview_card_providers_on_domain", unique: true
  end

  create_table "preview_card_trends", force: :cascade do |t|
    t.boolean "allowed", default: false, null: false
    t.string "language"
    t.bigint "preview_card_id", null: false
    t.integer "rank", default: 0, null: false
    t.float "score", default: 0.0, null: false
    t.index ["preview_card_id"], name: "index_preview_card_trends_on_preview_card_id", unique: true
  end

  create_table "preview_cards", force: :cascade do |t|
    t.bigint "author_account_id"
    t.string "author_name", default: "", null: false
    t.string "author_url", default: "", null: false
    t.string "blurhash"
    t.datetime "created_at", precision: nil, null: false
    t.string "description", default: "", null: false
    t.string "embed_url", default: "", null: false
    t.integer "height", default: 0, null: false
    t.text "html", default: "", null: false
    t.string "image_content_type"
    t.string "image_description", default: "", null: false
    t.string "image_file_name"
    t.integer "image_file_size"
    t.integer "image_storage_schema_version"
    t.datetime "image_updated_at", precision: nil
    t.string "language"
    t.integer "link_type"
    t.float "max_score"
    t.datetime "max_score_at", precision: nil
    t.string "provider_name", default: "", null: false
    t.string "provider_url", default: "", null: false
    t.datetime "published_at"
    t.string "title", default: "", null: false
    t.boolean "trendable"
    t.integer "type", default: 0, null: false
    t.bigint "unverified_author_account_id"
    t.datetime "updated_at", precision: nil, null: false
    t.string "url", default: "", null: false
    t.integer "width", default: 0, null: false
    t.index ["author_account_id"], name: "index_preview_cards_on_author_account_id", where: "(author_account_id IS NOT NULL)"
    t.index ["unverified_author_account_id", "id"], name: "index_preview_cards_on_unverified_author_account_id_and_id", where: "(unverified_author_account_id IS NOT NULL)"
    t.index ["url"], name: "index_preview_cards_on_url", unique: true
  end

  create_table "preview_cards_statuses", primary_key: ["status_id", "preview_card_id"], force: :cascade do |t|
    t.bigint "preview_card_id", null: false
    t.bigint "status_id", null: false
    t.string "url"
  end

  create_table "quotes", id: :bigint, default: -> { "timestamp_id('quotes'::text)" }, force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "activity_uri"
    t.string "approval_uri"
    t.datetime "created_at", null: false
    t.boolean "legacy", default: false, null: false
    t.bigint "quoted_account_id"
    t.bigint "quoted_status_id"
    t.integer "state", default: 0, null: false
    t.bigint "status_id", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "quoted_account_id", "id"], name: "index_quotes_on_account_id_and_quoted_account_id_and_id"
    t.index ["activity_uri"], name: "index_quotes_on_activity_uri", unique: true, where: "(activity_uri IS NOT NULL)"
    t.index ["approval_uri"], name: "index_quotes_on_approval_uri", where: "(approval_uri IS NOT NULL)"
    t.index ["quoted_account_id"], name: "index_quotes_on_quoted_account_id"
    t.index ["quoted_status_id", "id"], name: "index_quotes_on_quoted_status_id_and_id"
    t.index ["status_id"], name: "index_quotes_on_status_id", unique: true
  end

  create_table "relationship_severance_events", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "purged", default: false, null: false
    t.string "target_name", null: false
    t.integer "type", null: false
    t.datetime "updated_at", null: false
    t.index ["type", "target_name"], name: "index_relationship_severance_events_on_type_and_target_name"
  end

  create_table "relays", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.string "follow_activity_id"
    t.string "inbox_url", default: "", null: false
    t.integer "state", default: 0, null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "report_notes", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.text "content", null: false
    t.datetime "created_at", precision: nil, null: false
    t.bigint "report_id", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id"], name: "index_report_notes_on_account_id"
    t.index ["report_id"], name: "index_report_notes_on_report_id"
  end

  create_table "reports", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "action_taken_at", precision: nil
    t.bigint "action_taken_by_account_id"
    t.bigint "application_id"
    t.bigint "assigned_account_id"
    t.integer "category", default: 0, null: false
    t.text "comment", default: "", null: false
    t.datetime "created_at", precision: nil, null: false
    t.boolean "forwarded"
    t.bigint "rule_ids", array: true
    t.bigint "status_ids", default: [], null: false, array: true
    t.bigint "target_account_id", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "uri"
    t.index ["account_id"], name: "index_reports_on_account_id"
    t.index ["action_taken_by_account_id"], name: "index_reports_on_action_taken_by_account_id", where: "(action_taken_by_account_id IS NOT NULL)"
    t.index ["assigned_account_id"], name: "index_reports_on_assigned_account_id", where: "(assigned_account_id IS NOT NULL)"
    t.index ["target_account_id"], name: "index_reports_on_target_account_id"
  end

  create_table "rule_translations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "hint", default: "", null: false
    t.string "language", null: false
    t.bigint "rule_id", null: false
    t.text "text", default: "", null: false
    t.datetime "updated_at", null: false
    t.index ["rule_id", "language"], name: "index_rule_translations_on_rule_id_and_language", unique: true
  end

  create_table "rules", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.datetime "deleted_at", precision: nil
    t.text "hint", default: "", null: false
    t.integer "priority", default: 0, null: false
    t.text "text", default: "", null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "scheduled_statuses", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.jsonb "params"
    t.datetime "scheduled_at", precision: nil
    t.index ["account_id"], name: "index_scheduled_statuses_on_account_id"
    t.index ["scheduled_at"], name: "index_scheduled_statuses_on_scheduled_at"
  end

  create_table "scraper_run_logs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "error_count", default: 0, null: false
    t.text "error_message"
    t.integer "fetched", default: 0, null: false
    t.integer "imported", default: 0, null: false
    t.datetime "ran_at", null: false
    t.integer "skipped", default: 0, null: false
    t.string "source_name", null: false
    t.string "status", default: "ok", null: false
    t.datetime "updated_at", null: false
    t.index ["source_name", "ran_at"], name: "index_scraper_run_logs_on_source_name_and_ran_at"
  end

  create_table "session_activations", force: :cascade do |t|
    t.bigint "access_token_id"
    t.datetime "created_at", precision: nil, null: false
    t.inet "ip"
    t.string "session_id", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "user_agent", default: "", null: false
    t.bigint "user_id", null: false
    t.bigint "web_push_subscription_id"
    t.index ["access_token_id"], name: "index_session_activations_on_access_token_id"
    t.index ["session_id"], name: "index_session_activations_on_session_id", unique: true
    t.index ["user_id"], name: "index_session_activations_on_user_id"
  end

  create_table "settings", force: :cascade do |t|
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.text "value"
    t.string "var", null: false
    t.index ["var"], name: "index_settings_on_var", unique: true
  end

  create_table "severed_relationships", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "direction", null: false
    t.string "languages", array: true
    t.bigint "local_account_id", null: false
    t.boolean "notify"
    t.bigint "relationship_severance_event_id", null: false
    t.bigint "remote_account_id", null: false
    t.boolean "show_reblogs"
    t.datetime "updated_at", null: false
    t.index ["local_account_id", "relationship_severance_event_id"], name: "index_severed_relationships_on_local_account_and_event"
    t.index ["relationship_severance_event_id", "local_account_id", "direction", "remote_account_id"], name: "index_severed_relationships_on_unique_tuples", unique: true
    t.index ["remote_account_id"], name: "index_severed_relationships_on_remote_account_id"
  end

  create_table "site_contents", force: :cascade do |t|
    t.string "content_type", default: "text", null: false
    t.datetime "created_at", null: false
    t.string "key", null: false
    t.string "locale", default: "en", null: false
    t.datetime "updated_at", null: false
    t.text "value", default: "", null: false
    t.index ["key", "locale"], name: "index_site_contents_on_key_and_locale", unique: true
  end

  create_table "site_uploads", force: :cascade do |t|
    t.string "blurhash"
    t.datetime "created_at", precision: nil, null: false
    t.string "file_content_type"
    t.string "file_file_name"
    t.integer "file_file_size"
    t.datetime "file_updated_at", precision: nil
    t.json "meta"
    t.datetime "updated_at", precision: nil, null: false
    t.string "var", default: "", null: false
    t.index ["var"], name: "index_site_uploads_on_var", unique: true
  end

  create_table "software_updates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "release_notes", default: "", null: false
    t.integer "type", default: 0, null: false
    t.datetime "updated_at", null: false
    t.boolean "urgent", default: false, null: false
    t.string "version", null: false
    t.index ["version"], name: "index_software_updates_on_version", unique: true
  end

  create_table "status_edits", force: :cascade do |t|
    t.bigint "account_id"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.text "media_descriptions", array: true
    t.bigint "ordered_media_attachment_ids", array: true
    t.string "poll_options", array: true
    t.bigint "quote_id"
    t.boolean "sensitive"
    t.text "spoiler_text", default: "", null: false
    t.bigint "status_id", null: false
    t.text "text", default: "", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_status_edits_on_account_id"
    t.index ["status_id"], name: "index_status_edits_on_status_id"
  end

  create_table "status_pins", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.bigint "status_id", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["account_id", "status_id"], name: "index_status_pins_on_account_id_and_status_id", unique: true
    t.index ["status_id"], name: "index_status_pins_on_status_id"
  end

  create_table "status_stats", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.bigint "favourites_count", default: 0, null: false
    t.bigint "quotes_count", default: 0, null: false
    t.bigint "reblogs_count", default: 0, null: false
    t.bigint "replies_count", default: 0, null: false
    t.bigint "status_id", null: false
    t.bigint "untrusted_favourites_count"
    t.bigint "untrusted_reblogs_count"
    t.datetime "updated_at", precision: nil, null: false
    t.index ["status_id"], name: "index_status_stats_on_status_id", unique: true
  end

  create_table "status_trends", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.boolean "allowed", default: false, null: false
    t.string "language"
    t.integer "rank", default: 0, null: false
    t.float "score", default: 0.0, null: false
    t.bigint "status_id", null: false
    t.index ["account_id"], name: "index_status_trends_on_account_id"
    t.index ["status_id"], name: "index_status_trends_on_status_id", unique: true
  end

  create_table "statuses", id: :bigint, default: -> { "timestamp_id('statuses'::text)" }, force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "application_id"
    t.string "content_type"
    t.bigint "conversation_id"
    t.datetime "created_at", null: false
    t.datetime "deleted_at", precision: nil
    t.datetime "edited_at", precision: nil
    t.datetime "fetched_replies_at"
    t.bigint "in_reply_to_account_id"
    t.bigint "in_reply_to_id"
    t.string "language"
    t.boolean "local"
    t.boolean "local_only"
    t.bigint "ordered_media_attachment_ids", array: true
    t.bigint "poll_id"
    t.integer "quote_approval_policy", default: 0, null: false
    t.bigint "reblog_of_id"
    t.boolean "reply", default: false, null: false
    t.boolean "sensitive", default: false, null: false
    t.text "spoiler_text", default: "", null: false
    t.text "text", default: "", null: false
    t.boolean "trendable"
    t.datetime "updated_at", null: false
    t.string "uri"
    t.string "url"
    t.integer "visibility", default: 0, null: false
    t.index ["account_id", "id", "visibility", "updated_at"], name: "index_statuses_20190820", order: { id: :desc }, where: "(deleted_at IS NULL)"
    t.index ["account_id"], name: "index_statuses_on_account_id"
    t.index ["conversation_id"], name: "index_statuses_on_conversation_id"
    t.index ["deleted_at"], name: "index_statuses_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["id", "account_id"], name: "index_statuses_local_20190824", order: { id: :desc }, where: "((local OR (uri IS NULL)) AND (deleted_at IS NULL) AND (visibility = 0) AND (reblog_of_id IS NULL) AND ((NOT reply) OR (in_reply_to_account_id = account_id)))"
    t.index ["id", "language", "account_id"], name: "index_statuses_public_20250129", order: { id: :desc }, where: "((deleted_at IS NULL) AND (visibility = 0) AND (reblog_of_id IS NULL) AND ((NOT reply) OR (in_reply_to_account_id = account_id)))"
    t.index ["in_reply_to_account_id"], name: "index_statuses_on_in_reply_to_account_id", where: "(in_reply_to_account_id IS NOT NULL)"
    t.index ["in_reply_to_id"], name: "index_statuses_on_in_reply_to_id", where: "(in_reply_to_id IS NOT NULL)"
    t.index ["reblog_of_id", "account_id"], name: "index_statuses_on_reblog_of_id_and_account_id"
    t.index ["uri"], name: "index_statuses_on_uri", unique: true, opclass: :text_pattern_ops, where: "(uri IS NOT NULL)"
  end

  create_table "statuses_tags", primary_key: ["tag_id", "status_id"], force: :cascade do |t|
    t.bigint "status_id", null: false
    t.bigint "tag_id", null: false
    t.index ["status_id"], name: "index_statuses_tags_on_status_id"
  end

  create_table "tag_follows", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.bigint "tag_id", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "tag_id"], name: "index_tag_follows_on_account_id_and_tag_id", unique: true
    t.index ["tag_id"], name: "index_tag_follows_on_tag_id"
  end

  create_table "tag_trends", force: :cascade do |t|
    t.boolean "allowed", default: false, null: false
    t.string "language", default: "", null: false
    t.integer "rank", default: 0, null: false
    t.float "score", default: 0.0, null: false
    t.bigint "tag_id", null: false
    t.index ["tag_id", "language"], name: "index_tag_trends_on_tag_id_and_language", unique: true
  end

  create_table "tagged_objects", force: :cascade do |t|
    t.string "ap_type", null: false
    t.datetime "created_at", null: false
    t.bigint "object_id"
    t.string "object_type"
    t.bigint "status_id", null: false
    t.datetime "updated_at", null: false
    t.string "uri"
    t.index ["object_type", "object_id"], name: "index_tagged_objects_on_object"
    t.index ["status_id", "object_type", "object_id"], name: "idx_on_status_id_object_type_object_id_d6ebe374bd", unique: true, where: "((object_type IS NOT NULL) AND (object_id IS NOT NULL))"
    t.index ["status_id", "uri"], name: "index_tagged_objects_on_status_id_and_uri", unique: true, where: "(uri IS NOT NULL)"
  end

  create_table "tags", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.string "display_name"
    t.datetime "last_status_at", precision: nil
    t.boolean "listable"
    t.float "max_score"
    t.datetime "max_score_at", precision: nil
    t.string "name", default: "", null: false
    t.datetime "requested_review_at", precision: nil
    t.datetime "reviewed_at", precision: nil
    t.boolean "trendable"
    t.datetime "updated_at", precision: nil, null: false
    t.boolean "usable"
    t.index "lower((name)::text) text_pattern_ops", name: "index_tags_on_name_lower_btree", unique: true
  end

  create_table "terms_of_services", force: :cascade do |t|
    t.text "changelog", default: "", null: false
    t.datetime "created_at", null: false
    t.date "effective_date"
    t.datetime "notification_sent_at"
    t.datetime "published_at"
    t.text "text", default: "", null: false
    t.datetime "updated_at", null: false
    t.index ["effective_date"], name: "index_terms_of_services_on_effective_date", unique: true, where: "(effective_date IS NOT NULL)"
  end

  create_table "tombstones", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.boolean "by_moderator"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "uri", null: false
    t.index ["account_id"], name: "index_tombstones_on_account_id"
    t.index ["uri"], name: "index_tombstones_on_uri"
  end

  create_table "unavailable_domains", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.string "domain", default: "", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["domain"], name: "index_unavailable_domains_on_domain", unique: true
  end

  create_table "user_invite_requests", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.text "text"
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_user_invite_requests_on_user_id"
  end

  create_table "user_roles", force: :cascade do |t|
    t.integer "collection_limit", default: 10, null: false
    t.string "color", default: "", null: false
    t.datetime "created_at", null: false
    t.boolean "highlighted", default: false, null: false
    t.string "name", default: "", null: false
    t.bigint "permissions", default: 0, null: false
    t.integer "position", default: 0, null: false
    t.boolean "require_2fa", default: false, null: false
    t.datetime "updated_at", null: false
  end

  create_table "username_blocks", force: :cascade do |t|
    t.boolean "allow_with_approval", default: false, null: false
    t.datetime "created_at", null: false
    t.boolean "exact", default: false, null: false
    t.string "normalized_username", null: false
    t.datetime "updated_at", null: false
    t.string "username", null: false
    t.index "lower((username)::text)", name: "index_username_blocks_on_username_lower_btree", unique: true
    t.index ["normalized_username"], name: "index_username_blocks_on_normalized_username"
  end

  create_table "users", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "age_verified_at"
    t.boolean "approved", default: true, null: false
    t.string "chosen_languages", array: true
    t.datetime "confirmation_sent_at", precision: nil
    t.string "confirmation_token"
    t.datetime "confirmed_at", precision: nil
    t.integer "consumed_timestep"
    t.datetime "created_at", precision: nil, null: false
    t.bigint "created_by_application_id"
    t.datetime "current_sign_in_at", precision: nil
    t.boolean "disabled", default: false, null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.bigint "invite_id"
    t.datetime "last_emailed_at", precision: nil
    t.datetime "last_sign_in_at", precision: nil
    t.string "locale"
    t.string "otp_backup_codes", array: true
    t.boolean "otp_required_for_login", default: false, null: false
    t.string "otp_secret"
    t.boolean "require_tos_interstitial", default: false, null: false
    t.datetime "reset_password_sent_at", precision: nil
    t.string "reset_password_token"
    t.bigint "role_id"
    t.text "settings"
    t.integer "sign_in_count", default: 0, null: false
    t.string "sign_in_token"
    t.datetime "sign_in_token_sent_at", precision: nil
    t.inet "sign_up_ip"
    t.boolean "skip_sign_in_token"
    t.string "time_zone"
    t.string "unconfirmed_email"
    t.datetime "updated_at", precision: nil, null: false
    t.string "webauthn_id"
    t.index ["account_id"], name: "index_users_on_account_id"
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["created_by_application_id"], name: "index_users_on_created_by_application_id", where: "(created_by_application_id IS NOT NULL)"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true, opclass: :text_pattern_ops, where: "(reset_password_token IS NOT NULL)"
    t.index ["role_id"], name: "index_users_on_role_id", where: "(role_id IS NOT NULL)"
    t.index ["unconfirmed_email"], name: "index_users_on_unconfirmed_email", where: "(unconfirmed_email IS NOT NULL)"
  end

  create_table "visit_availabilities", force: :cascade do |t|
    t.bigint "community_visit_id", null: false
    t.datetime "created_at", null: false
    t.integer "kind", null: false
    t.datetime "updated_at", null: false
    t.index ["community_visit_id", "kind"], name: "idx_visit_availabilities_unique", unique: true
  end

  create_table "web_push_subscriptions", force: :cascade do |t|
    t.bigint "access_token_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.json "data"
    t.string "endpoint", null: false
    t.string "key_auth", null: false
    t.string "key_p256dh", null: false
    t.boolean "standard", default: false, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "user_id", null: false
    t.index ["access_token_id"], name: "index_web_push_subscriptions_on_access_token_id", where: "(access_token_id IS NOT NULL)"
    t.index ["user_id"], name: "index_web_push_subscriptions_on_user_id"
  end

  create_table "web_settings", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.json "data"
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_web_settings_on_user_id", unique: true
  end

  create_table "webauthn_credentials", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.string "external_id", null: false
    t.string "nickname", null: false
    t.string "public_key", null: false
    t.bigint "sign_count", default: 0, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "user_id"
    t.index ["external_id"], name: "index_webauthn_credentials_on_external_id", unique: true
    t.index ["user_id", "nickname"], name: "index_webauthn_credentials_on_user_id_and_nickname", unique: true
  end

  create_table "webhooks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "enabled", default: true, null: false
    t.string "events", default: [], null: false, array: true
    t.string "secret", default: "", null: false
    t.text "template"
    t.datetime "updated_at", null: false
    t.string "url", null: false
    t.index ["url"], name: "index_webhooks_on_url", unique: true
  end

  add_foreign_key "account_aliases", "accounts", on_delete: :cascade
  add_foreign_key "account_conversations", "accounts", on_delete: :cascade
  add_foreign_key "account_conversations", "conversations", on_delete: :cascade
  add_foreign_key "account_deletion_requests", "accounts", on_delete: :cascade
  add_foreign_key "account_domain_blocks", "accounts", name: "fk_206c6029bd", on_delete: :cascade
  add_foreign_key "account_migrations", "accounts", column: "target_account_id", on_delete: :nullify
  add_foreign_key "account_migrations", "accounts", on_delete: :cascade
  add_foreign_key "account_moderation_notes", "accounts", column: "target_account_id", on_delete: :cascade
  add_foreign_key "account_moderation_notes", "accounts", on_delete: :cascade
  add_foreign_key "account_notes", "accounts", column: "target_account_id", on_delete: :cascade
  add_foreign_key "account_notes", "accounts", on_delete: :cascade
  add_foreign_key "account_pins", "accounts", column: "target_account_id", on_delete: :cascade
  add_foreign_key "account_pins", "accounts", on_delete: :cascade
  add_foreign_key "account_relationship_severance_events", "accounts", on_delete: :cascade
  add_foreign_key "account_relationship_severance_events", "relationship_severance_events", on_delete: :cascade
  add_foreign_key "account_stats", "accounts", on_delete: :cascade
  add_foreign_key "account_statuses_cleanup_policies", "accounts", on_delete: :cascade
  add_foreign_key "account_warnings", "accounts", column: "target_account_id", on_delete: :cascade
  add_foreign_key "account_warnings", "accounts", on_delete: :nullify
  add_foreign_key "account_warnings", "reports", on_delete: :cascade
  add_foreign_key "accounts", "accounts", column: "moved_to_account_id", on_delete: :nullify
  add_foreign_key "admin_action_logs", "accounts", on_delete: :cascade
  add_foreign_key "announcement_mutes", "accounts", on_delete: :cascade
  add_foreign_key "announcement_mutes", "announcements", on_delete: :cascade
  add_foreign_key "announcement_reactions", "accounts", on_delete: :cascade
  add_foreign_key "announcement_reactions", "announcements", on_delete: :cascade
  add_foreign_key "announcement_reactions", "custom_emojis", on_delete: :cascade
  add_foreign_key "appeals", "account_warnings", on_delete: :cascade
  add_foreign_key "appeals", "accounts", column: "approved_by_account_id", on_delete: :nullify
  add_foreign_key "appeals", "accounts", column: "rejected_by_account_id", on_delete: :nullify
  add_foreign_key "appeals", "accounts", on_delete: :cascade
  add_foreign_key "backups", "users", on_delete: :nullify
  add_foreign_key "blocks", "accounts", column: "target_account_id", name: "fk_9571bfabc1", on_delete: :cascade
  add_foreign_key "blocks", "accounts", name: "fk_4269e03e65", on_delete: :cascade
  add_foreign_key "bookmarks", "accounts", on_delete: :cascade
  add_foreign_key "bookmarks", "statuses", on_delete: :cascade
  add_foreign_key "bulk_import_rows", "bulk_imports", on_delete: :cascade
  add_foreign_key "bulk_imports", "accounts", on_delete: :cascade
  add_foreign_key "canonical_email_blocks", "accounts", column: "reference_account_id", on_delete: :cascade
  add_foreign_key "civezza_member_stories", "accounts"
  add_foreign_key "collection_items", "accounts"
  add_foreign_key "collection_items", "collections", on_delete: :cascade
  add_foreign_key "collection_reports", "collections", on_delete: :cascade
  add_foreign_key "collection_reports", "reports", on_delete: :cascade
  add_foreign_key "collections", "accounts"
  add_foreign_key "collections", "tags"
  add_foreign_key "community_artists", "accounts"
  add_foreign_key "community_directory_permissions", "accounts"
  add_foreign_key "community_entry_notifications", "accounts", column: "recipient_account_id"
  add_foreign_key "community_entry_notifications", "accounts", column: "sender_account_id"
  add_foreign_key "community_entry_watches", "accounts"
  add_foreign_key "community_events", "accounts"
  add_foreign_key "community_events", "community_events", column: "parent_event_id", on_delete: :nullify
  add_foreign_key "community_listing_interests", "accounts"
  add_foreign_key "community_listing_interests", "community_listings"
  add_foreign_key "community_listings", "accounts"
  add_foreign_key "community_my_people", "accounts"
  add_foreign_key "community_my_people", "accounts", column: "member_account_id"
  add_foreign_key "community_notification_preferences", "accounts"
  add_foreign_key "community_properties", "accounts"
  add_foreign_key "community_quick_shares", "accounts"
  add_foreign_key "community_restaurants", "accounts"
  add_foreign_key "community_services", "accounts"
  add_foreign_key "community_visit_notifications", "accounts", column: "recipient_account_id"
  add_foreign_key "community_visit_notifications", "accounts", column: "sender_account_id"
  add_foreign_key "community_visit_notifications", "community_visits"
  add_foreign_key "community_visits", "accounts"
  add_foreign_key "conversation_mutes", "accounts", name: "fk_225b4212bb", on_delete: :cascade
  add_foreign_key "conversation_mutes", "conversations", on_delete: :cascade
  add_foreign_key "custom_emoji_categories", "custom_emojis", column: "featured_emoji_id", on_delete: :nullify
  add_foreign_key "custom_filter_keywords", "custom_filters", on_delete: :cascade
  add_foreign_key "custom_filter_statuses", "custom_filters", on_delete: :cascade
  add_foreign_key "custom_filter_statuses", "statuses", on_delete: :cascade
  add_foreign_key "custom_filters", "accounts", on_delete: :cascade
  add_foreign_key "email_domain_blocks", "email_domain_blocks", column: "parent_id", on_delete: :cascade
  add_foreign_key "email_subscriptions", "accounts", on_delete: :cascade
  add_foreign_key "fasp_backfill_requests", "fasp_providers"
  add_foreign_key "fasp_debug_callbacks", "fasp_providers"
  add_foreign_key "fasp_follow_recommendations", "accounts", column: "recommended_account_id"
  add_foreign_key "fasp_follow_recommendations", "accounts", column: "requesting_account_id"
  add_foreign_key "fasp_subscriptions", "fasp_providers"
  add_foreign_key "favourites", "accounts", name: "fk_5eb6c2b873", on_delete: :cascade
  add_foreign_key "favourites", "statuses", name: "fk_b0e856845e", on_delete: :cascade
  add_foreign_key "featured_tags", "accounts", on_delete: :cascade
  add_foreign_key "featured_tags", "tags", on_delete: :cascade
  add_foreign_key "follow_recommendation_mutes", "accounts", column: "target_account_id", on_delete: :cascade
  add_foreign_key "follow_recommendation_mutes", "accounts", on_delete: :cascade
  add_foreign_key "follow_recommendation_suppressions", "accounts", on_delete: :cascade
  add_foreign_key "follow_requests", "accounts", column: "target_account_id", name: "fk_9291ec025d", on_delete: :cascade
  add_foreign_key "follow_requests", "accounts", name: "fk_76d644b0e7", on_delete: :cascade
  add_foreign_key "follows", "accounts", column: "target_account_id", name: "fk_745ca29eac", on_delete: :cascade
  add_foreign_key "follows", "accounts", name: "fk_32ed1b5560", on_delete: :cascade
  add_foreign_key "generated_annual_reports", "accounts"
  add_foreign_key "identities", "users", name: "fk_bea040f377", on_delete: :cascade
  add_foreign_key "instance_moderation_notes", "accounts", on_delete: :cascade
  add_foreign_key "invites", "users", on_delete: :cascade
  add_foreign_key "keypairs", "accounts", on_delete: :cascade
  add_foreign_key "list_accounts", "accounts", on_delete: :cascade
  add_foreign_key "list_accounts", "follow_requests", on_delete: :cascade
  add_foreign_key "list_accounts", "follows", on_delete: :cascade
  add_foreign_key "list_accounts", "lists", on_delete: :cascade
  add_foreign_key "lists", "accounts", on_delete: :cascade
  add_foreign_key "login_activities", "users", on_delete: :cascade
  add_foreign_key "markers", "users", on_delete: :cascade
  add_foreign_key "media_attachments", "accounts", name: "fk_96dd81e81b", on_delete: :nullify
  add_foreign_key "media_attachments", "scheduled_statuses", on_delete: :nullify
  add_foreign_key "media_attachments", "statuses", on_delete: :nullify
  add_foreign_key "member_notification_category_subscriptions", "accounts"
  add_foreign_key "member_notification_preferences", "accounts"
  add_foreign_key "member_notification_targets", "accounts"
  add_foreign_key "member_notification_targets", "accounts", column: "target_account_id"
  add_foreign_key "member_welcome_digests", "accounts"
  add_foreign_key "mentions", "accounts", name: "fk_970d43f9d1", on_delete: :cascade
  add_foreign_key "mentions", "statuses", on_delete: :cascade
  add_foreign_key "mutes", "accounts", column: "target_account_id", name: "fk_eecff219ea", on_delete: :cascade
  add_foreign_key "mutes", "accounts", name: "fk_b8d8daf315", on_delete: :cascade
  add_foreign_key "newsletter_assets", "community_newsletters"
  add_foreign_key "notification_permissions", "accounts", column: "from_account_id", on_delete: :cascade
  add_foreign_key "notification_permissions", "accounts", on_delete: :cascade
  add_foreign_key "notification_policies", "accounts", on_delete: :cascade
  add_foreign_key "notification_requests", "accounts", column: "from_account_id", on_delete: :cascade
  add_foreign_key "notification_requests", "accounts", on_delete: :cascade
  add_foreign_key "notification_requests", "statuses", column: "last_status_id", on_delete: :nullify
  add_foreign_key "notifications", "accounts", column: "from_account_id", name: "fk_fbd6b0bf9e", on_delete: :cascade
  add_foreign_key "notifications", "accounts", name: "fk_c141c8ee55", on_delete: :cascade
  add_foreign_key "oauth_access_grants", "oauth_applications", column: "application_id", name: "fk_34d54b0a33", on_delete: :cascade
  add_foreign_key "oauth_access_grants", "users", column: "resource_owner_id", name: "fk_63b044929b", on_delete: :cascade
  add_foreign_key "oauth_access_tokens", "oauth_applications", column: "application_id", name: "fk_f5fc4c1ee3", on_delete: :cascade
  add_foreign_key "oauth_access_tokens", "users", column: "resource_owner_id", name: "fk_e84df68546", on_delete: :cascade
  add_foreign_key "oauth_applications", "users", column: "owner_id", name: "fk_b0988c7c0a", on_delete: :cascade
  add_foreign_key "poll_votes", "accounts", on_delete: :cascade
  add_foreign_key "poll_votes", "polls", on_delete: :cascade
  add_foreign_key "polls", "accounts", on_delete: :cascade
  add_foreign_key "polls", "statuses", on_delete: :cascade
  add_foreign_key "preview_card_trends", "preview_cards", on_delete: :cascade
  add_foreign_key "preview_cards", "accounts", column: "author_account_id", on_delete: :nullify
  add_foreign_key "preview_cards", "accounts", column: "unverified_author_account_id", on_delete: :nullify
  add_foreign_key "quotes", "accounts", column: "quoted_account_id", on_delete: :nullify
  add_foreign_key "quotes", "accounts", on_delete: :cascade
  add_foreign_key "quotes", "statuses", column: "quoted_status_id", on_delete: :nullify
  add_foreign_key "quotes", "statuses", on_delete: :cascade
  add_foreign_key "report_notes", "accounts", on_delete: :cascade
  add_foreign_key "report_notes", "reports", on_delete: :cascade
  add_foreign_key "reports", "accounts", column: "action_taken_by_account_id", name: "fk_bca45b75fd", on_delete: :nullify
  add_foreign_key "reports", "accounts", column: "assigned_account_id", on_delete: :nullify
  add_foreign_key "reports", "accounts", column: "target_account_id", name: "fk_eb37af34f0", on_delete: :cascade
  add_foreign_key "reports", "accounts", name: "fk_4b81f7522c", on_delete: :cascade
  add_foreign_key "reports", "oauth_applications", column: "application_id", on_delete: :nullify
  add_foreign_key "rule_translations", "rules", on_delete: :cascade
  add_foreign_key "scheduled_statuses", "accounts", on_delete: :cascade
  add_foreign_key "session_activations", "oauth_access_tokens", column: "access_token_id", name: "fk_957e5bda89", on_delete: :cascade
  add_foreign_key "session_activations", "users", name: "fk_e5fda67334", on_delete: :cascade
  add_foreign_key "severed_relationships", "accounts", column: "local_account_id", on_delete: :cascade
  add_foreign_key "severed_relationships", "accounts", column: "remote_account_id", on_delete: :cascade
  add_foreign_key "severed_relationships", "relationship_severance_events", on_delete: :cascade
  add_foreign_key "status_edits", "accounts", on_delete: :nullify
  add_foreign_key "status_edits", "statuses", on_delete: :cascade
  add_foreign_key "status_pins", "accounts", on_delete: :cascade
  add_foreign_key "status_pins", "statuses", on_delete: :cascade
  add_foreign_key "status_stats", "statuses", on_delete: :cascade
  add_foreign_key "status_trends", "accounts", on_delete: :cascade
  add_foreign_key "status_trends", "statuses", on_delete: :cascade
  add_foreign_key "statuses", "accounts", column: "in_reply_to_account_id", name: "fk_c7fa917661", on_delete: :nullify
  add_foreign_key "statuses", "accounts", name: "fk_9bda1543f7", on_delete: :cascade
  add_foreign_key "statuses", "statuses", column: "in_reply_to_id", on_delete: :nullify
  add_foreign_key "statuses", "statuses", column: "reblog_of_id", on_delete: :cascade
  add_foreign_key "statuses_tags", "statuses", on_delete: :cascade
  add_foreign_key "statuses_tags", "tags", name: "fk_3081861e21", on_delete: :cascade
  add_foreign_key "tag_follows", "accounts", on_delete: :cascade
  add_foreign_key "tag_follows", "tags", on_delete: :cascade
  add_foreign_key "tag_trends", "tags", on_delete: :cascade
  add_foreign_key "tagged_objects", "statuses", on_delete: :cascade
  add_foreign_key "tombstones", "accounts", on_delete: :cascade
  add_foreign_key "user_invite_requests", "users", on_delete: :cascade
  add_foreign_key "users", "accounts", name: "fk_50500f500d", on_delete: :cascade
  add_foreign_key "users", "invites", on_delete: :nullify
  add_foreign_key "users", "oauth_applications", column: "created_by_application_id", on_delete: :nullify
  add_foreign_key "users", "user_roles", column: "role_id", on_delete: :nullify
  add_foreign_key "visit_availabilities", "community_visits"
  add_foreign_key "web_push_subscriptions", "oauth_access_tokens", column: "access_token_id", on_delete: :cascade
  add_foreign_key "web_push_subscriptions", "users", on_delete: :cascade
  add_foreign_key "web_settings", "users", name: "fk_11910667b2", on_delete: :cascade
  add_foreign_key "webauthn_credentials", "users", on_delete: :cascade

  create_view "account_summaries", materialized: true, sql_definition: <<-SQL
      SELECT accounts.id AS account_id,
      mode() WITHIN GROUP (ORDER BY t0.language) AS language,
      mode() WITHIN GROUP (ORDER BY t0.sensitive) AS sensitive
     FROM (accounts
       CROSS JOIN LATERAL ( SELECT statuses.account_id,
              statuses.language,
              statuses.sensitive
             FROM statuses
            WHERE ((statuses.account_id = accounts.id) AND (statuses.deleted_at IS NULL) AND (statuses.reblog_of_id IS NULL))
            ORDER BY statuses.id DESC
           LIMIT 20) t0)
    WHERE ((accounts.suspended_at IS NULL) AND (accounts.silenced_at IS NULL) AND (accounts.moved_to_account_id IS NULL) AND (accounts.discoverable = true) AND (accounts.locked = false))
    GROUP BY accounts.id;
  SQL
  add_index "account_summaries", ["account_id", "language", "sensitive"], name: "idx_on_account_id_language_sensitive_250461e1eb"
  add_index "account_summaries", ["account_id"], name: "index_account_summaries_on_account_id", unique: true

  create_view "global_follow_recommendations", materialized: true, sql_definition: <<-SQL
      SELECT account_id,
      sum(rank) AS rank,
      array_agg(reason) AS reason
     FROM ( SELECT account_summaries.account_id,
              ((count(follows.id))::numeric / (1.0 + (count(follows.id))::numeric)) AS rank,
              'most_followed'::text AS reason
             FROM ((follows
               JOIN account_summaries ON ((account_summaries.account_id = follows.target_account_id)))
               JOIN users ON ((users.account_id = follows.account_id)))
            WHERE ((users.current_sign_in_at >= (now() - 'P30D'::interval)) AND (account_summaries.sensitive = false) AND (NOT (EXISTS ( SELECT 1
                     FROM follow_recommendation_suppressions
                    WHERE (follow_recommendation_suppressions.account_id = follows.target_account_id)))))
            GROUP BY account_summaries.account_id
           HAVING (count(follows.id) >= 5)
          UNION ALL
           SELECT account_summaries.account_id,
              (sum((status_stats.reblogs_count + status_stats.favourites_count)) / (1.0 + sum((status_stats.reblogs_count + status_stats.favourites_count)))) AS rank,
              'most_interactions'::text AS reason
             FROM ((status_stats
               JOIN statuses ON ((statuses.id = status_stats.status_id)))
               JOIN account_summaries ON ((account_summaries.account_id = statuses.account_id)))
            WHERE ((statuses.id >= (((date_part('epoch'::text, (now() - 'P30D'::interval)) * (1000)::double precision))::bigint << 16)) AND (account_summaries.sensitive = false) AND (NOT (EXISTS ( SELECT 1
                     FROM follow_recommendation_suppressions
                    WHERE (follow_recommendation_suppressions.account_id = statuses.account_id)))))
            GROUP BY account_summaries.account_id
           HAVING (sum((status_stats.reblogs_count + status_stats.favourites_count)) >= (5)::numeric)) t0
    GROUP BY account_id
    ORDER BY (sum(rank)) DESC;
  SQL
  add_index "global_follow_recommendations", ["account_id"], name: "index_global_follow_recommendations_on_account_id", unique: true

  create_view "instances", materialized: true, sql_definition: <<-SQL
      WITH domain_counts(domain, accounts_count) AS (
           SELECT accounts.domain,
              count(*) AS accounts_count
             FROM accounts
            WHERE (accounts.domain IS NOT NULL)
            GROUP BY accounts.domain
          )
   SELECT domain_counts.domain,
      domain_counts.accounts_count
     FROM domain_counts
  UNION
   SELECT domain_blocks.domain,
      COALESCE(domain_counts.accounts_count, (0)::bigint) AS accounts_count
     FROM (domain_blocks
       LEFT JOIN domain_counts ON (((domain_counts.domain)::text = (domain_blocks.domain)::text)))
  UNION
   SELECT domain_allows.domain,
      COALESCE(domain_counts.accounts_count, (0)::bigint) AS accounts_count
     FROM (domain_allows
       LEFT JOIN domain_counts ON (((domain_counts.domain)::text = (domain_allows.domain)::text)));
  SQL
  add_index "instances", "reverse(('.'::text || (domain)::text)), domain", name: "index_instances_on_reverse_domain"
  add_index "instances", ["domain"], name: "index_instances_on_domain", unique: true

  create_view "user_ips", sql_definition: <<-SQL
      SELECT user_id,
      ip,
      max(used_at) AS used_at
     FROM ( SELECT users.id AS user_id,
              users.sign_up_ip AS ip,
              users.created_at AS used_at
             FROM users
            WHERE (users.sign_up_ip IS NOT NULL)
          UNION ALL
           SELECT session_activations.user_id,
              session_activations.ip,
              session_activations.updated_at
             FROM session_activations
          UNION ALL
           SELECT login_activities.user_id,
              login_activities.ip,
              login_activities.created_at
             FROM login_activities
            WHERE (login_activities.success = true)) t0
    GROUP BY user_id, ip;
  SQL
end
