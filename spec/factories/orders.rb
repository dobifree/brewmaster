FactoryBot.define do
  factory :order do
    association :user
    recipe { nil }
    status { :draft }
    estimated_cost { 0 }
    submitted_at { nil }

    trait :submitted do
      status { :submitted }
      submitted_at { Time.current }
    end
  end
end
