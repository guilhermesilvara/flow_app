require 'digest'
require 'base64'
require 'json'
require 'openssl'

class Webhooks::MetaController < ApplicationController
  TAG_LENGTH = 16

  def receive
    if request.method == 'GET'
      if params['hub.mode'] == 'subscribe' && params['hub.verify_token'] == Rails.application.credentials.dig(:whatsapp, :verify_token)
        render plain: params['hub.challenge'], status: :ok
      else
        head :forbidden
      end
      return
    end

    begin
      body = JSON.parse(request.body.read)
      encrypted_flow_data = body['encrypted_flow_data']
      encrypted_aes_key = body['encrypted_aes_key']
      initial_vector = body['initial_vector']

      decrypted_data_json = decrypt_request(encrypted_flow_data, encrypted_aes_key, initial_vector)
      decrypted_payload = JSON.parse(decrypted_data_json)
      
      Rails.logger.info("WhatsApp Flow Decrypted Payload: #{decrypted_payload.inspect}")

      response_payload = {
        "data": {
          "status": "active"
        }
      }
      
      encrypted_response_string = encrypt_response(response_payload, @decrypted_aes_key, initial_vector)
      
      render plain: encrypted_response_string, status: :ok

    rescue OpenSSL::PKey::RSAError => e
      Rails.logger.error("WhatsApp Flow RSA Error: #{e.message}")
      head :unauthorized
    rescue OpenSSL::Cipher::CipherError => e
      Rails.logger.error("WhatsApp Flow Decryption Error: #{e.message}")
      head :unauthorized
    rescue JSON::ParserError => e
      Rails.logger.error("WhatsApp Flow JSON Error: #{e.message}")
      head :bad_request
    rescue => e
      Rails.logger.error("WhatsApp Flow Internal Error: #{e.message}")
      Rails.logger.error(e.backtrace.join("\n"))
      head :internal_server_error
    end
  end

  private

  def decrypt_request(encrypted_flow_data, encrypted_aes_key, initial_vector)
    private_key_pem = Rails.application.credentials.dig(:whatsapp, :flow_private_key_pem)
    raise "Rails.application.credentials.whatsapp[:flow_private_key_pem] not set" unless private_key_pem

    private_key_pem = private_key_pem.gsub('\\n', "\n")
    
    rsa_private_key = OpenSSL::PKey::RSA.new(private_key_pem)

    encrypted_aes_key_bytes = Base64.strict_decode64(encrypted_aes_key)
    decrypted_raw = rsa_private_key.private_decrypt(encrypted_aes_key_bytes, OpenSSL::PKey::RSA::NO_PADDING)
    
    @decrypted_aes_key = oaep_mgf1_sha256_unpad(decrypted_raw, 2048) 

    cipher = OpenSSL::Cipher.new('aes-128-gcm')
    cipher.decrypt
    cipher.key = @decrypted_aes_key
    
    iv = Base64.strict_decode64(initial_vector)
    cipher.iv_len = iv.bytesize
    cipher.iv = iv
    
    encrypted_data_with_tag = Base64.strict_decode64(encrypted_flow_data)
    
    tag = encrypted_data_with_tag[-TAG_LENGTH..-1]
    data = encrypted_data_with_tag[0...-TAG_LENGTH]
    
    cipher.auth_tag = tag
    cipher.auth_data = "" 
    
    decrypted_data = cipher.update(data) + cipher.final
    decrypted_data.force_encoding('UTF-8')
  end

  def oaep_mgf1_sha256_unpad(padded_msg, key_bits)
    k = key_bits / 8
    if padded_msg.bytesize != k
      raise OpenSSL::PKey::RSAError, "Decryption error"
    end

    h_len = 32 
    
    y = padded_msg.byteslice(0)
    masked_seed = padded_msg.byteslice(1, h_len)
    masked_db = padded_msg.byteslice(1 + h_len, k - h_len - 1)
    
    seed_mask = mgf1(masked_db, h_len)
    seed = xor_strings(masked_seed, seed_mask)
    
    db_mask = mgf1(seed, k - h_len - 1)
    db = xor_strings(masked_db, db_mask)
    
    l_hash = db.byteslice(0, h_len)
    empty_label_hash = OpenSSL::Digest::SHA256.digest("")
    
    unless l_hash == empty_label_hash
      raise OpenSSL::PKey::RSAError, "OAEP decoding error: Label hash mismatch"
    end
    
    separator_index = nil
    (h_len...db.bytesize).each do |i|
      byte = db.getbyte(i)
      if byte == 0x01
        separator_index = i
        break
      elsif byte != 0x00
        raise OpenSSL::PKey::RSAError, "OAEP decoding error: Invalid padding"
      end
    end
    
    unless separator_index
      raise OpenSSL::PKey::RSAError, "OAEP decoding error: Separator not found"
    end
    
    db.byteslice(separator_index + 1, db.bytesize - separator_index - 1)
  end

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

  def encrypt_response(response_payload, aes_key, request_iv_base64)
    decoded_iv = Base64.strict_decode64(request_iv_base64)
    inverted_iv = decoded_iv.bytes.map { |b| b ^ 0xFF }.pack('C*')
    
    cipher = OpenSSL::Cipher.new('aes-128-gcm')
    cipher.encrypt
    cipher.key = aes_key
    cipher.iv_len = inverted_iv.bytesize
    cipher.iv = inverted_iv
    cipher.auth_data = ""
    
    json_payload = response_payload.to_json
    encrypted_data = cipher.update(json_payload) + cipher.final
    tag = cipher.auth_tag
    
    final_payload = encrypted_data + tag
    
    Base64.strict_encode64(final_payload)
  end
end