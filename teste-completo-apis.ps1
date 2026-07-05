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
function Get-AuthSession {
    try {
        $sess = New-Object Microsoft.PowerShell.Commands.WebRequestSession
        $null = Invoke-WebRequest -Uri "$baseUrl/api/auth/login" -Method POST -Body $loginData -ContentType "application/json" -WebSession $sess -UseBasicParsing
        return $sess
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
        if ($Method -eq "GET") {
            $response = Invoke-WebRequest -Uri $Url -Method GET -WebSession $session -UseBasicParsing
        } else {
            $response = Invoke-WebRequest -Uri $Url -Method $Method -Body $Body -ContentType "application/json" -WebSession $session -UseBasicParsing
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
        
        # Status 200 (OK) e 201 (Created) são considerados sucesso
        $success = ($status -eq 200 -or $status -eq 201)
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
$session = Get-AuthSession
if (-not $session) {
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
# Obter email único para teste
$timestamp = (Get-Date).Ticks
$testEmail = "teste.api.$timestamp@gmw.com"

Test-API -Name "Criar Funcionario" -Url "$baseUrl/api/funcionarios" -Method "POST" -Body (@{
    name = "Funcionario Teste API"
    email = $testEmail
    telefone = "11999999999"
    cargo = "Desenvolvedor"
    departamento = "TI"
    role = "FUNCIONARIO"
    ativo = $true
} | ConvertTo-Json)

# Testes de Clientes
Write-Host "4. TESTANDO APIs DE CLIENTES..." -ForegroundColor Yellow
Test-API -Name "Listar Clientes" -Url "$baseUrl/api/clientes"
# Obter email único para teste
$timestamp = (Get-Date).Ticks
$testClienteEmail = "teste.cliente.$timestamp@exemplo.com"

Test-API -Name "Criar Cliente" -Url "$baseUrl/api/clientes" -Method "POST" -Body (@{
    nome = "Cliente Teste API"
    email = $testClienteEmail
    telefone = "11999999999"
    endereco = "Rua Teste, 123"
} | ConvertTo-Json)

# Testes de Projetos
Write-Host "5. TESTANDO APIs DE PROJETOS..." -ForegroundColor Yellow
Test-API -Name "Listar Projetos" -Url "$baseUrl/api/projetos"

# Obter um cliente real para usar na criação do projeto
try {
    $clientesResp = Invoke-WebRequest -Uri "$baseUrl/api/clientes" -Method GET -WebSession $session -UseBasicParsing
    $clientesJson = $clientesResp.Content | ConvertFrom-Json
    $firstClienteId = $null
    if ($clientesJson.success -and $clientesJson.data.Count -gt 0) {
        $firstClienteId = $clientesJson.data[0].id
    }
} catch {}

Test-API -Name "Criar Projeto" -Url "$baseUrl/api/projetos" -Method "POST" -Body (@{
    nome = "Projeto Teste API"
    descricao = "Projeto criado via teste de API"
    clienteId = $firstClienteId
    status = "ATIVO"
} | ConvertTo-Json)

# Testes de Lancamentos
Write-Host "6. TESTANDO APIs DE LANCAMENTOS..." -ForegroundColor Yellow
Test-API -Name "Listar Lancamentos" -Url "$baseUrl/api/lancamentos"

# Descobrir IDs reais para lançamento
try {
    $funcsResp = Invoke-WebRequest -Uri "$baseUrl/api/funcionarios" -Method GET -WebSession $session -UseBasicParsing
    $funcs = ($funcsResp.Content | ConvertFrom-Json).data
    $firstFuncId = if ($funcs.Count -gt 0) { $funcs[0].id } else { $null }
} catch {}

try {
    $projsResp = Invoke-WebRequest -Uri "$baseUrl/api/projetos" -Method GET -WebSession $session -UseBasicParsing
    $projs = ($projsResp.Content | ConvertFrom-Json).data
    $firstProjId = if ($projs.Count -gt 0) { $projs[0].id } else { $null }
} catch {}

Test-API -Name "Criar Lancamento" -Url "$baseUrl/api/lancamentos" -Method "POST" -Body (@{
    funcionarioId = $firstFuncId
    projetoId = $firstProjId
    data = (Get-Date -Format 'yyyy-MM-dd')
    horas = 2.5
    descricao = "Teste de API"
    valorTotal = 0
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
    foreach ($apiError in $errors) {
        $statusText = switch ($apiError.Status) {
            401 { "Nao Autorizado" }
            404 { "Nao Encontrado" }
            500 { "Erro Interno" }
            default { "Status $($apiError.Status)" }
        }
        Write-Host "   • $($apiError.Name): $statusText" -ForegroundColor Red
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



