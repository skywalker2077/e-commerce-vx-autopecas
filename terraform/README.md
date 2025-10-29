# VX Autopeças - Infraestrutura AWS com Terraform

Este diretório contém a configuração de infraestrutura como código (IaC) para o projeto VX Autopeças na AWS.

## 🏗️ Arquitetura Recomendada

### Ambiente de Produção
```
┌─────────────────────────────────────────────────────────────┐
│                     AWS Cloud (us-east-1)                  │
├─────────────────────────────────────────────────────────────┤
│  ┌─────────────────┐    ┌─────────────────┐                │
│  │   CloudFront    │    │    Route 53     │                │
│  │   (Global CDN)  │    │   (DNS + SSL)   │                │
│  └─────────┬───────┘    └─────────────────┘                │
│            │                                               │
│  ┌─────────▼───────────────────────────────────────────┐   │
│  │              Application Load Balancer              │   │
│  │                 (ALB + SSL/TLS)                     │   │
│  └─────────┬───────────────┬───────────────────────────┘   │
│            │               │                               │
│    ┌───────▼────┐  ┌──────▼────┐                          │
│    │    ECS     │  │    ECS    │                          │
│    │ Frontend   │  │  Backend  │                          │
│    │ (Next.js)  │  │(Node.js)  │                          │
│    └────────────┘  └─────┬─────┘                          │
│                          │                                │
│    ┌────────────┐  ┌─────▼─────┐  ┌─────────────┐         │
│    │   Redis    │  │    RDS    │  │     S3      │         │
│    │ ElastiCache│  │PostgreSQL │  │   Storage   │         │
│    └────────────┘  └───────────┘  └─────────────┘         │
└─────────────────────────────────────────────────────────────┘
```

## 📁 Estrutura dos Arquivos

```
terraform/
├── environments/
│   ├── dev/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── terraform.tfvars
│   └── prod/
│       ├── main.tf
│       ├── variables.tf
│       └── terraform.tfvars
├── modules/
│   ├── networking/
│   ├── compute/
│   ├── database/
│   ├── storage/
│   └── monitoring/
├── shared/
│   ├── backend.tf
│   └── providers.tf
└── scripts/
    ├── deploy.sh
    └── destroy.sh
```

## 🚀 Início Rápido

### 1. Pré-requisitos
```bash
# Instalar Terraform
# Windows (Chocolatey)
choco install terraform

# Instalar AWS CLI
# Windows (Chocolatey)
choco install awscli

# Configurar credenciais AWS
aws configure
```

### 2. Configuração Inicial
```bash
# Clone e navegue para o diretório
cd terraform/environments/dev

# Inicializar Terraform
terraform init

# Planejar deployment
terraform plan

# Aplicar infraestrutura
terraform apply
```

### 3. Variáveis de Ambiente
Criar arquivo `terraform.tfvars`:
```hcl
# Configurações do projeto
project_name = "vx-autopecas"
environment  = "dev"

# Networking
vpc_cidr = "10.0.0.0/16"
availability_zones = ["us-east-1a", "us-east-1b"]

# Database
db_instance_class = "db.t3.micro"
db_allocated_storage = 20

# ECS
ecs_cpu = 256
ecs_memory = 512
```

## 🏷️ Recursos AWS Utilizados

### Rede e Segurança
- **VPC** - Virtual Private Cloud isolada
- **Subnets** - Públicas e privadas em múltiplas AZs
- **Internet Gateway** - Acesso à internet
- **NAT Gateway** - Saída segura para recursos privados
- **Security Groups** - Firewall de instâncias
- **ACLs** - Controle de acesso de rede

### Compute
- **ECS Fargate** - Container orchestration serverless
- **Application Load Balancer** - Distribuição de tráfego
- **Auto Scaling** - Escalabilidade automática
- **CloudWatch** - Monitoramento e logs

### Database e Storage
- **RDS PostgreSQL** - Banco de dados gerenciado
- **ElastiCache Redis** - Cache em memória
- **S3** - Armazenamento de objetos
- **EFS** - Sistema de arquivos compartilhado

