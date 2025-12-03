class FileBlock < Block
  # Abstract block - FileBlock represents file attachments using Active Storage
  # Used to help other blocks manage/run files
  # Ancestry handles the hierarchy (parent directory relationship)
  # Data jsonb stores metadata only: { processing_status: "complete", checksum: "...", metadata: {...} }
  # Actual file content is stored via Active Storage

  # Active Storage attachment
  has_one_attached :file

  # FileBlocks are abstract (not directly creatable by users)
  after_initialize :set_abstract

  # Validations - file should be attached after creation
  validate :file_must_be_attached, on: :update

  def file_must_be_attached
    errors.add(:file, "must be attached") unless file.attached?
  end

  def filename
    file.attached? ? file.filename.to_s : nil
  end

  def content_type
    file.attached? ? file.content_type : nil
  end

  def file_size
    file.attached? ? file.byte_size : nil
  end

  def virtual_path
    # Build virtual path from ancestry
    return "" unless file.attached?

    path_parts = path.map { |block| "block_#{block.id}" }
    "/" + path_parts.join("/") + "/#{filename}"
  end

  def processing_status
    data["processing_status"]
  end

  def checksum
    data["checksum"]
  end

  private

  def set_abstract
    self.creatable = false if new_record?
  end

  def extract_searchable_content
    filename.to_s
  end
end
