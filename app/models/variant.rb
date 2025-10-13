class Variant
  include Mongoid::Document

  field :name, type: String
  field :img, type: String

  embedded_in :product
end
