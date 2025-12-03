FactoryBot.define do
  factory :block do
    data { {} }
    settings { {} }
    creatable { true }

    factory :markdown_block, class: 'MarkdownBlock' do
      data { { languages: ["ruby"] } }
    end

    factory :html_block, class: 'HtmlBlock' do
      data { { sanitized: true, render_mode: "inline" } }
    end

    factory :file_block, class: 'FileBlock' do
      data { {} }
      creatable { false }

      after(:build) do |file_block|
        file_block.file.attach(
          io: StringIO.new("test file content"),
          filename: "test.txt",
          content_type: "text/plain"
        )
      end
    end

    factory :image_block, class: 'ImageBlock' do
      data { { alt_text: "Test image", width: 800, height: 600 } }
      creatable { false }

      after(:build) do |image_block|
        image_block.file.attach(
          io: StringIO.new("fake image content"),
          filename: "test.jpg",
          content_type: "image/jpeg"
        )
      end
    end

    factory :directory_block, class: 'DirectoryBlock' do
      data { { description: "Test directory" } }
      creatable { false }
    end

    factory :image_collection_block, class: 'ImageCollectionBlock' do
      data { { title: "Image Collection" } }
    end

    factory :file_collection_block, class: 'FileCollectionBlock' do
      data { { name: "File Collection", description: "Test file collection" } }
      creatable { false }
    end

    factory :runnable_code_block, class: 'RunnableCodeBlock' do
      data { { language: "python" } }
      before(:create) do
        WasmRunnableProgrammingLanguage.find_or_create_by!(name: "python", version: "1.0", wasm_module: "pyodide", enabled: true)
      end
    end
  end
end
