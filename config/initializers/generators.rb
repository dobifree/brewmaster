# Convenciones de generación para brewmaster.
# - PKs y FKs en UUID (Postgres 17 trae gen_random_uuid() en el core).
# - RSpec como framework de tests; FactoryBot para fixtures.
Rails.application.config.generators do |g|
  g.orm :active_record, primary_key_type: :uuid
  g.test_framework :rspec,
    fixtures: true,
    view_specs: false,
    helper_specs: false,
    routing_specs: false,
    request_specs: true
  g.fixture_replacement :factory_bot, dir: "spec/factories"
end
