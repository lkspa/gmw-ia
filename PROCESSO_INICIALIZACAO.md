# 🔄 Processo de Inicialização - GMW Intranet Docker

Este documento explica detalhadamente como funciona a inicialização do sistema quando você executa `docker-compose up -d`.

## 📋 Visão Geral

Quando você executa o comando, o Docker Compose orquestra a inicialização de **2 serviços** em ordem específica:

1. **PostgreSQL** (banco de dados) - inicia primeiro
2. **Next.js App** (aplicação) - aguarda PostgreSQL estar pronto

---

## 🚀 Fluxo Completo de Inicialização

### **Fase 1: Preparação (Instantâneo)**

Quando você executa `docker-compose up -d`:

```
1. Docker lê docker-compose.yml
2. Verifica se imagens/containers já existem
3. Cria rede isolada "gmw-network"
4. Cria volume persistente "postgres_data" (se não existir)
5. Verifica variáveis do arquivo .env
```

### **Fase 2: PostgreSQL (10-30 segundos)**

```
┌─────────────────────────────────────────┐
│ 1. Pull imagem postgres:15-alpine       │
│    (se não estiver no cache)           │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│ 2. Criar container "gmw-postgres"      │
│    - Conecta ao volume postgres_data   │
│    - Configura variáveis de ambiente   │
│    - Expõe porta 5432                  │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│ 3. Iniciar processo PostgreSQL          │
│    - Inicializa banco se for primeira   │
│      vez (cria gmw_ia, usuário, etc)   │
│    - Ou conecta a dados existentes     │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│ 4. Health Check (a cada 10s)            │
│    - Executa: pg_isready                │
│    - Aguarda resposta "ready"            │
│    - Após 5 sucessos → marca como OK    │
└─────────────────────────────────────────┘
```

**Resultado:** PostgreSQL pronto e aceitando conexões.

### **Fase 3: Build da Aplicação Next.js (1-3 minutos na primeira vez)**

**IMPORTANTE:** Esta fase só acontece na **primeira vez** ou quando você faz rebuild.

```
┌─────────────────────────────────────────┐
│ 1. Ler Dockerfile                       │
│    - Identifica 2 stages (builder +     │
│      runner)                            │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│ STAGE 1: BUILDER                        │
│ ├─ Copiar package.json                  │
│ ├─ Copiar prisma/                       │
│ ├─ npm ci (instalar deps)               │
│ ├─ npx prisma generate                  │
│ ├─ Copiar código fonte                  │
│ └─ npm run build (compilar Next.js)     │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│ STAGE 2: RUNNER (imagem final)          │
│ ├─ Copiar arquivos compilados (.next)   │
│ ├─ Copiar node_modules                  │
│ ├─ Copiar prisma/                        │
│ ├─ Configurar usuário não-root          │
│ └─ Definir CMD ["npm", "start"]         │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│ 2. Criar imagem final                   │
│    - Tag: gmw-ia-app (ou automático)     │
└─────────────────────────────────────────┘
```

**Nota:** Nas próximas vezes (sem rebuild), usa a imagem já construída (instantâneo).

### **Fase 4: Início do Container App (aguarda PostgreSQL)**

```
┌─────────────────────────────────────────┐
│ 1. Verificar dependência                │
│    - depends_on: postgres (healthy)     │
│    - ⏸️ AGUARDA PostgreSQL estar OK      │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│ 2. Criar container "gmw-app"             │
│    - Conecta à rede gmw-network         │
│    - Expõe porta 3000                   │
│    - Injeta variáveis de ambiente       │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┘
│ 3. Executar CMD ["npm", "start"]         │
│    - Next.js inicia servidor            │
│    - Carrega rotas e componentes         │
│    - Prisma conecta ao PostgreSQL       │
│      (via DATABASE_URL)                  │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│ 4. Health Check (após 40s)              │
│    - GET http://localhost:3000/         │
│      api/health                          │
│    - Verifica conexão com banco         │
│    - Após 3 sucessos → marca como OK    │
└─────────────────────────────────────────┘
```

