# FriendlyBlog Development - Updated Architecture Documentation

## Project Overview

**FriendlyBlog** is a web application built with **Ruby on Rails 8.1.1**, **PostgreSQL**, and **TailwindCSS**. The application provides a flexible document management system with hierarchical organization, block-based content composition, and role-based access control.

---

## Core Architecture Principles

### Three-Layer Hierarchy System

1. **Document Hierarchy** (User-Managed)
   - Users navigate and organize documents in a tree structure
   - Managed by **Ancestry gem** - provides parent/children relationships
   - Example: `/projects/web-app/backend/documentation/`

2. **Block Hierarchy** (System-Managed)  
   - Internal file structure for blocks (users cannot modify)
   - Also managed by **Ancestry gem**
   - Example: DirectoryBlock containing FileBlocks

3. **Document-Block Composition**
   - Documents contain ordered blocks via `document_blocks` join table
   - Managed by **acts_as_list gem** for ordering
   - Same block can be reused across multiple documents

### Data Storage Strategy

```
Ancestry gem     → ALL hierarchy (parent/children/path/depth)
Active Storage   → ALL file content (actual files, images, code)
JSONB data       → ONLY behavioral/semantic metadata
JSONB settings   → Configuration and preferences
```

**Key Rule**: File content NEVER goes in JSONB. Files are stored via Active Storage, JSONB stores only metadata about behavior/configuration.

---

## Database Schema

### Users Table

```ruby
# Authentication: Devise (without :registerable, :recoverable)
t.string :email, null: false
t.string :encrypted_password, null: false
t.string :username
t.boolean :is_admin, default: false
t.string :roles, array: true, default: []  # ["author_editor", "moderator", "code_reviewer", "42user"]

# Trackable
t.integer :sign_in_count
t.datetime :current_sign_in_at
t.datetime :last_sign_in_at
t.string :current_sign_in_ip
t.string :last_sign_in_ip
```

### Documents Table

```ruby
# STI: PageDocument, NoteDocument, PostDocument, MLX42Document
t.string :type, null: false
t.string :title, null: false
t.text :description
t.references :user, null: false, foreign_key: true

# Publishing
t.boolean :published, default: false
t.datetime :published_at

# Ancestry for hierarchy
t.string :ancestry, collation: 'C'  # e.g., "1/5/23" for grandchild

# Data storage
t.jsonb :data, default: {}          # Document-specific metadata
t.jsonb :settings, default: {}      # User preferences

# Full-text search
t.text :search_text
t.virtual :search_vector, type: :tsvector  # Generated from search_text

# Counter caches
t.integer :comments_count, default: 0
t.integer :likes_count, default: 0

# Friendly URLs
t.string :slug

# Indexes
add_index :documents, :ancestry
add_index :documents, :search_vector, using: :gin
add_index :documents, [:data, :settings], using: :gin
```

**Important**: Documents can have children via `ancestry`. Any document type can be a parent. There is NO `DirectoryDocument` class - this is intentional for flexibility (a PageDocument can contain sub-pages).

### Blocks Table

```ruby
# STI: MarkdownBlock, HtmlBlock, DirectoryBlock, FileBlock, ImageBlock, 
#      RunnableCodeBlock, MLX42BlockCode, ImageCollectionBlock, FileCollectionBlock
t.string :type, null: false

# Data storage
t.jsonb :data, default: {}          # Block-specific metadata ONLY
t.jsonb :settings, default: {}      # Configuration

# System fields
t.boolean :creatable, default: true  # Abstract blocks are false

# Ancestry for hierarchy
t.string :ancestry, collation: 'C'

# Full-text search
t.text :search_text
t.virtual :search_vector, type: :tsvector

# Counter caches
t.integer :comments_count, default: 0
t.integer :likes_count, default: 0

# Indexes
add_index :blocks, :ancestry
add_index :blocks, :search_vector, using: :gin
add_index :blocks, :creatable
```

### DocumentBlocks Join Table

```ruby
# Many-to-many with ordering
t.references :document, null: false, foreign_key: true
t.references :block, null: false, foreign_key: true
t.integer :position, null: false, default: 0  # acts_as_list

add_index :document_blocks, [:document_id, :block_id], unique: true
add_index :document_blocks, [:document_id, :position]
```

### Polymorphic Tables

