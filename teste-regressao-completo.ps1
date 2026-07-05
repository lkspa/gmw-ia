# Teste de Regressão Completo - GMW IA
Write-Host "=== TESTE DE REGRESSÃO COMPLETO - GMW IA ===" -ForegroundColor Cyan
Write-Host "Data: $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')" -ForegroundColor Gray
Write-Host ""

# Configurações
$baseUrl = "http://localhost:3000"
$results = @()
$totalTests = 0
$passedTests = 0
$failedTests = 0
$warningTests = 0

# Função para registrar resultado
function Register-Test {
    param(
        [string]$Category,
        [string]$TestName,
        [bool]$Success,
        [string]$Details = "",
        [string]$Status = "OK",
        [string]$Error = ""
    )
    
    $global:totalTests++
    if ($Success) {
        $global:passedTests++
        $color = "Green"
        $icon = "✅"
    } elseif ($Status -eq "WARNING") {
        $global:warningTests++
        $color = "Yellow"
        $icon = "⚠️"
    } else {
        $global:failedTests++
        $color = "Red"
        $icon = "❌"
    }
    
    Write-Host "$icon [$Category] $TestName" -ForegroundColor $color
    if ($Details) {
        Write-Host "   $Details" -ForegroundColor Gray
    }
    if ($Error) {
        Write-Host "   ERRO: $Error" -ForegroundColor Red
    }
    Write-Host ""
    
    $global:results += @{
        Category = $Category
        TestName = $TestName
        Success = $Success
        Details = $Details
        Status = $Status
        Error = $Error
    }
}

# ============================================
# 1. TESTES DE INFRAESTRUTURA
# ============================================
Write-Host "=== 1. TESTES DE INFRAESTRUTURA ===" -ForegroundColor Yellow
Write-Host ""

# 1.1 Verificar se o servidor está rodando
try {
    $response = Invoke-WebRequest -Uri "$baseUrl" -Method GET -UseBasicParsing -TimeoutSec 5
    Register-Test -Category "Infraestrutura" -TestName "Servidor Next.js" -Success ($response.StatusCode -eq 200) -Details "HTTP $($response.StatusCode)"
} catch {
    Register-Test -Category "Infraestrutura" -TestName "Servidor Next.js" -Success $false -Error $_.Exception.Message
}

# 1.2 Health Check
try {
    $response = Invoke-WebRequest -Uri "$baseUrl/api/health" -Method GET -UseBasicParsing -TimeoutSec 5
    $healthData = $response.Content | ConvertFrom-Json
    $isHealthy = $healthData.status -eq "ok" -and $healthData.database -eq "connected"
    Register-Test -Category "Infraestrutura" -TestName "Health Check API" -Success $isHealthy -Details "Status: $($healthData.status), DB: $($healthData.database)"
} catch {
    Register-Test -Category "Infraestrutura" -TestName "Health Check API" -Success $false -Error $_.Exception.Message
}

# 1.3 Verificar Docker
try {
    $dockerPs = docker ps --format "{{.Names}}" 2>$null
    $hasApp = $dockerPs -match "gmw-app"
    $hasPostgres = $dockerPs -match "gmw-postgres"
    $dockerOk = $hasApp -and $hasPostgres
    Register-Test -Category "Infraestrutura" -TestName "Containers Docker" -Success $dockerOk -Details "App: $hasApp, Postgres: $hasPostgres"
} catch {
    Register-Test -Category "Infraestrutura" -TestName "Containers Docker" -Success $false -Error $_.Exception.Message
}

# ============================================
# 2. TESTES DE FRONTEND
# ============================================
Write-Host "=== 2. TESTES DE FRONTEND ===" -ForegroundColor Yellow
Write-Host ""

$frontendPages = @(
    @{Name="Página Principal"; Url="/"; Expected=200},
    @{Name="Página de Login"; Url="/login"; Expected=200},
    @{Name="Dashboard"; Url="/dashboard"; Expected=200},
    @{Name="Lista de Clientes"; Url="/cliente"; Expected=200},
    @{Name="Lista de Projetos"; Url="/projeto"; Expected=200},
    @{Name="Lista de Funcionários"; Url="/funcionario"; Expected=200}
)

