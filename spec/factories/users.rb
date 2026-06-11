FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "cliente#{n}@example.com" }
    password { "password123" }
    name { "Cliente de Prueba" }
    role { :client }

    trait :admin do
      sequence(:email) { |n| "admin#{n}@example.com" }
      role { :admin }
    end
  end
end
