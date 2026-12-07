module Customers
  class RegistrationsController < Devise::RegistrationsController
    helper Devise::Controllers::UrlHelpers

    def new
      build_resource
      yield resource if block_given?
      render "customers/registrations/new"
    end
  end
end