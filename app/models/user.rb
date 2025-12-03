class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  # Note: :registerable and :recoverable are excluded per CLAUDE.md
  devise :database_authenticatable, :rememberable, :validatable, :trackable

  # Validations
  validates :username, uniqueness: true, allow_nil: true
  validates :email, presence: true, uniqueness: true

  # Role constants
  ROLES = %w[author_editor moderator code_reviewer 42user].freeze

  # Role helper methods
  def has_role?(role)
    roles.include?(role.to_s)
  end

  def add_role(role)
    return false unless ROLES.include?(role.to_s)
    return true if has_role?(role)

    self.roles = (roles + [role.to_s]).uniq
    save
  end

  def remove_role(role)
    return true unless has_role?(role)

    self.roles = roles - [role.to_s]
    save
  end

  def author_editor?
    has_role?("author_editor")
  end

  def moderator?
    has_role?("moderator")
  end

  def code_reviewer?
    has_role?("code_reviewer")
  end

  def forty_two_user?
    has_role?("42user")
  end
end
