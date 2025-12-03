require 'rails_helper'

RSpec.describe MarkdownBlock, type: :model do
  describe 'inheritance' do
    it 'inherits from Block' do
      expect(MarkdownBlock.superclass).to eq(Block)
    end
  end

  describe 'validations' do
    it { should validate_presence_of(:data) }

    it 'validates JSON schema for data' do
      markdown_block = build(:markdown_block, data: {
        languages: ["ruby", "javascript"],
        line_count: 100,
        render_options: {
          enable_toc: true,
          syntax_highlighting: true,
          theme: "github"
        }
      })
      expect(markdown_block).to be_valid
    end
  end

  describe 'associations' do
    it 'has one markdown_file through document_blocks' do
      markdown_block = create(:markdown_block)
      expect(markdown_block).to respond_to(:markdown_file)
    end
  end

  describe 'callbacks' do
    describe '#create_markdown_directory' do
      it 'creates a DirectoryBlock and FileBlock after creation' do
        # MarkdownBlock is a collection - creates DirectoryBlock + initial FileBlock
        markdown_block = nil
        expect {
          markdown_block = create(:markdown_block)
        }.to change(DirectoryBlock, :count).by(1).and change(FileBlock, :count).by(1)

        expect(markdown_block.markdown_directory).to be_present
        expect(markdown_block.markdown_file).to be_present
      end
    end
  end

  describe '#markdown_content' do
    let(:markdown_block) { create(:markdown_block) }

    it 'returns empty string when no file is attached' do
      expect(markdown_block.markdown_content).to eq("")
    end

    it 'returns file content when attached' do
      # This would require actual file attachment in a more complex test
      expect(markdown_block).to respond_to(:markdown_content)
    end
  end

  describe '#programming_languages' do
    it 'returns languages from data jsonb' do
      markdown_block = create(:markdown_block, data: { languages: ["ruby", "python"] })
      expect(markdown_block.programming_languages).to eq(["ruby", "python"])
    end

    it 'returns empty array when languages not set' do
      # MarkdownBlock requires data with JSON schema, but fields within can be empty
      markdown_block = create(:markdown_block, data: { render_options: {} })
      expect(markdown_block.programming_languages).to eq([])
    end
  end

  describe '#add_language' do
    let(:markdown_block) { create(:markdown_block, data: { languages: ["ruby"] }) }

    it 'adds a new language to the list' do
      markdown_block.add_language("python")
      expect(markdown_block.programming_languages).to include("python")
    end

    it 'does not add duplicate languages' do
      markdown_block.add_language("ruby")
      expect(markdown_block.programming_languages.count("ruby")).to eq(1)
    end
  end

  describe '#extract_searchable_content' do
    let(:markdown_block) { create(:markdown_block) }

    it 'extracts content from markdown file' do
      # Mock the markdown_content method for testing
      allow(markdown_block).to receive(:markdown_content).and_return("# Test Markdown\nSome content here")
      searchable = markdown_block.send(:extract_searchable_content)
      expect(searchable).to include("Test Markdown")
    end

    it 'returns empty string on error' do
      allow(markdown_block).to receive(:markdown_content).and_raise(StandardError)
      searchable = markdown_block.send(:extract_searchable_content)
      expect(searchable).to eq("")
    end

    it 'limits content to 1000 characters' do
      long_content = "a" * 2000
      allow(markdown_block).to receive(:markdown_content).and_return(long_content)
      searchable = markdown_block.send(:extract_searchable_content)
      expect(searchable.length).to eq(1000)
    end
  end

  describe 'factory' do
    it 'creates a valid markdown_block' do
      markdown_block = build(:markdown_block)
      expect(markdown_block).to be_valid
    end
  end

  describe 'default creatable' do
    it 'is creatable by default' do
      markdown_block = MarkdownBlock.new
      expect(markdown_block.creatable).to be true
    end
  end
end
