FactoryBot.define do
  factory :comment do
    content { "Test comment" }
    anonymous { true }
    association :commentable, factory: :page_document

    trait :anonymous do
      anonymous { true }
    end

    trait :identified do
      anonymous { false }
    end
  end
end
