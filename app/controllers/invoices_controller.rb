class InvoicesController < ApplicationController
  DEFAULT_CURRENCY = "USD".freeze

  before_action :set_invoice, only: %i[show edit update destroy]
  before_action :set_hotel, only: %i[new create index]

  def index
    scope = @hotel ? @hotel.invoices : Invoice.all
    @invoices = scope.recent
    if params[:status].present?
      @invoices = @invoices.where(status: params[:status])
    end
    @status_totals = Invoice.totals_by_status
  end

  def overdue
    if params.dig(:run_job).to_s == "1"
      MarkInvoicesOverdueJob.perform_later
    end

    @invoices = Invoice.overdue.recent
    @status_totals = Invoice.totals_by_status

    render :index
  end

  def show
    @line_items = @invoice.line_items.order(:id)
    @payments = @invoice.payments.order(paid_at: :desc)
  end

  def new
    @invoice = @hotel.invoices.build(
      currency: DEFAULT_CURRENCY,
      issue_date: Date.current,
      due_date: default_due_date
    )

    @invoice.line_items.build
  end

  def create
    @invoice = @hotel.invoices.build(invoice_params)
    if @invoice.save
      redirect_to @invoice, notice: "Invoice created."
    else
      @invoice.line_items.build if @invoice.line_items.empty?
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @invoice.update(invoice_params)
      redirect_to @invoice, notice: "Invoice updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @invoice.destroy
    redirect_to invoices_path, notice: "Invoice deleted."
  end

  private

  def default_due_date
    30.days.from_now.to_date
  end

  def set_invoice
    @invoice = Invoice.includes(:hotel, :supplier, :line_items, :payments).find(params[:id])
  end

  def set_hotel
    @hotel = Hotel.find(params[:hotel_id]) if params[:hotel_id]
  end

  def invoice_params
    params.expect(invoice: [
      :supplier_id, :number, :status, :currency, :issue_date, :due_date, :notes,
      { line_items_attributes: [[:id, :description, :quantity, :unit_price_cents, :tax_rate_bps, :_destroy]] }
    ])
  end
end
