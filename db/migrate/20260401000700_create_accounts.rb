class CreateAccounts < ActiveRecord::Migration[7.1]
  def change
    create_table :accounts do |t|
      t.string :name, null: false
      t.string :account_type, null: false, default: "cash"
      t.decimal :balance, precision: 14, scale: 2, null: false, default: 0
      t.references :user, null: false, foreign_key: true
      t.references :currency, null: false, foreign_key: true
      t.timestamps
    end
    add_index :accounts, [:user_id, :name], unique: true
  end
end
