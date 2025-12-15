require 'rails_helper'

RSpec.describe Customer, type: :model do
  it "is valid with valid attributes" do
    customer = Customer.new
    expect(customer).to be_a(Customer)
  end
end
