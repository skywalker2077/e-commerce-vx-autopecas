# ===============================================
# TERRAFORM VARIABLES - DESENVOLVIMENTO
# ===============================================

# Configurações do Projeto
project_name = "vx-autopecas"
environment  = "dev"
aws_region   = "us-east-1"

# Networking
vpc_cidr                = "10.0.0.0/16"
az_count               = 2
enable_nat_gateway     = true
enable_vpn_gateway     = false

# Database (RDS PostgreSQL)
db_name                    = "vx_autopecas"
db_username               = "vxuser"
db_password               = "VxAutopecas2024!Dev"
db_instance_class         = "db.t3.micro"
db_engine_version         = "15.4"
db_allocated_storage      = 20
db_max_allocated_storage  = 100
db_backup_retention_period = 7
db_multi_az               = false
db_publicly_accessible    = false

# ElastiCache (Redis)
redis_node_type              = "cache.t3.micro"
redis_num_cache_nodes        = 1
redis_auth_token            = "VxAutopecasRedis2024DevToken"
redis_engine_version        = "7.0"
redis_parameter_group_name  = "default.redis7"

# ECS Configuration
ecs_cpu           = 256
ecs_memory        = 512
ecs_desired_count = 1
ecs_min_capacity  = 1
ecs_max_capacity  = 3

# Application Load Balancer
alb_enable_deletion_protection        = false
alb_idle_timeout                     = 60
alb_enable_cross_zone_load_balancing = true

# S3 Configuration
s3_bucket_name       = "vx-autopecas-storage-dev"
s3_enable_versioning = true
s3_enable_encryption = true

# CloudWatch Logs
log_retention_in_days     = 14
enable_detailed_monitoring = true

# Auto Scaling
cpu_target_value      = 70
memory_target_value   = 80
scale_up_cooldown     = 300
scale_down_cooldown   = 300

# Domain & SSL (não configurado para dev)
domain_name           = ""
subdomain_name        = ""
create_route53_zone   = false
create_acm_certificate = false

# Feature Flags
enable_waf           = false
enable_cloudfront    = false
enable_elasticache   = true
enable_rds_monitoring = true
enable_backup        = true

# Secrets Manager
secrets_recovery_window_in_days = 7

# Container Images
frontend_image = "nginx:alpine"
backend_image  = "node:18-alpine"
image_tag      = "latest"

# Tags Adicionais
additional_tags = {
  CostCenter = "development"
  Team       = "vx-autopecas"
  Purpose    = "e-commerce-development"
}

cost_center = "development"
owner       = "vx-autopecas-team"