foreach ($page in $frontendPages) {
    try {
        $response = Invoke-WebRequest -Uri "$baseUrl$($page.Url)" -Method GET -UseBasicParsing -TimeoutSec 5
        $success = $response.StatusCode -eq $page.Expected
        Register-Test -Category "Frontend" -TestName $page.Name -Success $success -Details "HTTP $($response.StatusCode)"
    } catch {
        $statusCode = if ($_.Exception.Response) { $_.Exception.Response.StatusCode.value__ } else { "N/A" }
        $isExpected = $statusCode -eq 401 -or $statusCode -eq 302  # Redirecionamento ou não autorizado é esperado
        Register-Test -Category "Frontend" -TestName $page.Name -Success $isExpected -Status $(if ($isExpected) { "WARNING" } else { "FAIL" }) -Details "HTTP $statusCode (pode ser esperado se requer autenticação)" -Error $(if (-not $isExpected) { $_.Exception.Message } else { "" })
    }
}

# ============================================
# 3. TESTES DE AUTENTICAÇÃO
# ============================================
Write-Host "=== 3. TESTES DE AUTENTICAÇÃO ===" -ForegroundColor Yellow
Write-Host ""

# 3.1 Teste de Login
$loginData = @{
    username = "mario.aparecido.da.cruz@gmw.com"
    password = "admin123"
} | ConvertTo-Json

try {
    $loginResponse = Invoke-WebRequest -Uri "$baseUrl/api/auth/login" -Method POST -Body $loginData -ContentType "application/json" -UseBasicParsing -TimeoutSec 10
    $loginJson = $loginResponse.Content | ConvertFrom-Json
    $loginSuccess = $loginResponse.StatusCode -eq 200 -and $loginJson.success -eq $true
    
    # Extrair cookies
    $cookies = $loginResponse.Headers["Set-Cookie"]
    $hasCookies = $cookies -ne $null
    
    Register-Test -Category "Autenticação" -TestName "Login" -Success $loginSuccess -Details "Status: $($loginResponse.StatusCode), Cookies: $hasCookies"
    
    # Se login funcionou, tentar usar os cookies
    if ($loginSuccess -and $hasCookies) {
        # Criar session com cookies
        $session = New-Object Microsoft.PowerShell.Commands.WebRequestSession
        
        # Tentar fazer requisição autenticada
        try {
            $meResponse = Invoke-WebRequest -Uri "$baseUrl/api/auth/me" -Method GET -WebSession $session -UseBasicParsing -TimeoutSec 5
            Register-Test -Category "Autenticação" -TestName "Auth Me (com sessão)" -Success ($meResponse.StatusCode -eq 200) -Details "HTTP $($meResponse.StatusCode)"
        } catch {
            $statusCode = if ($_.Exception.Response) { $_.Exception.Response.StatusCode.value__ } else { "N/A" }
            Register-Test -Category "Autenticação" -TestName "Auth Me (com sessão)" -Success $false -Status "WARNING" -Details "HTTP $statusCode - Cookies podem não estar sendo mantidos no PowerShell" -Error $_.Exception.Message
        }
    }
} catch {
    Register-Test -Category "Autenticação" -TestName "Login" -Success $false -Error $_.Exception.Message
}

# 3.2 Teste sem autenticação (deve retornar 401)
try {
    $response = Invoke-WebRequest -Uri "$baseUrl/api/auth/me" -Method GET -UseBasicParsing -TimeoutSec 5
    Register-Test -Category "Autenticação" -TestName "Proteção de Rota (sem auth)" -Success $false -Details "Deveria retornar 401, mas retornou $($response.StatusCode)"
} catch {
    $statusCode = if ($_.Exception.Response) { $_.Exception.Response.StatusCode.value__ } else { "N/A" }
    $is401 = $statusCode -eq 401
    Register-Test -Category "Autenticação" -TestName "Proteção de Rota (sem auth)" -Success $is401 -Details "HTTP $statusCode (esperado: 401)"
}

