# frozen_string_literal: true

require 'rails_helper'

RSpec.describe NewMemberAnnouncementWorker do
  subject { described_class.new }

  # account_attributes, not account: Fabricate(:account): a local account
  # fabricates its own user, which would add a second, duplicate recipient.
  def member(username, new_member_emails: true)
    Fabricate(:user, account_attributes: { username: username }).tap do |user|
      user.settings['notification_emails.new_member'] = new_member_emails
      user.save!
    end
  end

  let!(:new_user) { member('newcomer') }
  let!(:longtime) { member('longtime') }

  before do
    member('quiet', new_member_emails: false)
    member('demo_seed')
    # Signing up also sends upstream's own emails (welcome, admin notice);
    # count only what the worker sends.
    ActionMailer::Base.deliveries.clear
  end

  it 'emails every confirmed member who has not opted out, skipping demo accounts and the newcomer' do
    expect { subject.perform(new_user.id) }.to change(ActionMailer::Base.deliveries, :size).by(1)

    expect(ActionMailer::Base.deliveries.last.to).to eq([longtime.email])
  end

  it 'sends nothing when every other member has opted out' do
    longtime.settings['notification_emails.new_member'] = false
    longtime.save!

    expect { subject.perform(new_user.id) }.to_not change(ActionMailer::Base.deliveries, :size)
  end

  it 'does nothing for a user id that no longer exists' do
    expect { subject.perform(-1) }.to_not change(ActionMailer::Base.deliveries, :size)
  end
end
