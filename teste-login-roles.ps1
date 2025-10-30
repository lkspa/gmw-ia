Write-Host "=== TESTE DE LOGIN POR PERFIL ===" -ForegroundColor Cyan

$baseUrl = "http://localhost:3000"

$perfis = @(
    @{ nome = "Mario (ADMIN)"; username = "mario.aparecido.da.cruz@gmw.com"; password = "admin123" },
    @{ nome = "Silvia Piolli (GESTOR)"; username = "silvia.piolli@gmw.com"; password = "admin123" },
    @{ nome = "Alexandre Custodio (FUNCIONARIO)"; username = "alexandre@gmw.com"; password = "admin123" }
)

foreach ($p in $perfis) {
    Write-Host "Testando: $($p.nome)" -ForegroundColor Yellow
    $loginData = $p | ConvertTo-Json
    try {
        $response = Invoke-WebRequest -Uri "$baseUrl/api/auth/login" -Method POST -Body $loginData -ContentType "application/json" -UseBasicParsing
        Write-Host "  Status: $($response.StatusCode)" -ForegroundColor Green
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        Write-Host "  Falha: $status - $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "=== FIM ===" -ForegroundColor Cyan




