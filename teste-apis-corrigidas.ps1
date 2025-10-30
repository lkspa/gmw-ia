# teste-apis-corrigidas.ps1
# Teste das APIs apos correcoes do middleware

Write-Host "=================================================" -ForegroundColor Cyan
Write-Host "    TESTE DE APIs APOS CORRECOES" -ForegroundColor Cyan
Write-Host "    Sistema: GMW Intranet" -ForegroundColor Cyan
Write-Host "    Data: $(Get-Date -Format "dd/MM/yyyy HH:mm:ss")" -ForegroundColor Cyan
Write-Host "=================================================" -ForegroundColor Cyan
Write-Host ""

# Configuracoes
$baseUrl = "http://localhost:3000"
$adminEmail = "admin@gmw.com"
$adminPassword = "Teste1234"

# Funcao para fazer login
function Login-User {
    try {
        Write-Host "Fazendo login..." -ForegroundColor Yellow
        $loginData = @{
            email = $adminEmail
            password = $adminPassword
        } | ConvertTo-Json

        $response = Invoke-WebRequest -Uri "$baseUrl/api/auth/login" -Method POST -Body $loginData -ContentType "application/json" -UseBasicParsing
        $cookies = $response.Headers['Set-Cookie']
        Write-Host "Login OK! Status: $($response.StatusCode)" -ForegroundColor Green
        return $cookies
    }
    catch {
        Write-Host "Erro no login: $($_.Exception.Message)" -ForegroundColor Red
        return $null
    }
}

# Funcao para testar uma API
function Test-Api {
    param(
        [string]$Name,
        [string]$Url,
        [string]$Method = "GET",
        [string]$Cookies = $null,
        [string]$Body = $null
    )
    
    try {
        $headers = @{}
        if ($Cookies) {
            $headers["Cookie"] = $Cookies
        }
        
        if ($Method -eq "POST" -and $Body) {
            $response = Invoke-WebRequest -Uri $Url -Method $Method -Body $Body -ContentType "application/json" -Headers $headers -UseBasicParsing
        } else {
            $response = Invoke-WebRequest -Uri $Url -Method $Method -Headers $headers -UseBasicParsing
        }
        
        $status = $response.StatusCode
        if ($status -eq 200) {
            Write-Host "OK $Name : $status" -ForegroundColor Green
            return $true
        } else {
            Write-Host "AVISO $Name : $status" -ForegroundColor Yellow
            return $false
        }
    }
    catch {
        $status = $_.Exception.Response.StatusCode.value__
        Write-Host "ERRO $Name : $status" -ForegroundColor Red
        return $false
    }
}

# Executar testes
Write-Host "INICIANDO TESTES..." -ForegroundColor Yellow
Write-Host ""

# 1. Login
$cookies = Login-User
if (-not $cookies) {
    Write-Host "Falha no login. Abortando testes." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "TESTANDO APIs PROTEGIDAS..." -ForegroundColor Yellow
Write-Host ""

# 2. Testar APIs protegidas
$apis = @(
    @{Name="Auth Me"; Url="$baseUrl/api/auth/me"; Method="GET"},
    @{Name="Listar Funcionarios"; Url="$baseUrl/api/funcionarios"; Method="GET"},
    @{Name="Listar Clientes"; Url="$baseUrl/api/clientes"; Method="GET"},
    @{Name="Listar Projetos"; Url="$baseUrl/api/projetos"; Method="GET"},
    @{Name="Listar Lancamentos"; Url="$baseUrl/api/lancamentos"; Method="GET"},
    @{Name="Dashboard Stats"; Url="$baseUrl/api/dashboard/stats"; Method="GET"},
    @{Name="Dashboard Executivo"; Url="$baseUrl/api/dashboard/executivo"; Method="GET"},
    @{Name="Centros de Custo"; Url="$baseUrl/api/centros-custo"; Method="GET"}
)

$successCount = 0
$totalCount = $apis.Count

foreach ($api in $apis) {
    $result = Test-Api -Name $api.Name -Url $api.Url -Method $api.Method -Cookies $cookies
    if ($result) { $successCount++ }
}

Write-Host ""
Write-Host "TESTANDO CRIACAO DE DADOS..." -ForegroundColor Yellow
Write-Host ""

# 3. Testar criacao de dados
$createApis = @(
    @{
        Name="Criar Funcionario"; 
        Url="$baseUrl/api/funcionarios"; 
        Method="POST";
        Body=@{
            nome="Teste Funcionario"
            email="teste@gmw.com"
            senha="123456"
            role="USER"
            ativo=$true
        } | ConvertTo-Json
    },
    @{
        Name="Criar Cliente"; 
        Url="$baseUrl/api/clientes"; 
        Method="POST";
        Body=@{
            nome="Teste Cliente"
            email="cliente@teste.com"
            telefone="11999999999"
            ativo=$true
        } | ConvertTo-Json
    }
)

foreach ($api in $createApis) {
    $result = Test-Api -Name $api.Name -Url $api.Url -Method $api.Method -Cookies $cookies -Body $api.Body
    if ($result) { $successCount++ }
    $totalCount++
}

Write-Host ""
Write-Host "=================================================" -ForegroundColor Cyan
Write-Host "    RESULTADO FINAL" -ForegroundColor Cyan
Write-Host "=================================================" -ForegroundColor Cyan
Write-Host "APIs testadas: $totalCount" -ForegroundColor White
Write-Host "APIs funcionando: $successCount" -ForegroundColor Green
Write-Host "Taxa de sucesso: $([math]::Round(($successCount / $totalCount) * 100, 1))%" -ForegroundColor Yellow

if ($successCount -eq $totalCount) {
    Write-Host ""
    Write-Host "TODAS AS APIs ESTAO FUNCIONANDO!" -ForegroundColor Green
    Write-Host "Middleware de autenticacao corrigido com sucesso!" -ForegroundColor Green
} elseif ($successCount -gt ($totalCount * 0.8)) {
    Write-Host ""
    Write-Host "Maioria das APIs funcionando!" -ForegroundColor Green
    Write-Host "Algumas APIs ainda precisam de ajustes" -ForegroundColor Yellow
} else {
    Write-Host ""
    Write-Host "Ainda ha problemas com as APIs" -ForegroundColor Red
    Write-Host "Verificar logs do servidor para mais detalhes" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "=================================================" -ForegroundColor Cyan