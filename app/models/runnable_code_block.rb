class RunnableCodeBlock < Block
  include JsonSchemaValidatable

  # RunnableCodeBlock supports execution of code within the browser using WASM
  # Hosts a DirectoryBlock child (via ancestry) which contains FileBlocks for each code file
  # Data jsonb stores metadata: { language: "python", wasm_module: "pyodide", entry_point: "main.py", execution_status: "ready" }
  # Actual code files are stored via Active Storage in the directory's FileBlocks

  validates :data, presence: true
  validates_json_schema :data, schema_file: "runnable_code_block_data.json"
  validate :validate_supported_language

  after_create :create_code_directory

  def code_directory
    children.find_by(type: 'DirectoryBlock')
  end

  def language
    data["language"]
  end

  def wasm_module
    data["wasm_module"]
  end

  def entry_point
    data["entry_point"] || "main.#{default_extension}"
  end

  def code_files
    code_directory&.child_files || []
  end

  def add_code_file(filename:, content:)
    return unless code_directory

    file_block = FileBlock.create!(
      parent: code_directory,
      data: {
        description: "Code file for #{language}"
      },
      creatable: false
    )

    # Attach file content
    file_block.file.attach(
      io: StringIO.new(content),
      filename: filename,
      content_type: "text/plain"
    )

    file_block
  end

  private

  def validate_supported_language
    return unless data.present? && data["language"]

    unless WasmRunnableProgrammingLanguage.exists?(name: data["language"], enabled: true)
      errors.add(:data, "language '#{data['language']}' is not supported for WASM execution")
    end
  end

  def create_code_directory
    return if code_directory.present?

    DirectoryBlock.create!(
      parent: self,
      data: {
        description: "Code files for #{language} block"
      },
      creatable: false
    )
  end

  def default_extension
    case language
    when "python" then "py"
    when "javascript" then "js"
    when "ruby" then "rb"
    else "txt"
    end
  end

  def extract_searchable_content
    # Extract searchable content from code files
    code_files.map { |f| f.file.download if f.file.attached? }.compact.join(" ")[0..1000]
  rescue StandardError
    ""
  end
end
