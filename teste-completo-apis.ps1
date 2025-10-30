# Teste Completo de Todas as APIs do Sistema GMW Intranet
Write-Host "=== TESTE COMPLETO DE APIs - GMW INTRANET ===" -ForegroundColor Cyan
Write-Host "Data: $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')" -ForegroundColor Gray
Write-Host ""

# Configuracoes
$baseUrl = "http://localhost:3000"
$loginData = @{
    # Padrão de testes: Mario (ADMIN)
    username = "mario.aparecido.da.cruz@gmw.com"
    password = "admin123"
} | ConvertTo-Json

# Variaveis para armazenar resultados
$results = @()
$totalTests = 0
$passedTests = 0
$failedTests = 0

# Funcao para fazer login
function Get-AuthCookies {
    try {
        $loginResponse = Invoke-WebRequest -Uri "$baseUrl/api/auth/login" -Method POST -Body $loginData -ContentType "application/json" -UseBasicParsing
        return $loginResponse.Headers["Set-Cookie"]
    } catch {
        Write-Host "ERRO CRITICO: Falha no login - $($_.Exception.Message)" -ForegroundColor Red
        return $null
    }
}

# Funcao para testar uma API
function Test-API {
    param(
        [string]$Name,
        [string]$Url,
        [string]$Method = "GET",
        [hashtable]$Headers = @{},
        [string]$Body = $null,
        [string]$ExpectedStatus = "200"
    )
    
    $global:totalTests++
    Write-Host "   Testando: $Name" -ForegroundColor White
    
    try {
        $requestHeaders = $Headers.Clone()
        if ($cookies) {
            $requestHeaders["Cookie"] = $cookies
        }
        
        if ($Method -eq "GET") {
            $response = Invoke-WebRequest -Uri $Url -Method GET -Headers $requestHeaders -UseBasicParsing
        } else {
            $response = Invoke-WebRequest -Uri $Url -Method $Method -Body $Body -ContentType "application/json" -Headers $requestHeaders -UseBasicParsing
        }
        
        $status = $response.StatusCode
        $statusColor = if ($status -eq 200) { "Green" } elseif ($status -eq 401) { "Red" } elseif ($status -eq 404) { "Yellow" } else { "Yellow" }
        
        Write-Host "   Status: $status" -ForegroundColor $statusColor
        
        # Verificar se tem dados
        try {
            $jsonData = $response.Content | ConvertFrom-Json
            if ($jsonData.data) {
                $count = if ($jsonData.data -is [array]) { $jsonData.data.Count } else { 1 }
                Write-Host "   Dados: $count registro(s)" -ForegroundColor Green
            } else {
                Write-Host "   Dados: OK" -ForegroundColor Green
            }
        } catch {
            Write-Host "   Dados: Resposta nao e JSON" -ForegroundColor Yellow
        }
        
        $success = ($status -eq 200)
        if ($success) { $global:passedTests++ } else { $global:failedTests++ }
        
        $global:results += @{
            Name = $Name
            Status = $status
            Success = $success
            Error = $null
        }
        
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        Write-Host "   ERRO: Status $status - $($_.Exception.Message)" -ForegroundColor Red
        
        $global:failedTests++
        $global:results += @{
            Name = $Name
            Status = $status
            Success = $false
            Error = $_.Exception.Message
        }
    }
    
    Write-Host ""
}

# Iniciar testes
Write-Host "1. FAZENDO LOGIN..." -ForegroundColor Yellow
$cookies = Get-AuthCookies
if (-not $cookies) {
    Write-Host "ERRO: Nao foi possivel fazer login. Abortando testes." -ForegroundColor Red
    exit 1
}
Write-Host "   Login realizado com sucesso" -ForegroundColor Green
Write-Host ""

# Testes de Autenticacao
Write-Host "2. TESTANDO APIs DE AUTENTICACAO..." -ForegroundColor Yellow
Test-API -Name "Auth Me" -Url "$baseUrl/api/auth/me"
Test-API -Name "Auth Refresh" -Url "$baseUrl/api/auth/refresh" -Method "POST"

# Testes de Funcionarios
Write-Host "3. TESTANDO APIs DE FUNCIONARIOS..." -ForegroundColor Yellow
Test-API -Name "Listar Funcionarios" -Url "$baseUrl/api/funcionarios"
Test-API -Name "Criar Funcionario" -Url "$baseUrl/api/funcionarios" -Method "POST" -Body (@{
    nome = "Teste API"
    email = "teste.api@gmw.com"
    senha = "123456"
    role = "FUNCIONARIO"
    ativo = $true
} | ConvertTo-Json)

