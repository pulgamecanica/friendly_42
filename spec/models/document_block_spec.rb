require 'rails_helper'

RSpec.describe DocumentBlock, type: :model do
  describe 'associations' do
    it { should belong_to(:document) }
    it { should belong_to(:block) }
  end

  describe 'validations' do
    let(:document) { create(:page_document) }
    let(:block) { create(:markdown_block) }

    it 'validates uniqueness of block_id scoped to document_id' do
      create(:document_block, document: document, block: block)
      duplicate = build(:document_block, document: document, block: block)
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:block_id]).to be_present
    end

    it 'allows same block in different documents' do
      document2 = create(:page_document)
      create(:document_block, document: document, block: block)
      different_doc = build(:document_block, document: document2, block: block)
      expect(different_doc).to be_valid
    end
  end

  describe 'acts_as_list' do
    let(:document) { create(:page_document) }
    let(:block1) { create(:markdown_block) }
    let(:block2) { create(:markdown_block) }
    let(:block3) { create(:markdown_block) }

    let!(:db1) { create(:document_block, document: document, block: block1, position: 1) }
    let!(:db2) { create(:document_block, document: document, block: block2, position: 2) }
    let!(:db3) { create(:document_block, document: document, block: block3, position: 3) }

    it 'maintains position order' do
      expect(db1.position).to eq(1)
      expect(db2.position).to eq(2)
      expect(db3.position).to eq(3)
    end

    it 'moves block to top' do
      db3.move_to_top
      expect(db3.reload.position).to eq(1)
      expect(db1.reload.position).to eq(2)
      expect(db2.reload.position).to eq(3)
    end

    it 'moves block to bottom' do
      db1.move_to_bottom
      expect(db1.reload.position).to eq(3)
      expect(db2.reload.position).to eq(1)
      expect(db3.reload.position).to eq(2)
    end

    it 'moves block higher' do
      db3.move_higher
      expect(db3.reload.position).to eq(2)
      expect(db2.reload.position).to eq(3)
    end

    it 'moves block lower' do
      db1.move_lower
      expect(db1.reload.position).to eq(2)
      expect(db2.reload.position).to eq(1)
    end

    it 'inserts at specific position' do
      db3.insert_at(1)
      expect(db3.reload.position).to eq(1)
      expect(db1.reload.position).to eq(2)
      expect(db2.reload.position).to eq(3)
    end

    it 'identifies first position' do
      expect(db1.first?).to be true
      expect(db2.first?).to be false
    end

    it 'identifies last position' do
      expect(db3.last?).to be true
      expect(db2.last?).to be false
    end
  end

  describe 'scoped to document' do
    let(:document1) { create(:page_document) }
    let(:document2) { create(:page_document) }
    let(:block1) { create(:markdown_block) }
    let(:block2) { create(:markdown_block) }

    it 'maintains separate position sequences per document' do
      db1 = create(:document_block, document: document1, block: block1)
      db2 = create(:document_block, document: document2, block: block2)

      expect(db1.position).to eq(1)
      expect(db2.position).to eq(1)
    end
  end

  describe 'factory' do
    it 'creates a valid document_block' do
      document_block = build(:document_block)
      expect(document_block).to be_valid
    end
  end
end
