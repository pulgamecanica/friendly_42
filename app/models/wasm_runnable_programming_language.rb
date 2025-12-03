class WasmRunnableProgrammingLanguage < ApplicationRecord
  validates :name, presence: true, uniqueness: { scope: :version }
  validates :version, presence: true
  validates :wasm_module, presence: true

  scope :enabled, -> { where(enabled: true) }
  scope :disabled, -> { where(enabled: false) }

  def full_name
    "#{name} #{version}"
  end
end
