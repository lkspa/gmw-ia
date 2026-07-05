#!/bin/bash
# Script de backup do PostgreSQL

set -e

# Cores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Configurações
BACKUP_DIR="./backups"
CONTAINER_NAME="gmw-postgres"
DB_NAME="${POSTGRES_DB:-gmw_ia}"
DB_USER="${POSTGRES_USER:-gmw_user}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="${BACKUP_DIR}/backup_${DB_NAME}_${TIMESTAMP}.sql.gz"

echo -e "${YELLOW}Iniciando backup do banco de dados...${NC}"

# Criar diretório de backup se não existir
mkdir -p "$BACKUP_DIR"

# Verificar se o container está rodando
if ! docker ps | grep -q "$CONTAINER_NAME"; then
    echo -e "${RED}Erro: Container $CONTAINER_NAME não está rodando!${NC}"
    exit 1
fi

# Criar backup
echo -e "${YELLOW}Criando backup: $BACKUP_FILE${NC}"
docker exec -t "$CONTAINER_NAME" pg_dump -U "$DB_USER" -d "$DB_NAME" | gzip > "$BACKUP_FILE"

if [ $? -eq 0 ]; then
    echo -e "${GREEN}Backup criado com sucesso: $BACKUP_FILE${NC}"
    
    # Listar tamanho do arquivo
    FILE_SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
    echo -e "${GREEN}Tamanho do backup: $FILE_SIZE${NC}"
    
    # Remover backups antigos (manter últimos 7 dias)
    echo -e "${YELLOW}Removendo backups antigos (mais de 7 dias)...${NC}"
    find "$BACKUP_DIR" -name "backup_${DB_NAME}_*.sql.gz" -type f -mtime +7 -delete
    
    echo -e "${GREEN}Backup concluído!${NC}"
else
    echo -e "${RED}Erro ao criar backup!${NC}"
    exit 1
fi






