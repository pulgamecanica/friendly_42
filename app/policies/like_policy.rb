class LikePolicy < ApplicationPolicy
  def create?
    user.present?
  end

  def destroy?
    user.present? && (record.user_id == user.id || user.is_admin?)
  end
end
