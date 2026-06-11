# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_06_08_032615) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "conversations", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "last_message_at"
    t.integer "mode", default: 0, null: false
    t.uuid "order_id"
    t.text "summary"
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["order_id"], name: "index_conversations_on_order_id"
    t.index ["user_id"], name: "index_conversations_on_user_id"
  end

  create_table "ingredients", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.decimal "added_value", precision: 10, scale: 4, null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "ingredient_type", default: 0, null: false
    t.decimal "max_qty", precision: 10, scale: 2, null: false
    t.decimal "min_qty", precision: 10, scale: 2, null: false
    t.string "name", null: false
    t.integer "unit", default: 0, null: false
    t.decimal "unit_cost", precision: 10, scale: 4, null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_ingredients_on_active"
    t.index ["ingredient_type"], name: "index_ingredients_on_ingredient_type"
  end

  create_table "messages", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.text "content", default: "", null: false
    t.uuid "conversation_id", null: false
    t.datetime "created_at", null: false
    t.jsonb "metadata", default: {}, null: false
    t.integer "role", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["conversation_id", "created_at"], name: "index_messages_on_conversation_id_and_created_at"
    t.index ["conversation_id"], name: "index_messages_on_conversation_id"
  end

  create_table "order_ingredients", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.uuid "ingredient_id", null: false
    t.uuid "order_id", null: false
    t.decimal "quantity", precision: 10, scale: 2, null: false
    t.decimal "unit_cost_snapshot", precision: 10, scale: 4, null: false
    t.datetime "updated_at", null: false
    t.index ["ingredient_id"], name: "index_order_ingredients_on_ingredient_id"
    t.index ["order_id", "ingredient_id"], name: "index_order_ingredients_on_order_id_and_ingredient_id", unique: true
    t.index ["order_id"], name: "index_order_ingredients_on_order_id"
  end

  create_table "orders", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "conversation_id"
    t.datetime "created_at", null: false
    t.decimal "estimated_cost", precision: 12, scale: 2, default: "0.0", null: false
    t.uuid "recipe_id"
    t.integer "status", default: 0, null: false
    t.datetime "submitted_at"
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["conversation_id"], name: "index_orders_on_conversation_id"
    t.index ["recipe_id"], name: "index_orders_on_recipe_id"
    t.index ["status"], name: "index_orders_on_status"
    t.index ["user_id"], name: "index_orders_on_user_id"
  end

  create_table "recipe_ingredients", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.decimal "default_qty", precision: 10, scale: 2, default: "0.0", null: false
    t.uuid "ingredient_id", null: false
    t.uuid "recipe_id", null: false
    t.datetime "updated_at", null: false
    t.index ["ingredient_id"], name: "index_recipe_ingredients_on_ingredient_id"
    t.index ["recipe_id", "ingredient_id"], name: "index_recipe_ingredients_on_recipe_id_and_ingredient_id", unique: true
    t.index ["recipe_id"], name: "index_recipe_ingredients_on_recipe_id"
  end

  create_table "recipes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "is_public", default: false, null: false
    t.string "name", null: false
    t.integer "origin", default: 0, null: false
    t.string "style"
    t.datetime "updated_at", null: false
    t.uuid "user_id"
    t.index ["is_public"], name: "index_recipes_on_is_public"
    t.index ["user_id"], name: "index_recipes_on_user_id"
  end

  create_table "users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "name"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "role", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  add_foreign_key "conversations", "orders"
  add_foreign_key "conversations", "users"
  add_foreign_key "messages", "conversations"
  add_foreign_key "order_ingredients", "ingredients"
  add_foreign_key "order_ingredients", "orders"
  add_foreign_key "orders", "conversations"
  add_foreign_key "orders", "recipes"
  add_foreign_key "orders", "users"
  add_foreign_key "recipe_ingredients", "ingredients"
  add_foreign_key "recipe_ingredients", "recipes"
  add_foreign_key "recipes", "users"
end
