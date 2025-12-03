module RoleAuthorization
  extend ActiveSupport::Concern

  def require_role!(*roles)
    unless current_user && roles.any? { |r| current_user.has_role?(r) }
      redirect_to root_path, alert: "Not authorized"
    end
  end

  def require_owner_or_role!(record, *roles)
    unless current_user && (record.user_id == current_user.id || roles.any? { |r| current_user.has_role?(r) })
      redirect_to root_path, alert: "Not authorized"
    end
  end
end
