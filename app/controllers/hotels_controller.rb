class HotelsController < ApplicationController
  before_action :set_hotel, only: %i[show edit update destroy]

  def index
    @hotels = Hotel.by_name
  end

  def show
    @recent_invoices = @hotel.invoices.recent.includes(:supplier).limit(10)
    @outstanding_cents = @hotel.outstanding_balance_cents.to_i
  end

  def new
    @hotel = Hotel.new
  end

  def create
    @hotel = Hotel.new(hotel_params)
    if @hotel.save
      redirect_to @hotel, notice: "Hotel created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @hotel.update(hotel_params)
      redirect_to @hotel, notice: "Hotel updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @hotel.destroy
      redirect_to hotels_path, notice: "Hotel deleted."
    else
      redirect_to @hotel, alert: @hotel.errors.full_messages.to_sentence
    end
  end

  private

  def set_hotel
    @hotel = Hotel.find(params[:id])
  end

  def hotel_params
    params.expect(hotel: %i[name code city country timezone])
  end
end
