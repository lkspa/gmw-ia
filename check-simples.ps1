# Script simples para verificar APIs
Write-Host "=== VERIFICACAO DE APIs ===" -ForegroundColor Cyan
Write-Host ""

# Verificar se servidor esta rodando
Write-Host "1. Verificando se servidor esta rodando..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:3000" -UseBasicParsing -TimeoutSec 5
    Write-Host "   Servidor OK - Status: $($response.StatusCode)" -ForegroundColor Green
} catch {
    Write-Host "   Servidor NAO esta rodando: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "   Execute: cd C:\Python\Gmw-ia\gmw_intranet && npm run dev" -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# Testar login
Write-Host "2. Testando login..." -ForegroundColor Yellow
$loginData = @{
    username = "admin@gmw.com"
    password = "Teste1234"
} | ConvertTo-Json

try {
    $loginResponse = Invoke-WebRequest -Uri "http://localhost:3000/api/auth/login" -Method POST -Body $loginData -ContentType "application/json" -UseBasicParsing
    $cookies = $loginResponse.Headers["Set-Cookie"]
    Write-Host "   Login OK - Status: $($loginResponse.StatusCode)" -ForegroundColor Green
} catch {
    Write-Host "   Login FALHOU: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Testar APIs principais
Write-Host "3. Testando APIs principais..." -ForegroundColor Yellow

$apis = @(
    "Funcionarios",
    "Clientes", 
    "Projetos",
    "Lancamentos"
)

foreach ($api in $apis) {
    Write-Host "   Testando: $api" -ForegroundColor White
    
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000/api/$($api.ToLower())" -Method GET -Headers @{"Cookie"=$cookies} -UseBasicParsing
        Write-Host "   Status: $($response.StatusCode)" -ForegroundColor Green
        
        # Verificar se tem dados
        try {
            $jsonData = $response.Content | ConvertFrom-Json
            if ($jsonData.data) {
                $count = if ($jsonData.data -is [array]) { $jsonData.data.Count } else { 1 }
                Write-Host "   Registros: $count" -ForegroundColor Green
            }
        } catch {
            Write-Host "   Dados: Resposta nao e JSON" -ForegroundColor Yellow
        }
        
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        Write-Host "   ERRO: Status $status" -ForegroundColor Red
    }
    
    Write-Host ""
}

Write-Host "=== VERIFICACAO CONCLUIDA ===" -ForegroundColor Cyan






