class Api::V1::ProductsController < ApplicationController
  before_action :set_product, only: [:show, :update, :destroy]

  # GET /products
  def index
    products = Product.all
    render json: products
  end

  # GET /products/:id
  def show
    render json: @product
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
        :url, :id, :price, :name, :description, :vendor,
        variants: [:id, :name, :img],
        images: [],
        categories: [:name, :slug],
        characters: [:name, :slug]
      ).to_h

      # Find or create product by id
      product = Product.find_or_initialize_by(product_id: safe_p["id"])

      # Update all attributes safely
      product.update!(
        url: safe_p["url"],
        variants: safe_p["variants"],
        price: safe_p["price"],
        name: safe_p["name"],
        description: safe_p["description"],
        images: safe_p["images"],
        categories: safe_p["categories"],
        characters: safe_p["characters"],
        vendor: safe_p["vendor"]
      )

      created << product
    end

    render json: { imported: created.count, products: created }, status: :ok
  end

  def search
    slug = params[:slug]
    name = params[:name]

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

    render json: products
  end
  
  private

  def set_product
    @product = Product.find(params[:id])
  rescue Mongoid::Errors::DocumentNotFound
    render json: { error: "Product not found" }, status: :not_found
  end

  def product_params
    params.require(:product).permit(
      :url, :product_id, :price, :name, :description, :vendor,
      variants: [:id, :name, :img],
      images: [],
      categories: [:name, :slug],
      characters: [:name, :slug]
    )
  end
end
