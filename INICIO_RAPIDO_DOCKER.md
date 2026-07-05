# 🚀 Início Rápido - Docker Consolidado

## ✅ Tudo em um lugar só!

**Um único arquivo `docker-compose.yml` na raiz** controla:
- 🗄️ PostgreSQL (banco de dados)
- 🚀 Next.js (aplicação)
- 📦 Volumes persistentes
- 🔗 Rede isolada

## ⚡ Comandos Principais

### Iniciar tudo
```powershell
docker-compose up -d
```

### Ver status
```powershell
docker-compose ps
```

### Ver logs
```powershell
# Todos os serviços
docker-compose logs -f

# Apenas aplicação
docker-compose logs -f app

# Apenas banco
docker-compose logs -f postgres
```

### Parar tudo
```powershell
docker-compose down
```

### Parar e remover volumes (⚠️ apaga dados!)
```powershell
docker-compose down -v
```

## 📝 Primeira Vez

```powershell
# 1. Copiar configurações
Copy-Item .env.docker.example .env

# 2. Editar .env (opcional - valores padrão funcionam)
notepad .env

# 3. Iniciar tudo
docker-compose up -d

# 4. Aguardar ~2 minutos para build inicial

# 5. Acessar
# http://localhost:3000
```

## 💾 Backup/Restore

```powershell
# Backup
.\docker\backup.ps1

# Restore
.\docker\restore.ps1 .\backups\backup_gmw_ia_YYYYMMDD_HHMMSS.sql.gz
```

## 🔧 Rebuild após mudanças no código

```powershell
# Rebuild e restart apenas do app
docker-compose build app
docker-compose up -d app
```

## ✅ Verificar se está funcionando

```powershell
# Ver containers rodando
docker-compose ps

# Testar health check
curl http://localhost:3000/api/health

# Ver logs em tempo real
docker-compose logs -f
```

## 🆘 Problemas?

### Porta já em uso?
Edite `.env` e mude:
```
APP_PORT=3001
POSTGRES_PORT=5433
```

### Resetar tudo do zero?
```powershell
docker-compose down -v
docker-compose up -d
```

---

**Tudo consolidado em um único `docker-compose.yml`! 🎉**






