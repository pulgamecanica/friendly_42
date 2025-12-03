class CommentPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end

  def index?
    true
  end

  def show?
    true
  end

  def create?
    true # Anyone can create comments (anonymous or identified)
  end

  def update?
    false # Comments are immutable
  end

  def destroy?
    user&.moderator? || user&.is_admin?
  end

  def moderate?
    user&.moderator? || user&.is_admin?
  end
end
