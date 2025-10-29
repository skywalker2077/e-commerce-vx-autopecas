# ===============================================
# VARIABLES - VX Autopeças Desenvolvimento
# ===============================================

# Projeto
variable "project_name" {
  description = "Nome do projeto"
  type        = string
  default     = "vx-autopecas"
}

variable "environment" {
  description = "Ambiente (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "Região AWS"
  type        = string
  default     = "us-east-1"
}

# ===============================================
# NETWORKING
# ===============================================

variable "vpc_cidr" {
  description = "CIDR block para a VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  description = "Número de Availability Zones"
  type        = number
  default     = 2
}

variable "enable_nat_gateway" {
  description = "Habilitar NAT Gateway"
  type        = bool
  default     = true
}

variable "enable_vpn_gateway" {
  description = "Habilitar VPN Gateway"
  type        = bool
  default     = false
}

# ===============================================
# DATABASE (RDS)
# ===============================================

variable "db_name" {
  description = "Nome do banco de dados"
  type        = string
  default     = "vx_autopecas"
}

variable "db_username" {
  description = "Username do banco de dados"
  type        = string
  default     = "vxuser"
}

variable "db_password" {
  description = "Password do banco de dados"
  type        = string
  sensitive   = true
  default     = "VxAutopecas2024!Dev"
}

variable "db_instance_class" {
  description = "Classe da instância RDS"
  type        = string
  default     = "db.t3.micro"
}

variable "db_engine_version" {
  description = "Versão do PostgreSQL"
  type        = string
  default     = "15.4"
}

variable "db_allocated_storage" {
  description = "Storage alocado para RDS (GB)"
  type        = number
  default     = 20
}

variable "db_max_allocated_storage" {
  description = "Storage máximo para auto scaling (GB)"
  type        = number
  default     = 100
}

variable "db_backup_retention_period" {
  description = "Período de retenção de backup (dias)"
  type        = number
  default     = 7
}

variable "db_multi_az" {
  description = "Habilitar Multi-AZ deployment"
  type        = bool
  default     = false
}

variable "db_publicly_accessible" {
  description = "Tornar RDS publicamente acessível"
  type        = bool
  default     = false
}

# ===============================================
# ELASTICACHE (REDIS)
# ===============================================

variable "redis_node_type" {
  description = "Tipo de nó do Redis"
  type        = string
  default     = "cache.t3.micro"
}

variable "redis_num_cache_nodes" {
  description = "Número de nós do cache"
  type        = number
  default     = 1
}

variable "redis_auth_token" {
  description = "Token de autenticação do Redis"
  type        = string
  sensitive   = true
  default     = "VxAutopecasRedis2024DevToken"
}

variable "redis_engine_version" {
  description = "Versão do Redis"
  type        = string
  default     = "7.0"
}

variable "redis_parameter_group_name" {
  description = "Nome do parameter group do Redis"
  type        = string
  default     = "default.redis7"
}

# ===============================================
# ECS
# ===============================================

variable "ecs_cpu" {
  description = "CPU para tasks ECS (1024 = 1 vCPU)"
  type        = number
  default     = 256
}

variable "ecs_memory" {
  description = "Memória para tasks ECS (MB)"
  type        = number
  default     = 512
}

variable "ecs_desired_count" {
  description = "Número desejado de tasks ECS"
  type        = number
  default     = 1
}

variable "ecs_min_capacity" {
  description = "Capacidade mínima para auto scaling"
  type        = number
  default     = 1
}

variable "ecs_max_capacity" {
  description = "Capacidade máxima para auto scaling"
  type        = number
  default     = 3
}

# ===============================================
# APPLICATION LOAD BALANCER
# ===============================================

variable "alb_enable_deletion_protection" {
  description = "Habilitar proteção contra deleção do ALB"
  type        = bool
  default     = false
}

variable "alb_idle_timeout" {
  description = "Timeout de idle do ALB (segundos)"
  type        = number
  default     = 60
}

variable "alb_enable_cross_zone_load_balancing" {
  description = "Habilitar cross-zone load balancing"
  type        = bool
  default     = true
}

# ===============================================
# S3
# ===============================================

variable "s3_bucket_name" {
  description = "Nome do bucket S3"
  type        = string
  default     = ""
}

variable "s3_enable_versioning" {
  description = "Habilitar versionamento no S3"
  type        = bool
  default     = true
}

variable "s3_enable_encryption" {
  description = "Habilitar criptografia no S3"
  type        = bool
  default     = true
}

# ===============================================
# CLOUDWATCH
# ===============================================

variable "log_retention_in_days" {
  description = "Período de retenção dos logs CloudWatch (dias)"
  type        = number
  default     = 14
}

variable "enable_detailed_monitoring" {
  description = "Habilitar monitoramento detalhado"
  type        = bool
  default     = true
}

# ===============================================
# AUTO SCALING
# ===============================================

variable "cpu_target_value" {
  description = "Valor alvo de CPU para auto scaling (%)"
  type        = number
  default     = 70
}

variable "memory_target_value" {
  description = "Valor alvo de memória para auto scaling (%)"
  type        = number
  default     = 80
}

variable "scale_up_cooldown" {
  description = "Cooldown para scale up (segundos)"
  type        = number
  default     = 300
}

variable "scale_down_cooldown" {
  description = "Cooldown para scale down (segundos)"
  type        = number
  default     = 300
}

# ===============================================
# DOMAIN E SSL
# ===============================================

variable "domain_name" {
  description = "Nome do domínio principal"
  type        = string
  default     = ""
}

variable "subdomain_name" {
  description = "Nome do subdomínio"
  type        = string
  default     = ""
}

variable "create_route53_zone" {
  description = "Criar zona Route53"
  type        = bool
  default     = false
}

variable "create_acm_certificate" {
  description = "Criar certificado ACM"
  type        = bool
  default     = false
}

# ===============================================
# TAGS
# ===============================================

variable "additional_tags" {
  description = "Tags adicionais para recursos"
  type        = map(string)
  default     = {}
}

variable "cost_center" {
  description = "Centro de custo"
  type        = string
  default     = "development"
}

variable "owner" {
  description = "Proprietário dos recursos"
  type        = string
  default     = "vx-autopecas-team"
}

# ===============================================
# FEATURES FLAGS
# ===============================================

variable "enable_waf" {
  description = "Habilitar WAF"
  type        = bool
  default     = false
}

variable "enable_cloudfront" {
  description = "Habilitar CloudFront"
  type        = bool
  default     = false
}

variable "enable_elasticache" {
  description = "Habilitar ElastiCache"
  type        = bool
  default     = true
}

variable "enable_rds_monitoring" {
  description = "Habilitar enhanced monitoring RDS"
  type        = bool
  default     = true
}

variable "enable_backup" {
  description = "Habilitar backup automático"
  type        = bool
  default     = true
}

# ===============================================
# SECRETS MANAGER
# ===============================================

variable "secrets_recovery_window_in_days" {
  description = "Janela de recuperação para secrets (dias)"
  type        = number
  default     = 7
}

# ===============================================
# CONTAINER IMAGES
# ===============================================

variable "frontend_image" {
  description = "Imagem Docker do frontend"
  type        = string
  default     = "nginx:alpine"
}

variable "backend_image" {
  description = "Imagem Docker do backend"
  type        = string
  default     = "node:18-alpine"
}

variable "image_tag" {
  description = "Tag da imagem Docker"
  type        = string
  default     = "latest"
}