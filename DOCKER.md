# 🐳 GMW Intranet - Guia Docker

Este guia explica como executar todo o sistema GMW Intranet usando Docker, facilitando migrações entre ambientes e backups seguros.

## 📋 Índice

- [Vantagens](#vantagens)
- [Pré-requisitos](#pré-requisitos)
- [Instalação Rápida](#instalação-rápida)
- [Configuração](#configuração)
- [Uso](#uso)
- [Backup e Restore](#backup-e-restore)
- [Migração entre Ambientes](#migração-entre-ambientes)
- [Troubleshooting](#troubleshooting)

## ✨ Vantagens

✅ **Início automático**: Ao iniciar o Docker, todo o sistema fica disponível  
✅ **Migração fácil**: Copie os arquivos e execute `docker-compose up` em qualquer máquina  
✅ **Backup seguro**: Scripts automatizados para backup do PostgreSQL  
✅ **Isolamento**: Cada ambiente roda independentemente  
✅ **Portabilidade**: Funciona igual em Windows, Linux e macOS  
✅ **Versionamento**: Controle de versão do ambiente completo  

## 📦 Pré-requisitos

- Docker Desktop instalado ([Windows](https://www.docker.com/products/docker-desktop/), [Mac](https://www.docker.com/products/docker-desktop/), [Linux](https://docs.docker.com/engine/install/))
- Docker Compose (geralmente vem com Docker Desktop)
- 4GB de RAM livre (recomendado)

## 🚀 Instalação Rápida

### 1. Configurar variáveis de ambiente

```bash
# Copiar arquivo de exemplo
cp .env.docker.example .env

# Editar .env com suas configurações (opcional, padrões funcionam)
```

### 2. Iniciar o sistema

**Windows (PowerShell):**
```powershell
.\docker\start.ps1
```

**Linux/Mac:**
```bash
chmod +x docker/start.sh
./docker/start.sh
```

**Ou manualmente:**
```bash
docker-compose up -d
```

### 3. Acessar a aplicação

Abra seu navegador em: **http://localhost:3000**

## ⚙️ Configuração

### Variáveis de Ambiente (.env)

```env
# PostgreSQL
POSTGRES_USER=gmw_user
POSTGRES_PASSWORD=gmw_secure_password_2025  # ⚠️ MUDE EM PRODUÇÃO!
POSTGRES_DB=gmw_ia
POSTGRES_PORT=5432

# Aplicação Next.js
APP_PORT=3000

# NextAuth
NEXTAUTH_URL=http://localhost:3000
NEXTAUTH_SECRET=change-this-secret-in-production
```

⚠️ **IMPORTANTE**: Em produção, altere todas as senhas e secrets!

## 📖 Uso

### Comandos Básicos

```bash
# Iniciar sistema
docker-compose up -d

# Ver logs
docker-compose logs -f

# Ver logs apenas do app
docker-compose logs -f app

# Parar sistema
docker-compose down

# Parar e remover volumes (⚠️ apaga dados!)
docker-compose down -v

# Reiniciar apenas o app
docker-compose restart app

# Rebuild da aplicação após mudanças
docker-compose build app
docker-compose up -d app
```

### Acessar Banco de Dados

```bash
# Via psql dentro do container
docker exec -it gmw-postgres psql -U gmw_user -d gmw_ia

# Via Prisma Studio
cd gmw_intranet
docker-compose exec app npx prisma studio
```

### Executar Migrations

```bash
cd gmw_intranet
docker-compose exec app npx prisma migrate deploy
# ou
docker-compose exec app npx prisma db push
```

## 💾 Backup e Restore

### Backup Automático

**Windows (PowerShell):**
```powershell
.\docker\backup.ps1
```

**Linux/Mac:**
```bash
chmod +x docker/backup.sh
./docker/backup.sh
```

Os backups são salvos em `./backups/` com nome:
```
backup_gmw_ia_YYYYMMDD_HHMMSS.sql.gz
```

⚠️ Backups com mais de 7 dias são automaticamente removidos.

### Restore

**Windows (PowerShell):**
```powershell
.\docker\restore.ps1 .\backups\backup_gmw_ia_20250101_120000.sql.gz
```

**Linux/Mac:**
```bash
./docker/restore.sh ./backups/backup_gmw_ia_20250101_120000.sql.gz
```

### Backup Manual

```bash
# Criar backup
docker exec gmw-postgres pg_dump -U gmw_user -d gmw_ia > backup.sql

# Restaurar backup
docker exec -i gmw-postgres psql -U gmw_user -d gmw_ia < backup.sql
```

## 🌍 Migração entre Ambientes

### De Desenvolvimento para Produção

1. **Fazer backup do banco:**
   ```bash
   ./docker/backup.sh
   ```

2. **Copiar arquivos necessários:**
   - `docker-compose.yml`
   - `.env` (ajustar valores para produção)
   - `backups/backup_*.sql.gz` (backup mais recente)
   - Todo o diretório `gmw_intranet/`

3. **No servidor de produção:**
   ```bash
   # Configurar .env
   cp .env.docker.example .env
   # Editar .env com valores de produção
   
   # Iniciar containers
   docker-compose up -d
   
   # Restaurar backup
   ./docker/restore.sh backups/backup_gmw_ia_YYYYMMDD_HHMMSS.sql.gz
   
   # Executar migrations pendentes
   cd gmw_intranet
   docker-compose exec app npx prisma migrate deploy
   ```

### Migração Completa (Incluindo Código)

```bash
# 1. Fazer backup completo
./docker/backup.sh

# 2. Compactar tudo
tar -czf gmw-intranet-backup.tar.gz \
  docker-compose.yml \
  .env \
  backups/ \
  gmw_intranet/

# 3. Transferir para novo servidor (via SCP, FTP, etc.)
scp gmw-intranet-backup.tar.gz usuario@novo-servidor:/caminho/

# 4. No novo servidor
tar -xzf gmw-intranet-backup.tar.gz
docker-compose up -d
./docker/restore.sh backups/backup_mais_recente.sql.gz
```

## 🔧 Troubleshooting

### Container não inicia

```bash
# Ver logs detalhados
docker-compose logs app
docker-compose logs postgres

# Verificar se portas estão disponíveis
netstat -an | grep 3000  # Windows
lsof -i :3000            # Mac/Linux
```

### Banco de dados não conecta

```bash
# Verificar se PostgreSQL está rodando
docker ps | grep postgres

# Verificar logs do PostgreSQL
docker-compose logs postgres

# Testar conexão
docker exec -it gmw-postgres psql -U gmw_user -d gmw_ia -c "SELECT version();"
```

### Aplicação retorna erro 500

```bash
# Ver logs da aplicação
docker-compose logs -f app

# Verificar variáveis de ambiente
docker-compose exec app env | grep DATABASE_URL

# Rebuild da aplicação
docker-compose build app
docker-compose up -d app
```

### Limpar tudo e começar do zero

⚠️ **ATENÇÃO**: Isso apaga todos os dados!

```bash
# Parar e remover tudo
docker-compose down -v

# Remover imagens
docker rmi gmw-ia-app

# Limpar volumes órfãos
docker volume prune

# Recriar
docker-compose up -d
cd gmw_intranet
docker-compose exec app npx prisma db push
docker-compose exec app npx prisma db seed
```

### Porta já está em uso

Edite o arquivo `.env` e altere as portas:
```env
APP_PORT=3001
POSTGRES_PORT=5433
```

Depois:
```bash
docker-compose down
docker-compose up -d
```

## 📊 Monitoramento

### Verificar status dos containers

```bash
docker-compose ps
```

### Ver uso de recursos

```bash
docker stats
```

### Healthcheck

Os containers têm healthcheck configurado. Verificar status:

```bash
docker inspect gmw-postgres | grep -A 10 Health
docker inspect gmw-app | grep -A 10 Health
```

## 🔒 Segurança em Produção

1. **Altere todas as senhas** no arquivo `.env`
2. **Use secrets fortes** para `NEXTAUTH_SECRET`
3. **Configure firewall** para limitar acesso às portas
4. **Use HTTPS** com reverse proxy (Nginx, Traefik)
5. **Backups automáticos** em horários regulares
6. **Monitore logs** regularmente

## 📞 Suporte

Para problemas ou dúvidas:
1. Verifique os logs: `docker-compose logs -f`
2. Consulte a seção [Troubleshooting](#troubleshooting)
3. Verifique a documentação do Docker: https://docs.docker.com/

---

**Última atualização**: Janeiro 2025






