# Teste simples de cadastro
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
    
    # Dados do funcionario
    $funcionarioData = @{
        nome = "Alexandre Custodio"
        email = "alexandre.custodio@gmw.com"
        senha = "123456"
        role = "FUNCIONARIO"
        ativo = $true
    } | ConvertTo-Json

    Write-Host "Tentando cadastrar..." -ForegroundColor Yellow
    $response = Invoke-WebRequest -Uri "http://localhost:3000/api/funcionarios" -Method POST -Body $funcionarioData -ContentType "application/json" -Headers @{"Cookie"=$cookies} -UseBasicParsing
    Write-Host "Cadastro OK!" -ForegroundColor Green
    Write-Host $response.Content -ForegroundColor White
    
} catch {
    Write-Host "Erro: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Status: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
}
