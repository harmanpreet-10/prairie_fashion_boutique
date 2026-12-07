# frozen_string_literal: true

Devise.setup do |config|
  # Mailer configuration
  config.mailer_sender = 'please-change-me-at-config-initializers-devise@example.com'

  # Active Record configuration
  require 'devise/orm/active_record'

  # Authentication configuration
  config.case_insensitive_keys = [:email]
  config.strip_whitespace_keys = [:email]
  config.skip_session_storage = [:http_auth]

  # Secure password hashing
  config.stretches = Rails.env.test? ? 1 : 12

  # Account confirmation
  config.reconfirmable = true

  # Remember me configuration
  config.expire_all_remember_me_on_sign_out = true

  # Password and email validation
  config.password_length = 6..128
  config.email_regexp = /\A[^@\s]+@[^@\s]+\z/

  # Password recovery
  config.reset_password_within = 6.hours

  # Separate authentication views
  config.scoped_views = true

  # Keep customer and administrator sessions separate
  config.sign_out_all_scopes = false

  # Logout configuration
  config.sign_out_via = :delete

  # Hotwire and Turbo configuration
  config.responder.error_status = :unprocessable_content
  config.responder.redirect_status = :see_other
end