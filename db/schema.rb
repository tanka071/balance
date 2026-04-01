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

ActiveRecord::Schema[8.1].define(version: 2026_04_01_182518) do
  create_table "days", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "date", null: false
    t.string "day_of_week"
    t.string "dominant_emotion"
    t.text "key_insight"
    t.integer "processing_status", default: 0, null: false
    t.text "raw_input"
    t.json "sphere_scores", default: {}
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id", "date"], name: "index_days_on_user_id_and_date", unique: true
    t.index ["user_id"], name: "index_days_on_user_id"
  end

  create_table "entries", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "day_id", null: false
    t.string "feelings"
    t.text "notes"
    t.integer "sphere", null: false
    t.string "task", null: false
    t.datetime "updated_at", null: false
    t.index ["day_id"], name: "index_entries_on_day_id"
  end

  create_table "observations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "day_id", null: false
    t.text "detail"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["day_id"], name: "index_observations_on_day_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name", null: false
    t.string "password_digest", null: false
    t.integer "plan", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "days", "users"
  add_foreign_key "entries", "days"
  add_foreign_key "observations", "days"
end
