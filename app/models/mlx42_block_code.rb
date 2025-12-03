class MLX42BlockCode < Block
  include JsonSchemaValidatable

  # MLX42BlockCode is specialized for C code transpiled to WASM using MLX42 and Emscripten
  # Part of MLX42Document and enables integration with graphical rendering systems
  # Hosts a DirectoryBlock child (via ancestry) which contains C source files, headers, and compiled WASM output
  # Data jsonb stores metadata: { compilation_status: "pending|compiling|compiled|failed", compiler_version: "...", optimization_level: "O2" }
  # Actual C code files stored via Active Storage in the directory's FileBlocks

  validates :data, presence: true
  validates_json_schema :data, schema_file: "mlx42_block_code_data.json"

  after_create :create_mlx42_directory

  # Compilation statuses
  COMPILATION_STATUSES = %w[pending compiling compiled failed].freeze

  def mlx42_directory
    children.find_by(type: 'DirectoryBlock')
  end

  def compilation_status
    data["compilation_status"] || "pending"
  end

  def compilation_status=(status)
    return unless COMPILATION_STATUSES.include?(status)

    update(data: data.merge("compilation_status" => status))
  end

  def compiled?
    compilation_status == "compiled"
  end

  def failed?
    compilation_status == "failed"
  end

  def source_files
    mlx42_directory&.child_files&.select { |f| f.content_type&.include?("text") } || []
  end

  def wasm_output
    mlx42_directory&.child_files&.find { |f| f.filename&.end_with?(".wasm") }
  end

  def add_source_file(filename:, content:)
    return unless mlx42_directory

    file_block = FileBlock.create!(
      parent: mlx42_directory,
      data: {
        description: "MLX42 source file"
      },
      creatable: false
    )

    file_block.file.attach(
      io: StringIO.new(content),
      filename: filename,
      content_type: filename.end_with?(".h") ? "text/x-c-header" : "text/x-c"
    )

    file_block
  end

  def add_wasm_output(wasm_data:)
    return unless mlx42_directory

    file_block = FileBlock.create!(
      parent: mlx42_directory,
      data: {
        description: "Compiled WASM output"
      },
      creatable: false
    )

    file_block.file.attach(
      io: StringIO.new(wasm_data),
      filename: "output.wasm",
      content_type: "application/wasm"
    )

    file_block
  end

  private

  def create_mlx42_directory
    return if mlx42_directory.present?

    DirectoryBlock.create!(
      parent: self,
      data: {
        description: "MLX42 project files"
      },
      creatable: false
    )
  end

  def extract_searchable_content
    # Extract searchable content from C source files
    source_files.map { |f| f.file.download if f.file.attached? }.compact.join(" ")[0..1000]
  rescue StandardError
    ""
  end
end