# Testes de Clientes
Write-Host "4. TESTANDO APIs DE CLIENTES..." -ForegroundColor Yellow
Test-API -Name "Listar Clientes" -Url "$baseUrl/api/clientes"
Test-API -Name "Criar Cliente" -Url "$baseUrl/api/clientes" -Method "POST" -Body (@{
    nome = "Cliente Teste API"
    email = "teste@cliente.com"
    telefone = "11999999999"
    endereco = "Rua Teste, 123"
    ativo = $true
} | ConvertTo-Json)

# Testes de Projetos
Write-Host "5. TESTANDO APIs DE PROJETOS..." -ForegroundColor Yellow
Test-API -Name "Listar Projetos" -Url "$baseUrl/api/projetos"
Test-API -Name "Criar Projeto" -Url "$baseUrl/api/projetos" -Method "POST" -Body (@{
    nome = "Projeto Teste API"
    descricao = "Projeto criado via teste de API"
    clienteId = "cliente-mock"
    status = "ATIVO"
} | ConvertTo-Json)

# Testes de Lancamentos
Write-Host "6. TESTANDO APIs DE LANCAMENTOS..." -ForegroundColor Yellow
Test-API -Name "Listar Lancamentos" -Url "$baseUrl/api/lancamentos"
Test-API -Name "Criar Lancamento" -Url "$baseUrl/api/lancamentos" -Method "POST" -Body (@{
    funcionarioId = "funcionario-mock"
    projetoId = "projeto-mock"
    data = "2025-10-23"
    horas = 8.0
    descricao = "Teste de API"
    valorHora = 100.0
    valorTotal = 800.0
    aprovado = $false
} | ConvertTo-Json)

# Testes de Dashboard
Write-Host "7. TESTANDO APIs DE DASHBOARD..." -ForegroundColor Yellow
Test-API -Name "Dashboard Stats" -Url "$baseUrl/api/dashboard/stats?mes=10&ano=2025"
Test-API -Name "Dashboard Executivo" -Url "$baseUrl/api/dashboard/executivo?periodo=mes"

# Testes de Centros de Custo
Write-Host "8. TESTANDO APIs DE CENTROS DE CUSTO..." -ForegroundColor Yellow
Test-API -Name "Centros de Custo" -Url "$baseUrl/api/centros-custo"

# Testes de Leads
Write-Host "9. TESTANDO APIs DE LEADS..." -ForegroundColor Yellow
Test-API -Name "Listar Leads" -Url "$baseUrl/api/leads"
Test-API -Name "Criar Lead" -Url "$baseUrl/api/leads" -Method "POST" -Body (@{
    title = "Lead Teste API"
    company = "Empresa Teste"
    contactName = "Contato Teste"
    communicationChannel = "Email"
    stage = "NOVO"
    createdById = "user-mock"
} | ConvertTo-Json)

# Testes de Noticias
Write-Host "10. TESTANDO APIs DE NOTICIAS..." -ForegroundColor Yellow
Test-API -Name "Listar Noticias" -Url "$baseUrl/api/noticias"

# Resumo dos Testes
Write-Host "=== RESUMO DOS TESTES ===" -ForegroundColor Cyan
Write-Host "Total de APIs testadas: $totalTests" -ForegroundColor White
Write-Host "APIs funcionando: $passedTests" -ForegroundColor Green
Write-Host "APIs com erro: $failedTests" -ForegroundColor Red
Write-Host "Taxa de sucesso: $([math]::Round(($passedTests / $totalTests) * 100, 2))%" -ForegroundColor $(if ($passedTests -gt ($totalTests / 2)) { "Green" } else { "Red" })
Write-Host ""

# Detalhes dos erros
$errors = $results | Where-Object { -not $_.Success }
if ($errors.Count -gt 0) {
    Write-Host "APIs COM PROBLEMAS:" -ForegroundColor Red
    foreach ($error in $errors) {
        $statusText = switch ($error.Status) {
            401 { "Nao Autorizado" }
            404 { "Nao Encontrado" }
            500 { "Erro Interno" }
            default { "Status $($error.Status)" }
        }
        Write-Host "   • $($error.Name): $statusText" -ForegroundColor Red
    }
}

# APIs funcionando
$working = $results | Where-Object { $_.Success }
if ($working.Count -gt 0) {
    Write-Host ""
    Write-Host "APIS FUNCIONANDO:" -ForegroundColor Green
    foreach ($api in $working) {
        Write-Host "   • $($api.Name)" -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "=== TESTE CONCLUIDO ===" -ForegroundColor Cyan
Write-Host "Tempo total: $(Get-Date -Format 'HH:mm:ss')" -ForegroundColor Gray



