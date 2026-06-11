FactoryBot.define do
  factory :conversation do
    association :user
    order { nil }
    mode { :general }
    last_message_at { nil }

    trait :order_context do
      mode { :order_context }
      association :order
    end
  end
end