**Resultado:** Aplicação pronta em http://localhost:3000

---

## ⏱️ Tempos Estimados

### Primeira Inicialização (com build)
```
PostgreSQL:        ~15 segundos
Build App:         ~2-3 minutos
Start App:         ~30 segundos
────────────────────────────────
TOTAL:             ~3-4 minutos
```

### Inicializações Seguintes (sem rebuild)
```
PostgreSQL:        ~10 segundos
Start App:         ~20 segundos
────────────────────────────────
TOTAL:             ~30 segundos
```

### Se containers já estiverem rodando
```
TOTAL:             ~1 segundo (já estão up)
```

---

## 🔍 Como Verificar o Progresso

### Ver logs em tempo real
```powershell
docker-compose logs -f
```

### Ver apenas PostgreSQL
```powershell
docker-compose logs -f postgres
```

### Ver apenas App
```powershell
docker-compose logs -f app
```

### Ver status dos containers
```powershell
docker-compose ps
```

**Exemplo de output:**
```
NAME           STATUS                    PORTS
gmw-postgres   Up 15 seconds (healthy)   0.0.0.0:5432->5432/tcp
gmw-app        Up 10 seconds (starting)   0.0.0.0:3000->3000/tcp
```

**Status possíveis:**
- `Up` - Container rodando
- `healthy` - Health check passou
- `starting` - Health check ainda em progresso
- `unhealthy` - Health check falhou

---

## 🔄 Dependências e Ordem

```
docker-compose up -d
        ↓
    [Cria Rede]
    [Cria Volumes]
        ↓
    ┌─────────────────┐
    │  PostgreSQL     │ ← Inicia primeiro (sem dependências)
    │  (10-30s)       │
    └────────┬─────────┘
             │
             │ depends_on: service_healthy
             ↓
    ┌─────────────────┐
    │  Next.js App    │ ← Aguarda PostgreSQL estar healthy
    │  (20-30s)       │
    └─────────────────┘
        ↓
    Sistema Pronto!
```

---

## 🛑 O que acontece se algo falhar?

### PostgreSQL não inicia
```
❌ Container para imediatamente
❌ App não inicia (aguardando PostgreSQL)
✅ Logs mostram erro específico
```

### Build da App falha
```
❌ Imagem não é criada
❌ Container não inicia
✅ Logs mostram erro de compilação
```

### Health Check falha
```
⚠️ Container continua rodando
⚠️ Mas marcado como "unhealthy"
⚠️ Docker tenta reiniciar (restart: unless-stopped)
```

---

## 🔧 Comandos Úteis Durante Inicialização

### Forçar rebuild da aplicação
```powershell
docker-compose build app
docker-compose up -d app
```

### Verificar health checks
```powershell
docker inspect gmw-postgres | grep -A 10 Health
docker inspect gmw-app | grep -A 10 Health
```

### Reiniciar apenas um serviço
```powershell
docker-compose restart postgres  # ou app
```

### Parar tudo
```powershell
docker-compose down
```

---

## ✅ Como Saber que Está Pronto?

### 1. Verificar status
```powershell
docker-compose ps
```
Ambos devem mostrar `Up` e `healthy`.

### 2. Testar endpoint
```powershell
curl http://localhost:3000/api/health
```
Deve retornar: `{"status":"ok","database":"connected"}`

### 3. Acessar no navegador
```
http://localhost:3000
```
Deve carregar a página de login.

---

## 🎯 Resumo Rápido

```
Você executa: docker-compose up -d
        ↓
1. PostgreSQL sobe (~15s)
        ↓
2. Health check PostgreSQL OK
        ↓
3. App inicia build (se necessário)
        ↓
4. App inicia servidor (~20s)
        ↓
5. Health check App OK
        ↓
✅ Sistema disponível em http://localhost:3000
```

**Tempo total:** ~30s a 4min (dependendo se é primeira vez)

---

**Dica:** Use `docker-compose logs -f` para acompanhar tudo em tempo real! 🚀






