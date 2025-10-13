class Variant
  include Mongoid::Document

  field :variant_id, type: String
  field :name, type: String
  field :img, type: String

  embedded_in :product
end
