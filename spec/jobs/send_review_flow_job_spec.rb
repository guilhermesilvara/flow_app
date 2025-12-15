require 'rails_helper'

RSpec.describe SendReviewFlowJob, type: :job do
  let(:customer_phone) { "5511999999999" }
  let(:product_name) { "Produto Teste" }
  let(:flow_id) { "123456" }
  let(:token) { "test_token" }
  let(:phone_id) { "test_phone_id" }

  before do
    allow(ENV).to receive(:[]).and_call_original
    allow(ENV).to receive(:[]).with("WHATSAPP_ACCESS_TOKEN").and_return(token)
    allow(ENV).to receive(:[]).with("WHATSAPP_PHONE_NUMBER_ID").and_return(phone_id)
  end

  it "sends a message via WhatsApp API" do
    response_double = instance_double(Faraday::Response, success?: true, status: 200, body: "{}")
    allow(Faraday).to receive(:post).and_return(response_double)

    SendReviewFlowJob.perform_now(customer_phone, product_name, flow_id)

    expect(Faraday).to have_received(:post).with(
      "https://graph.facebook.com/v22.0/#{phone_id}/messages",
      anything,
      hash_including("Authorization" => "Bearer #{token}")
    )
  end

  it "raises an error if API call fails" do
    response_double = instance_double(Faraday::Response, success?: false, status: 400, body: "Error")
    allow(Faraday).to receive(:post).and_return(response_double)
    allow(Rails.logger).to receive(:error)

    expect {
      SendReviewFlowJob.perform_now(customer_phone, product_name, flow_id)
    }.to raise_error(RuntimeError, "WhatsApp API failed to send message.")
  end

  it "raises an error if ENV vars are missing" do
    allow(ENV).to receive(:[]).with("WHATSAPP_ACCESS_TOKEN").and_return(nil)
    expect {
      SendReviewFlowJob.perform_now(customer_phone, product_name, flow_id)
    }.to raise_error(RuntimeError, "WHATSAPP_ACCESS_TOKEN environment variable not set")
  end
end
