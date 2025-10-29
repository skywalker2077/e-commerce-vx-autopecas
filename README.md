# VX Autopeças - E-commerce

> Plataforma completa de e-commerce para venda de autopeças, desenvolvida com Next.js, Node.js e PostgreSQL. Deploy automatizado na AWS com Terraform.

[![Deploy Status](https://github.com/skywalker2077/e-commerce-vx-autopecas/workflows/VX%20Autopeças%20-%20Deploy%20AWS/badge.svg)](https://github.com/skywalker2077/e-commerce-vx-autopecas/actions)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

## 🚀 Tecnologias Utilizadas

### Frontend
- **Next.js 16** - Framework React com SSR/SSG
- **TypeScript** - Tipagem estática
- **Tailwind CSS** - Framework CSS utilitário
- **Lucide React** - Ícones modernos
- **ESLint** - Linting e qualidade de código

### Backend
- **Node.js** - Runtime JavaScript
- **Express.js** - Framework web
- **PostgreSQL** - Banco de dados relacional
- **JSON Web Tokens** - Autenticação
- **Bcrypt** - Criptografia de senhas
- **Helmet** - Segurança HTTP

### DevOps & Cloud
- **Docker** - Containerização
- **AWS** - Cloud provider (ECS, RDS, ALB, VPC)
- **Terraform** - Infrastructure as Code
- **GitHub Actions** - CI/CD pipeline
- **Amazon ECR** - Container registry

## 🎨 Design

O site utiliza uma paleta de cores profissional:
- **Preto** (#0f172a) - Headers e elementos principais
- **Azul** (#3b82f6) - Call-to-actions e destaque
- **Branco** (#ffffff) - Backgrounds e texto
- **Cinza** (várias tonalidades) - Elementos secundários

## 📋 Funcionalidades

### Para Clientes
- ✅ Catálogo de produtos com filtros
- ✅ Busca avançada por marca, modelo, categoria
- ✅ Página de detalhes do produto
- ✅ Carrinho de compras
- ✅ Sistema de avaliações
- ✅ Checkout simplificado
- ✅ Histórico de pedidos

### Para Administradores
- ✅ Painel administrativo completo
- ✅ Gerenciamento de produtos (CRUD)
- ✅ Controle de estoque
- ✅ Gestão de categorias
- ✅ Relatórios de vendas
- ✅ Dashboard com métricas

### Recursos Técnicos
- ✅ API REST completa
- ✅ Autenticação JWT
- ✅ Criptografia de senhas
- ✅ Rate limiting
- ✅ Validação de dados
- ✅ Paginação
- ✅ Soft delete
- ✅ Índices otimizados

## 🛠️ Instalação e Configuração

### Pré-requisitos
- Node.js 18+ 
- PostgreSQL 12+
- npm ou yarn
- Docker e Docker Compose (para containerização)

## � Quick Start

### 🌥️ Deploy na AWS (Recomendado)

```bash
# 1. Configure suas credenciais AWS
aws configure

# 2. Clone o repositório
git clone https://github.com/skywalker2077/e-commerce-vx-autopecas.git
cd e-commerce-vx-autopecas

# 3. Deploy desenvolvimento
terraform\scripts\deploy.bat dev apply

# 4. Deploy produção
terraform\scripts\deploy.bat prod apply
```

**📖 [Guia Completo de Deploy](docs/DEPLOY.md)**

### 🐳 Executar Localmente com Docker

```bash
# Clone o repositório
git clone https://github.com/skywalker2077/e-commerce-vx-autopecas.git
cd e-commerce-vx-autopecas

# Inicie os containers
docker-compose up -d

# Acesse:
# Frontend: http://localhost:3000
# API: http://localhost:3001
# Admin: http://localhost:3000/admin
```

### 💻 Desenvolvimento Local

```bash
# 1. Instalar dependências
npm install
cd backend && npm install && cd ..

# 2. Configurar PostgreSQL
docker run -d --name vx-db -p 5432:5432 -e POSTGRES_PASSWORD=vxpass123 postgres:15

# 3. Configurar ambiente
cp backend/.env.example backend/.env

# 4. Executar aplicação
npm run dev        # Frontend (porta 3000)
cd backend && npm run dev  # Backend (porta 3001)
```

## 🏗️ Arquitetura AWS

### Ambiente de Produção

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   CloudFront    │    │       ALB       │    │   ECS Fargate   │
│     (CDN)       │────│  Load Balancer  │────│   (Containers)  │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                                │                       │
                                │                       │
                       ┌─────────────────┐    ┌─────────────────┐
                       │      WAF        │    │       RDS       │
                       │   (Firewall)    │    │  (PostgreSQL)   │
                       └─────────────────┘    └─────────────────┘
                                                       │
                                              ┌─────────────────┐
                                              │  ElastiCache    │
                                              │     (Redis)     │
                                              └─────────────────┘
```

### Recursos AWS Utilizados

- **🌐 VPC**: Rede privada com Multi-AZ
- **🚀 ECS Fargate**: Containers serverless
- **🗄️ RDS PostgreSQL**: Banco de dados gerenciado
- **⚡ ElastiCache Redis**: Cache em memória
- **⚖️ Application Load Balancer**: Balanceamento de carga
- **🛡️ WAF**: Web Application Firewall
- **📦 ECR**: Registry de containers Docker
- **☁️ CloudFront**: CDN global
- **📊 CloudWatch**: Monitoramento e logs
- **🔐 Secrets Manager**: Gerenciamento de credenciais

### Custos Estimados

| Ambiente | Recursos | Custo Mensal |
|----------|----------|--------------|
| **Dev** | 1 task, db.t3.micro, básico | $115-150 |
| **Prod** | 2-4 tasks, db.t3.small, Multi-AZ | $230-310 |

## 📊 Monitoramento AWS

```powershell
# Status completo da infraestrutura
terraform\scripts\monitor.ps1 -Environment dev -Action all

# Verificar custos
terraform\scripts\monitor.ps1 -Environment prod -Action costs

# Verificar performance
terraform\scripts\monitor.ps1 -Environment prod -Action metrics
```

## 🔄 CI/CD Pipeline

O projeto utiliza **GitHub Actions** para deploy automatizado:

### Workflow Automático
- **Push para `develop`** → Deploy no ambiente de desenvolvimento
- **Push para `main`** → Deploy no ambiente de produção

### Deploy Manual
1. Acesse **Actions** no GitHub
2. Execute **VX Autopeças - Deploy AWS**
3. Escolha ambiente e ação (plan/apply/destroy)

### Pipeline Stages
```
Validate → Security Scan → Build Images → Deploy Infrastructure → Integration Tests → Notify
```

## 🐳 Desenvolvimento com Docker

### Scripts de Deploy

#### Windows PowerShell
```powershell

### Opção 1: Docker Compose

#### Ambiente de Desenvolvimento
```bash
# Iniciar apenas banco de dados e backend
docker-compose -f docker-compose.dev.yml up -d

# Ou usar o script helper
.\scripts\deploy.bat dev  # Windows
./scripts/deploy.sh dev   # Linux/Mac
```

#### Ambiente de Produção Completo
```bash
# Iniciar todos os serviços (Frontend, Backend, PostgreSQL, Redis, Nginx)
docker-compose up --build -d

# Ou usar o script helper
.\scripts\deploy.bat prod  # Windows
./scripts/deploy.sh prod   # Linux/Mac
```

### Opção 2: Containers Individuais

#### 1. Banco de Dados PostgreSQL
```bash
docker run -d \
  --name vx-autopecas-db \
  -e POSTGRES_DB=vx_autopecas \
  -e POSTGRES_USER=vxuser \
  -e POSTGRES_PASSWORD=vx_secure_password \
  -p 5432:5432 \
  postgres:15-alpine
```

#### 2. Backend API
```bash
# Build da imagem
docker build -t vx-autopecas/backend ./backend

# Executar container
docker run -d \
  --name vx-autopecas-api \
  --link vx-autopecas-db:database \
  -e DB_HOST=database \
  -e DB_USER=vxuser \
  -e DB_PASSWORD=vx_secure_password \
  -e DB_NAME=vx_autopecas \
  -e JWT_SECRET=jwt_secret_key \
  -p 3001:3001 \
  vx-autopecas/backend
```

#### 3. Frontend Next.js
```bash
# Build da imagem
docker build -t vx-autopecas/frontend .

# Executar container
docker run -d \
  --name vx-autopecas-web \
  --link vx-autopecas-api:backend \
  -e NEXT_PUBLIC_API_URL=http://localhost:3001 \
  -p 3000:3000 \
  vx-autopecas/frontend
```

### Scripts de Deploy Disponíveis

#### Windows
```cmd
# Ver todos os comandos
.\scripts\deploy.bat help

# Build das imagens
.\scripts\deploy.bat build

# Ambiente de desenvolvimento
.\scripts\deploy.bat dev

# Ambiente de produção
.\scripts\deploy.bat prod

# Parar containers
.\scripts\deploy.bat stop

# Ver logs
.\scripts\deploy.bat logs

# Limpeza completa
.\scripts\deploy.bat clean
```

#### Linux/Mac
```bash
# Dar permissão de execução
chmod +x scripts/deploy.sh

# Ver todos os comandos
./scripts/deploy.sh help

# Build das imagens
./scripts/deploy.sh build

# Ambiente de desenvolvimento
./scripts/deploy.sh dev

# Ambiente de produção
./scripts/deploy.sh prod

# Parar containers
./scripts/deploy.sh stop

# Ver logs
./scripts/deploy.sh logs

# Limpeza completa
./scripts/deploy.sh clean
```

### Acessos com Docker

Após iniciar os containers:

- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:3001
- **PostgreSQL**: localhost:5432
- **Nginx (Produção)**: http://localhost:80
- **Admin**: http://localhost:3000/admin
  - Email: admin@vxautopecas.com
  - Senha: admin123

### Monitoramento

#### Verificar status dos containers
```bash
docker-compose ps
```

#### Ver logs em tempo real
```bash
docker-compose logs -f
```

#### Acessar container
```bash
# Backend
docker exec -it vx-autopecas-api sh

# Frontend
docker exec -it vx-autopecas-web sh

# Database
docker exec -it vx-autopecas-db psql -U vxuser -d vx_autopecas
```

## 🛠️ Instalação Manual (Sem Docker)

### 1. Clone o repositório
```bash
git clone [URL_DO_REPOSITORIO]
cd e-commerce-vx-autopecas
```

### 2. Configuração do Backend

```bash
cd backend
npm install
```

#### Configurar variáveis de ambiente
```bash
cp .env.example .env
```

Edite o arquivo `.env` com suas configurações:
```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=vx_autopecas
DB_USER=postgres
DB_PASSWORD=sua_senha
JWT_SECRET=sua_chave_jwt_muito_segura
PORT=3001
NODE_ENV=development
FRONTEND_URL=http://localhost:3000
## 📚 Documentação Completa

### 📖 Guias Disponíveis
- **[Deploy AWS](docs/DEPLOY.md)** - Guia completo de deploy na AWS
- **[API Documentation](docs/API.md)** - Documentação da API REST
- **[Database Schema](docs/DATABASE.md)** - Esquema do banco de dados
- **[Docker Guide](docs/DOCKER.md)** - Guia de containerização

### 🏗️ Arquitetura da Aplicação

```
┌─────────────────────────────────────────────┐
│                 Frontend                    │
│              Next.js + React                │
│            TypeScript + Tailwind            │
└─────────────┬───────────────────────────────┘
              │ HTTP/REST API
    ┌─────────▼──────────┐
    │                    │
┌───▼────┐          ┌────▼────┐
│   UI   │          │   API   │
│ Pages  │          │ Routes  │
│Components│        │Middleware│
└────────┘          └─────┬───┘
                          │ SQL
                    ┌─────▼──┐    ┌───────┐
                    │PostgreSQL   │ Redis │
                    │  Database   │ Cache │
                    └─────────┘   └───────┘
```

### 🗂️ Estrutura do Projeto

```
e-commerce-vx-autopecas/
├── 🌐 Frontend (Next.js)
│   ├── src/app/                 # App Router (Next.js 13+)
│   ├── src/components/          # Componentes React
│   ├── src/lib/                 # Utilitários e configurações
│   └── public/                  # Assets estáticos
├── 🚀 Backend (Node.js)
│   ├── routes/                  # Rotas da API
│   ├── middleware/              # Middlewares Express
│   ├── config/                  # Configurações
│   └── scripts/                 # Scripts de banco
├── 🐳 Docker
│   ├── docker-compose.yml       # Orquestração local
│   ├── docker-compose.prod.yml  # Produção
│   └── scripts/                 # Scripts de deploy
├── ☁️ Terraform (AWS)
│   ├── environments/            # Dev e Prod
│   ├── modules/                 # Módulos reutilizáveis
│   └── scripts/                 # Scripts de deploy
├── 🔄 GitHub Actions
│   └── .github/workflows/       # CI/CD pipelines
└── 📚 Documentação
    └── docs/                    # Guias e manuais
```

## 🛠️ Desenvolvimento Local

### Pré-requisitos

- **Node.js 18+**
- **PostgreSQL 15+** (ou Docker)
- **Git**
- **VS Code** (recomendado)

### Instalação Rápida

```bash
# 1. Clone o repositório
git clone https://github.com/skywalker2077/e-commerce-vx-autopecas.git
cd e-commerce-vx-autopecas

# 2. Instalar dependências
npm install
cd backend && npm install && cd ..

# 3. Configurar banco (Docker)
docker run -d --name vx-db -p 5432:5432 \
  -e POSTGRES_DB=vx_autopecas \
  -e POSTGRES_USER=vxuser \
  -e POSTGRES_PASSWORD=vxpass123 \
  postgres:15

# 4. Configurar ambiente
cp backend/.env.example backend/.env

# 5. Inicializar banco
cd backend && npm run init-db && cd ..

# 6. Executar em desenvolvimento
npm run dev:all
```

### Comandos Disponíveis

```bash
# Desenvolvimento
npm run dev              # Frontend (Next.js)
npm run dev:backend      # Backend (Express)
npm run dev:all         # Frontend + Backend

# Build
npm run build           # Build frontend
npm run build:backend   # Build backend

# Testes
npm test               # Testes frontend
npm run test:backend   # Testes backend
npm run test:all      # Todos os testes

# Linting
npm run lint          # ESLint frontend
npm run lint:backend  # ESLint backend

# Docker
docker-compose up -d   # Subir containers
docker-compose down    # Parar containers
docker-compose logs -f # Ver logs
```

## 🌐 Acessos da Aplicação

### Local (Docker)
- **🖥️ Frontend**: http://localhost:3000
- **🔧 API**: http://localhost:3001
- **👑 Admin**: http://localhost:3000/admin
- **🗄️ PostgreSQL**: localhost:5432
- **🌐 Nginx**: http://localhost:80

### AWS (Produção)
- **🌍 Frontend**: https://seu-dominio.com
- **🔧 API**: https://api.seu-dominio.com
- **👑 Admin**: https://seu-dominio.com/admin

### Credenciais Padrão (Desenvolvimento)

```
📧 Email: admin@vxautopecas.com
🔐 Senha: admin123
```

## 🧪 Testes e Qualidade

### Testes Automatizados
- **Unit Tests**: Jest + Testing Library
- **Integration Tests**: Supertest (API)
- **E2E Tests**: Playwright (opcional)

### Code Quality
- **ESLint**: Linting JavaScript/TypeScript
- **Prettier**: Formatação de código
- **Husky**: Git hooks para qualidade
- **TypeScript**: Tipagem estática

### Security
- **Dependabot**: Atualizações de segurança
- **Trivy**: Scan de vulnerabilidades
- **OWASP**: Práticas de segurança web

## 🔧 Configuração Avançada

### Variáveis de Ambiente

#### Backend (.env)
```env
# Database
DATABASE_URL=postgresql://vxuser:vxpass123@localhost:5432/vx_autopecas

# Security
JWT_SECRET=sua_chave_secreta_super_segura
BCRYPT_ROUNDS=12

# API
PORT=3001
NODE_ENV=development
CORS_ORIGIN=http://localhost:3000

# Redis (opcional)
REDIS_URL=redis://localhost:6379
```

#### Frontend (next.config.js)
```javascript
/** @type {import('next').NextConfig} */
const nextConfig = {
  env: {
    NEXT_PUBLIC_API_URL: process.env.NEXT_PUBLIC_API_URL || 'http://localhost:3001',
  },
  // Configurações de produção
  output: 'standalone',
  experimental: {
    serverActions: true,
  },
}

module.exports = nextConfig
```
- `postgres_data`: Dados do PostgreSQL
- `redis_data`: Cache Redis
- `uploads`: Arquivos enviados

### Variáveis de Ambiente
Configuradas no `docker-compose.yml`:
- `DB_HOST`, `DB_USER`, `DB_PASSWORD`
- `JWT_SECRET`
- `NODE_ENV`
- `FRONTEND_URL`

## 🔧 Scripts Disponíveis

### Frontend
- `npm run dev` - Inicia servidor de desenvolvimento
- `npm run build` - Build para produção
- `npm run start` - Inicia servidor de produção
- `npm run lint` - Executa linting

### Backend
- `npm run dev` - Inicia servidor com nodemon
- `npm start` - Inicia servidor de produção
- `npm run init-db` - Inicializa banco de dados

## 📊 Estrutura do Banco de Dados

### Tabelas Principais

#### users
- id, name, email, password, phone, role, timestamps

#### categories
- id, name, slug, description, image_url, active, timestamps

#### products
- id, name, description, price, stock, category_id, brand, model, part_number, images, active, timestamps

#### orders
- id, user_id, total, status, shipping_address, payment_method, payment_status, tracking_code, timestamps

#### order_items
- id, order_id, product_id, quantity, price, timestamps

#### cart_items
- id, user_id, product_id, quantity, timestamps

## 🔐 Autenticação

### Usuário Administrador Padrão
- **Email:** admin@vxautopecas.com
- **Senha:** admin123

### Endpoints da API

#### Autenticação
- `POST /api/auth/register` - Registro de usuário
- `POST /api/auth/login` - Login
- `GET /api/auth/verify` - Verificar token

#### Produtos
- `GET /api/products` - Listar produtos
- `GET /api/products/:id` - Buscar produto
- `POST /api/products` - Criar produto (admin)
- `PUT /api/products/:id` - Atualizar produto (admin)
- `DELETE /api/products/:id` - Remover produto (admin)

#### Categorias
- `GET /api/categories` - Listar categorias
- `GET /api/categories/:slug` - Buscar categoria

#### Pedidos
- `POST /api/orders` - Criar pedido
- `GET /api/orders` - Listar pedidos do usuário
- `GET /api/orders/:id` - Buscar pedido específico

## 🚀 Deploy

### Frontend (Vercel)
```bash
npm run build
# Deploy na Vercel ou plataforma de sua escolha
```

### Backend (Railway/Heroku)
```bash
# Configurar variáveis de ambiente na plataforma
# Fazer deploy do diretório backend/
```

### Banco de Dados
- Recomendado: Railway PostgreSQL, Supabase ou Neon

## 🤝 Contribuição

1. Fork o projeto
2. Crie uma branch para sua feature (`git checkout -b feature/nova-feature`)
3. Commit suas mudanças (`git commit -m 'Adiciona nova feature'`)
4. Push para a branch (`git push origin feature/nova-feature`)
5. Abra um Pull Request

## 📄 Licença

## 🚀 Roadmap e Próximas Funcionalidades

### ✅ Concluído
- [x] Frontend completo com Next.js e Tailwind
- [x] Backend API REST com Node.js e Express
- [x] Banco de dados PostgreSQL com schema completo
- [x] Sistema de autenticação JWT
- [x] Painel administrativo (CRUD completo)
- [x] Containerização com Docker
- [x] Infraestrutura AWS com Terraform
- [x] CI/CD com GitHub Actions
- [x] Monitoramento e alertas
- [x] Scripts de deploy automatizado

### � Em Desenvolvimento
- [ ] Sistema de pagamentos (Stripe/PayPal)
- [ ] Notificações por email
- [ ] PWA (Progressive Web App)
- [ ] Chat de suporte em tempo real
- [ ] Sistema de cupons e promoções

### 📋 Backlog
- [ ] App mobile (React Native)
- [ ] Integração com marketplace (Mercado Livre)
- [ ] BI e relatórios avançados
- [ ] Sistema de afiliados
- [ ] Multi-tenancy para franquias

## 🤝 Contribuindo

### Como Contribuir

1. **Fork** o repositório
2. **Clone** seu fork: `git clone https://github.com/SEU_USUARIO/e-commerce-vx-autopecas.git`
3. **Crie** uma branch: `git checkout -b feature/nova-funcionalidade`
4. **Commit** suas mudanças: `git commit -m 'Add: nova funcionalidade'`
5. **Push** para a branch: `git push origin feature/nova-funcionalidade`
6. **Abra** um Pull Request

### Padrões de Código

```bash
# Antes de commitar
npm run lint          # Verificar linting
npm run test          # Executar testes
npm run build         # Testar build
```

### Estrutura de Commits

- `feat:` Nova funcionalidade
- `fix:` Correção de bug
- `docs:` Documentação
- `style:` Formatação
- `refactor:` Refatoração
- `test:` Testes
- `chore:` Manutenção

## 📄 Licença

Este projeto está licenciado sob a **MIT License** - veja o arquivo [LICENSE](LICENSE) para detalhes.

## 📞 Suporte e Contato

### 🐛 Reportar Bugs
- Abra uma [issue](https://github.com/skywalker2077/e-commerce-vx-autopecas/issues)
- Descreva o problema detalhadamente
- Inclua steps para reproduzir
- Adicione screenshots se necessário

### 💡 Solicitar Funcionalidades
- Abra uma [feature request](https://github.com/skywalker2077/e-commerce-vx-autopecas/issues/new?template=feature_request.md)
- Descreva a funcionalidade desejada
- Explique o caso de uso
- Inclua mockups se possível

### 📈 Status do Projeto

[![Build Status](https://github.com/skywalker2077/e-commerce-vx-autopecas/workflows/CI/badge.svg)](https://github.com/skywalker2077/e-commerce-vx-autopecas/actions)
[![Code Coverage](https://codecov.io/gh/skywalker2077/e-commerce-vx-autopecas/branch/main/graph/badge.svg)](https://codecov.io/gh/skywalker2077/e-commerce-vx-autopecas)
[![Dependencies](https://david-dm.org/skywalker2077/e-commerce-vx-autopecas.svg)](https://david-dm.org/skywalker2077/e-commerce-vx-autopecas)

### 🌟 Agradecimentos

- **Next.js Team** - Framework React incrível
- **Vercel** - Plataforma de deploy
- **AWS** - Infraestrutura cloud
- **PostgreSQL** - Banco de dados robusto
- **Docker** - Containerização
- **Terraform** - Infrastructure as Code
- **GitHub** - Hospedagem e CI/CD

### 📊 Estatísticas

```
📦 Tamanho do projeto: ~50MB
🗂️ Arquivos: 150+ files
📝 Linhas de código: 15,000+
🏷️ Versão: 1.0.0
🔧 Node.js: 18+
🐳 Docker: Multi-stage builds
☁️ AWS: Production ready
⚡ Performance: Optimized
🔒 Security: Best practices
```

---

<div align="center">

**VX Autopeças** - E-commerce Completo para Autopeças

Desenvolvido com ❤️ por **skywalker2077**

[🌐 Website](https://vxautopecas.com) • [📧 Email](mailto:contato@vxautopecas.com) • [📱 WhatsApp](https://wa.me/5511999999999)

</div>