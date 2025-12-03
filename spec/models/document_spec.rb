require 'rails_helper'

RSpec.describe Document, type: :model do
  describe 'associations' do
    it { should belong_to(:user) }
    it { should have_many(:document_blocks).dependent(:destroy) }
    it { should have_many(:blocks).through(:document_blocks) }
    it { should have_many(:comments).dependent(:destroy) }
    it { should have_many(:likes).dependent(:destroy) }
  end

  describe 'validations' do
    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:type) }
  end

  describe 'ancestry' do
    let(:user) { create(:user) }
    let(:root) { create(:page_document, user: user) }
    let(:child) { create(:page_document, user: user, parent: root) }
    let(:grandchild) { create(:page_document, user: user, parent: child) }

    it 'establishes parent-child relationships' do
      expect(child.parent).to eq(root)
      expect(root.children).to include(child)
    end

    it 'calculates depth correctly' do
      expect(root.depth).to eq(0)
      expect(child.depth).to eq(1)
      expect(grandchild.depth).to eq(2)
    end

    it 'generates correct path' do
      expect(grandchild.path).to eq([root, child, grandchild])
    end

    it 'generates full_path' do
      expect(grandchild.full_path).to eq("/#{root.title}/#{child.title}/#{grandchild.title}")
    end

    it 'validates max children limit' do
      Document::MAX_CHILDREN.times { create(:page_document, parent: root, user: user) }
      expect { create(:page_document, parent: root, user: user) }.to raise_error(ActiveRecord::RecordInvalid)
    end
  end

  describe 'publishing' do
    let(:document) { create(:page_document) }

    describe '#publish!' do
      it 'publishes the document' do
        document.publish!
        expect(document.published).to be true
        expect(document.published_at).to be_present
      end
    end

    describe '#unpublish!' do
      before { document.publish! }

      it 'unpublishes the document' do
        document.unpublish!
        expect(document.published).to be false
        expect(document.published_at).to be_nil
      end
    end
  end

  describe 'search' do
    let!(:doc1) { create(:page_document, title: "Ruby Programming") }
    let!(:doc2) { create(:page_document, title: "Python Guide") }

    it 'finds documents by search text' do
      results = Document.search_full_text("Ruby")
      expect(results).to include(doc1)
      expect(results).not_to include(doc2)
    end
  end

  describe 'STI subclasses' do
    it 'creates PageDocument' do
      doc = create(:page_document)
      expect(doc).to be_a(PageDocument)
    end

    it 'creates NoteDocument' do
      doc = create(:note_document)
      expect(doc).to be_a(NoteDocument)
    end

    it 'creates PostDocument' do
      doc = create(:post_document)
      expect(doc).to be_a(PostDocument)
    end

    it 'creates Mlx42Document for 42user' do
      doc = create(:mlx42_document)
      expect(doc).to be_a(Mlx42Document)
      expect(doc.user.forty_two_user?).to be true
    end
  end
end
