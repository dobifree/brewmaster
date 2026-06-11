FactoryBot.define do
  factory :recipe_ingredient do
    association :recipe
    association :ingredient
    default_qty { 1000 }
  end
end
