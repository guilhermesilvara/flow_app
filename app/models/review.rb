class Review < ApplicationRecord
  belongs_to :customer
  belongs_to :product, optional: true
  belongs_to :store
  belongs_to :flow_session, optional: true

  validates :rating, presence: true, inclusion: { in: 1..5 }

  # Alias for qualitative_feedback to handle legacy or convenience access if needed,
  # but primary column is qualitative_feedback.
  # attribute :comment, :string # This might confuse if column is renamed, better just rely on new name.
end
