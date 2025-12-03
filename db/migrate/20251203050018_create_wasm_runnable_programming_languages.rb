class CreateWasmRunnableProgrammingLanguages < ActiveRecord::Migration[8.1]
  def change
    create_table :wasm_runnable_programming_languages do |t|
      t.string :name, null: false
      t.string :version, null: false
      t.string :wasm_module, null: false
      t.boolean :enabled, default: true, null: false

      t.timestamps
    end

    add_index :wasm_runnable_programming_languages, [:name, :version], unique: true
    add_index :wasm_runnable_programming_languages, :enabled
  end
end
