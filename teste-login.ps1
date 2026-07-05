# Teste simples de login
Write-Host "Testando login..." -ForegroundColor Yellow

$loginData = @{
    # Padrão: Mario (ADMIN)
    username = "mario.aparecido.da.cruz@gmw.com"
    password = "admin123"
} | ConvertTo-Json

$session = New-Object Microsoft.PowerShell.Commands.WebRequestSession

try {
    $response = Invoke-WebRequest -Uri "http://localhost:3000/api/auth/login" -Method POST -Body $loginData -ContentType "application/json" -WebSession $session -UseBasicParsing
    Write-Host "Login OK - Status: $($response.StatusCode)" -ForegroundColor Green
    # Valida endpoint autenticado
    try {
        $me = Invoke-WebRequest -Uri "http://localhost:3000/api/auth/me" -Method GET -WebSession $session -UseBasicParsing
        Write-Host "Auth/Me OK - Status: $($me.StatusCode)" -ForegroundColor Green
    } catch {
        Write-Host "Auth/Me falhou: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
    }
} catch {
    Write-Host "Erro no login: $($_.Exception.Message)" -ForegroundColor Red
    if ($_.Exception.Response) { Write-Host "Status: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red }
}



