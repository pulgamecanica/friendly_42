class Mlx42Document < Document
  # Mlx42Document represents graphical documents using MLX42 and Emscripten
  # Accessible to 42Users for creating graphical content
  # Requires code review before publication

  # Custom validation for 42User access
  validate :user_must_be_42user, on: :create

  private

  def user_must_be_42user
    unless user&.forty_two_user? || user&.is_admin?
      errors.add(:user, "must be a 42User or admin to create MLX42 documents")
    end
  end
end
