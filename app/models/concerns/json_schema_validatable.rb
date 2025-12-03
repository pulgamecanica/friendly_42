module JsonSchemaValidatable
  extend ActiveSupport::Concern

  class_methods do
    def validates_json_schema(attribute, schema_file:)
      validate do
        schema_path = Rails.root.join("lib", "json_schemas", schema_file)
        next unless File.exist?(schema_path)

        schema = JSON.parse(File.read(schema_path))
        data_value = send(attribute)

        next if data_value.blank?

        errors_list = JSON::Validator.fully_validate(schema, data_value)

        if errors_list.any?
          errors.add(attribute, "JSON schema validation failed: #{errors_list.join(', ')}")
        end
      end
    end
  end
end
