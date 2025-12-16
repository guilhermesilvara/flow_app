require 'rails_helper'

RSpec.describe "Users::Registrations", type: :request do
  describe "POST /users" do
    let(:valid_attributes) { { email: 'newuser@example.com', password: 'password', password_confirmation: 'password' } }

    it "creates a new user" do
      expect {
        post user_registration_path, params: { user: valid_attributes }.to_json, headers: { 'Content-Type' => 'application/json' }
      }.to change(User, :count).by(1)
      expect(response).to have_http_status(200)
      expect(response.headers['Authorization']).to be_present
    end

    it "fails with invalid params" do
      post user_registration_path, params: { user: { email: '' } }.to_json, headers: { 'Content-Type' => 'application/json' }
      expect(response).to have_http_status(422)
    end
  end
end
