require 'rails_helper'

RSpec.describe FileBlock, type: :model do
  describe 'inheritance' do
    it 'inherits from Block' do
      expect(FileBlock.superclass).to eq(Block)
    end
  end

  describe 'Active Storage' do
    it 'has one attached file' do
      file_block = create(:file_block)
      expect(file_block.file).to be_attached
    end
  end

  describe 'validations' do
    let(:file_block) { create(:file_block) }

    it 'requires file to be attached on update' do
      file_block.file.purge
      file_block.valid?
      expect(file_block).not_to be_valid
      expect(file_block.errors[:file]).to include("must be attached")
    end
  end

  describe 'abstract block' do
    it 'sets creatable to false on initialization' do
      file_block = FileBlock.new
      expect(file_block.creatable).to be false
    end
  end

  describe '#filename' do
    it 'returns the filename when file is attached' do
      file_block = create(:file_block)
      expect(file_block.filename).to be_present
      expect(file_block.filename).to be_a(String)
    end

    it 'returns nil when no file is attached' do
      file_block = FileBlock.new
      expect(file_block.filename).to be_nil
    end
  end

  describe '#content_type' do
    it 'returns the content type when file is attached' do
      file_block = create(:file_block)
      expect(file_block.content_type).to be_present
    end

    it 'returns nil when no file is attached' do
      file_block = FileBlock.new
      expect(file_block.content_type).to be_nil
    end
  end

  describe '#file_size' do
    it 'returns the file size when file is attached' do
      file_block = create(:file_block)
      expect(file_block.file_size).to be > 0
    end

    it 'returns nil when no file is attached' do
      file_block = FileBlock.new
      expect(file_block.file_size).to be_nil
    end
  end

  describe '#virtual_path' do
    it 'returns empty string when no file is attached' do
      file_block = FileBlock.new
      expect(file_block.virtual_path).to eq("")
    end

    it 'generates correct virtual path for root file' do
      file_block = create(:file_block)
      expected_path = "/block_#{file_block.id}/#{file_block.filename}"
      expect(file_block.virtual_path).to eq(expected_path)
    end

    it 'generates correct virtual path with parent hierarchy' do
      parent = create(:file_block)
      child = create(:file_block, parent: parent)
      expected_path = "/block_#{parent.id}/block_#{child.id}/#{child.filename}"
      expect(child.virtual_path).to eq(expected_path)
    end
  end

  describe '#processing_status' do
    it 'retrieves processing_status from data jsonb' do
      file_block = create(:file_block, data: { processing_status: "complete" })
      expect(file_block.processing_status).to eq("complete")
    end
  end

  describe '#checksum' do
    it 'retrieves checksum from data jsonb' do
      file_block = create(:file_block, data: { checksum: "abc123" })
      expect(file_block.checksum).to eq("abc123")
    end
  end

  describe '#extract_searchable_content' do
    it 'extracts filename for search' do
      file_block = create(:file_block)
      expect(file_block.send(:extract_searchable_content)).to eq(file_block.filename)
    end
  end

  describe 'factory' do
    it 'creates a valid file_block' do
      file_block = build(:file_block)
      expect(file_block).to be_valid
    end
  end
end
