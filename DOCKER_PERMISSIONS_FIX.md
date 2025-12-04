# 🔧 Correção de Permissões no Docker

## Problema

Ao executar `docker-compose up web`, você pode receber erros de permissão:

```
Rails Error: Unable to access log file. Please ensure that /rails/log/development.log exists and is writable
Permission denied @ rb_sysopen - /rails/tmp/pids/server.pid
```

## Causa

Quando montamos o volume `.:/rails` no Docker, os arquivos pertencem ao usuário do host. O container roda como usuário `rails` (UID 1000), mas os arquivos podem pertencer a outro usuário, causando problemas de permissão.

## Solução Implementada

Foi criado um entrypoint (`bin/docker-entrypoint-dev`) que:

1. **Roda como root inicialmente** para corrigir permissões
2. **Cria os diretórios necessários** (`log`, `tmp/pids`, `storage`)
3. **Ajusta ownership e permissões** para o usuário `rails` (UID 1000)
4. **Muda para o usuário rails** antes de executar o comando

## Como Funciona

O entrypoint:
- Cria diretórios necessários se não existirem
- Define ownership como `rails:rails` (UID 1000:GID 1000)
- Define permissões como `775` para diretórios e `664` para arquivos de log
- Remove arquivos PID antigos
- Usa `gosu` para mudar para o usuário `rails` antes de executar comandos

## Reconstruir a Imagem

Após essas mudanças, você precisa reconstruir a imagem:

```bash
docker-compose build web
docker-compose up web
```

Ou use o script de setup:

```bash
bin/docker-setup
```

## Verificar Permissões

Se ainda houver problemas, você pode verificar as permissões dentro do container:

```bash
# Verificar ownership dos diretórios
docker-compose exec web ls -la log tmp storage

# Verificar usuário atual
docker-compose exec web whoami

# Verificar UID/GID do usuário rails
docker-compose exec web id rails
```

## Solução Alternativa (se necessário)

Se o problema persistir, você pode ajustar as permissões no host antes de montar:

```bash
# No host, ajustar permissões dos diretórios
chmod -R 775 log tmp storage
chown -R $(id -u):$(id -g) log tmp storage
```

Ou garantir que seu usuário tenha UID 1000:

```bash
# Verificar seu UID
id -u

# Se não for 1000, você pode criar o usuário rails no host com UID 1000
# ou ajustar o Dockerfile para usar seu UID
```

## Notas

- O entrypoint roda como root apenas para corrigir permissões
- Após corrigir permissões, muda para o usuário `rails` para segurança
- Os arquivos criados pelo container terão ownership `rails:rails`
- Arquivos modificados no host podem precisar de ajuste de permissões novamente

