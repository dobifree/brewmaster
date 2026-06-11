FactoryBot.define do
  factory :recipe do
    association :user
    sequence(:name) { |n| "Receta #{n}" }
    style { "American IPA" }
    origin { :custom }
    is_public { false }

    # Receta pública del admin (sin dueño).
    trait :admin_template do
      user { nil }
      origin { :fixed }
      is_public { true }
    end
  end
end
