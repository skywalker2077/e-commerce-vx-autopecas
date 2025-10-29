# VX Autopeças - Script de Monitoramento da Infraestrutura AWS
# Monitora recursos, custos e alertas da aplicação

# Verificar se AWS CLI está instalado
if (-not (Get-Command aws -ErrorAction SilentlyContinue)) {
    Write-Host "❌ AWS CLI não encontrado. Instale em: https://aws.amazon.com/cli/" -ForegroundColor Red
    exit 1
}

# Verificar credenciais AWS
try {
    aws sts get-caller-identity | Out-Null
} catch {
    Write-Host "❌ Credenciais AWS não configuradas. Execute: aws configure" -ForegroundColor Red
    exit 1
}

# Parâmetros
param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("dev", "prod")]
    [string]$Environment,
    
    [Parameter(Mandatory=$false)]
    [ValidateSet("status", "costs", "alarms", "logs", "metrics", "all")]
    [string]$Action = "status"
)

# Configurações
$Region = "us-east-1"
$ProjectName = "vx-autopecas"

# Configurar variáveis do ambiente
$EcsCluster = "$ProjectName-$Environment"
$EcsService = "$ProjectName-$Environment"
$RdsInstance = "$ProjectName-$Environment"
$ElastiCache = "$ProjectName-$Environment"
$LoadBalancer = "$ProjectName-alb-$Environment"

function Show-Header {
    param([string]$Title)
    Write-Host "`n" -NoNewline
    Write-Host "=" * 80 -ForegroundColor Blue
    Write-Host " VX AUTOPEÇAS - $Title " -ForegroundColor Yellow
    Write-Host "=" * 80 -ForegroundColor Blue
    Write-Host ""
}

function Get-ServiceStatus {
    Show-Header "STATUS DOS SERVIÇOS ($Environment)"
    
    # ECS Status
    Write-Host "🐳 ECS Cluster: $EcsCluster" -ForegroundColor Cyan
    try {
        $ecsStatus = aws ecs describe-clusters --clusters $EcsCluster --region $Region | ConvertFrom-Json
        if ($ecsStatus.clusters) {
            $cluster = $ecsStatus.clusters[0]
            Write-Host "   Status: $($cluster.status)" -ForegroundColor Green
            Write-Host "   Tasks Running: $($cluster.runningTasksCount)" -ForegroundColor Green
            Write-Host "   Active Services: $($cluster.activeServicesCount)" -ForegroundColor Green
        }
    } catch {
        Write-Host "   ❌ Cluster não encontrado ou erro de acesso" -ForegroundColor Red
    }
    
    # ECS Service Status
    Write-Host "`n🚀 ECS Service: $EcsService" -ForegroundColor Cyan
    try {
        $serviceStatus = aws ecs describe-services --cluster $EcsCluster --services $EcsService --region $Region | ConvertFrom-Json
        if ($serviceStatus.services) {
            $service = $serviceStatus.services[0]
            Write-Host "   Status: $($service.status)" -ForegroundColor Green
            Write-Host "   Desired Count: $($service.desiredCount)" -ForegroundColor Green
            Write-Host "   Running Count: $($service.runningCount)" -ForegroundColor Green
            Write-Host "   Pending Count: $($service.pendingCount)" -ForegroundColor Green
        }
    } catch {
        Write-Host "   ❌ Service não encontrado ou erro de acesso" -ForegroundColor Red
    }
    
    # RDS Status
    Write-Host "`n🗄️  RDS Instance: $RdsInstance" -ForegroundColor Cyan
    try {
        $rdsStatus = aws rds describe-db-instances --db-instance-identifier $RdsInstance --region $Region | ConvertFrom-Json
        if ($rdsStatus.DBInstances) {
            $db = $rdsStatus.DBInstances[0]
            $statusColor = if ($db.DBInstanceStatus -eq "available") { "Green" } else { "Yellow" }
            Write-Host "   Status: $($db.DBInstanceStatus)" -ForegroundColor $statusColor
            Write-Host "   Engine: $($db.Engine) $($db.EngineVersion)" -ForegroundColor Green
            Write-Host "   Instance Class: $($db.DBInstanceClass)" -ForegroundColor Green
            Write-Host "   Storage: $($db.AllocatedStorage) GB" -ForegroundColor Green
            Write-Host "   Multi-AZ: $($db.MultiAZ)" -ForegroundColor Green
        }
    } catch {
        Write-Host "   ❌ RDS Instance não encontrada ou erro de acesso" -ForegroundColor Red
    }
    
    # ElastiCache Status
    Write-Host "`n🗂️  ElastiCache Cluster: $ElastiCache" -ForegroundColor Cyan
    try {
        $cacheStatus = aws elasticache describe-cache-clusters --cache-cluster-id $ElastiCache --region $Region | ConvertFrom-Json
        if ($cacheStatus.CacheClusters) {
            $cache = $cacheStatus.CacheClusters[0]
            $statusColor = if ($cache.CacheClusterStatus -eq "available") { "Green" } else { "Yellow" }
            Write-Host "   Status: $($cache.CacheClusterStatus)" -ForegroundColor $statusColor
            Write-Host "   Engine: $($cache.Engine) $($cache.EngineVersion)" -ForegroundColor Green
            Write-Host "   Node Type: $($cache.CacheNodeType)" -ForegroundColor Green
            Write-Host "   Num Nodes: $($cache.NumCacheNodes)" -ForegroundColor Green
        }
    } catch {
        Write-Host "   ❌ ElastiCache Cluster não encontrado ou erro de acesso" -ForegroundColor Red
    }
    
    # Load Balancer Status
    Write-Host "`n⚖️  Application Load Balancer" -ForegroundColor Cyan
    try {
        $albStatus = aws elbv2 describe-load-balancers --region $Region | ConvertFrom-Json
        $alb = $albStatus.LoadBalancers | Where-Object { $_.LoadBalancerName -like "*$Environment*" } | Select-Object -First 1
        if ($alb) {
            $statusColor = if ($alb.State.Code -eq "active") { "Green" } else { "Yellow" }
            Write-Host "   Name: $($alb.LoadBalancerName)" -ForegroundColor Green
            Write-Host "   Status: $($alb.State.Code)" -ForegroundColor $statusColor
            Write-Host "   DNS Name: $($alb.DNSName)" -ForegroundColor Green
            Write-Host "   Type: $($alb.Type)" -ForegroundColor Green
        }
    } catch {
        Write-Host "   ❌ Load Balancer não encontrado ou erro de acesso" -ForegroundColor Red
    }
}

