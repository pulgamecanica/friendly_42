### **FriendlyBlog Development - Project Setup Instructions**

#### **Project Overview**

This project is a web application built with **Ruby on Rails** (latest version), using **PostgreSQL** as the database and **TailwindCSS** for styling. The main features of the application revolve around document management, user roles, and interaction with different types of blocks (e.g., Markdown, Images, Runnable Code).

---

#### **Key Entities and Relationships**

* **Users**:

  * A user can create, edit, and manage documents.
  * Users are assigned roles such as **Author/Editor**, **Moderator**, **Code Reviewer**, and **42User**.
  * Each user has a boolean field `is_admin?` to distinguish admins from regular users.
  * Users implement **Devise** for authentication, with tracking for sign-in information without registration or recoverable.

* **Documents**:

  * Documents have various types: `PageDocument`, `NoteDocument`, `PostDocument`, `MLX42Document`.
  * Documents are organized in directories, with a `root` directory as the starting point. A directory can have up to **42 children**.
  * Documents are associated with a `parent_directory`, and they are tagged and may have comments or likes anonymously.
  * **Data** (`data: jsonb`) is used for flexible document-specific attributes. Consider using a structured approach to validate JSON to avoid unstructured data (e.g., validation via schema or constraints).

* **Blocks**:

  * A **Block** can belong to one or more Documents, and each block type (e.g., **MarkdownBlock**, **ImageBlock**, **RunnableCodeBlock**) has a unique data structure.
  * Blocks have polymorphic types to support various content types (e.g., markdown, images, HTML, runnable code).
  * Blocks can have associated **likes** and **comments** (comments are stored anonymously).
  * The `data` field of each block is stored in **jsonb**, allowing flexibility for different block configurations (e.g., a MarkdownBlock might store programming languages or code snippets).

* **Roles**:
  * **Author/Editor**: Full document creation and editing rights (`/author/documents`).
  * **Moderator**: Access to comment management, including flagging or deleting comments.
  * **Code Reviewer**: Access to the `/code-reviews` interface for reviewing **GraphicalDocuments/MLX42Documents** of any users, and ability to approve or reject documents.
  * **42User**: Users authenticated via the **42API** have access to create **GraphicalDocuments/MLX42Documents** with specific creation methods (AI-assisted or manual).

---

#### **Database Model Details Hint**

For anyn jsonb type it's improtant to also define the schema and document it, as well as validate it, if possible with a library. As well as index it if relevan with GIN. 

1. **Documents Table**:

   * Fields:

     * `type:string`
     * `title:string`
     * `description:text`
     * `user_id:references` (author)
     * `published:boolean`
     * `published_at:datetime`
     * `parent_directory:references`
     * `data:jsonb`
     * `settings:jsonb`
     * `search_text:text`, `search_vector:tsvector`
     * `comments_count`, `likes_count`
     * Add necessary indexes for `slug` and `search_vector`.

2. **Blocks Table**:

   * Fields:
     * type:string: The type of the block (e.g., MarkdownBlock, ImageBlock, etc.).
     * data:jsonb: Stores block-specific data (e.g., content, configuration, etc.).
     * settings:jsonb: Stores configuration specific to the block type (optional, only if needed for customization).
     * creatable:boolean: Whether the block type is creatable by the user.
     * comments_count:integer: The number of comments associated with the block.
     * likes_count:integer: The number of likes associated with the block.
     * search_text:text: The plain-text searchable content from the block. This field will be indexed for fast full-text search.
     * Add necessary indexes.

---

#### **Block Types Overview**

Some blocks are "abstract" this means they don't allow the user to create them they also do not count for the block count, maybe we can have an extra method with returns the real block count. The abstract files are also never individually shown to the user in the edit, it makes no sense. And they should probably not be in the same hierarchy as the other blocks, since they usually "belong" (with the exception of the Directory Block "root" (/) of each project), but you can still logically get them this is just an abstraction to help us work easier. we could have document.blocks and document.abstract_blocks.

* **FileBlock** (Abstract)

  * The FileBlock is a specialized block designed to simulate the concept of a file attachment, which can be used to help other blocks, like RunnableCodeBlock, manage or run files. Essentially, an FileBlock doesn’t hold content directly but references files that other blocks need to use (e.g., for code execution, file attachments, etc.). It allows you to handle file references in a structured way, especially when these files need to be associated with different types of blocks. If we unify the a "file" block it's easier to centralize how it should be handled.

  * The FileBlock doesn’t directly contain meaningful content, but provides a way for other blocks (such as RunnableCodeBlock, ImageBlock, FileCollectionBlock) to reference files. An attached file must have/respect a certain hierarchy, so we can also "virtaully" simulate a directory which can be for example /<document_name_normalized>/<block_type_block_id>/ and the block should support this data structure (jsonb)

  Relation to Other Blocks: It's a helper block, used by other blocks to "simulate" a file attachment, making it essential for the modularity of other blocks like RunnableCodeBlock, which requires files for code execution.

