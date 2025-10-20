class Api::V1::ProductsController < ApplicationController
  before_action :set_product, only: [ :show, :update, :destroy ]

  # GET /products
  def index
    products = Product.all
    render json: products
  end

  # GET /products/:id
  def show
    render json: @product.as_json.merge(
      recommendations: recommended_products(@product)
    )
  end

  # POST /products
  def create
    product = Product.new(product_params)
    if product.save
      render json: product, status: :created
    else
      render json: { errors: product.errors }, status: :unprocessable_entity
    end
  end

  # PUT /products/:id
  def update
    if @product.update(product_params)
      render json: @product
    else
      render json: { errors: @product.errors }, status: :unprocessable_entity
    end
  end

  # DELETE /products/:id
  def destroy
    @product.destroy
    head :no_content
  end

  # POST /products/import
  def import
    products = params[:products] || []
    created = []

    products.each do |p|
      # Convert ActionController::Parameters → Hash
      safe_p = p.permit(
        :id, :price, :name, :description, :vendor, :status,
        variants: [ :id, :name, :img ],
        images: [],
        categories: [ :name, :slug ],
        characters: [ :name, :slug ]
      ).to_h

      # Find or create product by id
      product = Product.find_or_initialize_by(id: safe_p["id"])

      # Update all attributes safely
      product.update!(
        variants: safe_p["variants"],
        price: safe_p["price"],
        name: safe_p["name"],
        status: safe_p["status"],
        description: safe_p["description"],
        images: safe_p["images"],
        categories: safe_p["categories"],
        characters: safe_p["characters"],
        vendor: safe_p["vendor"]
      )

      created << product
    end

    render json: { imported: created.count }, status: :ok
  end

  def search
    slug = params[:slug]
    name = params[:name]
    page = params[:page] || 1
    per_page = params[:per_page] || 24

    products = Product.all

    if slug.present?
      products = products.or(
        { "categories.slug" => slug },
        { "characters.slug" => slug }
      )
    end

    if name.present?
      products = products.where(name: /#{Regexp.escape(name)}/i)
    end

    products = products.page(page).per(per_page)

    render json: {
      page: products.current_page,
      total: products.total_count,
      limit: per_page,
      results: products
    }
  end

  private

  def set_product
    @product = Product.find(params[:id])
  rescue Mongoid::Errors::DocumentNotFound
    render json: { error: "Product not found" }, status: :not_found
  end

  def product_params
    params.require(:product).permit(
      :id, :price, :name, :description, :vendor, :status,
      variants: [ :id, :name, :img ],
      images: [],
      categories: [ :name, :slug ],
      characters: [ :name, :slug ]
    )
  end

  def recommended_products(product, limit: 5)
    # Collect slugs
    character_slugs = product.characters.map { |c| c["slug"] }
    category_slugs  = product.categories.map { |c| c["slug"] }

    # Find products sharing at least one character or category, exclude current product
    candidates = Product.or(
      { "characters.slug" => { "$in" => character_slugs } },
      { "categories.slug"  => { "$in" => category_slugs } }
    ).where(:id.ne => product.id)

    # Pick random `limit` products
    candidates.to_a.sample(limit).map do |p|
      {
        id: p.id.to_s,
        name: p.name,
        price: p.price,
        image: p.images&.first
      }
    end
  end
end
