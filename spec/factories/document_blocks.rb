FactoryBot.define do
  factory :document_block do
    association :document, factory: :page_document
    association :block, factory: :markdown_block
    position { 1 }
  end
end
