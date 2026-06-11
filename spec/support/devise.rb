RSpec.configure do |config|
  # Helpers de Devise para request/controller/feature specs (sign_in / sign_out).
  config.include Devise::Test::IntegrationHelpers, type: :request
  config.include Devise::Test::IntegrationHelpers, type: :feature
end
