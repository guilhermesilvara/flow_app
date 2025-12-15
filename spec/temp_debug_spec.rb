require 'rails_helper'

RSpec.describe "Debug Factory", type: :model do
  it "creates a conversation" do
    c = create(:conversation)
    expect(c).to be_persisted
    puts "Conversation created: #{c.id}"
  end
end