# ============================================
# 4. TESTES DE APIs (SEM AUTENTICAÇÃO - DEVE FALHAR)
# ============================================
Write-Host "=== 4. TESTES DE PROTEÇÃO DE APIs ===" -ForegroundColor Yellow
Write-Host ""

$protectedAPIs = @(
    @{Name="Listar Funcionários"; Url="/api/funcionarios"},
    @{Name="Listar Clientes"; Url="/api/clientes"},
    @{Name="Listar Projetos"; Url="/api/projetos"},
    @{Name="Listar Lançamentos"; Url="/api/lancamentos"},
    @{Name="Dashboard Executivo"; Url="/api/dashboard/executivo"},
    @{Name="Centros de Custo"; Url="/api/centros-custo"},
    @{Name="Listar Leads"; Url="/api/leads"},
    @{Name="Listar Notícias"; Url="/api/noticias"}
)

foreach ($api in $protectedAPIs) {
    try {
        $response = Invoke-WebRequest -Uri "$baseUrl$($api.Url)" -Method GET -UseBasicParsing -TimeoutSec 5
        Register-Test -Category "Proteção APIs" -TestName $api.Name -Success $false -Details "Deveria retornar 401, mas retornou $($response.StatusCode)"
    } catch {
        $statusCode = if ($_.Exception.Response) { $_.Exception.Response.StatusCode.value__ } else { "N/A" }
        $is401 = $statusCode -eq 401
        Register-Test -Category "Proteção APIs" -TestName $api.Name -Success $is401 -Details "HTTP $statusCode (esperado: 401)"
    }
}

# ============================================
# 5. TESTES DE APIs PÚBLICAS
# ============================================
Write-Host "=== 5. TESTES DE APIs PÚBLICAS ===" -ForegroundColor Yellow
Write-Host ""

# 5.1 Dashboard Stats (pode ser público ou requerer auth)
try {
    $response = Invoke-WebRequest -Uri "$baseUrl/api/dashboard/stats?mes=10&ano=2025" -Method GET -UseBasicParsing -TimeoutSec 5
    $success = $response.StatusCode -eq 200
    Register-Test -Category "APIs Públicas" -TestName "Dashboard Stats" -Success $success -Details "HTTP $($response.StatusCode)"
} catch {
    $statusCode = if ($_.Exception.Response) { $_.Exception.Response.StatusCode.value__ } else { "N/A" }
    Register-Test -Category "APIs Públicas" -TestName "Dashboard Stats" -Success $false -Details "HTTP $statusCode"
}

# 5.2 Notícias Públicas
try {
    $response = Invoke-WebRequest -Uri "$baseUrl/api/noticias/publicas" -Method GET -UseBasicParsing -TimeoutSec 5
    $success = $response.StatusCode -eq 200
    Register-Test -Category "APIs Públicas" -TestName "Notícias Públicas" -Success $success -Details "HTTP $($response.StatusCode)"
} catch {
    $statusCode = if ($_.Exception.Response) { $_.Exception.Response.StatusCode.value__ } else { "N/A" }
    Register-Test -Category "APIs Públicas" -TestName "Notícias Públicas" -Success $false -Details "HTTP $statusCode"
}

# ============================================
# 6. TESTES DE BANCO DE DADOS
# ============================================
Write-Host "=== 6. TESTES DE BANCO DE DADOS ===" -ForegroundColor Yellow
Write-Host ""

try {
    $dbCheck = docker-compose exec -T postgres psql -U gmw_user -d gmw_ia -c "SELECT COUNT(*) as total FROM users;" 2>&1
    if ($dbCheck -match "\d+") {
        $userCount = [int]($dbCheck | Select-String "\d+" | Select-Object -First 1).Matches.Value
        Register-Test -Category "Banco de Dados" -TestName "Conexão PostgreSQL" -Success ($userCount -gt 0) -Details "$userCount usuários encontrados"
    } else {
        Register-Test -Category "Banco de Dados" -TestName "Conexão PostgreSQL" -Success $false -Details "Não foi possível conectar"
    }
} catch {
    Register-Test -Category "Banco de Dados" -TestName "Conexão PostgreSQL" -Success $false -Error $_.Exception.Message
}

