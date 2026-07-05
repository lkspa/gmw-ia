#!/bin/bash
# Script de restore do PostgreSQL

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

# Verificar se foi passado um arquivo de backup
if [ -z "$1" ]; then
    echo -e "${RED}Erro: Você deve especificar o arquivo de backup!${NC}"
    echo -e "${YELLOW}Uso: ./restore.sh <arquivo_backup.sql.gz>${NC}"
    echo -e "${YELLOW}Backups disponíveis:${NC}"
    ls -lh "$BACKUP_DIR"/backup_*.sql.gz 2>/dev/null || echo "Nenhum backup encontrado"
    exit 1
fi

BACKUP_FILE="$1"

# Verificar se o arquivo existe
if [ ! -f "$BACKUP_FILE" ]; then
    echo -e "${RED}Erro: Arquivo de backup não encontrado: $BACKUP_FILE${NC}"
    exit 1
fi

# Verificar se o container está rodando
if ! docker ps | grep -q "$CONTAINER_NAME"; then
    echo -e "${RED}Erro: Container $CONTAINER_NAME não está rodando!${NC}"
    exit 1
fi

# Confirmar restauração
echo -e "${RED}ATENÇÃO: Esta operação irá substituir TODOS os dados atuais!${NC}"
read -p "Tem certeza que deseja continuar? (digite 'sim' para confirmar): " confirmacao

if [ "$confirmacao" != "sim" ]; then
    echo -e "${YELLOW}Restauração cancelada.${NC}"
    exit 0
fi

echo -e "${YELLOW}Restaurando backup: $BACKUP_FILE${NC}"

# Restaurar backup
if [[ "$BACKUP_FILE" == *.gz ]]; then
    # Backup comprimido
    gunzip -c "$BACKUP_FILE" | docker exec -i "$CONTAINER_NAME" psql -U "$DB_USER" -d "$DB_NAME"
else
    # Backup não comprimido
    cat "$BACKUP_FILE" | docker exec -i "$CONTAINER_NAME" psql -U "$DB_USER" -d "$DB_NAME"
fi

if [ $? -eq 0 ]; then
    echo -e "${GREEN}Backup restaurado com sucesso!${NC}"
    echo -e "${YELLOW}Recomenda-se reiniciar a aplicação para garantir sincronização.${NC}"
else
    echo -e "${RED}Erro ao restaurar backup!${NC}"
    exit 1
fi






