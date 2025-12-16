require "openssl"
require "base64"
require "json"

module Security
  class FlowDecryptorService
    def initialize(encrypted_flow_data:, encrypted_aes_key:, initial_vector:)
      @encrypted_flow_data = encrypted_flow_data
      @encrypted_aes_key = encrypted_aes_key
      @initial_vector = initial_vector
      @private_key = OpenSSL::PKey::RSA.new(File.read(ENV.fetch("FLOW_PRIVATE_KEY_PATH", "private.pem")))
    end

    def call
      # 1. Decrypt AES Key using Private Key
      decoded_aes_key = Base64.decode64(@encrypted_aes_key)
      decrypted_aes_key = @private_key.private_decrypt(decoded_aes_key, OpenSSL::PKey::RSA::PKCS1_OAEP_PADDING)

      # 2. Decrypt Payload using AES-GCM
      decoded_flow_data = Base64.decode64(@encrypted_flow_data)
      decoded_iv = Base64.decode64(@initial_vector)

      msg_len = decoded_flow_data.length - 16 # Tag is last 16 bytes
      ciphertext = decoded_flow_data[0...msg_len]
      auth_tag = decoded_flow_data[msg_len..-1]

      cipher = OpenSSL::Cipher.new("aes-128-gcm")
      cipher.decrypt
      cipher.key = decrypted_aes_key
      cipher.iv = decoded_iv
      cipher.auth_tag = auth_tag
      # No auth_data defaults usually in simple flow implementation unless specified by Meta docs update

      decrypted_json = cipher.update(ciphertext) + cipher.final
      JSON.parse(decrypted_json)
    rescue StandardError => e
      Rails.logger.error("Flow Decryption Error: #{e.message}")
      nil
    end
  end
end
