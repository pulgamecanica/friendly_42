FactoryBot.define do
  factory :wasm_runnable_programming_language do
    sequence(:name) { |n| "lang_#{n}" }
    version { "1.0.0" }
    wasm_module { "test_module" }
    enabled { true }
  end
end
