# Script para fazer lancamento de horas do Alexandre
Write-Host "=== LANCAMENTO DE HORAS - ALEXANDRE CUSTODIO ===" -ForegroundColor Cyan
Write-Host ""

# Login primeiro
Write-Host "1. Fazendo login..." -ForegroundColor Yellow
$loginData = @{
    username = "admin@gmw.com"
    password = "Teste1234"
} | ConvertTo-Json

try {
    $loginResponse = Invoke-WebRequest -Uri "http://localhost:3000/api/auth/login" -Method POST -Body $loginData -ContentType "application/json" -UseBasicParsing
    $cookies = $loginResponse.Headers["Set-Cookie"]
    Write-Host "   Login OK" -ForegroundColor Green
    Write-Host ""

    # Buscar funcionario Alexandre
    Write-Host "2. Buscando funcionario Alexandre..." -ForegroundColor Yellow
    $funcionariosResponse = Invoke-WebRequest -Uri "http://localhost:3000/api/funcionarios" -Headers @{"Cookie"=$cookies} -UseBasicParsing
    $funcionariosResult = $funcionariosResponse.Content | ConvertFrom-Json
    $alexandre = $funcionariosResult.data | Where-Object { $_.name -eq "Alexandre Custodio" }
    
    if ($alexandre) {
        Write-Host "   Funcionario encontrado: $($alexandre.name) (ID: $($alexandre.id))" -ForegroundColor Green
    } else {
        Write-Host "   Funcionario Alexandre nao encontrado!" -ForegroundColor Red
        exit 1
    }
    Write-Host ""

    # Buscar projetos
    Write-Host "3. Buscando projetos..." -ForegroundColor Yellow
    try {
        $projetosResponse = Invoke-WebRequest -Uri "http://localhost:3000/api/projetos" -Headers @{"Cookie"=$cookies} -UseBasicParsing
        $projetosResult = $projetosResponse.Content | ConvertFrom-Json
        $projeto = $projetosResult.data[0]
        
        if ($projeto) {
            Write-Host "   Projeto selecionado: $($projeto.nome) (ID: $($projeto.id))" -ForegroundColor Green
        } else {
            Write-Host "   Nenhum projeto encontrado!" -ForegroundColor Red
            exit 1
        }
    } catch {
        Write-Host "   Erro ao buscar projetos: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "   Usando projeto mock..." -ForegroundColor Yellow
        $projeto = @{ id = "projeto-mock"; nome = "Projeto Mock" }
    }
    Write-Host ""

    # Fazer lancamento
    Write-Host "4. Fazendo lancamento de horas..." -ForegroundColor Yellow
    $lancamentoData = @{
        funcionarioId = $alexandre.id
        projetoId = $projeto.id
        data = "2025-10-23"
        horas = 8.0
        descricao = "Desenvolvimento de funcionalidades do sistema GMW Intranet - correcoes na tela de alocacao e lancamento de horas"
        valorHora = 85.0
        valorTotal = 680.0
        aprovado = $false
    } | ConvertTo-Json

    try {
        $lancamentoResponse = Invoke-WebRequest -Uri "http://localhost:3000/api/lancamentos" -Method POST -Body $lancamentoData -ContentType "application/json" -Headers @{"Cookie"=$cookies} -UseBasicParsing
        $lancamentoResult = $lancamentoResponse.Content | ConvertFrom-Json
        
        Write-Host "   Lancamento realizado com sucesso!" -ForegroundColor Green
        Write-Host "   ID: $($lancamentoResult.data.id)" -ForegroundColor White
        Write-Host "   Funcionario: $($alexandre.name)" -ForegroundColor White
        Write-Host "   Projeto: $($projeto.nome)" -ForegroundColor White
        Write-Host "   Data: 2025-10-23" -ForegroundColor White
        Write-Host "   Horas: 8h" -ForegroundColor White
        Write-Host "   Valor Total: R$ 680,00" -ForegroundColor White
        Write-Host ""
        
        Write-Host "=== PROCESSO CONCLUIDO COM SUCESSO! ===" -ForegroundColor Green
        Write-Host ""
        Write-Host "Resumo:" -ForegroundColor Cyan
        Write-Host "   • Funcionario: Alexandre Custodio (alexandre.custodio@gmw.com)" -ForegroundColor White
        Write-Host "   • Cargo: FUNCIONARIO" -ForegroundColor White
        Write-Host "   • Lancamento: 8h em $($projeto.nome)" -ForegroundColor White
        Write-Host "   • Valor Total: R$ 680,00" -ForegroundColor White
        
    } catch {
        Write-Host "   Erro ao fazer lancamento: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "   Status: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
    }

} catch {
    Write-Host "Erro geral: $($_.Exception.Message)" -ForegroundColor Red
}






