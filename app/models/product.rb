class Product
  include Mongoid::Document
  include Mongoid::Timestamps
  # Fields
  field :url, type: String
  field :price, type: Float
  field :name, type: String
  field :description, type: String
  field :images, type: Array
  field :vendor, type: String
  field :status, type: String, default: "available"

  # Embedded documents
  embeds_many :variants
  embeds_many :categories
  embeds_many :characters

  # Indexes
  index({ "characters.slug": 1 })
  index({ "categories.slug": 1 })
  index({ status: 1 })

  # Callbacks
  after_create -> { publish_product("created") }
  after_update -> { publish_product("updated") }
  after_destroy -> { publish_product("deleted") }

  # Methods
  def publish_product(event)
    ProductPublisher.publish_product_event(self, event)
  end

  # Optional: enum-like helpers
  STATUSES = %w[available sold_out discontinued]

  def available!
    update(status: "available")
  end

  def sold_out!
    update(status: "sold_out")
  end

  def discontinued!
    update(status: "discontinued")
  end

  def available?
    status == "available"
  end

  def sold_out?
    status == "sold_out"
  end

  def discontinued?
    status == "discontinued"
  end
end
