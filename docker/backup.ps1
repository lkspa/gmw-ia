# Script de backup do PostgreSQL (PowerShell para Windows)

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
$TIMESTAMP = Get-Date -Format "yyyyMMdd_HHmmss"
$BACKUP_FILE = "$BACKUP_DIR\backup_${DB_NAME}_${TIMESTAMP}.sql.gz"

Write-Warning "Iniciando backup do banco de dados..."

# Criar diretório de backup se não existir
if (!(Test-Path $BACKUP_DIR)) {
    New-Item -ItemType Directory -Path $BACKUP_DIR | Out-Null
}

# Verificar se o container está rodando
$containerRunning = docker ps --filter "name=$CONTAINER_NAME" --format "{{.Names}}"
if (!$containerRunning) {
    Write-Error "Erro: Container $CONTAINER_NAME não está rodando!"
    exit 1
}

# Criar backup
Write-Warning "Criando backup: $BACKUP_FILE"

# Usar docker exec para gerar backup comprimido diretamente no container
$tempFile = "$env:TEMP\backup_${TIMESTAMP}.sql"
docker exec $CONTAINER_NAME pg_dump -U $DB_USER -d $DB_NAME > $tempFile

if ($LASTEXITCODE -eq 0) {
    # Comprimir backup usando .NET GZipStream (mais eficiente que Compress-Archive)
    $inputBytes = [System.IO.File]::ReadAllBytes($tempFile)
    $outputStream = [System.IO.File]::Create($BACKUP_FILE)
    $gzipStream = New-Object System.IO.Compression.GZipStream($outputStream, [System.IO.Compression.CompressionLevel]::Optimal)
    $gzipStream.Write($inputBytes, 0, $inputBytes.Length)
    $gzipStream.Close()
    $outputStream.Close()
    Remove-Item $tempFile
    
    Write-Success "Backup criado com sucesso: $BACKUP_FILE"
    
    # Listar tamanho do arquivo
    $fileSize = (Get-Item $BACKUP_FILE).Length / 1MB
    Write-Success "Tamanho do backup: $([math]::Round($fileSize, 2)) MB"
    
    # Remover backups antigos (manter últimos 7 dias)
    Write-Warning "Removendo backups antigos (mais de 7 dias)..."
    Get-ChildItem -Path $BACKUP_DIR -Filter "backup_${DB_NAME}_*.sql.gz" | 
        Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-7) } | 
        Remove-Item -Force
    
    Write-Success "Backup concluído!"
} else {
    Write-Error "Erro ao criar backup!"
    exit 1
}

