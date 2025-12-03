class DocumentBlock < ApplicationRecord
  belongs_to :document
  belongs_to :block

  # Acts as list for ordering blocks within a document
  acts_as_list scope: :document

  validates :block_id, uniqueness: { scope: :document_id }
end
