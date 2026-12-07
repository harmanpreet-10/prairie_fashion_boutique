class Province < ApplicationRecord
  has_many :customers, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true

  validates :code, presence: true,
                   uniqueness: true,
                   format: { with: /\A[A-Z]{2}\z/ }

  def self.ransackable_attributes(auth_object = nil)
    %w[id name code created_at updated_at]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[customers]
  end
end