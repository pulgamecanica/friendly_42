class ImageBlock < FileBlock
  # Abstract block - ImageBlock inherits from FileBlock
  # Stores actual image via Active Storage (inherited has_one_attached :file)
  # Data jsonb stores metadata: { alt_text: "...", caption: "...", width: 800, height: 600, processing_status: "complete" }
  # Parent directory should be the images/ directory of the document

  ALLOWED_CONTENT_TYPES = %w[image/jpeg image/png image/gif image/webp].freeze

  validate :image_must_be_attached, on: :update
  validate :image_content_type_valid, on: :update
  validate :image_size_valid, on: :update

  def image_must_be_attached
    errors.add(:file, "must be attached") unless file.attached?
  end

  def image_content_type_valid
    return unless file.attached?
    unless ALLOWED_CONTENT_TYPES.include?(file.content_type)
      errors.add(:file, "must be an image (JPEG, PNG, GIF, or WebP)")
    end
  end

  def image_size_valid
    return unless file.attached?
    if file.byte_size > 10.megabytes
      errors.add(:file, "size must be less than 10MB")
    end
  end

  # Image variant processing (requires image_processing gem in production)
  def thumbnail(size: "200x200")
    return unless file.attached?

    file.variant(resize_to_limit: size.split("x").map(&:to_i))
  end

  def alt_text
    data["alt_text"] || filename
  end

  def caption
    data["caption"]
  end

  def dimensions
    {
      width: data["width"],
      height: data["height"]
    }
  end

  private

  def extract_searchable_content
    [alt_text, caption, filename].compact.join(" ")
  end
end
