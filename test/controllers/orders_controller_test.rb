require "test_helper"

class OrdersControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @customer = customers(:one)
    sign_in @customer
  end

  test "should redirect to cart when checkout is empty" do
    get new_order_url
    assert_redirected_to cart_path
  end

  test "should get show" do
    order = orders(:one)
    order.update!(customer: @customer)

    get order_url(order)
    assert_response :success
  end

  test "should get customer order history" do
    get orders_url
    assert_response :success
  end

  test "guest must sign in before checkout" do
    sign_out @customer

    get new_order_url
    assert_redirected_to new_customer_session_path
  end

  test "customer cannot access another customer's order" do
    order = orders(:one)
    order.update!(customer: customers(:two))

    get order_url(order)
    assert_response :not_found
  end
end