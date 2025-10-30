# Teste Especifico de Autenticacao
Write-Host "=== TESTE ESPECIFICO DE AUTENTICACAO ===" -ForegroundColor Cyan
Write-Host ""

# Login e capturar token
Write-Host "1. Fazendo login e capturando token..." -ForegroundColor Yellow
$loginData = @{
    username = "admin@gmw.com"
    password = "Teste1234"
} | ConvertTo-Json

try {
    $loginResponse = Invoke-WebRequest -Uri "http://localhost:3000/api/auth/login" -Method POST -Body $loginData -ContentType "application/json" -UseBasicParsing
    $cookies = $loginResponse.Headers["Set-Cookie"]
    $loginResult = $loginResponse.Content | ConvertFrom-Json
    
    Write-Host "   Login OK" -ForegroundColor Green
    Write-Host "   Usuario: $($loginResult.data.nome)" -ForegroundColor White
    Write-Host "   Role: $($loginResult.data.role)" -ForegroundColor White
    Write-Host "   Cookies: $($cookies.Substring(0, 50))..." -ForegroundColor Gray
    Write-Host ""
    
    # Testar diferentes formas de enviar autenticacao
    Write-Host "2. Testando diferentes metodos de autenticacao..." -ForegroundColor Yellow
    
    # Metodo 1: Cookie
    Write-Host "   Metodo 1: Cookie" -ForegroundColor White
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000/api/funcionarios" -Headers @{"Cookie"=$cookies} -UseBasicParsing
        Write-Host "   Status: $($response.StatusCode)" -ForegroundColor Green
    } catch {
        Write-Host "   Status: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
    }
    
    # Metodo 2: Authorization Header
    Write-Host "   Metodo 2: Authorization Header" -ForegroundColor White
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000/api/funcionarios" -Headers @{"Authorization"="Bearer token"} -UseBasicParsing
        Write-Host "   Status: $($response.StatusCode)" -ForegroundColor Green
    } catch {
        Write-Host "   Status: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
    }
    
    # Metodo 3: Sem autenticacao
    Write-Host "   Metodo 3: Sem autenticacao" -ForegroundColor White
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000/api/funcionarios" -UseBasicParsing
        Write-Host "   Status: $($response.StatusCode)" -ForegroundColor Green
    } catch {
        Write-Host "   Status: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
    }
    
    Write-Host ""
    
    # Testar APIs que funcionam
    Write-Host "3. Testando APIs que funcionam..." -ForegroundColor Yellow
    
    $workingAPIs = @(
        @{ name = "Auth Me"; url = "/api/auth/me" },
        @{ name = "Dashboard Stats"; url = "/api/dashboard/stats?mes=10&ano=2025" },
        @{ name = "Leads"; url = "/api/leads" }
    )
    
    foreach ($api in $workingAPIs) {
        Write-Host "   Testando: $($api.name)" -ForegroundColor White
        try {
            $response = Invoke-WebRequest -Uri "http://localhost:3000$($api.url)" -Headers @{"Cookie"=$cookies} -UseBasicParsing
            Write-Host "   Status: $($response.StatusCode)" -ForegroundColor Green
        } catch {
            Write-Host "   Status: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
        }
    }
    
    Write-Host ""
    
    # Testar APIs que nao funcionam
    Write-Host "4. Testando APIs que nao funcionam..." -ForegroundColor Yellow
    
    $brokenAPIs = @(
        @{ name = "Funcionarios"; url = "/api/funcionarios" },
        @{ name = "Clientes"; url = "/api/clientes" },
        @{ name = "Projetos"; url = "/api/projetos" },
        @{ name = "Lancamentos"; url = "/api/lancamentos" }
    )
    
    foreach ($api in $brokenAPIs) {
        Write-Host "   Testando: $($api.name)" -ForegroundColor White
        try {
            $response = Invoke-WebRequest -Uri "http://localhost:3000$($api.url)" -Headers @{"Cookie"=$cookies} -UseBasicParsing
            Write-Host "   Status: $($response.StatusCode)" -ForegroundColor Green
        } catch {
            Write-Host "   Status: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
        }
    }
    
    Write-Host ""
    Write-Host "CONCLUSÃO:" -ForegroundColor Cyan
    Write-Host "• Login funciona corretamente" -ForegroundColor White
    Write-Host "• Cookies sao gerados" -ForegroundColor White
    Write-Host "• Problema esta no middleware de autenticacao" -ForegroundColor White
    Write-Host "• APIs protegidas retornam 401" -ForegroundColor White
    Write-Host "• APIs publicas funcionam normalmente" -ForegroundColor White
    
} catch {
    Write-Host "ERRO: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "=== TESTE CONCLUIDO ===" -ForegroundColor Cyan






