class DirectoryBlock < Block
  include JsonSchemaValidatable

  # Note: There is no DocumentBlock! This is on purposes
  # Abstract block - DirectoryBlock can contain many FileBlocks, purely for organizational purposes
  # Uses ancestry for hierarchical file structure - parent/children relationships
  # Data jsonb stores metadata only: { description: "...", max_files: 100, mime_types_allowed: [...] }
  # No file attachment needed for directories

  validates_json_schema :data, schema_file: "directory_block_data.json"

  # Directories are abstract blocks, not directly creatable by users
  after_initialize :set_as_abstract, if: :new_record?

  def set_as_abstract
    self.creatable = false
  end

  def directory_path
    # Build path from ancestry
    "/" + path.map { |block| "block_#{block.id}" }.join("/") + "/"
  end

  def file_count
    children.count
  end

  def child_files
    children.where(type: "FileBlock")
  end

  def max_files
    data["max_files"]
  end

  def allowed_mime_types
    data["allowed_mime_types"] || []
  end

  private

  def extract_searchable_content
    data["description"].to_s
  end
end
