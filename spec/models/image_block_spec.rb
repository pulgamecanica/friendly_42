require 'rails_helper'

RSpec.describe ImageBlock, type: :model do
  describe 'inheritance' do
    it 'inherits from FileBlock' do
      expect(ImageBlock.superclass).to eq(FileBlock)
    end
  end

  describe 'constants' do
    it 'defines allowed content types' do
      expect(ImageBlock::ALLOWED_CONTENT_TYPES).to include('image/jpeg', 'image/png', 'image/gif', 'image/webp')
    end
  end

  describe 'validations' do
    describe 'image attachment' do
      let(:image_block) { create(:image_block) }

      it 'requires image to be attached on update' do
        image_block.file.purge
        image_block.valid?
        expect(image_block).not_to be_valid
        expect(image_block.errors[:file]).to include("must be attached")
      end
    end

    describe 'content type validation' do
      it 'accepts valid image content types' do
        image_block = create(:image_block)
        expect(image_block).to be_valid
      end

      it 'rejects invalid content types' do
        image_block = create(:image_block)
        allow(image_block.file).to receive(:content_type).and_return('application/pdf')
        image_block.valid?
        expect(image_block.errors[:file]).to include("must be an image (JPEG, PNG, GIF, or WebP)")
      end
    end

    describe 'file size validation' do
      it 'accepts images under 10MB' do
        image_block = create(:image_block)
        expect(image_block).to be_valid
      end

      it 'rejects images over 10MB' do
        image_block = create(:image_block)
        allow(image_block.file).to receive(:byte_size).and_return(11.megabytes)
        image_block.valid?
        expect(image_block.errors[:file]).to include("size must be less than 10MB")
      end
    end
  end

  describe '#alt_text' do
    it 'returns alt_text from data jsonb when present' do
      image_block = create(:image_block, data: { alt_text: "A beautiful landscape" })
      expect(image_block.alt_text).to eq("A beautiful landscape")
    end

    it 'falls back to filename when alt_text is not set' do
      image_block = create(:image_block, data: {})
      expect(image_block.alt_text).to eq(image_block.filename)
    end
  end

  describe '#caption' do
    it 'returns caption from data jsonb' do
      image_block = create(:image_block, data: { caption: "Sunset over mountains" })
      expect(image_block.caption).to eq("Sunset over mountains")
    end

    it 'returns nil when caption is not set' do
      image_block = create(:image_block, data: {})
      expect(image_block.caption).to be_nil
    end
  end

  describe '#dimensions' do
    it 'returns width and height from data jsonb' do
      image_block = create(:image_block, data: { width: 1920, height: 1080 })
      dimensions = image_block.dimensions
      expect(dimensions[:width]).to eq(1920)
      expect(dimensions[:height]).to eq(1080)
    end

    it 'returns nil values when dimensions are not set' do
      image_block = create(:image_block, data: {})
      dimensions = image_block.dimensions
      expect(dimensions[:width]).to be_nil
      expect(dimensions[:height]).to be_nil
    end
  end

  describe '#thumbnail' do
    let(:image_block) { create(:image_block) }

    it 'returns a variant when file is attached' do
      expect(image_block.thumbnail).to be_present
    end

    it 'returns nil when no file is attached' do
      image_block = ImageBlock.new
      expect(image_block.thumbnail).to be_nil
    end

    it 'accepts custom size parameter' do
      variant = image_block.thumbnail(size: "400x400")
      expect(variant).to be_present
    end
  end

  describe '#extract_searchable_content' do
    it 'combines alt_text, caption, and filename' do
      image_block = create(:image_block, data: {
        alt_text: "Mountain view",
        caption: "Beautiful scenery"
      })
      searchable = image_block.send(:extract_searchable_content)
      expect(searchable).to include("Mountain view")
      expect(searchable).to include("Beautiful scenery")
      expect(searchable).to include(image_block.filename)
    end

    it 'handles missing caption' do
      image_block = create(:image_block, data: { alt_text: "Test image" })
      searchable = image_block.send(:extract_searchable_content)
      expect(searchable).to include("Test image")
      expect(searchable).to include(image_block.filename)
    end
  end

  describe 'hierarchy' do
    it 'can have a parent directory' do
      directory = create(:directory_block)
      image_block = create(:image_block, parent: directory)
      expect(image_block.parent).to eq(directory)
    end
  end

  describe 'factory' do
    it 'creates a valid image_block' do
      image_block = build(:image_block)
      expect(image_block).to be_valid
    end
  end
end
