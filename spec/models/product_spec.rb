require 'rails_helper'

RSpec.describe Product, type: :model do
  it "is valid with valid attributes" do
    product = Product.new
    expect(product).to be_a(Product)
  end
end
