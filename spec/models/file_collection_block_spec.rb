require 'rails_helper'

RSpec.describe FileCollectionBlock, type: :model do
  describe 'inheritance' do
    it 'inherits from DirectoryBlock' do
      expect(FileCollectionBlock.superclass).to eq(DirectoryBlock)
    end
  end

  describe 'DirectoryBlock behavior' do
    let(:file_collection) { create(:file_collection_block) }

    it 'can have file children' do
      file = create(:file_block, parent: file_collection)
      expect(file_collection.children).to include(file)
    end

    it 'reports correct file count' do
      create(:file_block, parent: file_collection)
      create(:file_block, parent: file_collection)
      expect(file_collection.file_count).to eq(2)
    end

    it 'generates directory path' do
      expect(file_collection.directory_path).to include("block_#{file_collection.id}")
    end
  end

  describe 'data structure' do
    it 'can store name in data jsonb' do
      file_collection = create(:file_collection_block, data: { name: "Documents" })
      expect(file_collection.data["name"]).to eq("Documents")
    end

    it 'can store allowed_types in data jsonb' do
      file_collection = create(:file_collection_block, data: { allowed_types: ["pdf", "txt", "zip"] })
      expect(file_collection.data["allowed_types"]).to eq(["pdf", "txt", "zip"])
    end

    it 'can store description in data jsonb' do
      file_collection = create(:file_collection_block, data: { description: "Important files" })
      expect(file_collection.data["description"]).to eq("Important files")
    end
  end

  describe '#extract_searchable_content' do
    it 'combines name and description' do
      file_collection = create(:file_collection_block, data: {
        name: "Downloads",
        description: "User downloads folder"
      })
      searchable = file_collection.send(:extract_searchable_content)
      expect(searchable).to include("Downloads")
      expect(searchable).to include("User downloads folder")
    end

    it 'handles missing name' do
      file_collection = create(:file_collection_block, data: { description: "Files" })
      searchable = file_collection.send(:extract_searchable_content)
      expect(searchable).to eq("Files")
    end

    it 'handles missing description' do
      file_collection = create(:file_collection_block, data: { name: "Archive" })
      searchable = file_collection.send(:extract_searchable_content)
      expect(searchable).to eq("Archive")
    end

    it 'returns empty string when both missing' do
      file_collection = create(:file_collection_block, data: {})
      searchable = file_collection.send(:extract_searchable_content)
      expect(searchable).to eq("")
    end
  end

  describe 'inherited methods' do
    let(:file_collection) { create(:file_collection_block) }

    it 'inherits max_files method from DirectoryBlock' do
      file_collection.update(data: { max_files: 50 })
      expect(file_collection.max_files).to eq(50)
    end

    it 'inherits allowed_mime_types method from DirectoryBlock' do
      file_collection.update(data: { allowed_mime_types: ["application/pdf"] })
      expect(file_collection.allowed_mime_types).to eq(["application/pdf"])
    end

    it 'inherits child_files method from DirectoryBlock' do
      expect(file_collection).to respond_to(:child_files)
    end
  end

  describe 'factory' do
    it 'creates a valid file_collection_block' do
      file_collection = build(:file_collection_block)
      expect(file_collection).to be_valid
    end
  end

  describe 'default creatable' do
    it 'is not creatable by default (inherits from DirectoryBlock)' do
      file_collection = FileCollectionBlock.new
      expect(file_collection.creatable).to be false
    end
  end
end
