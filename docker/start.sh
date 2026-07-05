#!/bin/bash
# Script para iniciar o sistema completo

set -e

echo "🚀 Iniciando GMW Intranet..."

# Verificar se Docker está instalado
if ! command -v docker &> /dev/null; then
    echo "❌ Docker não está instalado. Por favor, instale o Docker primeiro."
    exit 1
fi

if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo "❌ Docker Compose não está instalado. Por favor, instale o Docker Compose primeiro."
    exit 1
fi

# Verificar se existe arquivo .env
if [ ! -f .env ]; then
    echo "⚠️  Arquivo .env não encontrado. Criando a partir de .env.docker.example..."
    cp .env.docker.example .env
    echo "⚠️  Por favor, edite o arquivo .env e ajuste as configurações antes de continuar."
    read -p "Pressione Enter para continuar após editar o .env..."
fi

# Criar diretório de backups
mkdir -p backups

# Subir os containers
echo "📦 Subindo containers..."
docker-compose up -d

# Aguardar PostgreSQL estar pronto
echo "⏳ Aguardando PostgreSQL estar pronto..."
sleep 5

# Aguardar app iniciar antes de migrations
echo "⏳ Aguardando aplicação iniciar..."
sleep 10

# Executar migrations
echo "🔄 Executando migrations do Prisma..."
docker-compose exec -T app npx prisma migrate deploy || docker-compose exec -T app npx prisma db push

echo "✅ Sistema iniciado com sucesso!"
echo ""
echo "📝 Próximos passos:"
echo "   - Acesse: http://localhost:3000"
echo "   - Para ver os logs: docker-compose logs -f"
echo "   - Para parar: docker-compose down"

