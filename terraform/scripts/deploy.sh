#!/bin/bash

# VX Autopeças - Script de Deploy Terraform
# Uso: ./deploy.sh [environment] [action]
# Exemplo: ./deploy.sh dev plan

set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Função para logging
log() {
    echo -e "${BLUE}[$(date +'%Y-%m-%d %H:%M:%S')] $1${NC}"
}

error() {
    echo -e "${RED}[ERROR] $1${NC}" >&2
}

success() {
    echo -e "${GREEN}[SUCCESS] $1${NC}"
}

warning() {
    echo -e "${YELLOW}[WARNING] $1${NC}"
}

# Função de ajuda
show_help() {
    cat << EOF
VX Autopeças - Script de Deploy Terraform

USAGE:
    ./deploy.sh [ENVIRONMENT] [ACTION]

ENVIRONMENTS:
    dev         Ambiente de desenvolvimento
    prod        Ambiente de produção

ACTIONS:
    plan        Executar terraform plan
    apply       Executar terraform apply
    destroy     Executar terraform destroy
    init        Executar terraform init
    validate    Validar configuração
    fmt         Formatar código Terraform
    state       Mostrar estado atual
    output      Mostrar outputs
    refresh     Atualizar estado

EXAMPLES:
    ./deploy.sh dev plan
    ./deploy.sh prod apply
    ./deploy.sh dev destroy

OPTIONS:
    -h, --help  Mostrar esta ajuda
    -v          Modo verbose
    -y          Confirmação automática (apenas para apply/destroy)

EOF
}

# Verificar pré-requisitos
check_prerequisites() {
    log "Verificando pré-requisitos..."
    
    # Verificar se terraform está instalado
    if ! command -v terraform &> /dev/null; then
        error "Terraform não está instalado. Instale em: https://terraform.io/downloads.html"
        exit 1
    fi
    
    # Verificar se AWS CLI está instalado
    if ! command -v aws &> /dev/null; then
        error "AWS CLI não está instalado. Instale em: https://aws.amazon.com/cli/"
        exit 1
    fi
    
    # Verificar credenciais AWS
    if ! aws sts get-caller-identity &> /dev/null; then
        error "Credenciais AWS não configuradas. Execute: aws configure"
        exit 1
    fi
    
    success "Pré-requisitos verificados"
}

# Validar parâmetros
validate_params() {
    if [[ -z "$ENVIRONMENT" ]]; then
        error "Ambiente não especificado"
        show_help
        exit 1
    fi
    
    if [[ "$ENVIRONMENT" != "dev" && "$ENVIRONMENT" != "prod" ]]; then
        error "Ambiente inválido. Use: dev ou prod"
        exit 1
    fi
    
    if [[ -z "$ACTION" ]]; then
        error "Ação não especificada"
        show_help
        exit 1
    fi
}

# Configurar backend remoto
setup_backend() {
    local env=$1
    log "Configurando backend remoto para $env..."
    
    # Criar bucket S3 para estado se não existir
    local bucket_name="vx-autopecas-terraform-state-$env"
    local region="us-east-1"
    
    if ! aws s3api head-bucket --bucket "$bucket_name" 2>/dev/null; then
        log "Criando bucket S3 para estado: $bucket_name"
        aws s3api create-bucket --bucket "$bucket_name" --region "$region"
        
        # Habilitar versionamento
        aws s3api put-bucket-versioning \
            --bucket "$bucket_name" \
            --versioning-configuration Status=Enabled
        
        # Habilitar criptografia
        aws s3api put-bucket-encryption \
            --bucket "$bucket_name" \
            --server-side-encryption-configuration '{
                "Rules": [{
                    "ApplyServerSideEncryptionByDefault": {
                        "SSEAlgorithm": "AES256"
                    }
                }]
            }'
    fi
    
    # Criar tabela DynamoDB para lock se não existir
    local table_name="vx-autopecas-terraform-locks"
    
    if ! aws dynamodb describe-table --table-name "$table_name" &>/dev/null; then
        log "Criando tabela DynamoDB para locks: $table_name"
        aws dynamodb create-table \
            --table-name "$table_name" \
            --attribute-definitions AttributeName=LockID,AttributeType=S \
            --key-schema AttributeName=LockID,KeyType=HASH \
            --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5
        
        # Aguardar tabela ficar ativa
        aws dynamodb wait table-exists --table-name "$table_name"
    fi
    
    success "Backend remoto configurado"
}

