require "test_helper"
require "openssl"
require "base64"
require "json"

class Webhooks::MetaControllerTest < ActionDispatch::IntegrationTest
  setup do
    @private_key = OpenSSL::PKey::RSA.new(2048)
    @public_key = @private_key.public_key
    @app_secret = "test_secret"
    
    # Mock Credentials
    @mock_credentials = {
      whatsapp: {
        flow_private_key_pem: @private_key.to_pem,
        app_secret: @app_secret,
        verify_token: "test_verify_token"
      }
    }
    
    # Stub Rails.application.credentials.dig
    Rails.application.credentials.stubs(:dig).with(:whatsapp, :flow_private_key_pem).returns(@private_key.to_pem)
    Rails.application.credentials.stubs(:dig).with(:whatsapp, :app_secret).returns(@app_secret)
    Rails.application.credentials.stubs(:dig).with(:whatsapp, :verify_token).returns("test_verify_token")
  end

  teardown do
    # Mocha automatically verifies and unstubs
  end

  test "should verify signature and decrypt payload" do
    # 1. Prepare Data
    aes_key = OpenSSL::Random.random_bytes(16) # 128 bit
    iv = OpenSSL::Random.random_bytes(16) # 16 bytes (Meta uses 16, GCM default is 12)
    
    flow_data = {
      "flow_token" => "TEST_TOKEN",
      "action" => "ping"
    }.to_json

    # 2. Encrypt AES Key with Public Key (RSA-OAEP SHA-256 Manual)
    # Helper methods for OAEP
    def mgf1(seed, mask_len)
      t = ""
      counter = 0
      while t.bytesize < mask_len
        c = [counter].pack("N")
        t << OpenSSL::Digest::SHA256.digest(seed + c)
        counter += 1
      end
      t.byteslice(0, mask_len)
    end

    def xor_strings(s1, s2)
      s1.bytes.zip(s2.bytes).map { |a, b| a ^ b }.pack("C*")
    end

    def oaep_mgf1_sha256_pad(msg, key_bits)
      k = key_bits / 8
      h_len = 32
      m_len = msg.bytesize
      
      l_hash = OpenSSL::Digest::SHA256.digest("")
      ps = "\x00" * (k - m_len - 2 * h_len - 2)
      
      db = l_hash + ps + "\x01" + msg
      seed = OpenSSL::Random.random_bytes(h_len)
      
      db_mask = mgf1(seed, k - h_len - 1)
      masked_db = xor_strings(db, db_mask)
      
      seed_mask = mgf1(masked_db, h_len)
      masked_seed = xor_strings(seed, seed_mask)
      
      "\x00" + masked_seed + masked_db
    end

    padded_key = oaep_mgf1_sha256_pad(aes_key, 2048)
    encrypted_aes_key = @public_key.public_encrypt(padded_key, OpenSSL::PKey::RSA::NO_PADDING)
    encrypted_aes_key_b64 = Base64.strict_encode64(encrypted_aes_key)

    # 3. Encrypt Flow Data with AES-GCM
    cipher = OpenSSL::Cipher.new("aes-128-gcm")
    cipher.encrypt
    cipher.key = aes_key
    cipher.iv_len = iv.bytesize
    cipher.iv = iv
    cipher.auth_data = ""
    
    encrypted_data = cipher.update(flow_data) + cipher.final
    tag = cipher.auth_tag
    
    encrypted_flow_data_b64 = Base64.strict_encode64(encrypted_data + tag)
    initial_vector_b64 = Base64.strict_encode64(iv)

    payload_hash = {
      "encrypted_flow_data" => encrypted_flow_data_b64,
      "encrypted_aes_key" => encrypted_aes_key_b64,
      "initial_vector" => initial_vector_b64
    }
    payload_json = payload_hash.to_json

    # 4. Sign Payload
    digest = OpenSSL::Digest.new('sha256')
    signature = 'sha256=' + OpenSSL::HMAC.hexdigest(digest, @app_secret, payload_json)

    # 5. Send Request
    post webhooks_meta_receive_url, 
         params: payload_json, 
         headers: { "X-Hub-Signature-256" => signature, "Content-Type" => "application/json" }

    assert_response :success
    
    # 6. Verify Response
    response_body = response.body
    assert_not_empty response_body
    
    # Decrypt Response
    # Inverted IV
    inverted_iv = iv.bytes.map { |b| b ^ 0xFF }.pack('C*')
    
    decoded_response = Base64.strict_decode64(response_body)
    resp_tag = decoded_response[-16..-1]
    resp_data = decoded_response[0...-16]
    
    decipher = OpenSSL::Cipher.new("aes-128-gcm")
    decipher.decrypt
    decipher.key = aes_key
    decipher.iv_len = inverted_iv.bytesize
    decipher.iv = inverted_iv
    decipher.auth_tag = resp_tag
    decipher.auth_data = ""
    
    decrypted_resp_json = decipher.update(resp_data) + decipher.final
    decrypted_resp = JSON.parse(decrypted_resp_json)
    
    assert_equal "active", decrypted_resp["data"]["status"]
  end

  # test "should reject invalid signature" do
  #   post webhooks_meta_receive_url, 
  #        params: {}, 
  #        headers: { "X-Hub-Signature-256" => "sha256=invalid" },
  #        as: :json
  #   assert_response :unauthorized
  # end
end
