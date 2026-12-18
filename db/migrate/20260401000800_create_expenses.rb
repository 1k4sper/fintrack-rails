class CreateExpenses < ActiveRecord::Migration[7.1]
  def change
    create_table :expenses do |t|
      t.references :user, null: false, foreign_key: true
      t.references :category, null: false, foreign_key: true
      t.references :account, null: false, foreign_key: true
      t.references :payment_method, null: false, foreign_key: true
      t.references :merchant, foreign_key: true
      t.references :currency, null: false, foreign_key: true
      t.decimal :amount, precision: 14, scale: 2, null: false
      t.date :spent_on, null: false
      t.string :description
      t.timestamps
    end
    add_index :expenses, [:user_id, :spent_on]
  end
end