```ruby
# Comments (on Documents or Blocks)
t.text :content, null: false
t.references :commentable, polymorphic: true, null: false, index: false
t.boolean :anonymous, default: true

# Likes (on Documents or Blocks)
t.references :likeable, polymorphic: true, null: false, index: false
```

### WASM Support

```ruby
# WasmRunnableProgrammingLanguages
t.string :name, null: false           # "python", "javascript", "ruby"
t.string :version, null: false        # "1.0.0"
t.string :wasm_module, null: false    # "pyodide", "quickjs"
t.boolean :enabled, default: true

add_index [:name, :version], unique: true
```

---

## Block Types Architecture

### Abstract Blocks (creatable: false)

These blocks exist for internal structure and are never directly created by users:

#### **FileBlock** (Abstract)
- Stores files via **Active Storage** (`has_one_attached :file`)
- Uses **Ancestry** for parent relationship
- JSONB stores: `{ description, processing_status, checksum }`
- Virtual path generated from ancestry: `"/block_1/block_5/filename.ext"`

#### **DirectoryBlock** (Abstract, extends Block)
- Container for FileBlocks/ImageBlocks, managed via **Ancestry**
- NO file attachment (directories don't store files themselves)
- JSONB stores: `{ description, max_files, allowed_mime_types, auto_organize }`
- Virtual path: `"/block_1/block_5/"`
- Inherits directly from Block (not FileBlock) to avoid STI confusion

**Note**: There is NO DocumentBlock! This is intentional. Documents don't need a "directory" class because any document can have children.

#### **ImageBlock** (Abstract, extends FileBlock)
- Image file via Active Storage with validation (JPEG, PNG, GIF, WebP < 10MB)
- JSONB stores: `{ alt_text, caption, width, height, processing_status }`
- Parent should be a DirectoryBlock within an ImageCollectionBlock

### User-Creatable Blocks (creatable: true)

**Core Design Pattern**: All user-facing blocks are **collections** that host DirectoryBlock children containing FileBlocks/ImageBlocks. This provides a consistent, extensible architecture where blocks can contain multiple files.

#### **MarkdownBlock** (Collection)
- **Collection of markdown files** via DirectoryBlock child
- On creation: automatically creates DirectoryBlock + initial empty FileBlock for `.md` content
- JSONB stores: `{ languages: ["ruby", "js"], line_count, render_options }`
- Content extracted from file for search indexing
- Structure: `MarkdownBlock → DirectoryBlock → FileBlock(s) with .md files`

**JSON Schema** (`lib/json_schemas/markdown_block_data.json`):
```json
{
  "properties": {
    "languages": { "type": "array", "items": { "type": "string" } },
    "line_count": { "type": "integer" },
    "render_options": {
      "type": "object",
      "properties": {
        "enable_toc": { "type": "boolean" },
        "syntax_highlighting": { "type": "boolean" },
        "theme": { "type": "string" }
      }
    }
  }
}
```

#### **HtmlBlock** (Collection)
- **Collection of HTML files** via DirectoryBlock child
- On creation: automatically creates DirectoryBlock + initial empty FileBlock for `.html` content
- JSONB stores: `{ sanitized: boolean, allowed_tags: [], render_mode: "inline|iframe" }`
- Structure: `HtmlBlock → DirectoryBlock → FileBlock(s) with .html files`

#### **ImageCollectionBlock** (Collection)
- **Collection of images** via DirectoryBlock child
- On creation: automatically creates DirectoryBlock (initially empty, user adds ImageBlocks)
- Organizes/manages image collections
- Structure: `ImageCollectionBlock → DirectoryBlock → ImageBlock(s)`

#### **FileCollectionBlock** (Collection)
- **Collection of generic files** via DirectoryBlock child
- For organizing arbitrary file types
- Files may have rendering or just offer download
- Structure: `FileCollectionBlock → DirectoryBlock → FileBlock(s)`

#### **RunnableCodeBlock** (Collection)
- **Collection of code files** via DirectoryBlock child
- Hosts code files for WASM execution (via Active Storage)
- JSONB stores: `{ language, wasm_module, entry_point, execution_status, execution_timeout, dependencies }`
- Validates language exists in `WasmRunnableProgrammingLanguages` table
- Structure: `RunnableCodeBlock → DirectoryBlock → FileBlock(s) with source code`

**JSON Schema** (`lib/json_schemas/runnable_code_block_data.json`):
```json
{
  "required": ["language"],
  "properties": {
    "language": { "type": "string" },
    "wasm_module": { "type": "string" },
    "entry_point": { "type": "string" },
    "execution_status": { 
      "type": "string", 
      "enum": ["ready", "running", "completed", "error"] 
    },
    "execution_timeout": { 
      "type": "integer", 
      "minimum": 1000, 
      "maximum": 60000 
    },
    "dependencies": { 
      "type": "array", 
      "items": { "type": "string" } 
    }
  }
}
```

#### **MLX42BlockCode** (Collection)
- **Collection of C/header files + compiled WASM** via DirectoryBlock child
- Specialized for C code transpiled to WASM via MLX42/Emscripten
- Hosts source files (.c, .h) and compiled .wasm output
- JSONB stores: `{ compilation_status, compiler_version, optimization_level, wasm_size, canvas_config }`
- Structure: `MLX42BlockCode → DirectoryBlock → FileBlock(s) with .c/.h/.wasm files`

**JSON Schema** (`lib/json_schemas/mlx42_block_code_data.json`):
```json
{
  "properties": {
    "compilation_status": { 
      "type": "string", 
      "enum": ["pending", "compiling", "compiled", "failed"] 
    },
    "compiler_version": { "type": "string" },
    "optimization_level": { 
      "type": "string", 
      "enum": ["O0", "O1", "O2", "O3", "Os"],
      "default": "O2"
    },
    "mlx42_version": { "type": "string" },
    "wasm_size": { "type": "integer" },
    "compilation_time": { "type": "number" },
    "canvas_config": {
      "type": "object",
      "properties": {
        "width": { "type": "integer" },
        "height": { "type": "integer" }
      }
    }
  }
}
```

---

## User Roles & Permissions

### Role System

Users have an array of roles: `roles: ["author_editor", "moderator", ...]`

**Available Roles**:
1. **author_editor** - Full document CRUD
2. **moderator** - Comment management
3. **code_reviewer** - MLX42Document review/approval (can modify)
4. **42user** - Create MLX42Documents (requires 42API authentication)

**Admin Flag**: `is_admin: true` bypasses all restrictions

### Authorization (Pundit Policies)

#### DocumentPolicy
```ruby
show?    → published OR owner OR admin
create?  → author_editor OR admin
update?  → owner OR admin OR (code_reviewer AND MLX42Document)
destroy? → owner OR admin
publish? → owner OR admin
```

#### MLX42DocumentPolicy (extends DocumentPolicy)
```ruby
create?  → (42user OR admin) AND has author_editor role
update?  → code_reviewer OR owner OR admin
review?  → code_reviewer OR admin
approve? → code_reviewer OR admin
reject?  → code_reviewer OR admin
```

#### CommentPolicy
```ruby
destroy? → moderator OR admin
flag?    → moderator OR admin
```

---

## Gems & Dependencies

### Core Rails
- **Ruby on Rails** 8.1.1
- **PostgreSQL** with extensions: `pg_trgm`, `unaccent`
- **TailwindCSS** for styling

### Authentication & Authorization
- **devise** - Authentication (without registration/recovery)
- **pundit** - Policy-based authorization

### Hierarchy & Organization
- **ancestry** - Tree structure for Documents and Blocks
- **acts_as_list** - Ordering blocks within documents
- **acts-as-taggable-on** - Tagging system for documents
- **friendly_id** - URL-friendly slugs

### Search & Data
- **pg_search** - Full-text search with PostgreSQL tsvector
- **json-schema** - Validate JSONB fields against schemas

### File Storage
- **Active Storage** (built-in) - All file content
- **image_processing** - Image transformations

### Testing
- **rspec-rails** - Testing framework
- **factory_bot_rails** - Test data factories
- **faker** - Generate fake data
- **shoulda-matchers** - RSpec matchers
- **database_cleaner-active_record** - Clean test database
- **simplecov** - Code coverage

---

## Model Methods Reference

### Ancestry Methods (Documents & Blocks)

```ruby
doc.parent              # Parent document
doc.children            # Direct children
doc.ancestors           # All ancestors (path to root)
doc.descendants         # All descendants
doc.siblings            # Siblings at same level
doc.subtree             # Self + all descendants
doc.path                # Array from root to self [root, parent, self]
doc.depth               # 0 = root, 1 = child, 2 = grandchild, etc.
doc.root?               # Is this a root node?
doc.leaf?               # Is this a leaf node (no children)?
doc.has_children?       # Boolean
doc.child_ids           # Array of child IDs
```

### Document Methods

```ruby
doc.publish!            # Set published=true, published_at=now
doc.unpublish!          # Set published=false, published_at=nil
doc.can_add_child?      # Check if under MAX_CHILDREN limit (42)
doc.full_path           # "/Projects/Web App/Backend API"
```

### DocumentBlock Methods (acts_as_list)

```ruby
db.move_to_top
db.move_to_bottom
db.move_higher
db.move_lower
db.insert_at(position)
db.first?
db.last?
```

### User Role Methods

```ruby
user.has_role?("author_editor")      # Boolean
user.add_role("moderator")           # Add role
user.remove_role("code_reviewer")    # Remove role
user.author_editor?                  # Helper
user.moderator?                      # Helper
user.code_reviewer?                  # Helper
user.forty_two_user?                 # Helper
```

---

## Testing Strategy

### Factory Patterns

```ruby
# User with roles
create(:user, :author_editor)
create(:user, :admin)

# Documents with hierarchy
root = create(:page_document)
child = create(:page_document, parent: root)
doc_with_children = create(:page_document, :with_children, children_count: 5)

# Published documents
create(:post_document, :published)

# MLX42 documents (creates 42user automatically)
create(:mlx42_document)

# Blocks
create(:markdown_block)
create(:runnable_code_block)  # Creates WASM language if needed

# Document-Block composition
create(:document_block, document: doc, block: block, position: 1)
```

### Coverage Goals
- Models: 100% (all validations, associations, methods)
- Policies: 100% (all authorization scenarios)
- Controllers: 90%+ (happy paths + error handling)

---

## Frontend Architecture (Future)

### Document Navigation
- Tree view showing document hierarchy
- Breadcrumb navigation
- User can create/organize directories
- Click to "open" and view document content

### Document Display
- Blocks displayed in order (by position)
- Each block renders according to type
- Users CANNOT reorganize block hierarchy (system-managed)

### MLX42 Documents
- Strict layout templates
- Users edit through forms (not direct block manipulation)
- Code reviewer interface for approval workflow

---

## Important Development Notes

### JSONB Validation
- Always create JSON schema file in `lib/json_schemas/`
- Use `JsonSchemaValidatable` concern
- Document schema in this file

### File Handling
- NEVER store file content in database
- ALWAYS use Active Storage
- Virtual paths generated from ancestry
- JSONB stores metadata only

### Migrations
- PostgreSQL extensions MUST be enabled first
- Polymorphic associations: use `index: false` to avoid duplicate indexes
- Ancestry columns: `t.string :ancestry, collation: 'C'`
- Virtual columns for tsvector: `as: "to_tsvector('english', coalesce(search_text, ''))"`

### Common Pitfalls
- ❌ Don't put file paths in JSONB
- ❌ Don't create DirectoryDocument class
- ❌ Don't let users modify block hierarchy
- ✅ Use Active Storage for files
- ✅ Use ancestry for hierarchy
- ✅ JSONB for metadata only

---

## Workflow Best Practices

### Testing First
- Write RSpec tests for all models
- Use factories, not fixtures
- Test ancestry relationships
- Test JSON schema validation
- Run SimpleCov for coverage

### Git Commits
- Only commit when explicitly asked
- Follow conventional commits format
- Include coverage reports in PR descriptions

### Code Quality
- Run bundle exec rubocop before committing
- Ensure all tests pass
- Maintain 90%+ coverage
- Document complex JSONB schemas

---

## Next Development Phases

1. **Controllers & Routes** - RESTful API for documents/blocks
2. **Views & Frontend** - TailwindCSS UI implementation
3. **42API Integration** - OAuth authentication for 42users
4. **MLX42 Compilation Pipeline** - Emscripten integration
5. **WASM Runtime** - Browser-based code execution
6. **Admin Panel** - Content management interface

---

## Conclusion

This architecture provides:
- ✅ **Flexible hierarchy** via Ancestry
- ✅ **Proper file storage** via Active Storage  
- ✅ **Clean data separation** (hierarchy ≠ files ≠ metadata)
- ✅ **Type safety** via JSON Schema validation
- ✅ **Performance** via PostgreSQL full-text search
- ✅ **Security** via Pundit policies
- ✅ **Testability** via RSpec + FactoryBot
- ✅ **Maintainability** via clear separation of concerns

The system is production-ready for further development.
