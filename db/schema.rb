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

ActiveRecord::Schema[8.1].define(version: 2026_05_27_000001) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "bulletin_issues", force: :cascade do |t|
    t.string "action"
    t.text "advice"
    t.text "associations"
    t.string "base_class"
    t.string "controller"
    t.datetime "created_at", null: false
    t.string "fingerprint", null: false
    t.datetime "first_seen_at"
    t.string "kind"
    t.datetime "last_seen_at"
    t.datetime "muted_until"
    t.integer "occurrence_count", default: 0, null: false
    t.datetime "resolved_at"
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["fingerprint"], name: "index_bulletin_issues_on_fingerprint", unique: true
    t.index ["last_seen_at"], name: "index_bulletin_issues_on_last_seen_at"
    t.index ["status"], name: "index_bulletin_issues_on_status"
  end

  create_table "bulletin_occurrences", force: :cascade do |t|
    t.string "action"
    t.text "backtrace"
    t.bigint "bulletin_issue_id", null: false
    t.string "controller"
    t.datetime "created_at", null: false
    t.string "path"
    t.string "request_id"
    t.index ["bulletin_issue_id", "created_at"], name: "index_bulletin_occurrences_on_bulletin_issue_id_and_created_at"
  end

  create_table "hotels", force: :cascade do |t|
    t.string "city"
    t.string "code", null: false
    t.string "country"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "timezone", default: "UTC", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_hotels_on_code", unique: true
  end

  create_table "invoices", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "currency", limit: 3, default: "USD", null: false
    t.date "due_date", null: false
    t.bigint "hotel_id", null: false
    t.date "issue_date", null: false
    t.text "notes"
    t.string "number", null: false
    t.string "status", default: "draft", null: false
    t.bigint "subtotal_cents", default: 0, null: false
    t.bigint "supplier_id", null: false
    t.bigint "tax_cents", default: 0, null: false
    t.bigint "total_cents", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["due_date"], name: "index_invoices_on_due_date"
    t.index ["hotel_id"], name: "index_invoices_on_hotel_id"
    t.index ["status"], name: "index_invoices_on_status"
    t.index ["supplier_id", "number"], name: "index_invoices_on_supplier_id_and_number", unique: true
    t.index ["supplier_id"], name: "index_invoices_on_supplier_id"
  end

  create_table "line_items", force: :cascade do |t|
    t.bigint "amount_cents", default: 0, null: false
    t.datetime "created_at", null: false
    t.string "description", null: false
    t.bigint "invoice_id", null: false
    t.decimal "quantity", precision: 12, scale: 3, default: "1.0", null: false
    t.integer "tax_rate_bps", default: 0, null: false
    t.bigint "unit_price_cents", null: false
    t.datetime "updated_at", null: false
    t.index ["invoice_id"], name: "index_line_items_on_invoice_id"
  end

  create_table "payments", force: :cascade do |t|
    t.bigint "amount_cents", null: false
    t.datetime "created_at", null: false
    t.bigint "invoice_id", null: false
    t.datetime "paid_at", null: false
    t.string "payment_method", null: false
    t.string "reference"
    t.datetime "updated_at", null: false
    t.index ["invoice_id"], name: "index_payments_on_invoice_id"
    t.index ["paid_at"], name: "index_payments_on_paid_at"
  end

  create_table "suppliers", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "category"
    t.datetime "created_at", null: false
    t.string "email"
    t.string "name", null: false
    t.string "tax_id"
    t.datetime "updated_at", null: false
    t.index ["category"], name: "index_suppliers_on_category"
    t.index ["tax_id"], name: "index_suppliers_on_tax_id", unique: true, where: "(tax_id IS NOT NULL)"
    t.check_constraint "category IS NOT NULL", name: "suppliers_category_not_null"
  end

  add_foreign_key "bulletin_occurrences", "bulletin_issues"
  add_foreign_key "invoices", "hotels"
  add_foreign_key "invoices", "suppliers"
  add_foreign_key "line_items", "invoices"
  add_foreign_key "payments", "invoices"
end
