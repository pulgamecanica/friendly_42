require 'rails_helper'

RSpec.describe ImageCollectionBlock, type: :model do
  describe 'inheritance' do
    it 'inherits from Block' do
      expect(ImageCollectionBlock.superclass).to eq(Block)
    end
  end

  describe 'associations' do
    it 'has one collection_directory' do
      image_collection = create(:image_collection_block)
      expect(image_collection).to respond_to(:collection_directory)
    end

    it 'destroys collection_directory when destroyed' do
      image_collection = create(:image_collection_block)
      # Force creation of directory
      image_collection.send(:create_collection_directory)
      directory_id = image_collection.data["directory_id"]

      expect {
        image_collection.destroy
      }.to change(DirectoryBlock, :count)
    end
  end

  describe 'callbacks' do
    describe '#create_collection_directory' do
      it 'creates a DirectoryBlock after creation' do
        image_collection = create(:image_collection_block)
        expect(image_collection.collection_directory).to be_present
        expect(image_collection.collection_directory).to be_a(DirectoryBlock)
      end

      it 'does not create duplicate directories' do
        image_collection = create(:image_collection_block)
        first_directory = image_collection.collection_directory

        image_collection.send(:create_collection_directory)
        expect(image_collection.collection_directory).to eq(first_directory)
      end

      it 'creates directory with correct name pattern' do
        image_collection = create(:image_collection_block)
        directory = image_collection.collection_directory

        expect(directory.data["name"]).to eq("collection_#{image_collection.id}")
      end

      it 'creates directory with correct path pattern' do
        image_collection = create(:image_collection_block)
        directory = image_collection.collection_directory

        # The directory is a child via ancestry, path is not stored in data
        expect(directory.parent).to eq(image_collection)
      end

      it 'sets directory as non-creatable' do
        image_collection = create(:image_collection_block)
        directory = image_collection.collection_directory

        expect(directory.creatable).to be false
      end
    end
  end

  describe '#extract_searchable_content' do
    it 'extracts title from data jsonb' do
      image_collection = create(:image_collection_block, data: { title: "My Photos" })
      searchable = image_collection.send(:extract_searchable_content)
      expect(searchable).to eq("My Photos")
    end

    it 'falls back to description when title not present' do
      image_collection = create(:image_collection_block, data: { description: "Photo gallery" })
      searchable = image_collection.send(:extract_searchable_content)
      expect(searchable).to eq("Photo gallery")
    end

    it 'returns empty string when neither title nor description present' do
      image_collection = create(:image_collection_block, data: {})
      searchable = image_collection.send(:extract_searchable_content)
      expect(searchable).to eq("")
    end
  end

  describe 'factory' do
    it 'creates a valid image_collection_block' do
      image_collection = build(:image_collection_block)
      expect(image_collection).to be_valid
    end
  end

  describe 'default creatable' do
    it 'is creatable by default' do
      image_collection = ImageCollectionBlock.new
      expect(image_collection.creatable).to be true
    end
  end
end
