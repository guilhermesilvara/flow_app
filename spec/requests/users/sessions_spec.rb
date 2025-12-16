require 'rails_helper'

RSpec.describe "Users::Sessions", type: :request do
  let(:user) { create(:user) }

  describe "POST /users/sign_in" do
    it "logs in successfully" do
      post user_session_path, params: { user: { email: user.email, password: user.password } }.to_json, headers: { 'Content-Type' => 'application/json' }
      expect(response).to have_http_status(200)
      expect(response.headers['Authorization']).to be_present
    end

    it "fails with invalid credentials" do
      post user_session_path, params: { user: { email: user.email, password: 'wrongpassword' } }.to_json, headers: { 'Content-Type' => 'application/json' }
      expect(response).to have_http_status(401)
    end
  end

  describe "DELETE /users/sign_out" do
    it "logs out successfully" do
      auth_headers = Devise::JWT::TestHelpers.auth_headers({ 'Accept' => 'application/json' }, user)
      delete destroy_user_session_path, headers: auth_headers
      expect(response).to have_http_status(200)
    end
  end
end
