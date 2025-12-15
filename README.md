# Flow App

Aplicação Rails API para gerenciamento de fluxos de revisão e sistema RAG para atendimento automatizado via WhatsApp.

## 🌟 Funcionalidades Principais

- **Flow de Revisão**: Gerenciamento de feedbacks e aprovações.
- **Sistema RAG (Retrieval-Augmented Generation)**:
  - Atendimento automatizado com IA (OpenAI).
  - Contexto personalizado por Loja (`Store`).
  - Histórico de conversas (`Conversation`).
  - Integração assíncrona via Sidekiq.
- **API Restfult**: Documentada com Swagger/OpenAPI.

## 🐳 Executando com Docker (Recomendado)

A forma mais fácil de executar a aplicação é usando Docker e Docker Compose. Isso isola completamente a aplicação e não requer instalação de dependências no sistema host.

### Pré-requisitos Docker

- **Docker** (versão 20.10 ou superior)
- **Docker Compose** (versão 2.0 ou superior)

### Início Rápido com Docker

1. **Configure as variáveis de ambiente do WhatsApp**:
   ```bash
   cp env.docker.example .env.docker
   # Edite .env.docker e configure suas variáveis do WhatsApp
   ```

2. **Execute o script de setup**:
   ```bash
   bin/docker-setup
   ```

   Este script irá:
   - Construir as imagens Docker
   - Iniciar os containers (PostgreSQL, Redis, Rails, Sidekiq)
   - Executar as migrations do banco de dados

3. **Acesse a aplicação**:
   - Rails: http://localhost:3000
   - PostgreSQL: localhost:5432
   - Redis: localhost:6379

### Comandos Docker Úteis

```bash
# Ver logs de todos os serviços
docker-compose logs -f

# Ver logs de um serviço específico
docker-compose logs -f web
docker-compose logs -f sidekiq

# Parar todos os containers
docker-compose down

# Parar e remover volumes (apaga dados do banco)
docker-compose down -v

# Reiniciar um serviço específico
docker-compose restart web

# Executar comandos Rails
docker-compose exec web bin/rails console
docker-compose exec web bin/rails test
docker-compose exec web bin/rails db:migrate

# Reconstruir imagens após mudanças no Gemfile
docker-compose build
docker-compose up -d

# Acessar shell do container
docker-compose exec web bash
```

### Estrutura Docker

O ambiente Docker inclui:
- **web**: Servidor Rails (porta 3000)
- **sidekiq**: Processador de jobs em background
- **db**: PostgreSQL 16 (porta 5432)
- **redis**: Redis 7 (porta 6379)

Todos os serviços estão isolados em uma rede Docker privada (`flow_app_network`), garantindo que não haja interferência externa.

---

## 📋 Pré-requisitos (Instalação Manual)

Se preferir executar sem Docker, certifique-se de ter instalado:

- **Ruby 3.3.5** (verifique com `ruby -v`)
- **PostgreSQL** (versão 9.3 ou superior)
- **Redis** (necessário para Sidekiq)
- **Bundler** (`gem install bundler`)

### Instalando dependências do sistema

#### Ubuntu/Debian:
```bash
sudo apt-get update
sudo apt-get install -y postgresql postgresql-contrib redis-server
```

#### macOS (com Homebrew):
```bash
brew install postgresql redis
brew services start postgresql
brew services start redis
```

## 🚀 Configuração e Instalação

### 1. Clone o repositório (se ainda não tiver feito)
```bash
git clone <url-do-repositorio>
cd flow_app
```

### 2. Instale as dependências Ruby
```bash
bundle install
```

### 3. Configure o banco de dados

#### 3.1. Crie o banco de dados PostgreSQL
```bash
# Crie um usuário PostgreSQL (se necessário)
sudo -u postgres createuser -s $USER

# Ou crie um usuário específico
sudo -u postgres createuser flow_app
sudo -u postgres psql -c "ALTER USER flow_app WITH PASSWORD 'sua_senha';"
```

#### 3.2. Configure o arquivo `config/database.yml` (se necessário)

O arquivo já está configurado para desenvolvimento, mas você pode ajustar as credenciais se necessário:

```yaml
development:
  <<: *default
  database: flow_app_development
  username: seu_usuario  # opcional, padrão é o usuário do sistema
  password: sua_senha     # opcional, se configurou senha
  host: localhost         # opcional
  port: 5432              # opcional
```

#### 3.3. Crie e configure o banco de dados
```bash
bin/rails db:create
bin/rails db:migrate
```

### 4. Configure o Redis

O Redis é necessário para o Sidekiq (processamento de jobs em background).

#### Verifique se o Redis está rodando:
```bash
redis-cli ping
# Deve retornar: PONG
```

#### Se não estiver rodando:
```bash
# Ubuntu/Debian
sudo systemctl start redis-server
sudo systemctl enable redis-server

# macOS
brew services start redis
```

### 5. Configure variáveis de ambiente

Copie o arquivo de exemplo e ajuste conforme necessário:
```bash
cp env.example .env
```

**Importante**: A gem `dotenv-rails` está configurada para carregar automaticamente o arquivo `.env` em desenvolvimento e teste. Após criar o arquivo, você precisará reiniciar o servidor Rails para que as variáveis sejam carregadas.

Edite o arquivo `.env` e configure as variáveis necessárias:

