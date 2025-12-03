class CreateDocumentBlocks < ActiveRecord::Migration[8.1]
  def change
    create_table :document_blocks do |t|
      t.references :document, null: false, foreign_key: true
      t.references :block, null: false, foreign_key: true
      t.integer :position, null: false, default: 0

      t.timestamps
    end

    add_index :document_blocks, [:document_id, :block_id], unique: true
    add_index :document_blocks, [:document_id, :position]
  end
end