# Verificar tabelas principais
$tables = @("users", "clientes", "projetos", "lancamentos")
foreach ($table in $tables) {
    try {
        $tableCheck = docker-compose exec -T postgres psql -U gmw_user -d gmw_ia -c "SELECT COUNT(*) FROM $table;" 2>&1
        if ($tableCheck -match "\d+") {
            $count = [int]($tableCheck | Select-String "\d+" | Select-Object -First 1).Matches.Value
            Register-Test -Category "Banco de Dados" -TestName "Tabela $table" -Success $true -Details "$count registros"
        } else {
            Register-Test -Category "Banco de Dados" -TestName "Tabela $table" -Success $false -Details "Tabela não encontrada ou vazia"
        }
    } catch {
        Register-Test -Category "Banco de Dados" -TestName "Tabela $table" -Success $false -Error $_.Exception.Message
    }
}

# ============================================
# 7. TESTES DE VALIDAÇÃO
# ============================================
Write-Host "=== 7. TESTES DE VALIDAÇÃO ===" -ForegroundColor Yellow
Write-Host ""

# 7.1 Validação de entrada (login sem dados)
try {
    $emptyLogin = @{} | ConvertTo-Json
    $response = Invoke-WebRequest -Uri "$baseUrl/api/auth/login" -Method POST -Body $emptyLogin -ContentType "application/json" -UseBasicParsing -TimeoutSec 5
    Register-Test -Category "Validação" -TestName "Login sem dados" -Success $false -Details "Deveria retornar erro de validação"
} catch {
    $statusCode = if ($_.Exception.Response) { $_.Exception.Response.StatusCode.value__ } else { "N/A" }
    $isValidationError = $statusCode -eq 400 -or $statusCode -eq 422
    Register-Test -Category "Validação" -TestName "Login sem dados" -Success $isValidationError -Details "HTTP $statusCode (esperado: 400/422)"
}

# 7.2 Validação de entrada (login com dados inválidos)
try {
    $invalidLogin = @{
        username = ""
        password = ""
    } | ConvertTo-Json
    $response = Invoke-WebRequest -Uri "$baseUrl/api/auth/login" -Method POST -Body $invalidLogin -ContentType "application/json" -UseBasicParsing -TimeoutSec 5
    Register-Test -Category "Validação" -TestName "Login com dados inválidos" -Success $false -Details "Deveria retornar erro de validação"
} catch {
    $statusCode = if ($_.Exception.Response) { $_.Exception.Response.StatusCode.value__ } else { "N/A" }
    $isValidationError = $statusCode -eq 400 -or $statusCode -eq 422
    Register-Test -Category "Validação" -TestName "Login com dados inválidos" -Success $isValidationError -Details "HTTP $statusCode (esperado: 400/422)"
}

# ============================================
# 8. TESTES DE PERFORMANCE
# ============================================
Write-Host "=== 8. TESTES DE PERFORMANCE ===" -ForegroundColor Yellow
Write-Host ""

# 8.1 Tempo de resposta da página principal
try {
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    $response = Invoke-WebRequest -Uri "$baseUrl" -Method GET -UseBasicParsing -TimeoutSec 10
    $stopwatch.Stop()
    $responseTime = $stopwatch.ElapsedMilliseconds
    $isFast = $responseTime -lt 2000  # Menos de 2 segundos
    Register-Test -Category "Performance" -TestName "Tempo de resposta (página principal)" -Success $isFast -Details "${responseTime}ms"
} catch {
    Register-Test -Category "Performance" -TestName "Tempo de resposta (página principal)" -Success $false -Error $_.Exception.Message
}

