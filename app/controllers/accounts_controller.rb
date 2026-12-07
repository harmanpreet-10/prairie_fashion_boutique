class AccountsController < ApplicationController
  before_action :authenticate_customer!

  def show
    @customer = current_customer
    @provinces = Province.order(:name)
  end

  def update
    @customer = current_customer
    @provinces = Province.order(:name)

    @customer.assign_attributes(account_params)

    valid = @customer.valid?

    if @customer.name.blank?
      @customer.errors.add(:name, "can't be blank")
    end

    if @customer.shipping_address.blank?
      @customer.errors.add(:shipping_address, "can't be blank")
    end

    if @customer.province.blank?
      @customer.errors.add(:province, "must be selected")
    end

    if valid && @customer.errors.empty? && @customer.save
      redirect_to account_path,
                  notice: "Your shipping information was saved successfully.",
                  status: :see_other
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def account_params
    params.require(:customer).permit(
      :name,
      :shipping_address,
      :province_id
    )
  end
end