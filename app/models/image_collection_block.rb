class ImageCollectionBlock < Block
  # ImageCollectionBlock hosts a DirectoryBlock child (via ancestry) which can only hold ImageBlock children
  # Enables organizing/managing collections of images
  # Directory path: images/collection_<id>/

  after_create :create_collection_directory

  def collection_directory
    children.find_by(type: 'DirectoryBlock')
  end

  private

  def create_collection_directory
    return if collection_directory.present?

    DirectoryBlock.create!(
      parent: self,
      data: {
        name: "collection_#{id}",
        description: "Image collection directory for block #{id}"
      },
      creatable: false
    )
  end

  def extract_searchable_content
    data["title"] || data["description"] || ""
  end
end
