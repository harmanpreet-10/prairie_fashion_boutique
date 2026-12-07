module Customers
  class SessionsController < Devise::SessionsController
    helper Devise::Controllers::UrlHelpers

    def new
      self.resource = resource_class.new(sign_in_params)
      clean_up_passwords(resource)
      yield resource if block_given?
      render "customers/sessions/new"
    end
  end
end