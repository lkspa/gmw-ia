# Teste de cadastro de funcionario
Write-Host "Testando cadastro de funcionario..." -ForegroundColor Yellow

# Login primeiro
$loginData = @{
    username = "admin@gmw.com"
    password = "Teste1234"
} | ConvertTo-Json

try {
    $loginResponse = Invoke-WebRequest -Uri "http://localhost:3000/api/auth/login" -Method POST -Body $loginData -ContentType "application/json" -UseBasicParsing
    $cookies = $loginResponse.Headers["Set-Cookie"]
    Write-Host "Login OK" -ForegroundColor Green
    
    # Testar cadastro
    $funcionarioData = @{
        name = "Teste Funcionario"
        email = "teste@teste.com"
        orgRole = "DESENVOLVEDOR"
        tipoContrato = "CLT"
        valorHora = 50.0
        telefone = "11999999999"
        endereco = "Rua Teste, 123"
    } | ConvertTo-Json

    Write-Host "Tentando cadastrar funcionario..." -ForegroundColor Yellow
    $response = Invoke-WebRequest -Uri "http://localhost:3000/api/funcionarios" -Method POST -Body $funcionarioData -ContentType "application/json" -Headers @{"Cookie"=$cookies} -UseBasicParsing
    Write-Host "Cadastro OK!" -ForegroundColor Green
    Write-Host $response.Content -ForegroundColor White
    
} catch {
    Write-Host "Erro: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Status: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
}






