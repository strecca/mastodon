# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CommunityEvent do
  describe 'event_time' do
    it 'normalizes the ways a start time is written to HH:MM' do
      { '15' => '15:00', '15.30' => '15:30', '9:05' => '09:05', '21h00' => '21:00', '15:30' => '15:30' }.each do |typed, stored|
        event = Fabricate.build(:community_event, event_time: typed)
        expect(event).to be_valid
        expect(event.event_time).to eq(stored)
      end
    end

    it 'stores a blank time as nil' do
      expect(Fabricate.build(:community_event, event_time: ' ').tap(&:valid?).event_time).to be_nil
    end

    it 'rejects a time that is not a clock time' do
      expect(Fabricate.build(:community_event, event_time: '25:00')).to_not be_valid
      expect(Fabricate.build(:community_event, event_time: 'sera')).to_not be_valid
    end
  end

  describe 'end_date' do
    it 'may not be before the event date' do
      event = Fabricate.build(:community_event, event_date: 3.days.from_now, end_date: 1.day.from_now)

      expect(event).to_not be_valid
      expect(event.errors[:end_date]).to be_present
    end

    it 'may be the same day or later' do
      expect(Fabricate.build(:community_event, event_date: 3.days.from_now, end_date: 3.days.from_now)).to be_valid
      expect(Fabricate.build(:community_event, event_date: 3.days.from_now, end_date: 5.days.from_now)).to be_valid
    end
  end

  describe 'sub-events' do
    let(:festival) { Fabricate(:community_event, event_name: 'Festa patronale') }

    it 'links a sub-event to its main event both ways' do
      concert = Fabricate(:community_event, parent_event: festival)

      expect(festival.sub_events).to contain_exactly(concert)
      expect(concert.parent_event).to eq(festival)
    end

    it 'allows only one level: a sub-event cannot be a main event' do
      concert = Fabricate(:community_event, parent_event: festival)
      encore = Fabricate.build(:community_event, parent_event: concert)

      expect(encore).to_not be_valid
      expect(encore.errors[:parent_event]).to be_present
    end

    it 'refuses to make an event with its own sub-events into a sub-event' do
      Fabricate(:community_event, parent_event: festival)
      other = Fabricate(:community_event)

      festival.parent_event = other
      expect(festival).to_not be_valid
    end

    it 'refuses an event as its own main event' do
      festival.parent_event_id = festival.id

      expect(festival).to_not be_valid
    end

    it 'keeps the sub-events, unlinked, when the main event is deleted' do
      concert = Fabricate(:community_event, parent_event: festival)

      festival.destroy!

      expect(concert.reload.parent_event_id).to be_nil
    end
  end
end
