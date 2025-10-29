# VX Autopeças - Guia de Deploy AWS com Terraform

## 🚀 Deploy Automatizado com GitHub Actions

### Pré-requisitos

1. **Conta AWS**:
   - Acesso programático configurado
   - Permissões adequadas para ECS, RDS, VPC, ALB, etc.

2. **Secrets do GitHub**:
   ```
   AWS_ACCESS_KEY_ID
   AWS_SECRET_ACCESS_KEY
   SLACK_WEBHOOK_URL (opcional)
   ```

3. **Branches**:
   - `main` → ambiente de produção
   - `develop` → ambiente de desenvolvimento

### Deploy Automático

#### Push para Branch
```bash
# Deploy automático para dev
git checkout develop
git push origin develop

# Deploy automático para prod
git checkout main
git push origin main
```

#### Deploy Manual
1. Acesse **Actions** no GitHub
2. Selecione **VX Autopeças - Deploy AWS**
3. Clique em **Run workflow**
4. Escolha:
   - Environment: `dev` ou `prod`
   - Action: `plan` ou `apply`

### Workflow do Deploy

```
┌─────────────────┐
│   Setup         │ → Determina ambiente baseado na branch
└─────────────────┘
          │
┌─────────────────┐
│   Validate      │ → Linting, testes, validação Terraform
└─────────────────┘
          │
┌─────────────────┐
│   Security      │ → Scan de vulnerabilidades
└─────────────────┘
          │
┌─────────────────┐
│   Build         │ → Build e push das imagens Docker
└─────────────────┘
          │
┌─────────────────┐
│   Deploy        │ → Deploy da infraestrutura AWS
└─────────────────┘
          │
┌─────────────────┐
│ Integration     │ → Testes de integração
└─────────────────┘
          │
┌─────────────────┐
│   Notify        │ → Notificação do status
└─────────────────┘
```

## 🛠️ Deploy Manual Local

### 1. Pré-requisitos

```powershell
# Instalar Terraform
winget install HashiCorp.Terraform

# Instalar AWS CLI
winget install Amazon.AWSCLI

# Configurar credenciais AWS
aws configure
```

### 2. Deploy com Script Windows

```powershell
# Navegar para o diretório do projeto
cd "C:\Users\Usuário\VS\e-commerce-vx autopeças\terraform\scripts"

# Deploy desenvolvimento
.\deploy.bat dev plan
.\deploy.bat dev apply

# Deploy produção
.\deploy.bat prod plan
.\deploy.bat prod apply
```

### 3. Deploy Manual Terraform

```powershell
# Desenvolvimento
cd terraform\environments\dev
terraform init
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"

# Produção
cd ..\prod
terraform init
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
```

## 📊 Monitoramento

### Script de Monitoramento

```powershell
# Status geral
.\monitor.ps1 -Environment dev -Action all

# Apenas status dos serviços
.\monitor.ps1 -Environment dev -Action status

# Análise de custos
.\monitor.ps1 -Environment dev -Action costs

# Alarmes CloudWatch
.\monitor.ps1 -Environment dev -Action alarms

# Logs da aplicação
.\monitor.ps1 -Environment dev -Action logs

# Métricas de performance
.\monitor.ps1 -Environment dev -Action metrics
```

### Dashboards AWS

1. **CloudWatch Dashboard**:
   - CPU e memória dos containers
   - Conexões RDS
   - Latência do ALB
   - Throughput da aplicação

2. **Cost Explorer**:
   - Custos por serviço
   - Tendências mensais
   - Alertas de orçamento

3. **X-Ray** (se habilitado):
   - Tracing de requisições
   - Performance de endpoints
   - Análise de gargalos

## 🔧 Troubleshooting

### Problemas Comuns

#### 1. Deploy Falha
```powershell
# Verificar logs do Terraform
terraform show
terraform refresh
terraform state list

# Verificar recursos AWS
aws ecs describe-services --cluster vx-autopecas-dev --services vx-autopecas-dev
aws rds describe-db-instances --db-instance-identifier vx-autopecas-dev
```

#### 2. Aplicação Não Responde
```powershell
# Verificar logs ECS
aws logs describe-log-groups
aws logs get-log-events --log-group-name "/ecs/vx-autopecas-dev" --log-stream-name "STREAM_NAME"

# Verificar load balancer
aws elbv2 describe-load-balancers
aws elbv2 describe-target-health --target-group-arn "TARGET_GROUP_ARN"
```

