class CreateCategories < ActiveRecord::Migration[7.1]
  def change
    create_table :categories do |t|
      t.string :name, null: false
      t.string :kind, null: false, default: "expense"
      t.string :color, null: false, default: "#6366f1"
      t.references :user, foreign_key: true
      t.timestamps
    end
    add_index :categories, [:user_id, :name, :kind], unique: true, name: "index_categories_on_user_name_kind"
  end
end
