# Teste de senhas
Write-Host "Testando senhas..." -ForegroundColor Yellow

$passwords = @('admin123', 'Teste1234', 'gestor123', 'func123')

foreach($pwd in $passwords) {
    Write-Host "Testando: $pwd" -ForegroundColor Yellow
    
    $loginData = @{
        username = "admin@gmw.com"
        password = $pwd
    } | ConvertTo-Json

    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000/api/auth/login" -Method POST -Body $loginData -ContentType "application/json" -UseBasicParsing
        Write-Host "SUCESSO com senha: $pwd" -ForegroundColor Green
        break
    } catch {
        Write-Host "Falhou com senha: $pwd - Status: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
    }
}






