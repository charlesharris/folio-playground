class CreateSuppliers < ActiveRecord::Migration[8.1]
  def change
    create_table :suppliers do |t|
      t.string :name, null: false
      t.string :tax_id
      t.string :email
      t.string :category
      t.boolean :active, default: true, null: false

      t.timestamps
    end

    add_index :suppliers, :tax_id, unique: true, where: "tax_id IS NOT NULL"
    add_index :suppliers, :category
  end
end
