class MarkdownBlock < Block
  include JsonSchemaValidatable

  # MarkdownBlock supports markdown text and embedded code snippets
  # Hosts one FileBlock child (via ancestry) which stores the actual .md file via Active Storage
  # Data jsonb stores metadata only: { languages: ["ruby", "javascript"], line_count: 100, render_options: {...} }
  # Actual markdown content is in the FileBlock's attached file

  validates :data, presence: true
  validates_json_schema :data, schema_file: "markdown_block_data.json"

  after_create :create_markdown_directory

  def markdown_directory
    children.find_by(type: 'DirectoryBlock')
  end

  def markdown_file
    markdown_directory&.children&.find_by(type: 'FileBlock')
  end

  def markdown_content
    return "" unless markdown_file&.file&.attached?

    markdown_file.file.download
  end

  def programming_languages
    data["languages"] || []
  end

  def add_language(lang)
    languages = programming_languages
    languages << lang unless languages.include?(lang)
    update(data: data.merge("languages" => languages))
  end

  private

  def create_markdown_directory
    return if markdown_directory.present?

    # Create directory for markdown file collection
    directory = DirectoryBlock.create!(
      parent: self,
      data: {
        name: "markdown_#{id}",
        description: "Markdown file collection for block #{id}"
      },
      creatable: false
    )

    # Create initial empty markdown file
    FileBlock.create!(
      parent: directory,
      data: {
        description: "Markdown content file"
      },
      creatable: false
    )
  end

  def extract_searchable_content
    # Extract content from attached file for search indexing
    markdown_content.to_s[0, 1000] # Index first 1000 chars
  rescue StandardError
    "" # Return empty string if file not accessible
  end
end
