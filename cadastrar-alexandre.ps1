# Script PowerShell para cadastrar Alexandre Custodio
Write-Host "Iniciando cadastro do funcionario Alexandre Custodio..." -ForegroundColor Blue
Write-Host ""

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
    # 1. Login
    Write-Host "1. Fazendo login..." -ForegroundColor Yellow
    $loginData = @{
        email = "admin@gmw.com"
        password = "admin123"
    } | ConvertTo-Json

    $loginResponse = Invoke-WebRequest -Uri "http://localhost:3000/api/auth/login" -Method POST -Body $loginData -ContentType "application/json" -UseBasicParsing
    $cookies = $loginResponse.Headers["Set-Cookie"]
    Write-Host "Login realizado com sucesso" -ForegroundColor Green
    Write-Host ""

    # 2. Cadastrar funcionario
    Write-Host "2. Cadastrando funcionario Alexandre Custodio..." -ForegroundColor Yellow
    $funcionarioResponse = Invoke-WebRequest -Uri "http://localhost:3000/api/funcionarios" -Method POST -Body $funcionarioData -ContentType "application/json" -Headers @{"Cookie"=$cookies} -UseBasicParsing
    $funcionarioResult = $funcionarioResponse.Content | ConvertFrom-Json
    
    Write-Host "Funcionario cadastrado com sucesso!" -ForegroundColor Green
    Write-Host "   ID: $($funcionarioResult.data.id)" -ForegroundColor White
    Write-Host "   Nome: $($funcionarioResult.data.name)" -ForegroundColor White
    Write-Host "   Email: $($funcionarioResult.data.email)" -ForegroundColor White
    Write-Host ""

    # 3. Buscar projetos
    Write-Host "3. Buscando projetos disponiveis..." -ForegroundColor Yellow
    $projetosResponse = Invoke-WebRequest -Uri "http://localhost:3000/api/projetos" -Headers @{"Cookie"=$cookies} -UseBasicParsing
    $projetosResult = $projetosResponse.Content | ConvertFrom-Json
    $projetos = $projetosResult.data

    if ($projetos.Count -eq 0) {
        throw "Nenhum projeto encontrado para fazer o lancamento"
    }

    $projeto = $projetos[0]
    Write-Host "Projeto selecionado: $($projeto.nome) (ID: $($projeto.id))" -ForegroundColor Green
    Write-Host ""

    # 4. Fazer lancamento
    Write-Host "4. Fazendo lancamento de horas..." -ForegroundColor Yellow
    $lancamentoCompleto = @{
        funcionarioId = $funcionarioResult.data.id
        projetoId = $projeto.id
        data = "2025-10-23"
        horas = 8.0
        descricao = "Desenvolvimento de funcionalidades do sistema GMW Intranet - correcoes na tela de alocacao e lancamento de horas"
        valorTotal = 680.0
    } | ConvertTo-Json

    $lancamentoResponse = Invoke-WebRequest -Uri "http://localhost:3000/api/lancamentos" -Method POST -Body $lancamentoCompleto -ContentType "application/json" -Headers @{"Cookie"=$cookies} -UseBasicParsing
    $lancamentoResult = $lancamentoResponse.Content | ConvertFrom-Json

    Write-Host "Lancamento de horas realizado com sucesso!" -ForegroundColor Green
    Write-Host "   Funcionario: Alexandre Custodio" -ForegroundColor White
    Write-Host "   Projeto: $($projeto.nome)" -ForegroundColor White
    Write-Host "   Data: 2025-10-23" -ForegroundColor White
    Write-Host "   Horas: 8h" -ForegroundColor White
    Write-Host "   Valor Total: R$ 680,00" -ForegroundColor White
    Write-Host ""

    Write-Host "Cadastro e lancamento concluidos com sucesso!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Resumo:" -ForegroundColor Cyan
    Write-Host "   • Funcionario: Alexandre Custodio (alexandre.custodio@gmw.com)" -ForegroundColor White
    Write-Host "   • Cargo: DESENVOLVEDOR" -ForegroundColor White
    Write-Host "   • Tipo de Contrato: CLT" -ForegroundColor White
    Write-Host "   • Valor por Hora: R$ 85,00" -ForegroundColor White
    Write-Host "   • Lancamento: 8h em $($projeto.nome)" -ForegroundColor White
    Write-Host "   • Valor Total: R$ 680,00" -ForegroundColor White

} catch {
    Write-Host "Erro durante o processo: $($_.Exception.Message)" -ForegroundColor Red
}