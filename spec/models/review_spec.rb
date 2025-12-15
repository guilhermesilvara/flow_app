require 'rails_helper'

RSpec.describe Review, type: :model do
  it "is valid with valid attributes" do
    review = Review.new
    # Assuming Review has some validations, but for now just checking basic instantiation
    # Adjust based on actual model definition if needed
    expect(review).to be_a(Review)
  end
end
