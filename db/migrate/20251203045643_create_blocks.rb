class CreateBlocks < ActiveRecord::Migration[8.1]
  def change
    create_table :blocks do |t|
      t.string :type, null: false
      t.jsonb :data, default: {}, null: false
      t.jsonb :settings, default: {}, null: false
      t.boolean :creatable, default: true, null: false
      t.integer :comments_count, default: 0, null: false
      t.integer :likes_count, default: 0, null: false
      t.text :search_text
      t.virtual :search_vector, type: :tsvector, as: "to_tsvector('english', coalesce(search_text, ''))", stored: true
      t.string :ancestry, collation: 'C', null: true

      t.timestamps
    end

    add_index :blocks, :type
    add_index :blocks, :ancestry
    add_index :blocks, :search_vector, using: :gin
    add_index :blocks, :data, using: :gin
    add_index :blocks, :settings, using: :gin
    add_index :blocks, :creatable
  end
end
