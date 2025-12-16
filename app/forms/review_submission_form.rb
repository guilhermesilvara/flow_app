class ReviewSubmissionForm
  include ActiveModel::Model

  attr_accessor :customer_id, :store_id, :product_id, :rating, :qualitative_feedback, :flow_token

  validates :customer_id, :store_id, :rating, presence: true
  validates :rating, inclusion: { in: 1..5 }

  def submit
    return false unless valid?

    ActiveRecord::Base.transaction do
      session = FlowSession.find_by(flow_token: flow_token) if flow_token.present?

      review = Review.create!(
        customer_id: customer_id,
        store_id: store_id,
        product_id: product_id,
        rating: rating,
        qualitative_feedback: qualitative_feedback,
        flow_session: session
      )

      session&.update!(status: "product_complete") if session&.status == "pending"

      true
    end
  rescue ActiveRecord::RecordInvalid
    false
  end
end
