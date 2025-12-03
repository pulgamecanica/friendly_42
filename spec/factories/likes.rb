FactoryBot.define do
  factory :like do
    association :likeable, factory: :page_document
  end
end
