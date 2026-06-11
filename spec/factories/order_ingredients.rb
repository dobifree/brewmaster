FactoryBot.define do
  factory :order_ingredient do
    association :order
    association :ingredient
    quantity { 1000 }
    # unit_cost_snapshot se congela automáticamente desde el ingrediente.
  end
end
