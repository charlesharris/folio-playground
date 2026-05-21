class CreateHotels < ActiveRecord::Migration[8.1]
  def change
    create_table :hotels do |t|
      t.string :name, null: false
      t.string :code, null: false
      t.string :city
      t.string :country
      t.string :timezone, default: "UTC", null: false

      t.timestamps
    end

    add_index :hotels, :code, unique: true
  end
end
