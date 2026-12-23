# frozen_string_literal: true

# Start time ("HH:MM") for events, and an optional link from a sub-event to
# its main event (e.g. one concert inside a festival programme). The table
# is small (~400 rows), so a plain in-transaction change is safe.
class AddEventTimeAndParentToCommunityEvents < ActiveRecord::Migration[8.1]
  def change
    add_column :community_events, :event_time, :string, limit: 5
    safety_assured do
      add_reference :community_events, :parent_event, null: true, index: true,
                                                      foreign_key: { to_table: :community_events, on_delete: :nullify }
    end
  end
end
