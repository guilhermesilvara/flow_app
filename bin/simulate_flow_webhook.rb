#!/usr/bin/env ruby
require 'openssl'
require 'base64'
require 'json'
require 'net/http'
require 'uri'

# 1. Carregar Configurações (Simulando o ambiente Rails ou hardcoded para teste)
# Tenta carregar do Rails se possível, senão pede input ou usa placeholder
begin
  require_relative '../config/environment'
  PRIVATE_KEY_PEM = Rails.application.credentials.dig(:whatsapp, :flow_private_key_pem)
  APP_SECRET = Rails.application.credentials.dig(:whatsapp, :app_secret)
rescue
  puts "Não foi possível carregar o ambiente Rails. Certifique-se de executar via 'bin/rails runner bin/simulate_flow_webhook.rb'"
  exit 1
end

unless PRIVATE_KEY_PEM
  puts "ERRO: Chave privada não encontrada em Rails.application.credentials.whatsapp[:flow_private_key_pem]"
  exit 1
end

# 2. Preparar Dados
# Derivar a chave pública da chave privada (Meta faz isso com a chave que você sobe)
private_key = OpenSSL::PKey::RSA.new(PRIVATE_KEY_PEM)
public_key = private_key.public_key

# Dados do Flow (Payload descriptografado)
flow_data = {
  "flow_token" => "TEST_TOKEN_#{Time.now.to_i}",
  "action" => "ping",
  "screen" => "START",
  "data" => {
    "some_param" => "some_value"
  }
}.to_json

puts "--- Payload Original ---"
puts flow_data
puts "------------------------"

# 3. Criptografia (Simulando o que a Meta faz)

# A. Gerar chave AES e IV aleatórios
aes_key = OpenSSL::Random.random_bytes(16) # 128 bits
iv = OpenSSL::Random.random_bytes(12)      # 12 bytes (GCM)

# B. Criptografar a chave AES com a chave Pública (RSA-OAEP SHA-256)
# Meta usa SHA-256 para o hash OAEP e MGF1
pkey = OpenSSL::PKey::RSA.new(PRIVATE_KEY_PEM) # Precisamos da chave publica, mas podemos extrair da privada ou usar a publica se tivermos
public_key = pkey.public_key

# B. Criptografar a chave AES com a chave Pública (RSA-OAEP SHA-256 Manual)
# Como OpenSSL::PKey::CTX não está disponível, fazemos o padding manual e depois encriptação RSA pura (NO_PADDING)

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
  
  # Max msg length = k - 2*h_len - 2
  if m_len > k - 2 * h_len - 2
    raise "Message too long"
  end
  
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

padded_key = oaep_mgf1_sha256_pad(aes_key, 2048) # Assumindo chave de 2048 bits
encrypted_aes_key = public_key.public_encrypt(padded_key, OpenSSL::PKey::RSA::NO_PADDING)
encrypted_aes_key_b64 = Base64.strict_encode64(encrypted_aes_key)

# C. Criptografar o payload com AES-GCM
cipher = OpenSSL::Cipher.new('aes-128-gcm')
cipher.encrypt
cipher.key = aes_key
cipher.iv = iv
cipher.auth_data = "" # AAD vazio

encrypted_data = cipher.update(flow_data) + cipher.final
tag = cipher.auth_tag

# Juntar dados criptografados + tag
encrypted_flow_data_b64 = Base64.strict_encode64(encrypted_data + tag)
initial_vector_b64 = Base64.strict_encode64(iv)

# 4. Montar o JSON final
payload = {
  "encrypted_flow_data" => encrypted_flow_data_b64,
  "encrypted_aes_key" => encrypted_aes_key_b64,
  "initial_vector" => initial_vector_b64
}
payload_json = payload.to_json

puts "--- Payload Criptografado (JSON) ---"
puts payload_json
puts "------------------------------------"

# 5. Gerar Assinatura (X-Hub-Signature-256)
signature = ""
if APP_SECRET
  digest = OpenSSL::Digest.new('sha256')
  signature = 'sha256=' + OpenSSL::HMAC.hexdigest(digest, APP_SECRET, payload_json)
  puts "Assinatura Gerada: #{signature}"
else
  puts "AVISO: App Secret não encontrado. Assinatura será inválida/vazia."
end

# 6. Enviar Requisição (Opcional)
# url = URI("http://localhost:3000/webhooks/meta/receive")
# puts "\nEnviando para #{url}..."

# http = Net::HTTP.new(url.host, url.port)
# request = Net::HTTP::Post.new(url)
# request["Content-Type"] = "application/json"
# request["X-Hub-Signature-256"] = signature
# request.body = payload_json

# begin
#   response = http.request(request)
#   puts "Status: #{response.code}"
#   puts "Body: #{response.body}"
# rescue => e
#   puts "Erro ao enviar requisição: #{e.message}"
# end

puts "\n--- Comando CURL para teste ---"
puts "curl --location 'http://localhost:3000/webhooks/meta/receive' \\"
puts "--header 'Content-Type: application/json' \\"
puts "--header 'X-Hub-Signature-256: #{signature}' \\"
puts "--data '#{payload_json}'"
