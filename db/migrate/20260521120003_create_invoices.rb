class CreateInvoices < ActiveRecord::Migration[8.1]
  def change
    create_table :invoices do |t|
      t.references :hotel, null: false, foreign_key: true
      t.references :supplier, null: false, foreign_key: true
      t.string :number, null: false
      t.string :status, null: false, default: "draft"
      t.string :currency, null: false, default: "USD", limit: 3
      t.date :issue_date, null: false
      t.date :due_date, null: false
      t.bigint :subtotal_cents, null: false, default: 0
      t.bigint :tax_cents, null: false, default: 0
      t.bigint :total_cents, null: false, default: 0
      t.text :notes

      t.timestamps
    end

    add_index :invoices, [:supplier_id, :number], unique: true
    add_index :invoices, :status
    add_index :invoices, :due_date
  end
end
