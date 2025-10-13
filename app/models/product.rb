class Product
  include Mongoid::Document
  include Mongoid::Timestamps

  field :url, type: String
  field :product_id, type: String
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
  index({ product_id: 1 }, unique: true)

  # ✅ This works out of the box
  after_create :publish_product

  def publish_product
    payload = {
      id: product_id,
      price: price,
      name: name,
      images: [images&.first].compact, # keep only the first image
      categories: categories.map { |c| { name: c.name, slug: c.slug } },
      characters: characters.map { |ch| { name: ch.name, slug: ch.slug } }
  }.to_json

    puts payload 
  end
end
