# frozen_string_literal: true

module Bulletin
  class ApplicationController < ActionController::Base
    protect_from_forgery with: :exception
    layout "bulletin/application"

    before_action :authenticate_bulletin!

    private

    # Mirrors the Sidekiq::Web / Flipper pattern: delegate auth to the host via
    # a configurable callable, and fail closed outside development by default.
    def authenticate_bulletin!
      auth = Bulletin.config.authenticate_with

      if auth
        head :forbidden unless auth.call(request)
      elsif !Rails.env.development?
        head :forbidden
      end
    end
  end
end
