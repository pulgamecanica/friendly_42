class Document < ApplicationRecord
  include PgSearch::Model

  extend FriendlyId
  acts_as_taggable_on :tags
  has_ancestry

  # Full-text search configuration
  pg_search_scope :search_full_text,
    against: :search_text,
    using: {
      tsearch: {
        tsvector_column: :search_vector,
        dictionary: "english"
      }
    }

  # Associations
  belongs_to :user
  has_many :document_blocks, dependent: :destroy
  has_many :blocks, through: :document_blocks
  has_many :abstract_blocks, -> { where(creatable: false) }, through: :document_blocks, source: :block
  has_many :comments, as: :commentable, dependent: :destroy
  has_many :likes, as: :likeable, dependent: :destroy

  # Validations
  validates :title, presence: true
  validates :type, presence: true
  validate :max_children_limit

  # Callbacks
  before_save :update_search_text

  # FriendlyId
  friendly_id :title, use: :slugged

  # Scopes
  scope :published, -> { where(published: true) }
  scope :unpublished, -> { where(published: false) }
  scope :published_or_owned_by, ->(user) {
    if user
      published.or(where(user_id: user.id))
    else
      published
    end
  }

  # Maximum children per directory (as per spec: up to 42 children)
  MAX_CHILDREN = 42

  def publish!
    update(published: true, published_at: Time.current)
  end

  def unpublish!
    update(published: false, published_at: nil)
  end

  # Hierarchy helper methods (leveraging ancestry)
  def full_path
    "/" + path.map(&:title).join("/")
  end

  private

  def max_children_limit
    return unless parent_id

    siblings_count = parent.children.where.not(id: id).count
    if siblings_count >= MAX_CHILDREN
      errors.add(:parent, "can have at most #{MAX_CHILDREN} children")
    end
  end

  def update_search_text
    self.search_text = [title, description, tags.pluck(:name).join(" ")].compact.join(" ")
  end
end
