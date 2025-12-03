class Like < ApplicationRecord
  belongs_to :likeable, polymorphic: true, counter_cache: :likes_count

  # Ensure uniqueness if we add user association later
  # validates :likeable_id, uniqueness: { scope: [:likeable_type, :user_id] }
end