#### Variáveis obrigatórias para WhatsApp:
- `WHATSAPP_VERIFY_TOKEN`: Token de verificação usado no webhook (GET /webhooks/meta/receive)
- `WHATSAPP_FLOW_PRIVATE_KEY_PEM`: Chave privada RSA em formato PEM para descriptografar dados do Flow
- `WHATSAPP_APP_SECRET`: App Secret usado para validar assinaturas dos webhooks
- `WHATSAPP_ACCESS_TOKEN`: Access Token para enviar mensagens via WhatsApp API
- `WHATSAPP_PHONE_NUMBER_ID`: Phone Number ID do WhatsApp Business

#### Variáveis IA (Novo):
- `OPENAI_ACCESS_TOKEN`: Chave de API da OpenAI (necessária para o RAG).

#### Variáveis opcionais:
- `REDIS_URL`: URL de conexão do Redis (padrão: `redis://localhost:6379/0`)
- `DATABASE_URL`: URL de conexão do PostgreSQL (opcional)
- `RAILS_MAX_THREADS`: Número de threads do Puma (padrão: 5)
- `PORT`: Porta do servidor Rails (padrão: 3000)

**Nota**: As variáveis do WhatsApp são obrigatórias para o funcionamento completo da aplicação. Sem elas, os webhooks e envio de mensagens não funcionarão.

### 6. Execute o script de setup (recomendado)
```bash
bin/setup
```

Este script irá:
- Instalar dependências
- Preparar o banco de dados
- Limpar logs e arquivos temporários

## ▶️ Executando a Aplicação

### Modo Desenvolvimento

#### Opção 1: Iniciar manualmente (Recomendado para iniciantes)

**Terminal 1 - Rails Server:**
```bash
rails s
# ou
bin/rails server
```

**Terminal 2 - Sidekiq (para processar jobs em background):**
```bash
bundle exec sidekiq
```

A aplicação estará disponível em: `http://localhost:3000`

#### Opção 2: Usar o script bin/dev

```bash
bin/dev
```

Este script inicia o Rails server. Você ainda precisará iniciar o Sidekiq em outro terminal.

#### Opção 3: Usar Foreman (inicia tudo de uma vez)

Se você tiver o Foreman instalado (`gem install foreman`), pode usar:

```bash
foreman start -f Procfile.dev
```

Isso iniciará tanto o Rails server quanto o Sidekiq simultaneamente.

### Verificando se tudo está funcionando

1. **Rails Server**: Acesse `http://localhost:3000` no navegador ou faça uma requisição:
   ```bash
   curl http://localhost:3000
   ```

2. **Sidekiq Web UI** (opcional): Para visualizar o dashboard do Sidekiq, adicione a rota no `config/routes.rb`:
   ```ruby
   require 'sidekiq/web'
   mount Sidekiq::Web => '/sidekiq'
   ```
   Depois acesse: `http://localhost:3000/sidekiq`

3. **Documentação da API (Swagger)**:
   Acesse a documentação interativa da API em:
   `http://localhost:3000/api-docs`

## 🧪 Executando Testes

```bash
# Executar todos os testes
bin/rails test

# Executar testes de um arquivo específico
bin/rails test test/models/customer_test.rb

# Executar testes com cobertura
bin/rails test --verbose
```

## 📝 Estrutura do Projeto

- `app/models/`: Modelos (Customer, Product, Review, Store, Conversation, Message)
- `app/controllers/api/v1/`: Endpoints da API (Stores, Customers, Conversations)
- `app/services/`: Lógica de negócios (AiConversationService)
- `app/jobs/`: Jobs do Sidekiq (ProcessConversationJob)
- `config/`: Configurações da aplicação
- `db/`: Migrações e schema do banco de dados

## 🔧 Comandos Úteis

```bash
# Criar nova migration
bin/rails generate migration NomeDaMigration

# Rodar migrations
bin/rails db:migrate

# Reverter última migration
bin/rails db:rollback

# Ver rotas disponíveis
bin/rails routes

# Console Rails
bin/rails console

# Limpar logs
bin/rails log:clear

# Verificar sintaxe com RuboCop
bin/rubocop
```

## 🐛 Solução de Problemas

### Erro: "Could not connect to database"
- Verifique se o PostgreSQL está rodando: `sudo systemctl status postgresql`
- Verifique se o banco de dados foi criado: `bin/rails db:create`
- Verifique as credenciais em `config/database.yml`

### Erro: "Connection refused" (Redis)
- Verifique se o Redis está rodando: `redis-cli ping`
- Inicie o Redis: `sudo systemctl start redis-server` ou `brew services start redis`

### Erro: "Sidekiq jobs não estão sendo processados"
- Certifique-se de que o Sidekiq está rodando em um terminal separado
- Verifique se o Redis está acessível
- Verifique os logs do Sidekiq

### Erro: "Port 3000 already in use"
- Use outra porta: `PORT=3001 rails s`
- Ou pare o processo que está usando a porta 3000

## 📚 Recursos Adicionais

- [Rails Guides](https://guides.rubyonrails.org/)
- [Sidekiq Documentation](https://github.com/sidekiq/sidekiq/wiki)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)

## 🤝 Contribuindo

1. Crie uma branch para sua feature (`git checkout -b feature/nova-feature`)
2. Commit suas mudanças (`git commit -am 'Adiciona nova feature'`)
3. Push para a branch (`git push origin feature/nova-feature`)
4. Abra um Pull Request

## 📄 Licença

[Adicione informações de licença aqui]
