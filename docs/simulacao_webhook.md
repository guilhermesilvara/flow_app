# Simulação e Detalhes Técnicos do Webhook WhatsApp Flow

Este documento explica como simular uma chamada de webhook do WhatsApp Flow localmente e detalha as regras de criptografia implementadas.

## Detalhes Técnicos da Implementação

O controlador `Webhooks::MetaController` implementa o protocolo de segurança exigido pela Meta para o WhatsApp Flows.

### 1. Descriptografia da Requisição (Decrypt Request)

A Meta envia um payload criptografado contendo:
- `encrypted_aes_key`: A chave AES usada para criptografar os dados, criptografada com sua Chave Pública (RSA).
- `initial_vector`: O vetor de inicialização (IV) usado na criptografia AES.
- `encrypted_flow_data`: O payload JSON criptografado com AES-GCM.

**Regras Importantes:**
- **RSA-OAEP com SHA-256**: A Meta utiliza o algoritmo RSA com padding OAEP e hash SHA-256 para criptografar a chave AES. Como a biblioteca padrão do Ruby (`openssl`) usa SHA-1 por padrão no método `private_decrypt` e a classe `OpenSSL::PKey::CTX` (necessária para configurar SHA-256) pode não estar disponível em todos os ambientes, implementamos uma **decodificação manual do OAEP SHA-256** (`oaep_mgf1_sha256_unpad`).
- **IV Dinâmico**: O IV enviado pela Meta pode ter 12 bytes (padrão GCM) ou 16 bytes. O código ajusta dinamicamente o tamanho esperado (`cipher.iv_len`) com base no IV recebido.

### 2. Criptografia da Resposta (Encrypt Response)

A resposta para a Meta também deve ser criptografada usando a mesma chave AES recebida na requisição.

**Regras Importantes:**
- **IV Invertido**: Para a resposta, deve-se usar um novo IV gerado pela **inversão de todos os bits** do IV da requisição original (`byte ^ 0xFF`).
- **AES-GCM**: O payload de resposta é criptografado usando AES-128-GCM com a chave AES descriptografada e o IV invertido.
- **Tag de Autenticação**: A tag de autenticação GCM é anexada ao final do texto cifrado.

## Simulação Local

Para testar localmente, você precisa gerar um payload criptografado com a **SUA Chave Pública Local** (derivada da sua chave privada local).

Use o script `bin/simulate_flow_webhook.rb`:

```bash
bin/rails runner bin/simulate_flow_webhook.rb
```

Este script gera um comando `curl` válido que você pode executar no terminal para testar o endpoint `/webhooks/meta/receive`.

### Configuração de Credenciais

Certifique-se de que suas credenciais do Rails estão configuradas corretamente:

```bash
EDITOR="code --wait" rails credentials:edit
```

```yaml
whatsapp:
  app_secret: "SEU_APP_SECRET" # Opcional se a validação de assinatura estiver desligada
  verify_token: "SEU_VERIFY_TOKEN"
  flow_private_key_pem: |
    -----BEGIN PRIVATE KEY-----
    ... SUA CHAVE PRIVADA LOCAL ...
    -----END PRIVATE KEY-----
```
