class Customer < ApplicationRecord
  devise :database_authenticatable,
         :registerable,
         :recoverable,
         :rememberable,
         :validatable

  belongs_to :province, optional: true

  has_many :orders, dependent: :restrict_with_error

  validates :name, length: { maximum: 100 },
                   allow_blank: true

  validates :shipping_address,
            length: { maximum: 500 },
            allow_blank: true

  def self.ransackable_attributes(auth_object = nil)
    %w[id name email shipping_address province_id created_at updated_at]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[province orders]
  end
end