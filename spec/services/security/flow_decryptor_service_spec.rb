require 'rails_helper'

RSpec.describe Security::FlowDecryptorService do
  # Mocking encrypted data structure
  let(:encrypted_flow_data) { "encrypted_data" }
  let(:encrypted_aes_key) { "encrypted_key" }
  let(:initial_vector) { "iv" }
  
  before do
    allow(File).to receive(:read).and_return("private_key")
    allow(ENV).to receive(:fetch).and_return("private.pem")
    allow(OpenSSL::PKey::RSA).to receive(:new).and_return(instance_double(OpenSSL::PKey::RSA, private_decrypt: 'decrypted'))
  end

  describe '#call' do
    it 'decrypts successfully with valid keys' do
      # This is hard to test without real keys, so we mock the OpenSSL chain
      allow(File).to receive(:read).and_return("private_key_content")
      allow(ENV).to receive(:fetch).and_return("private.pem")

      # Mock RSA
      mock_pkey = instance_double(OpenSSL::PKey::RSA)
      allow(OpenSSL::PKey::RSA).to receive(:new).and_return(mock_pkey)
      allow(mock_pkey).to receive(:private_decrypt).and_return("decrypted_aes_key")

      # Mock Cipher
      mock_cipher = instance_double(OpenSSL::Cipher)
      allow(OpenSSL::Cipher).to receive(:new).and_return(mock_cipher)
      allow(mock_cipher).to receive(:decrypt)
      allow(mock_cipher).to receive(:key=)
      allow(mock_cipher).to receive(:iv=)
      allow(mock_cipher).to receive(:auth_tag=)
      allow(mock_cipher).to receive(:update).and_return('{"flow_token":"xyz","rating":5}')
      allow(mock_cipher).to receive(:final).and_return('')

      service = described_class.new(
        encrypted_flow_data: Base64.encode64("encrypted_payload_bytes_plus_tag"),
        encrypted_aes_key: Base64.encode64("encrypted_aes_key_bytes"),
        initial_vector: Base64.encode64("iv_bytes")
      )

      result = service.call
      expect(result).to eq({ "flow_token" => "xyz", "rating" => 5 })
    end

    it 'handles errors gracefully during initialization' do
      allow(File).to receive(:read).and_return("key")
      allow(OpenSSL::PKey::RSA).to receive(:new).and_raise(StandardError.new("Key error"))
      
      expect {
        described_class.new(
          encrypted_flow_data: "bad",
          encrypted_aes_key: "bad",
          initial_vector: "bad"
        )
      }.to raise_error(StandardError, "Key error")
    end
  end
end