function Get-CostAnalysis {
    Show-Header "ANÁLISE DE CUSTOS ($Environment)"
    
    # Período dos últimos 30 dias
    $startDate = (Get-Date).AddDays(-30).ToString("yyyy-MM-dd")
    $endDate = (Get-Date).ToString("yyyy-MM-dd")
    
    Write-Host "📊 Custos dos últimos 30 dias ($startDate até $endDate)" -ForegroundColor Cyan
    
    try {
        # Custo total por serviço
        $costData = aws ce get-cost-and-usage `
            --time-period Start=$startDate,End=$endDate `
            --granularity MONTHLY `
            --metrics BlendedCost `
            --group-by Type=DIMENSION,Key=SERVICE `
            --region $Region | ConvertFrom-Json
        
        if ($costData.ResultsByTime) {
            $results = $costData.ResultsByTime[0]
            Write-Host "`n💰 Custos por Serviço:" -ForegroundColor Yellow
            
            foreach ($group in $results.Groups | Sort-Object { [double]$_.Metrics.BlendedCost.Amount } -Descending | Select-Object -First 10) {
                $service = $group.Keys[0]
                $cost = [math]::Round([double]$group.Metrics.BlendedCost.Amount, 2)
                $currency = $group.Metrics.BlendedCost.Unit
                
                if ($cost -gt 0.01) {
                    Write-Host "   $service`: $cost $currency" -ForegroundColor Green
                }
            }
            
            # Custo total
            $totalCost = [math]::Round([double]$results.Total.BlendedCost.Amount, 2)
            $currency = $results.Total.BlendedCost.Unit
            Write-Host "`n💵 Custo Total: $totalCost $currency" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "❌ Erro ao obter dados de custo" -ForegroundColor Red
    }
    
    # Estimativa de custo mensal
    Write-Host "`n📈 Estimativa de Custo Mensal ($Environment):" -ForegroundColor Cyan
    if ($Environment -eq "dev") {
        Write-Host "   ECS Fargate (1 task): ~$15-20" -ForegroundColor Green
        Write-Host "   RDS db.t3.micro: ~$15-20" -ForegroundColor Green
        Write-Host "   ElastiCache t3.micro: ~$12-15" -ForegroundColor Green
        Write-Host "   ALB + Data Transfer: ~$20-25" -ForegroundColor Green
        Write-Host "   S3 + CloudFront: ~$5-10" -ForegroundColor Green
        Write-Host "   NAT Gateway: ~$45-50" -ForegroundColor Green
        Write-Host "   CloudWatch: ~$5-10" -ForegroundColor Green
        Write-Host "   ─────────────────────────" -ForegroundColor Blue
        Write-Host "   Total Estimado: $115-150/mês" -ForegroundColor Yellow
    } else {
        Write-Host "   ECS Fargate (2-4 tasks): ~$30-60" -ForegroundColor Green
        Write-Host "   RDS db.t3.small Multi-AZ: ~$35-45" -ForegroundColor Green
        Write-Host "   ElastiCache t3.small: ~$25-30" -ForegroundColor Green
        Write-Host "   ALB + Data Transfer: ~$30-40" -ForegroundColor Green
        Write-Host "   S3 + CloudFront: ~$10-20" -ForegroundColor Green
        Write-Host "   NAT Gateway (2 AZs): ~$90-100" -ForegroundColor Green
        Write-Host "   CloudWatch: ~$10-15" -ForegroundColor Green
        Write-Host "   ─────────────────────────" -ForegroundColor Blue
        Write-Host "   Total Estimado: $230-310/mês" -ForegroundColor Yellow
    }
}

