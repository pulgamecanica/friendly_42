class CreateLikes < ActiveRecord::Migration[8.1]
  def change
    create_table :likes do |t|
      t.references :likeable, polymorphic: true, null: false, index: false

      t.timestamps
    end

    add_index :likes, [:likeable_type, :likeable_id]
  end
end
