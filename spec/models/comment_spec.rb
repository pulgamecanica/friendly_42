require 'rails_helper'

RSpec.describe Comment, type: :model do
  describe 'associations' do
    it { should belong_to(:commentable) }
  end

  describe 'validations' do
    it { should validate_presence_of(:content) }
  end

  describe 'polymorphic associations' do
    let(:document) { create(:page_document) }
    let(:block) { create(:markdown_block) }

    it 'can belong to a document' do
      comment = create(:comment, commentable: document)
      expect(comment.commentable).to eq(document)
      expect(comment.commentable_type).to eq('Document')
    end

    it 'can belong to a block' do
      comment = create(:comment, commentable: block)
      expect(comment.commentable).to eq(block)
      expect(comment.commentable_type).to eq('Block')
    end
  end

  describe 'counter cache' do
    let(:document) { create(:page_document) }

    it 'increments comments_count when comment is created' do
      expect { create(:comment, commentable: document) }
        .to change { document.reload.comments_count }.by(1)
    end

    it 'decrements comments_count when comment is destroyed' do
      comment = create(:comment, commentable: document)
      expect { comment.destroy }
        .to change { document.reload.comments_count }.by(-1)
    end
  end

  describe 'scopes' do
    let!(:anonymous_comment) { create(:comment, :anonymous) }
    let!(:identified_comment) { create(:comment, :identified) }

    describe '.anonymous' do
      it 'returns only anonymous comments' do
        expect(Comment.anonymous).to include(anonymous_comment)
        expect(Comment.anonymous).not_to include(identified_comment)
      end
    end

    describe '.identified' do
      it 'returns only identified comments' do
        expect(Comment.identified).to include(identified_comment)
        expect(Comment.identified).not_to include(anonymous_comment)
      end
    end
  end

  describe 'factory' do
    it 'creates a valid comment' do
      comment = build(:comment)
      expect(comment).to be_valid
    end

    it 'creates an anonymous comment with trait' do
      comment = create(:comment, :anonymous)
      expect(comment.anonymous).to be true
    end

    it 'creates an identified comment with trait' do
      comment = create(:comment, :identified)
      expect(comment.anonymous).to be false
    end
  end
end
