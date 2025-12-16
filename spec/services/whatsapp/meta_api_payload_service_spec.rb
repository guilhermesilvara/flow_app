require 'rails_helper'

RSpec.describe Whatsapp::MetaApiPayloadService do
  let(:customer_name) { "Guilherme" }
  let(:store_name) { "Loja Teste" }
  let(:order_number) { "12345" }
  let(:delivery_info) { "Entregue em SP" }
  let(:flow_token) { "token-xyz" }

  describe '#call' do
    it 'returns the correctly structured payload' do
      service = described_class.new(
        customer_name: customer_name,
        store_name: store_name,
        order_number: order_number,
        delivery_info: delivery_info,
        flow_token: flow_token
      )

      payload = service.call

      expect(payload[:type]).to eq("template")
      expect(payload[:template][:name]).to eq("product_review")
      expect(payload[:template][:language][:code]).to eq("pt_BR")
      
      # Verify positional parameters
      body_params = payload[:template][:components].find { |c| c[:type] == "body" }[:parameters]
      expect(body_params[0][:text]).to eq(customer_name)
      expect(body_params[1][:text]).to eq(store_name)
      expect(body_params[2][:text]).to eq(order_number)
      expect(body_params[3][:text]).to eq(delivery_info)

      # Verify Flow Button
      button = payload[:template][:components].find { |c| c[:type] == "button" }
      expect(button[:sub_type]).to eq("flow")
      expect(button[:parameters][0][:action][:flow_token]).to eq(flow_token)
    end
  end
end
