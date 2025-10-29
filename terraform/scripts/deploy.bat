@echo off
REM VX Autopeças - Script de Deploy Terraform para Windows
REM Uso: deploy.bat [environment] [action]
REM Exemplo: deploy.bat dev plan

setlocal enabledelayedexpansion

REM Cores para output (limitado no CMD)
set "GREEN=[92m"
set "RED=[91m"
set "YELLOW=[93m"
set "BLUE=[94m"
set "NC=[0m"

REM Verificar argumentos
if "%1"=="" goto show_help
if "%2"=="" goto show_help
if "%1"=="help" goto show_help
if "%1"=="-h" goto show_help
if "%1"=="--help" goto show_help

set ENVIRONMENT=%1
set ACTION=%2

REM Validar ambiente
if not "%ENVIRONMENT%"=="dev" if not "%ENVIRONMENT%"=="prod" (
    echo %RED%[ERROR] Ambiente inválido. Use: dev ou prod%NC%
    goto show_help
)

echo %BLUE%[INFO] VX Autopeças - Deploy Terraform%NC%
echo %BLUE%[INFO] Ambiente: %ENVIRONMENT%%NC%
echo %BLUE%[INFO] Ação: %ACTION%%NC%
echo.

REM Verificar pré-requisitos
call :check_prerequisites
if errorlevel 1 exit /b 1

REM Configurar diretório
set TF_DIR=environments\%ENVIRONMENT%
if not exist "%TF_DIR%" (
    echo %RED%[ERROR] Diretório não encontrado: %TF_DIR%%NC%
    exit /b 1
)

REM Executar ação
call :setup_backend %ENVIRONMENT%
cd "%TF_DIR%"
call :run_terraform %ACTION%
cd ..\..

echo.
echo %GREEN%[SUCCESS] Operação concluída: %ACTION%%NC%
goto :eof

:check_prerequisites
echo %BLUE%[INFO] Verificando pré-requisitos...%NC%

REM Verificar Terraform
terraform version >nul 2>&1
if errorlevel 1 (
    echo %RED%[ERROR] Terraform não encontrado. Instale em: https://terraform.io/downloads.html%NC%
    exit /b 1
)

REM Verificar AWS CLI
aws --version >nul 2>&1
if errorlevel 1 (
    echo %RED%[ERROR] AWS CLI não encontrado. Instale em: https://aws.amazon.com/cli/%NC%
    exit /b 1
)

REM Verificar credenciais AWS
aws sts get-caller-identity >nul 2>&1
if errorlevel 1 (
    echo %RED%[ERROR] Credenciais AWS não configuradas. Execute: aws configure%NC%
    exit /b 1
)

echo %GREEN%[SUCCESS] Pré-requisitos verificados%NC%
goto :eof

:setup_backend
set ENV=%1
echo %BLUE%[INFO] Configurando backend remoto para %ENV%...%NC%

REM Criar bucket S3 para estado se não existir
set BUCKET_NAME=vx-autopecas-terraform-state-%ENV%
set REGION=us-east-1

aws s3api head-bucket --bucket "%BUCKET_NAME%" >nul 2>&1
if errorlevel 1 (
    echo %BLUE%[INFO] Criando bucket S3: %BUCKET_NAME%%NC%
    aws s3api create-bucket --bucket "%BUCKET_NAME%" --region "%REGION%" >nul
    
    REM Habilitar versionamento
    aws s3api put-bucket-versioning --bucket "%BUCKET_NAME%" --versioning-configuration Status=Enabled >nul
    
    REM Habilitar criptografia
    aws s3api put-bucket-encryption --bucket "%BUCKET_NAME%" --server-side-encryption-configuration "{\"Rules\":[{\"ApplyServerSideEncryptionByDefault\":{\"SSEAlgorithm\":\"AES256\"}}]}" >nul
)

REM Criar tabela DynamoDB para locks se não existir
set TABLE_NAME=vx-autopecas-terraform-locks

aws dynamodb describe-table --table-name "%TABLE_NAME%" >nul 2>&1
if errorlevel 1 (
    echo %BLUE%[INFO] Criando tabela DynamoDB: %TABLE_NAME%%NC%
    aws dynamodb create-table --table-name "%TABLE_NAME%" --attribute-definitions AttributeName=LockID,AttributeType=S --key-schema AttributeName=LockID,KeyType=HASH --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 >nul
    
    REM Aguardar tabela ficar ativa
    aws dynamodb wait table-exists --table-name "%TABLE_NAME%"
)

echo %GREEN%[SUCCESS] Backend remoto configurado%NC%
goto :eof

:run_terraform
set TF_ACTION=%1

if "%TF_ACTION%"=="init" (
    echo %BLUE%[INFO] Inicializando Terraform...%NC%
    terraform init -upgrade
    goto :eof
)

if "%TF_ACTION%"=="plan" (
    echo %BLUE%[INFO] Executando terraform plan...%NC%
    terraform plan -var-file="terraform.tfvars" -out="tfplan"
    goto :eof
)

if "%TF_ACTION%"=="apply" (
    echo %BLUE%[INFO] Executando terraform apply...%NC%
    terraform apply -var-file="terraform.tfvars"
    goto :eof
)

if "%TF_ACTION%"=="destroy" (
    echo %YELLOW%[WARNING] ATENÇÃO: Esta ação irá destruir todos os recursos!%NC%
    set /p confirm="Tem certeza? Digite 'yes' para continuar: "
    if "!confirm!"=="yes" (
        terraform destroy -var-file="terraform.tfvars"
    ) else (
        echo %BLUE%[INFO] Operação cancelada%NC%
    )
    goto :eof
)

if "%TF_ACTION%"=="validate" (
    echo %BLUE%[INFO] Validando configuração...%NC%
    terraform validate
    goto :eof
)

if "%TF_ACTION%"=="fmt" (
    echo %BLUE%[INFO] Formatando código...%NC%
    terraform fmt -recursive
    goto :eof
)

if "%TF_ACTION%"=="state" (
    echo %BLUE%[INFO] Mostrando estado atual...%NC%
    terraform state list
    goto :eof
)

if "%TF_ACTION%"=="output" (
    echo %BLUE%[INFO] Mostrando outputs...%NC%
    terraform output
    goto :eof
)

if "%TF_ACTION%"=="refresh" (
    echo %BLUE%[INFO] Atualizando estado...%NC%
    terraform refresh -var-file="terraform.tfvars"
    goto :eof
)

echo %RED%[ERROR] Ação inválida: %TF_ACTION%%NC%
goto show_help

:show_help
echo.
echo VX Autopeças - Script de Deploy Terraform
echo.
echo USAGE:
echo     deploy.bat [ENVIRONMENT] [ACTION]
echo.
echo ENVIRONMENTS:
echo     dev         Ambiente de desenvolvimento
echo     prod        Ambiente de produção
echo.
echo ACTIONS:
echo     init        Executar terraform init
echo     plan        Executar terraform plan
echo     apply       Executar terraform apply
echo     destroy     Executar terraform destroy
echo     validate    Validar configuração
echo     fmt         Formatar código Terraform
echo     state       Mostrar estado atual
echo     output      Mostrar outputs
echo     refresh     Atualizar estado
echo.
echo EXAMPLES:
echo     deploy.bat dev plan
echo     deploy.bat prod apply
echo     deploy.bat dev destroy
echo.
goto :eof