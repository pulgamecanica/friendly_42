require 'rails_helper'

RSpec.describe Block, type: :model do
  describe 'associations' do
    it { should have_many(:document_blocks).dependent(:destroy) }
    it { should have_many(:documents).through(:document_blocks) }
    it { should have_many(:comments).dependent(:destroy) }
    it { should have_many(:likes).dependent(:destroy) }
  end

  describe 'validations' do
    it { should validate_presence_of(:type) }
  end

  describe 'ancestry' do
    # Use DirectoryBlock for ancestry tests since it doesn't auto-create children
    let(:parent_block) { create(:directory_block) }
    let(:child_block) { create(:directory_block, parent: parent_block) }
    let(:grandchild_block) { create(:directory_block, parent: child_block) }

    it 'establishes parent-child relationships' do
      expect(child_block.parent).to eq(parent_block)
      expect(parent_block.children).to include(child_block)
    end

    it 'calculates depth correctly' do
      expect(parent_block.depth).to eq(0)
      expect(child_block.depth).to eq(1)
      expect(grandchild_block.depth).to eq(2)
    end

    it 'generates correct path' do
      expect(grandchild_block.path).to eq([parent_block, child_block, grandchild_block])
    end

    it 'identifies root blocks' do
      expect(parent_block.root?).to be true
      expect(child_block.root?).to be false
    end

    it 'identifies leaf blocks' do
      expect(grandchild_block.is_childless?).to be true
      expect(child_block.is_childless?).to be false
    end
  end

  describe 'scopes' do
    let!(:creatable_block) { create(:markdown_block) }
    let!(:abstract_block) { create(:file_block, creatable: false) }

    describe '.creatable' do
      it 'returns only creatable blocks' do
        expect(Block.creatable).to include(creatable_block)
        expect(Block.creatable).not_to include(abstract_block)
      end
    end

    describe '.abstract' do
      it 'returns only abstract blocks' do
        expect(Block.abstract).to include(abstract_block)
        expect(Block.abstract).not_to include(creatable_block)
      end
    end
  end

  describe 'search' do
    let!(:block1) do
      block = create(:markdown_block)
      block.update_column(:search_text, 'Ruby programming language')
      block
    end
    let!(:block2) do
      block = create(:markdown_block)
      block.update_column(:search_text, 'Python guide')
      block
    end

    it 'finds blocks by search text' do
      results = Block.search_full_text('Ruby')
      expect(results).to include(block1)
      expect(results).not_to include(block2)
    end
  end

  describe 'callbacks' do
    describe '#update_search_text' do
      it 'updates search_text before save' do
        block = create(:markdown_block)
        # search_text will be empty string for blocks without content
        # The callback is called, but extract_searchable_content returns ""
        expect(block.search_text).to eq("")
      end
    end
  end

  describe 'STI subclasses' do
    it 'creates MarkdownBlock' do
      block = create(:markdown_block)
      expect(block).to be_a(MarkdownBlock)
    end

    it 'creates HtmlBlock' do
      block = create(:html_block)
      expect(block).to be_a(HtmlBlock)
    end

    it 'creates FileBlock' do
      block = create(:file_block)
      expect(block).to be_a(FileBlock)
    end

    it 'creates ImageBlock' do
      block = create(:image_block)
      expect(block).to be_a(ImageBlock)
    end
  end

  describe 'default values' do
    it 'defaults creatable to true' do
      block = MarkdownBlock.new
      expect(block.creatable).to be true
    end
  end
end
