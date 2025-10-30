# Script para verificar APIs apos login
Write-Host "=== CHECK DE APIs APOS LOGIN ===" -ForegroundColor Cyan
Write-Host ""

# Login primeiro
Write-Host "1. Fazendo login..." -ForegroundColor Yellow
$loginData = @{
    # Padrão de testes: Mario (ADMIN)
    username = "mario.aparecido.da.cruz@gmw.com"
    password = "admin123"
} | ConvertTo-Json

try {
    $loginResponse = Invoke-WebRequest -Uri "http://localhost:3000/api/auth/login" -Method POST -Body $loginData -ContentType "application/json" -UseBasicParsing
    $cookies = $loginResponse.Headers["Set-Cookie"]
    if (-not $cookies) { throw "Cookie de autenticação não retornado" }
    Write-Host "   Login realizado com sucesso" -ForegroundColor Green
} catch {
    Write-Host "   Falha no login: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "   Abortando testes de APIs." -ForegroundColor Red
    exit 1
}
Write-Host ""

# Lista de APIs para testar
$apis = @(
    @{ name = "Auth Me"; url = "/api/auth/me"; method = "GET" },
    @{ name = "Funcionarios"; url = "/api/funcionarios"; method = "GET" },
    @{ name = "Clientes"; url = "/api/clientes"; method = "GET" },
    @{ name = "Projetos"; url = "/api/projetos"; method = "GET" },
    @{ name = "Lancamentos"; url = "/api/lancamentos"; method = "GET" },
    @{ name = "Dashboard Stats"; url = "/api/dashboard/stats?mes=10&ano=2025"; method = "GET" },
    @{ name = "Dashboard Executivo"; url = "/api/dashboard/executivo?periodo=mes"; method = "GET" },
    @{ name = "Centros de Custo"; url = "/api/centros-custo"; method = "GET" }
)

Write-Host "2. Testando APIs..." -ForegroundColor Yellow
Write-Host ""

$results = @()

foreach ($api in $apis) {
    Write-Host "   Testando: $($api.name)" -ForegroundColor White
    
    try {
        if ($api.method -eq "GET") {
            $response = Invoke-WebRequest -Uri "http://localhost:3000$($api.url)" -Method GET -Headers @{"Cookie"=$cookies} -UseBasicParsing
        } else {
            $response = Invoke-WebRequest -Uri "http://localhost:3000$($api.url)" -Method $api.method -Headers @{"Cookie"=$cookies} -UseBasicParsing
        }
        
        $status = $response.StatusCode
        $statusColor = if ($status -eq 200) { "Green" } elseif ($status -eq 401) { "Red" } else { "Yellow" }
        
        Write-Host "   Status: $status" -ForegroundColor $statusColor
        
        # Tentar parsear JSON para verificar se tem dados
        try {
            $jsonData = $response.Content | ConvertFrom-Json
            if ($jsonData.data) {
                $count = if ($jsonData.data -is [array]) { $jsonData.data.Count } else { 1 }
                Write-Host "   Dados: $count registro(s)" -ForegroundColor Green
            } else {
                Write-Host "   Dados: OK" -ForegroundColor Green
            }
        } catch {
            Write-Host "   Dados: Resposta nao e JSON valido" -ForegroundColor Yellow
        }
        
        $results += @{
            Name = $api.name
            Status = $status
            Success = ($status -eq 200)
        }
        
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        Write-Host "   Erro: $status - $($_.Exception.Message)" -ForegroundColor Red
        
        $results += @{
            Name = $api.name
            Status = $status
            Success = $false
        }
    }
    
    Write-Host ""
}

# Resumo
Write-Host "=== RESUMO DOS TESTES ===" -ForegroundColor Cyan
$successCount = ($results | Where-Object { $_.Success }).Count
$totalCount = $results.Count

Write-Host "Total de APIs testadas: $totalCount" -ForegroundColor White
Write-Host "APIs funcionando: $successCount" -ForegroundColor Green
Write-Host "APIs com erro: $($totalCount - $successCount)" -ForegroundColor Red
Write-Host ""

# Detalhes dos erros
$errors = $results | Where-Object { -not $_.Success }
if ($errors.Count -gt 0) {
    Write-Host "APIs com problemas:" -ForegroundColor Red
    foreach ($error in $errors) {
        Write-Host "   • $($error.Name): Status $($error.Status)" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "=== TESTE CONCLUIDO ===" -ForegroundColor Cyan