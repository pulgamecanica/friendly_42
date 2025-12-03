FactoryBot.define do
  factory :document do
    association :user
    sequence(:title) { |n| "Document #{n}" }
    description { "Test description" }
    published { false }
    data { {} }
    settings { {} }

    trait :published do
      published { true }
      published_at { Time.current }
    end

    factory :page_document, class: 'PageDocument'
    factory :note_document, class: 'NoteDocument'
    factory :post_document, class: 'PostDocument' do
      trait :published do
        published { true }
        published_at { Time.current }
      end
    end
    
    factory :mlx42_document, class: 'Mlx42Document' do
      association :user, :forty_two_user
    end

    trait :with_children do
      transient do
        children_count { 2 }
      end

      after(:create) do |document, evaluator|
        create_list(:page_document, evaluator.children_count, parent: document, user: document.user)
      end
    end
  end
end
