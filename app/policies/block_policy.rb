class BlockPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      if user&.is_admin?
        scope.all
      elsif user
        scope.where(creatable: true)
      else
        scope.none
      end
    end
  end

  def index?
    user.present?
  end

  def show?
    user.present?
  end

  def create?
    user&.author_editor? || user&.is_admin?
  end

  def update?
    user&.author_editor? || user&.is_admin?
  end

  def destroy?
    user&.author_editor? || user&.is_admin?
  end
end
