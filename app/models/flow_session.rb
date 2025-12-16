class FlowSession < ApplicationRecord
  belongs_to :customer
  belongs_to :store
  belongs_to :product, optional: true
  has_one :review

  validates :flow_token, presence: true, uniqueness: true
  validates :step, presence: true
  validates :status, presence: true

  # Enum for status management could be useful, or simple string constants
  # Keeping it simple as strings for now based on requirement "Values: pending, ..."
  validates :status, inclusion: { in: %w[pending product_complete store_complete expired] }
end