* **DirectoryBlock** (Abstract)
  * Is a FileBlock which can contain many FileBlock(s)
  * It has a name and usually that depends on who owns it
  * a document might need to have multiple directory blocks in order to support different kinds of blocks, but regardless we should follow rules. For example all ImageCollectionBlocks can ensure the existence of the documents DirectoryBlock (images/) and the ImageCollectionBlock will then create it's personal directory for storing it's images images/collection_<x>/

* **MarkdownBlock**:

  * Supports markdown text and stores embedded programming languages and code snippets in its `data` field.
  * Hosts one FileBlock which is defines the Markdown file.

* **ImageBlock**: (Abstract, it's a fileblock)

  * Stores an attached image and allows for customization via the `data` field.
  * Inherits FileBlock and adds image validation and image processing it; jpeg, png; etc; etc.
  * When creating an image, it's parent directory should be the images/ directory of the document.

* **ImageCollectionBlock**:

  * Hosts a **DirectoryBlock** which can only hold ImageBlock children and enables organizing/managing collections of images.

* **FileCollectionBlock**:

  * A **DirectoryBlock**. Can detect support generic files, the files might have a rendering form or just offer download.

* **RunnableCodeBlock**:

  * Supports execution of code within the browser using **WASM** and files stored in a **DirectoryBlock**. We need a `WASMRunnableProgrammingLanguages` model for tracking supported languages.

* **HTML Block**:

  * Allows embedding HTML.
  * Hosts a **FileBlock**

* **MLX42BlockCode**:

  * A specialized block for **C code** that will be transpiled to **WASM** using **MLX42** and **Emscripten**.
  * This block is part of the **MLX42Document** and enables integration with graphical rendering systems.
  * It hosts a **DirectoryBlock**

---

#### **Roles and Permissions**

* **Author/Editor**: Full access to create, edit, and delete documents. No restrictions on document types.

* **Moderator**: Can moderate comments, including flagging, deleting, or adding notes.

* **Code Reviewer**: Can access **GraphicalDocuments** and **MLX42Documents** waiting for review and approval. Review comments are stored with an author, and the code may undergo automated compilation and validation before approval. The code reviewer CAN modify the Document!

* **42User**: Special users authenticated via the **42API** who can create **GraphicalDocuments/MLX42Documents** under restricted conditions (AI-assisted or manual creation mode). Following strict layouts which restrict the block structure. For example the MLX42Documents should have by default a title, description; etc. And this will be used to update the layout blocks to "prefill" the templates. although the user does not literally modifies the blocks, since it must be compatible with different layouts.

---

#### **Claude Configuration for the Project**

1. **File References**:

   * Use the `@filepath` syntax for file references instead of `/file:filepath`.
   * File references are the preferred way to include content without duplicating it.

2. **Configuration Files**:

   * Before writing to `CLAUDE.md`, always check if it already exists to avoid overwriting user configurations.
   * Use file references for framework content and avoid appending to `CLAUDE.md`. Store framework-specific content in separate files (e.g., `.claude-on-rails/context.md`).

3. **Documentation**:

   * Use `> ` to prefix Claude prompts for clear distinction from shell commands.
   * Clearly specify where commands should be run (e.g., terminal vs. Claude prompt).

4. **Ruby Gem Best Practices**:

   * Keep development dependencies in `Gemfile`, not in the `.gemspec`.
   * Run `bundle exec rake` before committing to catch syntax/style issues.
   * For gem releases, use `bundle exec rake release`, then manually create a GitHub release with `gh release create`.

5. **Generator Best Practices**:

   * Ensure generators are idempotent: running them multiple times shouldn't duplicate files or content.
   * Provide clear next steps after generation and preview what will be created before running the generator.

6. **Testing**:

   * **RSpec** is the exclusive testing framework. Avoid using **Minitest** or other frameworks.
   * Ensure that any changes are tested with a real Rails project before releasing.
   * Always ensure a **clean build** before considering a release.

---

#### **Workflow Guidance**

* Perform multiple independent operations simultaneously to maximize efficiency.
* Avoid prematurely reporting the status of the project (e.g., "859 passing tests, 1 failing..."). Always address the final test before making any announcements.

---

#### **Release Guidance**

* **Releases**: Never announce a release unless all tests pass and there are no outstanding issues in the build.
* **Clean Build**: Ensure there are no failing tests before considering a release candidate.

---

#### **Conclusion**

This setup provides a structured and flexible foundation for developing and managing the **FriendlyBlog** web application. It prioritizes efficient collaboration, flexibility in managing documents and blocks, and a streamlined release process.
