require 'rails_helper'

RSpec.describe DirectoryBlock, type: :model do
  describe 'inheritance' do
    it 'inherits from Block' do
      expect(DirectoryBlock.superclass).to eq(Block)
    end
  end

  describe 'JSON schema validation' do
    it 'validates data against schema' do
      directory_block = build(:directory_block, data: {
        description: "Test directory",
        max_files: 100,
        allowed_mime_types: ["image/jpeg", "image/png"]
      })
      expect(directory_block).to be_valid
    end
  end

  describe 'validations' do
    it 'does not require file attachment' do
      directory_block = create(:directory_block)
      expect(directory_block).to be_valid
    end
  end

  describe '#directory_path' do
    it 'generates correct path for root directory' do
      directory_block = create(:directory_block)
      expected_path = "/block_#{directory_block.id}/"
      expect(directory_block.directory_path).to eq(expected_path)
    end

    it 'generates correct path with parent hierarchy' do
      parent = create(:directory_block)
      child = create(:directory_block, parent: parent)
      expected_path = "/block_#{parent.id}/block_#{child.id}/"
      expect(child.directory_path).to eq(expected_path)
    end
  end

  describe '#file_count' do
    it 'returns the number of child files' do
      directory = create(:directory_block)
      create(:file_block, parent: directory)
      create(:file_block, parent: directory)
      expect(directory.file_count).to eq(2)
    end

    it 'returns 0 when no children exist' do
      directory = create(:directory_block)
      expect(directory.file_count).to eq(0)
    end
  end

  describe '#child_files' do
    it 'returns only FileBlock children' do
      directory = create(:directory_block)
      file1 = create(:file_block, parent: directory)
      file2 = create(:file_block, parent: directory)
      subdirectory = create(:directory_block, parent: directory)

      expect(directory.child_files).to include(file1, file2)
      expect(directory.child_files).not_to include(subdirectory)
    end
  end

  describe '#max_files' do
    it 'retrieves max_files from data jsonb' do
      directory = create(:directory_block, data: { max_files: 50 })
      expect(directory.max_files).to eq(50)
    end
  end

  describe '#allowed_mime_types' do
    it 'retrieves allowed_mime_types from data jsonb' do
      directory = create(:directory_block, data: { allowed_mime_types: ["image/jpeg"] })
      expect(directory.allowed_mime_types).to eq(["image/jpeg"])
    end

    it 'returns empty array when not set' do
      directory = create(:directory_block, data: {})
      expect(directory.allowed_mime_types).to eq([])
    end
  end

  describe '#extract_searchable_content' do
    it 'extracts description for search' do
      directory = create(:directory_block, data: { description: "Test directory" })
      expect(directory.send(:extract_searchable_content)).to eq("Test directory")
    end
  end

  describe 'hierarchy' do
    it 'can have file children' do
      directory = create(:directory_block)
      file = create(:file_block, parent: directory)
      expect(directory.children).to include(file)
    end

    it 'can have subdirectory children' do
      parent_dir = create(:directory_block)
      child_dir = create(:directory_block, parent: parent_dir)
      expect(parent_dir.children).to include(child_dir)
    end
  end

  describe 'factory' do
    it 'creates a valid directory_block' do
      directory_block = build(:directory_block)
      expect(directory_block).to be_valid
    end
  end
end
