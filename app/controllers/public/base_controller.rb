module Public
  class BaseController < ApplicationController
    before_action :load_or_create_anonymous_user

    private

    def load_or_create_anonymous_user
      @current_anon ||= User.find_or_create_by!(email: "anonymous@example.com") do |u|
        u.password = SecureRandom.hex(16)
        u.username = "Anonymous"
      end
    end

    def current_or_anonymous_user
      current_user || @current_anon
    end
  end
end
