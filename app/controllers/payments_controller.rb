class PaymentsController < ApplicationController
  DEFAULT_PAYMENT_METHOD = "ach".freeze

  before_action :set_invoice

  def index
    @payments = @invoice.payments.order(paid_at: :desc)
  end

  def new
    @payment = @invoice.payments.build(
      amount_cents: @invoice.balance_cents,
      paid_at: Time.current,
      payment_method: DEFAULT_PAYMENT_METHOD
    )
  end

  def create
    @payment = @invoice.payments.build(payment_params)
    if @payment.save
      redirect_to @invoice, notice: "Payment recorded."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_invoice
    @invoice = Invoice.find(params[:invoice_id])
  end

  def payment_params
    params.expect(payment: %i[amount_cents paid_at payment_method reference])
  end
end
