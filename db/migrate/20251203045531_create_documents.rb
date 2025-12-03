class CreateDocuments < ActiveRecord::Migration[8.1]
  def change
    create_table :documents do |t|
      t.string :type, null: false
      t.string :title, null: false
      t.text :description
      t.references :user, null: false, foreign_key: true
      t.boolean :published, default: false, null: false
      t.datetime :published_at
      t.string :ancestry, collation: 'C', null: true
      t.jsonb :data, default: {}, null: false
      t.jsonb :settings, default: {}, null: false
      t.text :search_text
      t.virtual :search_vector, type: :tsvector, as: "to_tsvector('english', coalesce(search_text, ''))", stored: true
      t.integer :comments_count, default: 0, null: false
      t.integer :likes_count, default: 0, null: false
      t.string :slug

      t.timestamps
    end

    add_index :documents, :type
    add_index :documents, :slug, unique: true
    add_index :documents, :ancestry
    add_index :documents, :search_vector, using: :gin
    add_index :documents, :data, using: :gin
    add_index :documents, :settings, using: :gin
    add_index :documents, :published
    add_index :documents, :published_at
  end
end
