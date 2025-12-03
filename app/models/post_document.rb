class PostDocument < Document
  # PostDocument represents blog posts
  # Public-facing content with publication dates

  validates :published_at, presence: true, if: :published?
end
