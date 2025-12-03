# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2025_12_03_131759) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pg_trgm"
  enable_extension "unaccent"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "blocks", force: :cascade do |t|
    t.string "ancestry", collation: "C"
    t.integer "comments_count", default: 0, null: false
    t.boolean "creatable", default: true, null: false
    t.datetime "created_at", null: false
    t.jsonb "data", default: {}, null: false
    t.integer "likes_count", default: 0, null: false
    t.text "search_text"
    t.virtual "search_vector", type: :tsvector, as: "to_tsvector('english'::regconfig, COALESCE(search_text, ''::text))", stored: true
    t.jsonb "settings", default: {}, null: false
    t.string "type", null: false
    t.datetime "updated_at", null: false
    t.index ["ancestry"], name: "index_blocks_on_ancestry"
    t.index ["creatable"], name: "index_blocks_on_creatable"
    t.index ["data"], name: "index_blocks_on_data", using: :gin
    t.index ["search_vector"], name: "index_blocks_on_search_vector", using: :gin
    t.index ["settings"], name: "index_blocks_on_settings", using: :gin
    t.index ["type"], name: "index_blocks_on_type"
  end

  create_table "comments", force: :cascade do |t|
    t.boolean "anonymous", default: true, null: false
    t.bigint "commentable_id", null: false
    t.string "commentable_type", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["commentable_type", "commentable_id"], name: "index_comments_on_commentable_type_and_commentable_id"
  end

  create_table "document_blocks", force: :cascade do |t|
    t.bigint "block_id", null: false
    t.datetime "created_at", null: false
    t.bigint "document_id", null: false
    t.integer "position", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["block_id"], name: "index_document_blocks_on_block_id"
    t.index ["document_id", "block_id"], name: "index_document_blocks_on_document_id_and_block_id", unique: true
    t.index ["document_id", "position"], name: "index_document_blocks_on_document_id_and_position"
    t.index ["document_id"], name: "index_document_blocks_on_document_id"
  end

  create_table "documents", force: :cascade do |t|
    t.string "ancestry", collation: "C"
    t.integer "comments_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.jsonb "data", default: {}, null: false
    t.text "description"
    t.integer "likes_count", default: 0, null: false
    t.boolean "published", default: false, null: false
    t.datetime "published_at"
    t.text "search_text"
    t.virtual "search_vector", type: :tsvector, as: "to_tsvector('english'::regconfig, COALESCE(search_text, ''::text))", stored: true
    t.jsonb "settings", default: {}, null: false
    t.string "slug"
    t.string "title", null: false
    t.string "type", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["ancestry"], name: "index_documents_on_ancestry"
    t.index ["data"], name: "index_documents_on_data", using: :gin
    t.index ["published"], name: "index_documents_on_published"
    t.index ["published_at"], name: "index_documents_on_published_at"
    t.index ["search_vector"], name: "index_documents_on_search_vector", using: :gin
    t.index ["settings"], name: "index_documents_on_settings", using: :gin
    t.index ["slug"], name: "index_documents_on_slug", unique: true
    t.index ["type"], name: "index_documents_on_type"
    t.index ["user_id"], name: "index_documents_on_user_id"
  end

  create_table "friendly_id_slugs", force: :cascade do |t|
    t.datetime "created_at"
    t.string "scope"
    t.string "slug", null: false
    t.integer "sluggable_id", null: false
    t.string "sluggable_type", limit: 50
    t.index ["slug", "sluggable_type", "scope"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type_and_scope", unique: true
    t.index ["slug", "sluggable_type"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type"
    t.index ["sluggable_type", "sluggable_id"], name: "index_friendly_id_slugs_on_sluggable_type_and_sluggable_id"
  end

  create_table "likes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "likeable_id", null: false
    t.string "likeable_type", null: false
    t.datetime "updated_at", null: false
    t.index ["likeable_type", "likeable_id"], name: "index_likes_on_likeable_type_and_likeable_id"
  end

  create_table "taggings", force: :cascade do |t|
    t.string "context", limit: 128
    t.datetime "created_at", precision: nil
    t.bigint "tag_id"
    t.bigint "taggable_id"
    t.string "taggable_type"
    t.bigint "tagger_id"
    t.string "tagger_type"
    t.string "tenant", limit: 128
    t.index ["context"], name: "index_taggings_on_context"
    t.index ["tag_id", "taggable_id", "taggable_type", "context", "tagger_id", "tagger_type"], name: "taggings_idx", unique: true
    t.index ["tag_id"], name: "index_taggings_on_tag_id"
    t.index ["taggable_id", "taggable_type", "context"], name: "taggings_taggable_context_idx"
    t.index ["taggable_id", "taggable_type", "tagger_id", "context"], name: "taggings_idy"
    t.index ["taggable_id"], name: "index_taggings_on_taggable_id"
    t.index ["taggable_type", "taggable_id"], name: "index_taggings_on_taggable_type_and_taggable_id"
    t.index ["taggable_type"], name: "index_taggings_on_taggable_type"
    t.index ["tagger_id", "tagger_type"], name: "index_taggings_on_tagger_id_and_tagger_type"
    t.index ["tagger_id"], name: "index_taggings_on_tagger_id"
    t.index ["tagger_type", "tagger_id"], name: "index_taggings_on_tagger_type_and_tagger_id"
    t.index ["tenant"], name: "index_taggings_on_tenant"
  end

  create_table "tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.integer "taggings_count", default: 0
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_tags_on_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.boolean "is_admin", default: false, null: false
    t.datetime "last_sign_in_at"
    t.string "last_sign_in_ip"
    t.datetime "remember_created_at"
    t.string "roles", default: [], array: true
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "updated_at", null: false
    t.string "username"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["roles"], name: "index_users_on_roles", using: :gin
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  create_table "wasm_runnable_programming_languages", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "enabled", default: true, null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.string "version", null: false
    t.string "wasm_module", null: false
    t.index ["enabled"], name: "index_wasm_runnable_programming_languages_on_enabled"
    t.index ["name", "version"], name: "index_wasm_runnable_programming_languages_on_name_and_version", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "document_blocks", "blocks"
  add_foreign_key "document_blocks", "documents"
  add_foreign_key "documents", "users"
  add_foreign_key "taggings", "tags"
end
