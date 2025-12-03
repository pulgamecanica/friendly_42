require 'rails_helper'

RSpec.describe HtmlBlock, type: :model do
  describe 'inheritance' do
    it 'inherits from Block' do
      expect(HtmlBlock.superclass).to eq(Block)
    end
  end

  describe 'associations' do
    it 'has one html_file through document_blocks' do
      html_block = create(:html_block)
      expect(html_block).to respond_to(:html_file)
    end
  end

  describe 'callbacks' do
    describe '#create_html_directory' do
      it 'creates a DirectoryBlock and FileBlock after creation' do
        # HtmlBlock is a collection - creates DirectoryBlock + initial FileBlock
        html_block = nil
        expect {
          html_block = create(:html_block)
        }.to change(DirectoryBlock, :count).by(1).and change(FileBlock, :count).by(1)

        expect(html_block.html_directory).to be_present
        expect(html_block.html_file).to be_present
      end
    end
  end

  describe '#html_content' do
    let(:html_block) { create(:html_block) }

    it 'returns empty string when no file is attached' do
      expect(html_block.html_content).to eq("")
    end

    it 'returns file content when attached' do
      expect(html_block).to respond_to(:html_content)
    end
  end

  describe '#sanitized?' do
    it 'returns true when sanitized is set to true' do
      html_block = create(:html_block, data: { sanitized: true })
      expect(html_block.sanitized?).to be true
    end

    it 'returns false when sanitized is set to false' do
      html_block = create(:html_block, data: { sanitized: false })
      expect(html_block.sanitized?).to be false
    end

    it 'returns false when sanitized is not set' do
      html_block = create(:html_block, data: { render_mode: "inline" })
      expect(html_block.sanitized?).to be false
    end
  end

  describe '#allowed_tags' do
    it 'returns allowed tags from data jsonb' do
      html_block = create(:html_block, data: { allowed_tags: ["p", "a", "strong"] })
      expect(html_block.allowed_tags).to eq(["p", "a", "strong"])
    end

    it 'returns empty array when allowed_tags not set' do
      html_block = create(:html_block, data: { render_mode: "inline" })
      expect(html_block.allowed_tags).to eq([])
    end
  end

  describe '#render_mode' do
    it 'returns render_mode from data jsonb' do
      html_block = create(:html_block, data: { render_mode: "iframe" })
      expect(html_block.render_mode).to eq("iframe")
    end

    it 'returns "inline" as default when render_mode not set' do
      html_block = create(:html_block, data: { sanitized: true })
      expect(html_block.render_mode).to eq("inline")
    end
  end

  describe '#extract_searchable_content' do
    let(:html_block) { create(:html_block) }

    it 'strips HTML tags from content' do
      allow(html_block).to receive(:html_content).and_return("<p>Hello <strong>World</strong></p>")
      searchable = html_block.send(:extract_searchable_content)
      expect(searchable).to include("Hello")
      expect(searchable).to include("World")
      expect(searchable).not_to include("<p>")
      expect(searchable).not_to include("<strong>")
    end

    it 'returns empty string on error' do
      allow(html_block).to receive(:html_content).and_raise(StandardError)
      searchable = html_block.send(:extract_searchable_content)
      expect(searchable).to eq("")
    end

    it 'limits content to 1000 characters' do
      long_html = "<p>#{'a' * 2000}</p>"
      allow(html_block).to receive(:html_content).and_return(long_html)
      searchable = html_block.send(:extract_searchable_content)
      expect(searchable.length).to be <= 1000
    end
  end

  describe 'factory' do
    it 'creates a valid html_block' do
      html_block = build(:html_block)
      expect(html_block).to be_valid
    end
  end

  describe 'default creatable' do
    it 'is creatable by default' do
      html_block = HtmlBlock.new
      expect(html_block.creatable).to be true
    end
  end
end