# Executar terraform
run_terraform() {
    local env=$1
    local action=$2
    local tf_dir="./environments/$env"
    
    if [[ ! -d "$tf_dir" ]]; then
        error "Diretório não encontrado: $tf_dir"
        exit 1
    fi
    
    log "Executando Terraform no ambiente: $env"
    cd "$tf_dir"
    
    case $action in
        "init")
            log "Inicializando Terraform..."
            terraform init -upgrade
            ;;
        "plan")
            log "Executando terraform plan..."
            terraform plan -var-file="terraform.tfvars" -out="tfplan"
            ;;
        "apply")
            log "Executando terraform apply..."
            if [[ "$AUTO_APPROVE" == "true" ]]; then
                terraform apply -var-file="terraform.tfvars" -auto-approve
            else
                terraform apply -var-file="terraform.tfvars"
            fi
            ;;
        "destroy")
            warning "ATENÇÃO: Esta ação irá destruir todos os recursos!"
            if [[ "$AUTO_APPROVE" == "true" ]]; then
                terraform destroy -var-file="terraform.tfvars" -auto-approve
            else
                read -p "Tem certeza? Digite 'yes' para continuar: " confirm
                if [[ "$confirm" == "yes" ]]; then
                    terraform destroy -var-file="terraform.tfvars"
                else
                    log "Operação cancelada"
                    exit 0
                fi
            fi
            ;;
        "validate")
            log "Validando configuração..."
            terraform validate
            ;;
        "fmt")
            log "Formatando código..."
            terraform fmt -recursive
            ;;
        "state")
            log "Mostrando estado atual..."
            terraform state list
            ;;
        "output")
            log "Mostrando outputs..."
            terraform output
            ;;
        "refresh")
            log "Atualizando estado..."
            terraform refresh -var-file="terraform.tfvars"
            ;;
        *)
            error "Ação inválida: $action"
            show_help
            exit 1
            ;;
    esac
    
    success "Operação concluída: $action"
}

# Backup do estado
backup_state() {
    local env=$1
    log "Criando backup do estado..."
    
    local backup_dir="./backups/$env/$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$backup_dir"
    
    # Fazer backup do estado local se existir
    if [[ -f "./environments/$env/terraform.tfstate" ]]; then
        cp "./environments/$env/terraform.tfstate" "$backup_dir/"
    fi
    
    # Fazer backup via terraform state pull
    cd "./environments/$env"
    terraform state pull > "$backup_dir/terraform.tfstate.backup"
    
    success "Backup criado em: $backup_dir"
}

# Verificar drift
check_drift() {
    local env=$1
    log "Verificando drift de configuração..."
    
    cd "./environments/$env"
    terraform plan -var-file="terraform.tfvars" -detailed-exitcode
    
    local exit_code=$?
    case $exit_code in
        0)
            success "Nenhum drift detectado"
            ;;
        1)
            error "Erro ao verificar drift"
            exit 1
            ;;
        2)
            warning "Drift detectado! Execute terraform apply para corrigir"
            ;;
    esac
}

# Função principal
main() {
    local start_time=$(date +%s)
    
    log "Iniciando deploy VX Autopeças..."
    log "Ambiente: $ENVIRONMENT"
    log "Ação: $ACTION"
    
    check_prerequisites
    validate_params
    
    # Backup apenas para apply/destroy
    if [[ "$ACTION" == "apply" || "$ACTION" == "destroy" ]]; then
        backup_state "$ENVIRONMENT"
    fi
    
    # Setup backend apenas para init/apply
    if [[ "$ACTION" == "init" || "$ACTION" == "apply" ]]; then
        setup_backend "$ENVIRONMENT"
    fi
    
    run_terraform "$ENVIRONMENT" "$ACTION"
    
    # Verificar drift após apply
    if [[ "$ACTION" == "apply" ]]; then
        check_drift "$ENVIRONMENT"
    fi
    
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    
    success "Deploy concluído em ${duration}s"
    
    # Mostrar outputs importantes
    if [[ "$ACTION" == "apply" ]]; then
        log "Outputs importantes:"
        cd "./environments/$ENVIRONMENT"
        terraform output | grep -E "(vpc_id|rds_endpoint|redis_endpoint)"
    fi
}

# Parse argumentos
while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -v|--verbose)
            set -x
            shift
            ;;
        -y|--yes)
            AUTO_APPROVE="true"
            shift
            ;;
        *)
            if [[ -z "$ENVIRONMENT" ]]; then
                ENVIRONMENT=$1
            elif [[ -z "$ACTION" ]]; then
                ACTION=$1
            else
                error "Argumento desconhecido: $1"
                show_help
                exit 1
            fi
            shift
            ;;
    esac
done

# Executar função principal
main