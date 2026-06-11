FactoryBot.define do
  factory :ingredient do
    sequence(:name) { |n| "Malta Pale Ale #{n}" }
    description { "Base maltosa que aporta cuerpo, color dorado y dulzor de fondo." }
    ingredient_type { :malt }
    unit { :g }
    min_qty { 100 }
    max_qty { 5000 }
    unit_cost { 0.004 }
    added_value { 0.008 }
    active { true }

    trait :hop do
      sequence(:name) { |n| "Citra #{n}" }
      description { "Lúpulo aromático cítrico y tropical; aporta amargor y aroma." }
      ingredient_type { :hop }
      min_qty { 5 }
      max_qty { 70 }
      unit_cost { 0.12 }
      added_value { 0.28 }
    end

    trait :yeast do
      sequence(:name) { |n| "Safale US-05 #{n}" }
      description { "Levadura ale limpia y versátil." }
      ingredient_type { :yeast }
      min_qty { 5 }
      max_qty { 25 }
      unit_cost { 0.30 }
      added_value { 0.60 }
    end

    trait :inactive do
      active { false }
    end
  end
end
