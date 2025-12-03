FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    sequence(:username) { |n| "user#{n}" }
    password { "password123" }
    is_admin { false }
    roles { [] }

    trait :admin do
      is_admin { true }
    end

    trait :author_editor do
      after(:create) do |user|
        user.add_role("author_editor")
      end
    end

    trait :moderator do
      after(:create) do |user|
        user.add_role("moderator")
      end
    end

    trait :code_reviewer do
      after(:create) do |user|
        user.add_role("code_reviewer")
      end
    end

    trait :forty_two_user do
      after(:create) do |user|
        user.add_role("42user")
      end
    end
  end
end

