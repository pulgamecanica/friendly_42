require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    subject { build(:user) }

    it { should validate_presence_of(:email) }
    it { should validate_uniqueness_of(:email).case_insensitive }
    it { should validate_uniqueness_of(:username).allow_nil }
  end

  describe 'roles' do
    let(:user) { create(:user) }

    describe '#has_role?' do
      it 'returns false for a role the user does not have' do
        expect(user.has_role?("author_editor")).to be false
      end

      it 'returns true for a role the user has' do
        user.add_role("author_editor")
        expect(user.has_role?("author_editor")).to be true
      end
    end

    describe '#add_role' do
      it 'adds a valid role to the user' do
        expect { user.add_role("author_editor") }.to change { user.roles.count }.by(1)
      end

      it 'does not add an invalid role' do
        expect { user.add_role("invalid_role") }.not_to change { user.roles.count }
      end

      it 'does not add duplicate roles' do
        user.add_role("author_editor")
        expect { user.add_role("author_editor") }.not_to change { user.roles.count }
      end
    end

    describe '#remove_role' do
      before { user.add_role("author_editor") }

      it 'removes a role from the user' do
        expect { user.remove_role("author_editor") }.to change { user.roles.count }.by(-1)
      end

      it 'returns true when removing a role the user does not have' do
        expect(user.remove_role("moderator")).to be true
      end
    end

    describe 'role helper methods' do
      it '#author_editor? returns true when user has the role' do
        user.add_role("author_editor")
        expect(user.author_editor?).to be true
      end

      it '#moderator? returns true when user has the role' do
        user.add_role("moderator")
        expect(user.moderator?).to be true
      end

      it '#code_reviewer? returns true when user has the role' do
        user.add_role("code_reviewer")
        expect(user.code_reviewer?).to be true
      end

      it '#forty_two_user? returns true when user has the role' do
        user.add_role("42user")
        expect(user.forty_two_user?).to be true
      end
    end
  end

  describe 'factory traits' do
    it 'creates an admin user with :admin trait' do
      user = create(:user, :admin)
      expect(user.is_admin).to be true
    end

    it 'creates an author_editor user with :author_editor trait' do
      user = create(:user, :author_editor)
      expect(user.author_editor?).to be true
    end

    it 'creates a moderator user with :moderator trait' do
      user = create(:user, :moderator)
      expect(user.moderator?).to be true
    end

    it 'creates a code_reviewer user with :code_reviewer trait' do
      user = create(:user, :code_reviewer)
      expect(user.code_reviewer?).to be true
    end

    it 'creates a 42user with :forty_two_user trait' do
      user = create(:user, :forty_two_user)
      expect(user.forty_two_user?).to be true
    end
  end
end
