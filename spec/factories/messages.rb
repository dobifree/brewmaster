FactoryBot.define do
  factory :message do
    association :conversation
    role { :user }
    content { "¿Qué lúpulo me recomiendas para una IPA tropical?" }
    metadata { {} }

    trait :assistant do
      role { :assistant }
      content { "Te recomiendo Citra y Mosaic por sus notas tropicales." }
    end
  end
end
