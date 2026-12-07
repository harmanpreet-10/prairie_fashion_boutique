class ApplicationController < ActionController::Base
  allow_browser versions: :modern

  stale_when_importmap_changes

  protected

  def after_sign_in_path_for(resource)
    if resource.is_a?(Customer) || resource_name_for_customer?
      root_path
    else
      super
    end
  end

  def after_sign_out_path_for(resource_or_scope)
    if resource_or_scope == :customer ||
       resource_or_scope.is_a?(Customer)
      root_path
    else
      super
    end
  end

  private

  def resource_name_for_customer?
    request.env["devise.mapping"]&.name == :customer
  end
end