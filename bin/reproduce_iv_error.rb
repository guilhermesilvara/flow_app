require 'openssl'
require 'base64'
require 'json'

def encrypt_response(response_payload, aes_key, request_iv_base64)
  puts "Request IV Base64: #{request_iv_base64}"
  decoded_iv = Base64.strict_decode64(request_iv_base64)
  puts "Decoded IV Length: #{decoded_iv.bytesize}"
  
  inverted_iv = decoded_iv.bytes.map { |b| b ^ 0xFF }.pack('C*')
  puts "Inverted IV Length: #{inverted_iv.bytesize}"
  
  cipher = OpenSSL::Cipher.new('aes-128-gcm')
  cipher.encrypt
  cipher.key = aes_key
  
  begin
    cipher.iv_len = inverted_iv.bytesize
    puts "Set IV len to #{inverted_iv.bytesize}"
  rescue => e
    puts "Error setting IV len: #{e.message}"
  end

  begin
    cipher.iv = inverted_iv
    puts "Set IV successfully"
  rescue => e
    puts "Error setting IV: #{e.message}"
    puts e.backtrace
  end
  
  cipher.auth_data = ""
  
  json_payload = response_payload.to_json
  encrypted_data = cipher.update(json_payload) + cipher.final
  tag = cipher.auth_tag
  
  final_payload = encrypted_data + tag
  
  Base64.strict_encode64(final_payload)
end

aes_key = OpenSSL::Random.random_bytes(16)
request_iv = "EOB+I+rUY2dIjXx7DZxPPA==" # 16 bytes

begin
  encrypt_response({success: true}, aes_key, request_iv)
  puts "Encryption successful"
rescue => e
  puts "Encryption failed: #{e.message}"
end