#### 3. Problemas de Conectividade
```powershell
# Verificar security groups
aws ec2 describe-security-groups --group-names "vx-autopecas-*"

# Verificar subnets e routing
aws ec2 describe-subnets
aws ec2 describe-route-tables
```

### Comandos de Diagnóstico

```powershell
# Status completo da infraestrutura
.\monitor.ps1 -Environment dev -Action all

# Verificar custos
aws ce get-cost-and-usage --time-period Start=2024-01-01,End=2024-01-31 --granularity MONTHLY --metrics BlendedCost

# Health check manual
curl http://ALB_DNS_NAME/health
curl http://ALB_DNS_NAME/api/health
```

## 🔄 Rollback

### Rollback Automático
```powershell
# Rollback para versão anterior
git revert HEAD
git push origin main

# Ou usando tag específica
git reset --hard v1.0.0
git push --force-with-lease origin main
```

### Rollback Manual
```powershell
# Listar versões das imagens
aws ecr describe-images --repository-name vx-autopecas-frontend-dev

# Atualizar service com imagem anterior
aws ecs update-service --cluster vx-autopecas-dev --service vx-autopecas-dev --task-definition TASK_DEFINITION:REVISION
```

## 🧹 Cleanup

### Destruir Ambiente
```powershell
# Via script
.\deploy.bat dev destroy

# Via Terraform
cd terraform\environments\dev
terraform destroy -var-file="terraform.tfvars"
```

### Limpeza Completa
```powershell
# Remover imagens ECR
aws ecr list-images --repository-name vx-autopecas-frontend-dev --query 'imageIds[*]' --output json | aws ecr batch-delete-image --repository-name vx-autopecas-frontend-dev --image-ids file:///dev/stdin

# Remover bucket S3 de estado
aws s3 rm s3://vx-autopecas-terraform-state-dev --recursive
aws s3api delete-bucket --bucket vx-autopecas-terraform-state-dev

# Remover tabela DynamoDB
aws dynamodb delete-table --table-name vx-autopecas-terraform-locks
```

## 📈 Otimização de Custos

### Desenvolvimento
- **Desligar recursos fora do horário**:
  ```powershell
  # Parar ECS service
  aws ecs update-service --cluster vx-autopecas-dev --service vx-autopecas-dev --desired-count 0
  
  # Parar RDS instance
  aws rds stop-db-instance --db-instance-identifier vx-autopecas-dev
  ```

### Produção
- **Auto Scaling configurado**
- **Spot instances para tasks não críticas**
- **Reserved instances para RDS**
- **CloudFront para cache de assets**

### Monitoramento de Custos
```powershell
# Configurar budget alerts
aws budgets create-budget --account-id ACCOUNT_ID --budget file://budget.json

# Configurar cost anomaly detection
aws ce create-anomaly-detector --anomaly-detector file://detector.json
```

## 🔐 Segurança

### Checklist de Segurança
- [ ] WAF habilitado no ALB
- [ ] SSL/TLS certificates configurados
- [ ] Security groups com least privilege
- [ ] RDS com backup e encryption
- [ ] Secrets Manager para credenciais
- [ ] VPC Flow Logs habilitados
- [ ] CloudTrail configurado
- [ ] IAM roles com permissões mínimas

### Auditoria
```powershell
# Verificar configurações de segurança
aws config get-compliance-summary
aws securityhub get-findings

# Verificar vulnerabilidades
aws inspector describe-findings
```

---

## 📞 Suporte

Para problemas com o deploy:

1. **Verificar logs**: `.\monitor.ps1 -Environment dev -Action logs`
2. **Verificar status**: `.\monitor.ps1 -Environment dev -Action status`
3. **Consultar documentação AWS**
4. **Abrir issue no repositório**

**Custos Estimados**:
- **Desenvolvimento**: $115-150/mês
- **Produção**: $230-310/mês

**Links Úteis**:
- [AWS Console](https://console.aws.amazon.com/)
- [Terraform Registry](https://registry.terraform.io/)
- [VX Autopeças Repository](https://github.com/skywalker2077/e-commerce-vx-autopecas)