function Get-CloudWatchAlarms {
    Show-Header "ALARMES CLOUDWATCH ($Environment)"
    
    try {
        $alarms = aws cloudwatch describe-alarms --region $Region | ConvertFrom-Json
        $envAlarms = $alarms.MetricAlarms | Where-Object { $_.AlarmName -like "*$Environment*" -or $_.AlarmName -like "*$ProjectName*" }
        
        if ($envAlarms) {
            Write-Host "🚨 Alarmes Configurados:" -ForegroundColor Cyan
            foreach ($alarm in $envAlarms) {
                $statusColor = switch ($alarm.StateValue) {
                    "OK" { "Green" }
                    "ALARM" { "Red" }
                    "INSUFFICIENT_DATA" { "Yellow" }
                    default { "White" }
                }
                
                Write-Host "   📊 $($alarm.AlarmName)" -ForegroundColor White
                Write-Host "      Status: $($alarm.StateValue)" -ForegroundColor $statusColor
                Write-Host "      Métrica: $($alarm.MetricName)" -ForegroundColor Gray
                Write-Host "      Threshold: $($alarm.Threshold)" -ForegroundColor Gray
                if ($alarm.StateReason) {
                    Write-Host "      Razão: $($alarm.StateReason)" -ForegroundColor Gray
                }
                Write-Host ""
            }
        } else {
            Write-Host "ℹ️  Nenhum alarme encontrado para o ambiente $Environment" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "❌ Erro ao obter alarmes do CloudWatch" -ForegroundColor Red
    }
}

function Get-ApplicationLogs {
    Show-Header "LOGS DA APLICAÇÃO ($Environment)"
    
    Write-Host "📋 Logs recentes dos serviços:" -ForegroundColor Cyan
    
    # ECS Task Logs
    try {
        Write-Host "`n🐳 ECS Service Logs (últimas 50 linhas):" -ForegroundColor Yellow
        $logGroup = "/ecs/$ProjectName-$Environment"
        
        $streams = aws logs describe-log-streams --log-group-name $logGroup --order-by LastEventTime --descending --max-items 1 --region $Region | ConvertFrom-Json
        if ($streams.logStreams) {
            $latestStream = $streams.logStreams[0].logStreamName
            $logs = aws logs get-log-events --log-group-name $logGroup --log-stream-name $latestStream --limit 50 --region $Region | ConvertFrom-Json
            
            foreach ($event in $logs.events | Select-Object -Last 10) {
                $timestamp = [DateTimeOffset]::FromUnixTimeMilliseconds($event.timestamp).ToString("yyyy-MM-dd HH:mm:ss")
                Write-Host "   [$timestamp] $($event.message)" -ForegroundColor Gray
            }
        }
    } catch {
        Write-Host "   ℹ️  Logs do ECS não disponíveis ou log group não existe" -ForegroundColor Yellow
    }
    
    # RDS Logs
    try {
        Write-Host "`n🗄️  RDS Error Logs (se habilitado):" -ForegroundColor Yellow
        $rdsLogs = aws rds describe-db-log-files --db-instance-identifier $RdsInstance --region $Region | ConvertFrom-Json
        if ($rdsLogs.DescribeDBLogFiles) {
            $errorLog = $rdsLogs.DescribeDBLogFiles | Where-Object { $_.LogFileName -like "*error*" } | Select-Object -First 1
            if ($errorLog) {
                Write-Host "   📄 $($errorLog.LogFileName) (Size: $($errorLog.Size) bytes)" -ForegroundColor Gray
            }
        }
    } catch {
        Write-Host "   ℹ️  Logs do RDS não disponíveis" -ForegroundColor Yellow
    }
}

function Get-PerformanceMetrics {
    Show-Header "MÉTRICAS DE PERFORMANCE ($Environment)"
    
    $endTime = Get-Date
    $startTime = $endTime.AddHours(-1)
    
    Write-Host "📈 Métricas da última hora:" -ForegroundColor Cyan
    
    # CPU Utilization do ECS
    try {
        Write-Host "`n🖥️  CPU Utilization (ECS):" -ForegroundColor Yellow
        $cpuMetrics = aws cloudwatch get-metric-statistics `
            --namespace "AWS/ECS" `
            --metric-name "CPUUtilization" `
            --dimensions Name=ServiceName,Value=$EcsService Name=ClusterName,Value=$EcsCluster `
            --start-time $startTime.ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ") `
            --end-time $endTime.ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ") `
            --period 300 `
            --statistics Average,Maximum `
            --region $Region | ConvertFrom-Json
        
        if ($cpuMetrics.Datapoints) {
            $avgCpu = [math]::Round(($cpuMetrics.Datapoints | Measure-Object -Property Average -Average).Average, 2)
            $maxCpu = [math]::Round(($cpuMetrics.Datapoints | Measure-Object -Property Maximum -Maximum).Maximum, 2)
            Write-Host "   Média: $avgCpu%" -ForegroundColor Green
            Write-Host "   Máximo: $maxCpu%" -ForegroundColor Green
        }
    } catch {
        Write-Host "   ℹ️  Métricas de CPU não disponíveis" -ForegroundColor Yellow
    }
    
    # Memory Utilization do ECS
    try {
        Write-Host "`n🧠 Memory Utilization (ECS):" -ForegroundColor Yellow
        $memMetrics = aws cloudwatch get-metric-statistics `
            --namespace "AWS/ECS" `
            --metric-name "MemoryUtilization" `
            --dimensions Name=ServiceName,Value=$EcsService Name=ClusterName,Value=$EcsCluster `
            --start-time $startTime.ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ") `
            --end-time $endTime.ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ") `
            --period 300 `
            --statistics Average,Maximum `
            --region $Region | ConvertFrom-Json
        
        if ($memMetrics.Datapoints) {
            $avgMem = [math]::Round(($memMetrics.Datapoints | Measure-Object -Property Average -Average).Average, 2)
            $maxMem = [math]::Round(($memMetrics.Datapoints | Measure-Object -Property Maximum -Maximum).Maximum, 2)
            Write-Host "   Média: $avgMem%" -ForegroundColor Green
            Write-Host "   Máximo: $maxMem%" -ForegroundColor Green
        }
    } catch {
        Write-Host "   ℹ️  Métricas de memória não disponíveis" -ForegroundColor Yellow
    }
    
    # RDS Connections
    try {
        Write-Host "`n🔗 Database Connections (RDS):" -ForegroundColor Yellow
        $dbConnections = aws cloudwatch get-metric-statistics `
            --namespace "AWS/RDS" `
            --metric-name "DatabaseConnections" `
            --dimensions Name=DBInstanceIdentifier,Value=$RdsInstance `
            --start-time $startTime.ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ") `
            --end-time $endTime.ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ") `
            --period 300 `
            --statistics Average,Maximum `
            --region $Region | ConvertFrom-Json
        
        if ($dbConnections.Datapoints) {
            $avgConn = [math]::Round(($dbConnections.Datapoints | Measure-Object -Property Average -Average).Average, 0)
            $maxConn = [math]::Round(($dbConnections.Datapoints | Measure-Object -Property Maximum -Maximum).Maximum, 0)
            Write-Host "   Média: $avgConn conexões" -ForegroundColor Green
            Write-Host "   Máximo: $maxConn conexões" -ForegroundColor Green
        }
    } catch {
        Write-Host "   ℹ️  Métricas de conexões RDS não disponíveis" -ForegroundColor Yellow
    }
}

# Executar função baseada na ação
switch ($Action) {
    "status" { Get-ServiceStatus }
    "costs" { Get-CostAnalysis }
    "alarms" { Get-CloudWatchAlarms }
    "logs" { Get-ApplicationLogs }
    "metrics" { Get-PerformanceMetrics }
    "all" {
        Get-ServiceStatus
        Get-CostAnalysis
        Get-CloudWatchAlarms
        Get-ApplicationLogs
        Get-PerformanceMetrics
    }
}

Write-Host "`n✅ Monitoramento concluído!" -ForegroundColor Green
Write-Host "`nPara mais informações, acesse o AWS Console:" -ForegroundColor Cyan
Write-Host "🌐 https://console.aws.amazon.com/cloudwatch/" -ForegroundColor Blue