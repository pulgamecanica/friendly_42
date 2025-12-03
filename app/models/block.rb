class Block < ApplicationRecord
  include PgSearch::Model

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
  has_many :document_blocks, dependent: :destroy
  has_many :documents, through: :document_blocks
  has_many :comments, as: :commentable, dependent: :destroy
  has_many :likes, as: :likeable, dependent: :destroy

  # Validations
  validates :type, presence: true

  # Callbacks
  before_save :update_search_text

  # Scopes
  scope :creatable, -> { where(creatable: true) }
  scope :abstract, -> { where(creatable: false) }

  private

  def update_search_text
    self.search_text = extract_searchable_content
  end

  def extract_searchable_content
    # Override in subclasses to extract searchable content
    ""
  end
end
