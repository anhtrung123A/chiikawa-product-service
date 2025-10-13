class ProductPublisher
  EXCHANGE_NAME = "product.events"

  def self.publish_product_event(product, event)
    exchange = $channel.fanout(EXCHANGE_NAME)
    payload = {
        id: product.id,
        price: product.price,
        name: product.name,
        images: [product.images&.first].compact, # keep only the first image
        categories: product.categories.map { |c| { name: c.name, slug: c.slug } },
        characters: product.characters.map { |ch| { name: ch.name, slug: ch.slug }},
        status: product.status,
        created_at: product.created_at,
        event: event
    }.to_json    
    exchange.publish(payload)
    Rails.logger.info("Published product event: #{payload}")
  end
end