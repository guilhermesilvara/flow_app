require 'openssl'
require 'base64'

iv = Base64.strict_decode64("EOB+I+rUY2dIjXx7DZxPPA==")
puts "IV Length: #{iv.bytesize}"

cipher = OpenSSL::Cipher.new('aes-128-gcm')
cipher.decrypt
cipher.key = OpenSSL::Random.random_bytes(16)

begin
  cipher.iv_len = iv.bytesize
  cipher.iv = iv
  puts "Success setting IV of length #{iv.bytesize}"
rescue => e
  puts "Error: #{e.message}"
end
