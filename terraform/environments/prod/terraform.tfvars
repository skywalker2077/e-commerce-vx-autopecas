# ===============================================
# TERRAFORM VARIABLES - PRODUÇÃO
# ===============================================

# Configurações do Projeto
project_name = "vx-autopecas"
environment  = "prod"
aws_region   = "us-east-1"

# Networking
vpc_cidr                = "10.1.0.0/16"
az_count               = 3
enable_nat_gateway     = true
enable_vpn_gateway     = false

# Database (RDS PostgreSQL)
db_name                    = "vx_autopecas"
db_username               = "vxuser"
db_password               = "VxAutopecasProd2024!Secure"
db_instance_class         = "db.t3.small"
db_engine_version         = "15.4"
db_allocated_storage      = 100
db_max_allocated_storage  = 1000
db_backup_retention_period = 30
db_multi_az               = true
db_publicly_accessible    = false

# ElastiCache (Redis)
redis_node_type              = "cache.t3.small"
redis_num_cache_nodes        = 2
redis_auth_token            = "VxAutopecasRedis2024ProdSecureToken"
redis_engine_version        = "7.0"
redis_parameter_group_name  = "default.redis7"

# ECS Configuration
ecs_cpu           = 512
ecs_memory        = 1024
ecs_desired_count = 2
ecs_min_capacity  = 2
ecs_max_capacity  = 10

# Application Load Balancer
alb_enable_deletion_protection        = true
alb_idle_timeout                     = 60
alb_enable_cross_zone_load_balancing = true

# S3 Configuration
s3_bucket_name       = "vx-autopecas-storage-prod"
s3_enable_versioning = true
s3_enable_encryption = true

# CloudWatch Logs
log_retention_in_days     = 30
enable_detailed_monitoring = true

# Auto Scaling
cpu_target_value      = 70
memory_target_value   = 80
scale_up_cooldown     = 180
scale_down_cooldown   = 300

# Domain & SSL
domain_name           = "vxautopecas.com.br"
subdomain_name        = "www"
create_route53_zone   = true
create_acm_certificate = true

# Feature Flags
enable_waf           = true
enable_cloudfront    = true
enable_elasticache   = true
enable_rds_monitoring = true
enable_backup        = true

# Secrets Manager
secrets_recovery_window_in_days = 30

# Container Images
frontend_image = "vxautopecas/frontend"
backend_image  = "vxautopecas/backend"
image_tag      = "v1.0.0"

# Tags Adicionais
additional_tags = {
  CostCenter = "production"
  Team       = "vx-autopecas"
  Purpose    = "e-commerce-production"
  Backup     = "daily"
  Security   = "high"
}

cost_center = "production"
owner       = "vx-autopecas-team"