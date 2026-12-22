# frozen_string_literal: true

class DirectoryController < ApplicationController
  include WebAppControllerConcern

  before_action :require_enabled!

  def show
    # Fork: 60 s stale-if-error like HomeController (a day-old page was served on flaky cellular, 2026-08-05)
    expires_in(15.seconds, public: true, stale_while_revalidate: 30.seconds, stale_if_error: 60.seconds) unless user_signed_in?
  end

  private

  def require_enabled!
    not_found unless Setting.profile_directory
  end
end
