# Script para cadastrar Alexandre Custodio
Write-Host "Cadastrando Alexandre Custodio..." -ForegroundColor Blue

# Dados do funcionario
$funcionarioData = @{
    name = "Alexandre Custodio"
    email = "alexandre.custodio@gmw.com"
    orgRole = "DESENVOLVEDOR"
    tipoContrato = "CLT"
    valorHora = 85.0
    telefone = "11987654321"
    endereco = "Rua das Flores, 123 - Sao Paulo/SP"
} | ConvertTo-Json

try {
    # Login
    Write-Host "Fazendo login..." -ForegroundColor Yellow
$loginData = @{
    username = "admin@gmw.com"
    password = "Teste1234"
} | ConvertTo-Json

    $loginResponse = Invoke-WebRequest -Uri "http://localhost:3000/api/auth/login" -Method POST -Body $loginData -ContentType "application/json" -UseBasicParsing
    $cookies = $loginResponse.Headers["Set-Cookie"]
    Write-Host "Login realizado com sucesso" -ForegroundColor Green

    # Cadastrar funcionario
    Write-Host "Cadastrando funcionario..." -ForegroundColor Yellow
    $funcionarioResponse = Invoke-WebRequest -Uri "http://localhost:3000/api/funcionarios" -Method POST -Body $funcionarioData -ContentType "application/json" -Headers @{"Cookie"=$cookies} -UseBasicParsing
    $funcionarioResult = $funcionarioResponse.Content | ConvertFrom-Json
    
    Write-Host "Funcionario cadastrado com sucesso!" -ForegroundColor Green
    Write-Host "ID: $($funcionarioResult.data.id)" -ForegroundColor White
    Write-Host "Nome: $($funcionarioResult.data.name)" -ForegroundColor White
    Write-Host "Email: $($funcionarioResult.data.email)" -ForegroundColor White

    # Buscar projetos
    Write-Host "Buscando projetos..." -ForegroundColor Yellow
    $projetosResponse = Invoke-WebRequest -Uri "http://localhost:3000/api/projetos" -Headers @{"Cookie"=$cookies} -UseBasicParsing
    $projetosResult = $projetosResponse.Content | ConvertFrom-Json
    $projeto = $projetosResult.data[0]
    
    Write-Host "Projeto selecionado: $($projeto.nome)" -ForegroundColor Green

    # Fazer lancamento
    Write-Host "Fazendo lancamento de horas..." -ForegroundColor Yellow
    $lancamentoData = @{
        funcionarioId = $funcionarioResult.data.id
        projetoId = $projeto.id
        data = "2025-10-23"
        horas = 8.0
        descricao = "Desenvolvimento de funcionalidades do sistema GMW Intranet - correcoes na tela de alocacao e lancamento de horas"
        valorTotal = 680.0
    } | ConvertTo-Json

    $lancamentoResponse = Invoke-WebRequest -Uri "http://localhost:3000/api/lancamentos" -Method POST -Body $lancamentoData -ContentType "application/json" -Headers @{"Cookie"=$cookies} -UseBasicParsing
    $lancamentoResult = $lancamentoResponse.Content | ConvertFrom-Json

    Write-Host "Lancamento realizado com sucesso!" -ForegroundColor Green
    Write-Host "Funcionario: Alexandre Custodio" -ForegroundColor White
    Write-Host "Projeto: $($projeto.nome)" -ForegroundColor White
    Write-Host "Data: 2025-10-23" -ForegroundColor White
    Write-Host "Horas: 8h" -ForegroundColor White
    Write-Host "Valor Total: R$ 680,00" -ForegroundColor White

    Write-Host "Processo concluido com sucesso!" -ForegroundColor Green

} catch {
    Write-Host "Erro: $($_.Exception.Message)" -ForegroundColor Red
}
