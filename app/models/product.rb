class Product
  include Mongoid::Document
  include Mongoid::Timestamps

  field :url, type: String
  field :price, type: Float
  field :name, type: String
  field :description, type: String
  field :images, type: Array
  field :vendor, type: String

  # Embedded documents
  embeds_many :variants
  embeds_many :categories
  embeds_many :characters

  # Indexes
  index({ "characters.slug": 1 })
  index({ "categories.slug": 1 })

  after_create -> { publish_product("created") }

  def publish_product(event)
    ProductPublisher.publish_product_event(self, event)
  end
end
