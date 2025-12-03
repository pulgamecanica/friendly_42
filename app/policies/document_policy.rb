class DocumentPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      if user&.is_admin?
        scope.all
      elsif user
        scope.where(published: true).or(scope.where(user_id: user.id))
      else
        scope.published
      end
    end
  end

  def index?
    true
  end

  def show?
    record.published? || user_is_owner? || user&.is_admin?
  end

  def create?
    user&.author_editor? || user&.is_admin?
  end

  def update?
    user_is_owner? || user&.is_admin? || (user&.code_reviewer? && record.is_a?(MLX42Document))
  end

  def destroy?
    user_is_owner? || user&.is_admin?
  end

  def publish?
    user_is_owner? || user&.is_admin?
  end

  def unpublish?
    user_is_owner? || user&.is_admin?
  end

  private

  def user_is_owner?
    user && record.user_id == user.id
  end
end
