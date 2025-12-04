# Como Corrigir o Erro de Credentials

Se você está recebendo o erro `ActiveSupport::MessageEncryptor::InvalidMessage`, isso significa que o arquivo `config/credentials.yml.enc` está corrompido ou a chave `config/master.key` não corresponde.

## Solução Rápida

Regenere o arquivo de credentials:

```bash
# Opção 1: Editar e salvar (mesmo que vazio)
EDITOR="nano" rails credentials:edit
# Pressione Ctrl+X, depois Y, depois Enter para salvar

# Opção 2: Deletar e recriar
rm config/credentials.yml.enc config/master.key
EDITOR="nano" rails credentials:edit
# Adicione qualquer conteúdo (ex: "# Empty") e salve
```

## Solução Alternativa (se não precisar de credentials)

Se você não está usando credentials (como neste projeto que usa ENV), você pode simplesmente regenerar com conteúdo vazio:

```bash
rm config/credentials.yml.enc config/master.key
echo "# Empty credentials - using ENV variables" | EDITOR="cat" rails credentials:edit
```

Ou use o script helper:

```bash
bin/fix_credentials
```

## Verificar se Funcionou

Após regenerar, teste:

```bash
bin/rails s
```

O servidor deve iniciar sem erros.

