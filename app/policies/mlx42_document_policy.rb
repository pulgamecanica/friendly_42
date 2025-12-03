class MLX42DocumentPolicy < DocumentPolicy
  def create?
    (user&.forty_two_user? || user&.is_admin?) && super
  end

  def update?
    # Code reviewers can also modify MLX42 documents
    user&.code_reviewer? || super
  end

  def review?
    user&.code_reviewer? || user&.is_admin?
  end

  def approve?
    user&.code_reviewer? || user&.is_admin?
  end

  def reject?
    user&.code_reviewer? || user&.is_admin?
  end
end
