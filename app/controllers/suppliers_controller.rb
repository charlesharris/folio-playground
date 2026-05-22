class SuppliersController < ApplicationController
  before_action :set_supplier, only: %i[show edit update destroy]

  def index
#    @suppliers = Supplier.all.to_a.sort_by(&:name)
#    if params[:category].present?
#      @suppliers = @suppliers.select { |s| s.category == params[:category] }
#    end
#    @category_counts = Supplier.category_counts
    if params[:category].present?
      @suppliers = Supplier.in_category(params[:category]).order(:name)
    else
      @suppliers = Supplier.order(:name)
    end

    @category_counts = Supplier.category_counts
  end

  def show
    @invoices = @supplier.invoices.recent.includes(:hotel).limit(20)
  end

  def new
    @supplier = Supplier.new
  end

  def create
    @supplier = Supplier.new(supplier_params)
    if @supplier.save
      redirect_to @supplier, notice: "Supplier created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @supplier.update(supplier_params)
      redirect_to @supplier, notice: "Supplier updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @supplier.destroy
      redirect_to suppliers_path, notice: "Supplier deleted."
    else
      redirect_to @supplier, alert: @supplier.errors.full_messages.to_sentence
    end
  end

  private

  def set_supplier
    @supplier = Supplier.find(params[:id])
  end

  def supplier_params
    params.expect(supplier: %i[name tax_id email category active])
  end
end
