class HtmlBlock < Block
  # HTMLBlock allows embedding HTML
  # Hosts a FileBlock child (via ancestry) which stores the actual .html file via Active Storage
  # Data jsonb stores metadata: { sanitized: true, allowed_tags: [...], render_mode: "iframe" }
  # Actual HTML content is in the FileBlock's attached file

  after_create :create_html_directory

  def html_directory
    children.find_by(type: 'DirectoryBlock')
  end

  def html_file
    html_directory&.children&.find_by(type: 'FileBlock')
  end

  def html_content
    return "" unless html_file&.file&.attached?

    html_file.file.download
  end

  def sanitized?
    data["sanitized"] == true
  end

  def allowed_tags
    data["allowed_tags"] || []
  end

  def render_mode
    data["render_mode"] || "inline" # or "iframe"
  end

  private

  def create_html_directory
    return if html_directory.present?

    # Create directory for html file collection
    directory = DirectoryBlock.create!(
      parent: self,
      data: {
        name: "html_#{id}",
        description: "HTML file collection for block #{id}"
      },
      creatable: false
    )

    # Create initial empty html file
    FileBlock.create!(
      parent: directory,
      data: {
        description: "HTML content file"
      },
      creatable: false
    )
  end

  def extract_searchable_content
    # Strip HTML tags for search indexing
    content = html_content.to_s
    content.gsub(/<[^>]*>/, " ")[0, 1000] # Index first 1000 chars without tags
  rescue StandardError
    ""
  end
end
