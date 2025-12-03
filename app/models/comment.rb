class Comment < ApplicationRecord
  belongs_to :commentable, polymorphic: true, counter_cache: :comments_count

  validates :content, presence: true

  # Scopes
  scope :anonymous, -> { where(anonymous: true) }
  scope :identified, -> { where(anonymous: false) }
end
