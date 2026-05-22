class SuppliersCategoryNotNull < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def up
    add_check_constraint :suppliers, "category IS NOT NULL", name: "suppliers_category_not_null", validate: false
    validate_check_constraint :suppliers, name: "suppliers_category_not_null"
  end

  def down
    remove_check_constraint :suppliers, name: "suppliers_category_not_null"
  end
end
