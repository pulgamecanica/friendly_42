class ApplicationController < ActionController::Base
  include Pundit::Authorization

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  # allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  # Pundit: handle unauthorized access
  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def user_not_authorized(exception)
    policy_name = exception.policy.class.to_s.underscore.gsub(/_policy$/, '')
    action_name = exception.query.to_s.gsub(/\?$/, '')

    flash[:alert] = "You are not authorized to #{action_name} this #{policy_name.humanize.downcase}."
    redirect_to root_path
  end
end
