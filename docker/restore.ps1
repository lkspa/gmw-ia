# Script de restore do PostgreSQL (PowerShell para Windows)

param(
    [Parameter(Mandatory=$true)]
    [string]$BackupFile
)

$ErrorActionPreference = "Stop"

# Cores para output
function Write-Success { Write-Host $args -ForegroundColor Green }
function Write-Warning { Write-Host $args -ForegroundColor Yellow }
function Write-Error { Write-Host $args -ForegroundColor Red }

# Configurações
$BACKUP_DIR = ".\backups"
$CONTAINER_NAME = "gmw-postgres"
$DB_NAME = if ($env:POSTGRES_DB) { $env:POSTGRES_DB } else { "gmw_ia" }
$DB_USER = if ($env:POSTGRES_USER) { $env:POSTGRES_USER } else { "gmw_user" }

# Verificar se o arquivo existe
if (!(Test-Path $BackupFile)) {
    Write-Error "Erro: Arquivo de backup não encontrado: $BackupFile"
    Write-Warning "Backups disponíveis:"
    Get-ChildItem -Path $BACKUP_DIR -Filter "backup_*.sql.gz" | ForEach-Object { Write-Host "  $($_.FullName)" }
    exit 1
}

# Verificar se o container está rodando
$containerRunning = docker ps --filter "name=$CONTAINER_NAME" --format "{{.Names}}"
if (!$containerRunning) {
    Write-Error "Erro: Container $CONTAINER_NAME não está rodando!"
    exit 1
}

# Confirmar restauração
Write-Error "ATENÇÃO: Esta operação irá substituir TODOS os dados atuais!"
$confirmacao = Read-Host "Tem certeza que deseja continuar? (digite 'sim' para confirmar)"

if ($confirmacao -ne "sim") {
    Write-Warning "Restauração cancelada."
    exit 0
}

Write-Warning "Restaurando backup: $BackupFile"

# Extrair e restaurar backup
if ($BackupFile -like "*.gz") {
    # Backup comprimido - descomprimir usando .NET GZipStream
    $tempFile = "$env:TEMP\restore_$(Get-Date -Format 'yyyyMMdd_HHmmss').sql"
    $inputStream = [System.IO.File]::OpenRead($BackupFile)
    $gzipStream = New-Object System.IO.Compression.GZipStream($inputStream, [System.IO.Compression.CompressionMode]::Decompress)
    $outputStream = [System.IO.File]::Create($tempFile)
    $gzipStream.CopyTo($outputStream)
    $gzipStream.Close()
    $inputStream.Close()
    $outputStream.Close()
    
    # Restaurar backup
    Get-Content $tempFile -Raw | docker exec -i $CONTAINER_NAME psql -U $DB_USER -d $DB_NAME
    Remove-Item $tempFile -Force
} else {
    # Backup não comprimido
    Get-Content $BackupFile -Raw | docker exec -i $CONTAINER_NAME psql -U $DB_USER -d $DB_NAME
}

if ($LASTEXITCODE -eq 0) {
    Write-Success "Backup restaurado com sucesso!"
    Write-Warning "Recomenda-se reiniciar a aplicação para garantir sincronização."
} else {
    Write-Error "Erro ao restaurar backup!"
    exit 1
}

