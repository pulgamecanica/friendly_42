module Authenticated
  class BaseController < ApplicationController
    before_action :authenticate_user!

    # Pundit: ensure all authenticated actions are authorized
    after_action :verify_authorized, except: :index
    after_action :verify_policy_scoped, only: :index
  end
end
