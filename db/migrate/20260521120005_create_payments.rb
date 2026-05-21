class CreatePayments < ActiveRecord::Migration[8.1]
  def change
    create_table :payments do |t|
      t.references :invoice, null: false, foreign_key: true
      t.bigint :amount_cents, null: false
      t.datetime :paid_at, null: false
      t.string :payment_method, null: false
      t.string :reference

      t.timestamps
    end

    add_index :payments, :paid_at
  end
end
