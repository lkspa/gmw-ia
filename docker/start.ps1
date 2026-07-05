# Script para iniciar o sistema completo (PowerShell)

$ErrorActionPreference = "Stop"

Write-Host "🚀 Iniciando GMW Intranet..." -ForegroundColor Cyan

# Verificar se Docker está instalado
if (!(Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "❌ Docker não está instalado. Por favor, instale o Docker primeiro." -ForegroundColor Red
    exit 1
}

# Verificar Docker Compose
if (!(Get-Command docker-compose -ErrorAction SilentlyContinue) -and 
    !(docker compose version 2>$null)) {
    Write-Host "❌ Docker Compose não está instalado. Por favor, instale o Docker Compose primeiro." -ForegroundColor Red
    exit 1
}

# Verificar se existe arquivo .env
if (!(Test-Path .env)) {
    Write-Host "⚠️  Arquivo .env não encontrado. Criando a partir de .env.docker.example..." -ForegroundColor Yellow
    Copy-Item .env.docker.example .env
    Write-Host "⚠️  Por favor, edite o arquivo .env e ajuste as configurações antes de continuar." -ForegroundColor Yellow
    Read-Host "Pressione Enter para continuar após editar o .env"
}

# Criar diretório de backups
if (!(Test-Path backups)) {
    New-Item -ItemType Directory -Path backups | Out-Null
}

# Subir os containers
Write-Host "📦 Subindo containers..." -ForegroundColor Cyan
docker-compose up -d

# Aguardar PostgreSQL estar pronto
Write-Host "⏳ Aguardando PostgreSQL estar pronto..." -ForegroundColor Cyan
Start-Sleep -Seconds 5

# Executar migrations
Write-Host "🔄 Executando migrations do Prisma..." -ForegroundColor Cyan
Start-Sleep -Seconds 10  # Aguardar app iniciar
try {
    docker-compose exec -T app npx prisma migrate deploy
} catch {
    docker-compose exec -T app npx prisma db push
}

Write-Host "✅ Sistema iniciado com sucesso!" -ForegroundColor Green
Write-Host ""
Write-Host "📝 Próximos passos:" -ForegroundColor Cyan
Write-Host "   - Acesse: http://localhost:3000"
Write-Host "   - Para ver os logs: docker-compose logs -f"
Write-Host "   - Para parar: docker-compose down"