### Rede de Entrega
- **CloudFront** - CDN global
- **Route 53** - DNS e health checks
- **Certificate Manager** - SSL/TLS automático

## 💰 Estimativa de Custos

### Ambiente de Desenvolvimento (Mensal)
- **ECS Fargate**: ~$15-30
- **RDS db.t3.micro**: ~$15
- **ElastiCache cache.t3.micro**: ~$15
- **ALB**: ~$20
- **NAT Gateway**: ~$35
- **S3**: ~$5
- **Total**: ~$105-125/mês

### Ambiente de Produção (Mensal)
- **ECS Fargate**: ~$50-100
- **RDS db.t3.small**: ~$30
- **ElastiCache cache.t3.small**: ~$30
- **ALB**: ~$20
- **NAT Gateway**: ~$35
- **CloudFront**: ~$10
- **S3**: ~$10
- **Total**: ~$185-235/mês

## 🔒 Segurança

### Práticas Implementadas
- **WAF** - Web Application Firewall
- **Security Groups** - Acesso mínimo necessário
- **IAM Roles** - Princípio do menor privilégio
- **Secrets Manager** - Gerenciamento de credenciais
- **VPC Flow Logs** - Auditoria de rede
- **CloudTrail** - Auditoria de API calls

### Criptografia
- **RDS** - Encryption at rest
- **S3** - Server-side encryption
- **ECS** - Encryption in transit
- **ALB** - SSL/TLS termination

## 📊 Monitoramento

### CloudWatch Dashboards
- **Application Metrics**
  - Response time
  - Error rate
  - Throughput
  - CPU/Memory utilization

- **Database Metrics**
  - Connection count
  - Query performance
  - Storage utilization

- **Infrastructure Metrics**
  - ECS service health
  - Load balancer health
  - Auto scaling events

### Alertas
- **High Error Rate** (> 5%)
- **High Response Time** (> 2s)
- **Database Connection Issues**
- **ECS Service Failures**
- **High CPU/Memory Usage** (> 80%)

## 🚀 Deploy Pipeline

### CI/CD com GitHub Actions
```yaml
# .github/workflows/deploy.yml
name: Deploy to AWS
on:
  push:
    branches: [main]

jobs:
  terraform:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Setup Terraform
        uses: hashicorp/setup-terraform@v2
      - name: Terraform Apply
        run: |
          cd terraform/environments/prod
          terraform init
          terraform apply -auto-approve
```

## 🔄 Backup e Disaster Recovery

### Estratégia de Backup
- **RDS Automated Backups** - 7 dias de retenção
- **S3 Cross-Region Replication** - Replicação automática
- **ECS Service Discovery** - Alta disponibilidade

### Disaster Recovery
- **Multi-AZ Deployment** - Failover automático
- **Database Read Replicas** - Leitura distribuída
- **Application Load Balancer** - Health checks

## 📋 Comandos Úteis

### Terraform
```bash
# Inicializar
terraform init

# Planejar
terraform plan -var-file="terraform.tfvars"

# Aplicar
terraform apply -var-file="terraform.tfvars"

# Destruir
terraform destroy -var-file="terraform.tfvars"

# Formatar código
terraform fmt -recursive

# Validar configuração
terraform validate
```

### AWS CLI
```bash
# Listar recursos ECS
aws ecs list-clusters

# Ver logs do CloudWatch
aws logs describe-log-groups

# Status do RDS
aws rds describe-db-instances

# Status do S3
aws s3 ls
```

## 🎯 Próximos Passos

1. **Implementar WAF Rules**
2. **Configurar CloudWatch Synthetic Monitoring**
3. **Implementar Blue/Green Deployment**
4. **Adicionar ElasticSearch para logs**
5. **Configurar API Gateway**
6. **Implementar Lambda Functions para tasks**

---

**Custos estimados podem variar baseados no uso real e região AWS selecionada.*