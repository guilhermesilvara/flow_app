# 🐳 Guia Docker - Flow App

Este guia explica como executar a aplicação Flow App usando Docker e Docker Compose.

## 📋 Pré-requisitos

- **Docker** (versão 20.10 ou superior)
- **Docker Compose** (versão 2.0 ou superior)

Verifique se estão instalados:
```bash
docker --version
docker-compose --version
```

## 🚀 Início Rápido

### 1. Configure as variáveis de ambiente

```bash
cp env.docker.example .env.docker
```

Edite o arquivo `.env.docker` e configure suas variáveis do WhatsApp:
```bash
WHATSAPP_VERIFY_TOKEN=seu_token_aqui
WHATSAPP_FLOW_PRIVATE_KEY_PEM=sua_chave_privada_aqui
WHATSAPP_APP_SECRET=seu_app_secret_aqui
WHATSAPP_ACCESS_TOKEN=seu_access_token_aqui
WHATSAPP_PHONE_NUMBER_ID=seu_phone_number_id_aqui
```

### 2. Execute o script de setup

```bash
bin/docker-setup
```

Este script irá:
- Construir as imagens Docker
- Iniciar todos os containers
- Executar as migrations do banco de dados

### 3. Acesse a aplicação

- **Rails API**: http://localhost:3000
- **PostgreSQL**: localhost:5432
- **Redis**: localhost:6379

## 📦 Serviços Disponíveis

O `docker-compose.yml` inclui os seguintes serviços:

| Serviço | Container | Porta | Descrição |
|---------|-----------|-------|-----------|
| **web** | `flow_app_web` | 3000 | Servidor Rails |
| **sidekiq** | `flow_app_sidekiq` | - | Processador de jobs em background |
| **db** | `flow_app_postgres` | 5432 | PostgreSQL 16 |
| **redis** | `flow_app_redis` | 6379 | Redis 7 |

## 🔧 Comandos Úteis

### Gerenciamento de Containers

```bash
# Iniciar todos os serviços
docker-compose up -d

# Parar todos os serviços
docker-compose down

# Parar e remover volumes (apaga dados do banco)
docker-compose down -v

# Ver status dos containers
docker-compose ps

# Reiniciar um serviço específico
docker-compose restart web
docker-compose restart sidekiq
```

### Logs

```bash
# Ver logs de todos os serviços
docker-compose logs -f

# Ver logs de um serviço específico
docker-compose logs -f web
docker-compose logs -f sidekiq
docker-compose logs -f db
docker-compose logs -f redis

# Ver últimas 100 linhas
docker-compose logs --tail=100 web
```

### Executar Comandos Rails

```bash
# Console Rails
docker-compose exec web bin/rails console

# Executar migrations
docker-compose exec web bin/rails db:migrate

# Criar migration
docker-compose exec web bin/rails generate migration NomeDaMigration

# Executar testes
docker-compose exec web bin/rails test

# Ver rotas
docker-compose exec web bin/rails routes
```

### Acessar Shell do Container

```bash
# Shell do container web
docker-compose exec web bash

# Shell do container sidekiq
docker-compose exec sidekiq bash

# Shell do PostgreSQL
docker-compose exec db psql -U flow_app -d flow_app_development

# Shell do Redis
docker-compose exec redis redis-cli
```

### Reconstruir Imagens

```bash
# Reconstruir após mudanças no Gemfile
docker-compose build

# Reconstruir sem cache
docker-compose build --no-cache

# Reconstruir e reiniciar
docker-compose build && docker-compose up -d
```

## 🔒 Isolamento e Segurança

### Rede Privada

Todos os serviços estão isolados em uma rede Docker privada (`flow_app_network`):
- Os serviços se comunicam usando os nomes dos containers (ex: `db`, `redis`)
- Não há exposição desnecessária de portas para o host
- Apenas as portas necessárias são expostas (3000, 5432, 6379)

### Volumes Persistentes

Os dados são persistidos em volumes Docker:
- `postgres_data`: Dados do PostgreSQL
- `redis_data`: Dados do Redis
- `bundle_cache`: Cache de gems do Bundler
- `node_modules`: Módulos Node.js (se necessário)

### Variáveis de Ambiente

As variáveis sensíveis são carregadas do arquivo `.env.docker`:
- Este arquivo não deve ser commitado no Git (já está no `.gitignore`)
- Use `env.docker.example` como template

## 🐛 Solução de Problemas

### Erro: "Cannot connect to database"

```bash
# Verifique se o PostgreSQL está rodando
docker-compose ps db

# Verifique os logs
docker-compose logs db

# Reinicie o serviço
docker-compose restart db
```

### Erro: "Cannot connect to Redis"

```bash
# Verifique se o Redis está rodando
docker-compose ps redis

# Verifique os logs
docker-compose logs redis

# Teste a conexão
docker-compose exec redis redis-cli ping
```

### Erro: "Port already in use"

Se as portas 3000, 5432 ou 6379 já estiverem em uso:

1. Pare os serviços locais que estão usando essas portas
2. Ou altere as portas no `docker-compose.yml`:

```yaml
ports:
  - "3001:3000"  # Muda porta externa para 3001
```

### Limpar tudo e recomeçar

```bash
# Parar e remover tudo
docker-compose down -v

# Remover imagens
docker-compose rm -f

# Reconstruir do zero
bin/docker-setup
```

### Verificar uso de recursos

```bash
# Ver uso de recursos dos containers
docker stats

# Ver uso de disco
docker system df
```

## 📝 Desenvolvimento

### Hot Reload

O código é montado como volume, então mudanças no código são refletidas automaticamente. Apenas reinicie o servidor se necessário:

```bash
docker-compose restart web
```

### Adicionar Nova Gem

1. Adicione a gem ao `Gemfile`
2. Reconstrua a imagem:
   ```bash
   docker-compose build web
   docker-compose up -d web
   ```

### Executar Scripts

```bash
# Executar script Ruby
docker-compose exec web bin/rails runner bin/simulate_flow_webhook.rb

# Executar rake tasks
docker-compose exec web bin/rails db:seed
```

## 🚢 Produção

O `Dockerfile` atual é otimizado para produção. Para deploy em produção:

1. Use o `Dockerfile` (não o `Dockerfile.dev`)
2. Configure variáveis de ambiente adequadas
3. Use um orquestrador como Kubernetes ou Docker Swarm
4. Configure SSL/TLS com um reverse proxy (nginx, Traefik, etc.)

## 📚 Recursos Adicionais

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Rails on Docker](https://guides.rubyonrails.org/getting_started_with_rails.html#using-docker)

