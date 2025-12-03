class FileCollectionBlock < DirectoryBlock
  # FileCollectionBlock is a DirectoryBlock that can detect and support generic files
  # Files might have a rendering form or just offer download
  # Data structure: { name: "collection_name", allowed_types: ["pdf", "txt", "zip"] }

  def extract_searchable_content
    [data["name"], data["description"]].compact.join(" ")
  end
end
