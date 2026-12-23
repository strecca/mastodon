# frozen_string_literal: true

require 'rails_helper'

# Events shares CommunityCategoryController with Artists (see
# community_artists_spec.rb for the full shared-logic coverage) -- this
# spec only exercises what's actually unique to Events: the different sort
# menu, the 2-photo cap, and a basic CRUD smoke test.
RSpec.describe 'Community Events' do
  let(:owner)   { Fabricate(:user).account }
  let(:token)   { Fabricate(:accessible_access_token, resource_owner_id: owner.user.id) }
  let(:headers) { { 'Authorization' => "Bearer #{token.token}" } }

  describe 'GET /api/v1/community_events' do
    it 'defaults to soonest-first (event_date ascending), not newest-created' do
      Fabricate(:community_event, event_name: 'Later', event_date: 2.weeks.from_now, status: :approved)
      Fabricate(:community_event, event_name: 'Sooner', event_date: 1.day.from_now, status: :approved)

      get '/api/v1/community_events'

      names = response.parsed_body['entries'].map { |e| e['event_name'] }
      expect(names).to eq(%w(Sooner Later))
    end

    it 'sorts by event_date descending when sort=past' do
      Fabricate(:community_event, event_name: 'OlderEvent', event_date: 2.weeks.ago, status: :approved)
      Fabricate(:community_event, event_name: 'NewerEvent', event_date: 1.day.ago, status: :approved)

      get '/api/v1/community_events', params: { sort: 'past' }

      names = response.parsed_body['entries'].map { |e| e['event_name'] }
      expect(names).to eq(%w(NewerEvent OlderEvent))
    end
  end

  describe 'POST /api/v1/community_events' do
    let(:valid_params) do
      { entry: { category: ['Music'], event_name: 'New Event', event_description: 'Desc',
                 location_town_city: 'Civezza', contact_info_1: 'a@b.com', event_date: 1.week.from_now } }
    end

    it 'creates the entry as pending by default' do
      post '/api/v1/community_events', headers: headers, params: valid_params

      expect(response).to have_http_status(201)
      expect(response.parsed_body['status']).to eq('pending')
    end

    # Confirms the 2-photo cap survives in the shared concern (default
    # elsewhere is 3) -- see max_media_ids override in the controller.
    it 'caps uploaded photos at 2, not the default 3' do
      media = Array.new(3) { Fabricate(:media_attachment, account: owner) }

      post '/api/v1/community_events', headers: headers,
                                       params: valid_params.merge(media_ids: media.map(&:id))

      expect(response.parsed_body['image_media_ids'].size).to eq(2)
    end
  end

  describe 'PATCH /api/v1/community_events/:id' do
    let!(:entry) { Fabricate(:community_event, account: owner, status: :approved) }

    context 'when called by someone other than the owner' do
      let(:other)         { Fabricate(:user).account }
      let(:other_token)   { Fabricate(:accessible_access_token, resource_owner_id: other.user.id) }
      let(:other_headers) { { 'Authorization' => "Bearer #{other_token.token}" } }

      it 'is forbidden' do
        patch "/api/v1/community_events/#{entry.id}", headers: other_headers,
                                                      params: { entry: { event_name: 'Hijacked' } }

        expect(response).to have_http_status(403)
      end
    end
  end

  describe 'DELETE /api/v1/community_events/:id' do
    let!(:entry) { Fabricate(:community_event, account: owner, status: :approved) }

    it 'allows the owner to delete' do
      expect do
        delete "/api/v1/community_events/#{entry.id}", headers: headers
      end.to change(CommunityEvent, :count).by(-1)

      expect(response).to have_http_status(204)
    end
  end

  describe 'calendar window and paging (2026-12-23)' do
    it 'with ?from= returns events still running on or after that day, oldest first' do
      Fabricate(:community_event, event_name: 'LongPast', event_date: 300.days.ago)
      Fabricate(:community_event, event_name: 'StillRunning', event_date: 10.days.ago, end_date: 2.days.from_now)
      Fabricate(:community_event, event_name: 'Upcoming', event_date: 3.days.from_now)

      get '/api/v1/community_events', params: { from: Date.current.iso8601, per_page: 500 }

      expect(response.parsed_body['entries'].map { |e| e['event_name'] }).to eq(%w(StillRunning Upcoming))
    end

    it 'does not serve a cached answer for a different page size' do
      3.times { |i| Fabricate(:community_event, event_name: "E#{i}", event_date: (i + 1).days.from_now) }

      get '/api/v1/community_events', params: { per_page: 1 }
      get '/api/v1/community_events', params: { per_page: 3 }

      expect(response.parsed_body['entries'].size).to eq(3)
    end

    it 'lists start time and end date in the list response' do
      Fabricate(:community_event, event_time: '15:30', event_date: 1.day.from_now, end_date: 3.days.from_now)

      get '/api/v1/community_events'

      expect(response.parsed_body['entries'].first).to include('event_time' => '15:30', 'end_date' => be_present)
    end

    it 'with ?main_only=1 leaves out sub-events' do
      festival = Fabricate(:community_event, event_name: 'Festival', event_date: 1.day.from_now)
      Fabricate(:community_event, event_name: 'Concert', parent_event: festival, event_date: 1.day.from_now)

      get '/api/v1/community_events', params: { main_only: 1 }

      expect(response.parsed_body['entries'].map { |e| e['event_name'] }).to eq(%w(Festival))
    end
  end

  describe 'sub-events' do
    let(:valid_params) do
      { entry: { category: ['Festival'], event_name: 'Concert', event_description: 'Desc', location_town_city: 'Civezza',
                 contact_info_1: 'a@b.com', event_date: 1.week.from_now, event_time: '21.00' } }
    end

    it 'lets the owner of the main event add a sub-event, with its time' do
      festival = Fabricate(:community_event, account: owner)

      post '/api/v1/community_events', headers: headers,
                                       params: valid_params.deep_merge(entry: { parent_event_id: festival.id })

      expect(response).to have_http_status(201)
      expect(response.parsed_body).to include('parent_event_id' => festival.id.to_s, 'event_time' => '21:00')
    end

    it "refuses to attach a sub-event to someone else's main event" do
      festival = Fabricate(:community_event, account: Fabricate(:account))

      post '/api/v1/community_events', headers: headers,
                                       params: valid_params.deep_merge(entry: { parent_event_id: festival.id })

      expect(response).to have_http_status(422)
      expect(CommunityEvent.where(parent_event_id: festival.id)).to be_empty
    end

    it 'lets a trusted member attach to any main event' do
      CommunityDirectoryPermission.create!(account: owner, trusted: true, is_steward: false, category_key: nil)
      festival = Fabricate(:community_event, account: Fabricate(:account))

      post '/api/v1/community_events', headers: headers,
                                       params: valid_params.deep_merge(entry: { parent_event_id: festival.id })

      expect(response).to have_http_status(201)
    end

    it 'shows the main event and the approved programme on the detail page' do
      festival = Fabricate(:community_event, event_name: 'Festa patronale')
      Fabricate(:community_event, event_name: 'Processione', parent_event: festival, event_time: '10:00')
      Fabricate(:community_event, event_name: 'Pending bit', parent_event: festival, status: :pending)

      get "/api/v1/community_events/#{festival.id}"

      expect(response.parsed_body['sub_events'].map { |e| e['event_name'] }).to eq(%w(Processione))
      sub_id = response.parsed_body['sub_events'].first['id']

      get "/api/v1/community_events/#{sub_id}"

      expect(response.parsed_body['parent_event']).to include('event_name' => 'Festa patronale')
    end
  end

  describe 'Read a poster' do
    let(:media) { Fabricate(:media_attachment, account: owner) }
    let(:reading) { { 'is_event_poster' => true, 'events' => [{ 'event_name' => 'Festa di Natale' }] } }

    before do
      allow(CommunityEventPosterReader).to receive(:new).and_return(instance_double(CommunityEventPosterReader, read: reading))
    end

    # Mastodon's require_user! answers a missing sign-in with 422 (as for create).
    it 'refuses signed-out visitors' do
      get '/api/v1/community_events/poster_access'
      expect(response).to have_http_status(422)

      post '/api/v1/community_events/read_poster', params: { media_id: media.id }
      expect(response).to have_http_status(422)
    end

    it 'is not offered to ordinary members, and refuses their requests' do
      get '/api/v1/community_events/poster_access', headers: headers
      expect(response.parsed_body).to eq('allowed' => false)

      post '/api/v1/community_events/read_poster', headers: headers, params: { media_id: media.id }
      expect(response).to have_http_status(403)
    end

    context 'when the member is a moderator' do
      before { owner.user.update!(role: UserRole.find_by(name: 'Moderator')) }

      it 'is offered, and returns the reading of their own photo' do
        get '/api/v1/community_events/poster_access', headers: headers
        expect(response.parsed_body).to eq('allowed' => true)

        post '/api/v1/community_events/read_poster', headers: headers, params: { media_id: media.id }
        expect(response).to have_http_status(200)
        expect(response.parsed_body['events'].first['event_name']).to eq('Festa di Natale')
      end

      it "refuses to read someone else's photo" do
        other_media = Fabricate(:media_attachment, account: Fabricate(:account))

        post '/api/v1/community_events/read_poster', headers: headers, params: { media_id: other_media.id }

        expect(response).to have_http_status(404)
      end

      it 'explains when the poster cannot be read' do
        allow(CommunityEventPosterReader).to receive(:new)
          .and_return(instance_double(CommunityEventPosterReader).tap { |r| allow(r).to receive(:read).and_raise(CommunityEventPosterReader::Error, 'x') })

        post '/api/v1/community_events/read_poster', headers: headers, params: { media_id: media.id }

        expect(response).to have_http_status(422)
        expect(response.parsed_body['error']).to be_present
      end
    end

    it 'is offered to a trusted member' do
      CommunityDirectoryPermission.create!(account: owner, trusted: true, is_steward: false, category_key: nil)

      get '/api/v1/community_events/poster_access', headers: headers

      expect(response.parsed_body).to eq('allowed' => true)
    end
  end
end
