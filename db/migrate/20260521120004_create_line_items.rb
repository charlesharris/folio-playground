class CreateLineItems < ActiveRecord::Migration[8.1]
  def change
    create_table :line_items do |t|
      t.references :invoice, null: false, foreign_key: true
      t.string :description, null: false
      t.decimal :quantity, precision: 12, scale: 3, null: false, default: 1
      t.bigint :unit_price_cents, null: false
      t.integer :tax_rate_bps, null: false, default: 0
      t.bigint :amount_cents, null: false, default: 0

      t.timestamps
    end
  end
end
