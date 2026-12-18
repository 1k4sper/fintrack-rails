class CreateBudgets < ActiveRecord::Migration[7.1]
  def change
    create_table :budgets do |t|
      t.references :user, null: false, foreign_key: true
      t.references :category, null: false, foreign_key: true
      t.references :currency, null: false, foreign_key: true
      t.date :period_month, null: false
      t.decimal :limit_amount, precision: 14, scale: 2, null: false
      t.timestamps
    end
    add_index :budgets, [:user_id, :category_id, :period_month], unique: true, name: "index_budgets_unique"
  end
end
