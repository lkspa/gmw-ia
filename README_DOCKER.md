# 🐳 GMW Intranet - Docker Setup Completo

## ✅ Tudo consolidado em um único lugar!

**Um único `docker-compose.yml` na raiz** controla PostgreSQL + Next.js juntos.

### É possível colocar o sistema todo no Docker?
**SIM!** Tudo está configurado e pronto para uso em um único arquivo.

### Quando o Docker ligar, o sistema fica disponível?
**SIM!** Ao executar `docker-compose up -d`, todo o sistema sobe automaticamente:
- ✅ PostgreSQL inicia e fica pronto
- ✅ Next.js aplicação compila e sobe
- ✅ Health checks garantem que está funcionando
- ✅ Sistema disponível em http://localhost:3000
- ✅ **Tudo em um comando, tudo em um lugar!**

### Seria mais fácil para migrar de ambientes?
**SIM!** Migração em 3 passos:
1. Fazer backup: `.\docker\backup.ps1`
2. Copiar arquivos para novo servidor
3. Executar: `docker-compose up -d` e restaurar backup

### Seria mais seguro para backup?
**SIM!** Scripts automatizados:
- ✅ Backup diário programado (pode configurar cron/task scheduler)
- ✅ Backups comprimidos (economia de espaço)
- ✅ Limpeza automática de backups antigos (>7 dias)
- ✅ Restore simples e seguro

## 🚀 Início Rápido

### 1. Primeira vez

```powershell
# Copiar configurações
Copy-Item .env.docker.example .env

# Iniciar sistema
.\docker\start.ps1
```

### 2. Uso diário

```powershell
# Iniciar
docker-compose up -d

# Ver logs
docker-compose logs -f

# Parar
docker-compose down
```

### 3. Backup

```powershell
# Backup manual
.\docker\backup.ps1

# Restore
.\docker\restore.ps1 .\backups\backup_gmw_ia_20250101_120000.sql.gz
```

## 📁 Estrutura Consolidada

```
.
├── docker-compose.yml          # ⭐ ÚNICO ARQUIVO - Tudo aqui! (PostgreSQL + Next.js)
├── .env.docker.example         # Template de variáveis
├── .dockerignore               # Arquivos ignorados no build
├── DOCKER.md                   # Documentação completa
├── INICIO_RAPIDO_DOCKER.md     # Guia rápido de comandos
│
├── docker/
│   ├── start.ps1              # Script de inicialização (Windows)
│   ├── start.sh               # Script de inicialização (Linux/Mac)
│   ├── backup.ps1             # Backup PostgreSQL (Windows)
│   ├── backup.sh              # Backup PostgreSQL (Linux/Mac)
│   ├── restore.ps1            # Restore PostgreSQL (Windows)
│   └── restore.sh             # Restore PostgreSQL (Linux/Mac)
│
└── gmw_intranet/
    └── docker/
        └── Dockerfile         # Imagem da aplicação Next.js
```

**Importante:** Existe apenas um `docker-compose.yml` na raiz. Tudo roda junto!

## 🔧 Configuração

Edite `.env` para ajustar:
- Senhas do banco
- Portas
- Secrets do NextAuth

## 📖 Documentação Completa

Consulte `DOCKER.md` para:
- Troubleshooting
- Migração entre ambientes
- Segurança em produção
- Monitoramento

---

**Pronto para usar!** 🎉

