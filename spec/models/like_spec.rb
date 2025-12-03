require 'rails_helper'

RSpec.describe Like, type: :model do
  describe 'associations' do
    it { should belong_to(:likeable) }
  end

  describe 'polymorphic associations' do
    let(:document) { create(:page_document) }
    let(:block) { create(:markdown_block) }

    it 'can belong to a document' do
      like = create(:like, likeable: document)
      expect(like.likeable).to eq(document)
      expect(like.likeable_type).to eq('Document')
    end

    it 'can belong to a block' do
      like = create(:like, likeable: block)
      expect(like.likeable).to eq(block)
      expect(like.likeable_type).to eq('Block')
    end
  end

  describe 'counter cache' do
    let(:document) { create(:page_document) }

    it 'increments likes_count when like is created' do
      expect { create(:like, likeable: document) }
        .to change { document.reload.likes_count }.by(1)
    end

    it 'decrements likes_count when like is destroyed' do
      like = create(:like, likeable: document)
      expect { like.destroy }
        .to change { document.reload.likes_count }.by(-1)
    end
  end

  describe 'factory' do
    it 'creates a valid like' do
      like = build(:like)
      expect(like).to be_valid
    end
  end
end