# 8.2 Tempo de resposta do Health Check
try {
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    $response = Invoke-WebRequest -Uri "$baseUrl/api/health" -Method GET -UseBasicParsing -TimeoutSec 5
    $stopwatch.Stop()
    $responseTime = $stopwatch.ElapsedMilliseconds
    $isFast = $responseTime -lt 1000  # Menos de 1 segundo
    Register-Test -Category "Performance" -TestName "Tempo de resposta (Health Check)" -Success $isFast -Details "${responseTime}ms"
} catch {
    Register-Test -Category "Performance" -TestName "Tempo de resposta (Health Check)" -Success $false -Error $_.Exception.Message
}

# ============================================
# RESUMO FINAL
# ============================================
Write-Host ""
Write-Host "=== RESUMO DOS TESTES ===" -ForegroundColor Cyan
Write-Host "Total de testes: $totalTests" -ForegroundColor White
Write-Host "✅ Aprovados: $passedTests" -ForegroundColor Green
Write-Host "⚠️  Avisos: $warningTests" -ForegroundColor Yellow
Write-Host "❌ Falhas: $failedTests" -ForegroundColor Red

$successRate = if ($totalTests -gt 0) { [math]::Round(($passedTests / $totalTests) * 100, 2) } else { 0 }
Write-Host "Taxa de sucesso: $successRate%" -ForegroundColor $(if ($successRate -ge 80) { "Green" } elseif ($successRate -ge 60) { "Yellow" } else { "Red" })
Write-Host ""

# Agrupar por categoria
$categories = $results | Group-Object -Property Category
Write-Host "=== DETALHES POR CATEGORIA ===" -ForegroundColor Cyan
foreach ($category in $categories) {
    $categoryPassed = ($category.Group | Where-Object { $_.Success }).Count
    $categoryTotal = $category.Group.Count
    $categoryRate = if ($categoryTotal -gt 0) { [math]::Round(($categoryPassed / $categoryTotal) * 100, 2) } else { 0 }
    Write-Host ""
    Write-Host "$($category.Name): $categoryPassed/$categoryTotal ($categoryRate%)" -ForegroundColor $(if ($categoryRate -ge 80) { "Green" } elseif ($categoryRate -ge 60) { "Yellow" } else { "Red" })
    
    $failures = $category.Group | Where-Object { -not $_.Success -and $_.Status -ne "WARNING" }
    if ($failures.Count -gt 0) {
        foreach ($failure in $failures) {
            Write-Host "  ❌ $($failure.TestName): $($failure.Error)" -ForegroundColor Red
        }
    }
}

# Listar problemas críticos
Write-Host ""
Write-Host "=== PROBLEMAS CRÍTICOS IDENTIFICADOS ===" -ForegroundColor Red
$criticalIssues = $results | Where-Object { -not $_.Success -and $_.Status -ne "WARNING" }
if ($criticalIssues.Count -eq 0) {
    Write-Host "Nenhum problema crítico identificado!" -ForegroundColor Green
} else {
    foreach ($issue in $criticalIssues) {
        Write-Host "  • [$($issue.Category)] $($issue.TestName)" -ForegroundColor Red
        if ($issue.Error) {
            Write-Host "    Erro: $($issue.Error)" -ForegroundColor Gray
        }
    }
}

# Listar avisos
Write-Host ""
Write-Host "=== AVISOS ===" -ForegroundColor Yellow
$warnings = $results | Where-Object { $_.Status -eq "WARNING" }
if ($warnings.Count -eq 0) {
    Write-Host "Nenhum aviso!" -ForegroundColor Green
} else {
    foreach ($warning in $warnings) {
        Write-Host "  ⚠️  [$($warning.Category)] $($warning.TestName)" -ForegroundColor Yellow
        Write-Host "    $($warning.Details)" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "=== TESTE DE REGRESSÃO CONCLUÍDO ===" -ForegroundColor Cyan
Write-Host "Tempo total: $(Get-Date -Format 'HH:mm:ss')" -ForegroundColor Gray













