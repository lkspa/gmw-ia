# GMW-IA / GMW Intranet — Documentação Completa do Projeto

> Sistema interno da **GMW IT Consultoria** para gestão operacional, comercial e financeira.  
> Gerado em: julho/2026

---

## Índice

1. [Visão geral e objetivos](#1-visão-geral-e-objetivos)
2. [Estrutura de pastas do repositório](#2-estrutura-de-pastas-do-repositório)
3. [Como os módulos se relacionam](#3-como-os-módulos-se-relacionam)
4. [Funcionalidades](#4-funcionalidades)
5. [Arquitetura técnica](#5-arquitetura-técnica)
6. [Docker e infraestrutura](#6-docker-e-infraestrutura)
7. [Banco de dados](#7-banco-de-dados)
8. [APIs REST](#8-apis-rest)
9. [Camadas de segurança](#9-camadas-de-segurança)
10. [Fluxos principais](#10-fluxos-principais)
11. [Pontos de atenção](#11-pontos-de-atenção)
12. [Como executar localmente](#12-como-executar-localmente)

---

## 1. Visão geral e objetivos

### O que é

O **GMW-IA** é uma intranet full-stack que centraliza clientes, projetos, equipe, horas, despesas e pipeline comercial em uma única plataforma web, com visão operacional e executiva para diferentes perfis.

### Objetivos de negócio

| Objetivo | Como o sistema atende |
|----------|----------------------|
| Controlar rentabilidade | Receita, custo de pessoas, despesas, impostos e lucro por projeto e consolidado (Dashboard CEO) |
| Apontar e aprovar horas | Lançamentos com workflow `RASCUNHO → SUBMETIDO → APROVADO/REPROVADO` |
| Gerir alocações | Percentual de cada funcionário por cliente/projeto, com custo/hora derivado (CLT/PJ/Flex) |
| Comercializar leads | Pipeline Kanban com reuniões, eventos e transcrição por IA |
| Governança interna | Papéis (Admin/Gestor/Funcionário), auditoria, bloqueios e notícias internas |

### Público-alvo interno

| Papel | Responsabilidades no sistema |
|-------|------------------------------|
| **ADMIN** | Configuração, fechamentos, despesas, usuários, bloqueios, notícias |
| **GESTOR** | Clientes, projetos, aprovações, dashboards, gestão de equipe |
| **FUNCIONARIO** | Lançamento de horas e visão limitada aos próprios dados |

### Stack principal

Next.js 14 · React 18 · TypeScript · Prisma 5 · PostgreSQL 15 · Tailwind CSS · OpenAI API · Docker

---

## 2. Estrutura de pastas do repositório

```
Gmw-ia/                                    # Raiz do repositório
│
├── docker-compose.yml                       # Orquestração: PostgreSQL + Next.js (produção)
├── docker-compose.dev.yml                   # Override para hot-reload em desenvolvimento
├── docker/                                  # Scripts operacionais (Windows + Linux)
│   ├── start.ps1 / start.sh                 # Inicialização do ambiente
│   ├── backup.ps1 / backup.sh               # Backup do PostgreSQL
│   └── restore.ps1 / restore.sh             # Restauração de backup
│
├── backups/                                 # Volume montado para dumps SQL
│
├── gmw_intranet/                            # ★ Aplicação principal (Next.js)
│   │
│   ├── docker/
│   │   ├── Dockerfile                       # Build multi-stage (Node 18 Alpine)
│   │   ├── env.local.example                # Template de variáveis locais
│   │   ├── env.example                      # Template geral
│   │   └── env.production.example           # Template de produção
│   │
│   ├── docs/                                # Documentação interna do app
│   │   ├── README.md
│   │   ├── INSTALACAO_RAPIDA.md
│   │   ├── DOCKER_SETUP.md
│   │   └── FUNCIONALIDADE_TRANSCRICAO_IA.md
│   │
│   ├── prisma/
│   │   ├── schema.prisma                    # Schema do banco (21 modelos)
│   │   ├── seed.ts                          # Dados iniciais (15 clientes, 62 usuários)
│   │   └── migrations/                      # Migrações SQL
│   │
│   ├── public/                              # Assets estáticos
│   │
│   ├── scripts/                             # Scripts auxiliares de build/deploy
│   │
│   ├── tests/                               # Testes (Vitest)
│   │
│   └── src/                                 # ★ Código-fonte da aplicação
│       │
│       ├── middleware.ts                    # Headers de segurança (páginas, não API)
│       │
│       ├── app/                             # Next.js App Router (páginas + API)
│       │   ├── page.tsx                     # Landing page
│       │   ├── login/                       # Tela de login
│       │   ├── dashboard/                   # Dashboards (geral, CEO, por projeto)
│       │   ├── dashboard-executivo/         # Visão executiva
│       │   ├── leads/                       # CRM / pipeline comercial
│       │   ├── admin/leads/                 # Kanban de leads (admin)
│       │   ├── cliente/                     # Listagem e detalhe de clientes
│       │   ├── projeto/                     # Listagem e detalhe de projetos
│       │   ├── funcionario/                 # Gestão de funcionários
│       │   ├── funcionario-home/            # Home do funcionário
│       │   ├── lancamento-horas/            # Apontamento de horas
│       │   ├── gestor-clientes/             # Visão do gestor por clientes
│       │   ├── gestor-projetos/             # Visão do gestor por projetos
│       │   ├── arvore-clientes/             # Árvore hierárquica de clientes
│       │   ├── administrativo/              # Módulo admin (despesas, horas, bloqueios, etc.)
│       │   ├── cadastro/                    # Formulários de cadastro
│       │   ├── noticias/                    # Notícias internas
│       │   ├── historico/                   # Histórico de alterações
│       │   ├── timeline-atividades/         # Timeline de atividades
│       │   └── api/                         # ★ ~76 endpoints REST (ver seção 8)
│       │
│       ├── components/                      # Componentes React reutilizáveis
│       │   ├── Layout.tsx                   # Layout principal com sidebar
│       │   ├── ProtectedRoute.tsx           # Guard de rota por autenticação
│       │   ├── AccessControl.tsx            # Guard por papel (role)
│       │   ├── ui/                          # Design system (Card, Sidebar, Toast, Skeleton…)
│       │   ├── modals/                      # Modais de cadastro/edição
│       │   ├── clientes/                    # KPIs, timeline, tabela financeira
│       │   ├── kanban/                      # Board Kanban de leads
│       │   ├── leads/                       # Abas e componentes de leads
│       │   ├── lead/                        # Follow-up, relógio de leads
│       │   └── onboarding/                  # Tour guiado para novos usuários
│       │
│       ├── contexts/
│       │   └── UserContext.tsx              # Contexto global do usuário logado
│       │
│       ├── hooks/                           # React hooks customizados (React Query)
│       │   ├── useApiQuery.ts               # Hook genérico de API
│       │   ├── useClientes.ts
│       │   ├── useProjetos.ts
│       │   ├── useFuncionarios.ts
│       │   ├── useLancamentos.ts
│       │   ├── useDashboard.ts
│       │   ├── useAudit.ts
│       │   ├── useBloqueioLancamento.ts
│       │   └── useClientIP.ts
│       │
│       ├── lib/                             # Bibliotecas e utilitários compartilhados
│       │   ├── api.ts                       # Cliente HTTP oficial (fetch wrapper)
│       │   ├── auth.ts                      # JWT, cookies, requireAuth, requireRole
│       │   ├── auth-config.ts               # NextAuth (legado, usado em meetings)
│       │   ├── admin-auth.ts                # requireAdmin, withAdminAuth
│       │   ├── middleware.ts                # Compositor: rate limit + CORS + CSRF + auth
│       │   ├── middleware/csrf.ts           # Wrapper CSRF para rotas
│       │   ├── prisma.ts                    # Singleton PrismaClient
│       │   ├── db.ts                        # Segundo singleton (NextAuth/meetings)
│       │   ├── validations.ts               # Schemas Zod (login, cliente, projeto…)
│       │   ├── rbac.ts                      # Permissões granulares de leads
│       │   ├── csrf.ts                      # Geração/validação de tokens CSRF
│       │   ├── ratelimit.ts                 # Rate limiting in-memory por IP
│       │   ├── cors.ts                      # CORS wrapper
│       │   ├── openai.ts                    # Cliente OpenAI
│       │   ├── meeting-summary.ts           # Processamento de resumo de reuniões
│       │   ├── lead-events.ts               # Eventos de leads
│       │   ├── audit.ts                     # Mock de audit (frontend/localStorage)
│       │   ├── http.ts                      # Helpers ok() / fail()
│       │   ├── logger.ts                    # Logs condicionais
│       │   ├── ipUtils.ts                   # IP e user-agent
│       │   ├── utils.ts                     # Utilitários gerais
│       │   ├── error-messages.ts            # Mensagens de erro padronizadas
│       │   ├── leads/                       # Tipos e alertas de leads
│       │   └── services/
│       │       └── historicoService.ts      # Serviço de histórico (lib)
│       │
│       ├── server/                          # Lógica de negócio server-side
│       │   ├── middleware/
│       │   │   └── authz.ts                 # Autorização por escopo (cliente/projeto)
│       │   └── services/                    # ★ Regras de negócio complexas
│       │       ├── custos.ts                # Cálculo de custo/hora CLT/PJ/Flex
│       │       ├── clienteFinance.ts        # Financeiro por cliente
│       │       ├── clienteTimeline.ts       # Timeline de cliente
│       │       ├── projetoDetalhe.ts        # Detalhe e KPIs de projeto
│       │       ├── despesa.ts               # CRUD e regras de despesas
│       │       ├── distribuicaoDespesas.ts  # Distribuição de despesas admin
│       │       ├── fechamento.ts            # Fechamentos mensais
│       │       ├── congelamento.ts          # Congelamento de períodos
│       │       ├── lancamentoHoraAdmin.ts   # Administração de horas
│       │       ├── noticia.ts               # Notícias internas
│       │       ├── adminSettings.ts         # Configurações do sistema
│       │       ├── audit.ts                 # Persistência de audit log
│       │       └── vigencia.ts              # Parâmetros de custo vigentes
│       │
│       ├── types/
│       │   └── auth.ts                      # Role, Scope, SessionUser
│       │
│       └── data/                            # Dados estáticos/mock (se houver)
│
├── DOCKER.md                                # Documentação Docker detalhada
├── README_DOCKER.md                         # Guia rápido Docker
├── INICIO_RAPIDO_DOCKER.md                  # Comandos rápidos
├── PROCESSO_INICIALIZACAO.md                # Fluxo de inicialização
└── RELATORIO_*.md                           # Relatórios de QA, segurança, UX, etc.
```

---

## 3. Como os módulos se relacionam

### 3.1 Visão em camadas

```mermaid
flowchart TB
    subgraph UI["Camada de Apresentação"]
        PAGES["app/*/page.tsx<br/>33 páginas"]
        COMP["components/<br/>modals, ui, clientes, kanban"]
        HOOKS["hooks/<br/>useClientes, useProjetos…"]
        CTX["contexts/UserContext"]
    end

    subgraph API["Camada de API (Next.js Route Handlers)"]
        ROUTES["app/api/**/route.ts<br/>~76 endpoints"]
        MW["lib/middleware.ts<br/>rate limit · CORS · CSRF · auth"]
        AUTHZ["server/middleware/authz.ts<br/>escopo por cliente/projeto"]
    end

    subgraph BIZ["Camada de Negócio"]
        SVC["server/services/<br/>custos, fechamento, finance…"]
        VAL["lib/validations.ts<br/>Zod schemas"]
        RBAC["lib/rbac.ts<br/>permissões de leads"]
    end

    subgraph DATA["Camada de Dados"]
        PRISMA["lib/prisma.ts"]
        PG[("PostgreSQL 15")]
    end

    subgraph EXT["Serviços Externos"]
        OAI["OpenAI API<br/>transcrição e resumo"]
    end

    PAGES --> COMP
    PAGES --> HOOKS
    HOOKS --> CTX
    HOOKS -->|"lib/api.ts"| ROUTES
    ROUTES --> MW
    MW --> AUTHZ
    AUTHZ --> VAL
    ROUTES --> SVC
    ROUTES --> RBAC
    SVC --> PRISMA
    ROUTES --> PRISMA
    PRISMA --> PG
    ROUTES --> OAI
```

### 3.2 Mapa: Página → API → Serviço → Modelo

| Módulo | Página(s) | API(s) principal(is) | Serviço(s) | Modelo(s) Prisma |
|--------|-----------|---------------------|------------|------------------|
| **Login** | `app/login/` | `/api/auth/login`, `/api/auth/me` | — | `User` |
| **Dashboard CEO** | `app/dashboard/ceo/` | `/api/dashboard/ceo` | `custos`, `clienteFinance` | `Lancamento`, `Despesa`, `Projeto` |
| **Dashboard geral** | `app/dashboard/` | `/api/dashboard`, `/api/dashboard/stats` | — | vários |
| **Leads / Kanban** | `app/leads/`, `app/admin/leads/` | `/api/leads/*`, `/api/meetings/*` | — | `Lead`, `LeadEvent`, `Meeting` |
| **Transcrição IA** | modal em leads | `/api/process-transcription`, `/api/meetings/[id]/summarize` | `openai`, `meeting-summary` | `MeetingSummary` |
| **Clientes** | `app/cliente/`, `app/arvore-clientes/` | `/api/clientes/*` | `clienteFinance`, `clienteTimeline` | `Cliente`, `GestorCliente` |
| **Projetos** | `app/projeto/`, `app/gestor-projetos/` | `/api/projetos/*` | `projetoDetalhe` | `Projeto`, `Alocacao` |
| **Funcionários** | `app/funcionario/` | `/api/funcionarios/*` | `custos`, `vigencia` | `User`, `ContratoFunc`, `FuncionarioRate` |
| **Lançamento horas** | `app/lancamento-horas/` | `/api/lancamentos/*`, `/api/lancamento-horas/*` | `lancamentoHoraAdmin` | `Lancamento` |
| **Despesas** | `app/administrativo/despesas/` | `/api/despesas/*` | `despesa`, `distribuicaoDespesas` | `Despesa`, `CategoriaDespesa` |
| **Fechamentos** | administrativo | `/api/fechamentos/*` | `fechamento`, `congelamento` | vários |
| **Alocações** | modais / gestor | `/api/alocacoes/*`, `/api/projetos/[id]/alocacoes` | — | `Alocacao`, `FuncionarioAlocacao` |
| **Notícias** | `app/noticias/` | `/api/noticias/*` | `noticia` | `Noticia` |
| **Bloqueios** | `app/administrativo/bloqueios/` | `/api/admin/desbloqueio` | — | `Bloqueio` |
| **Auditoria** | `app/historico/` | `/api/audit`, `/api/historico` | `audit`, `historicoService` | `AuditLog` |
| **Configurações** | `app/administrativo/configuracoes/` | `/api/admin/settings`, `/api/parametros-custos/*` | `adminSettings`, `vigencia` | `ParametrosCustos` |

### 3.3 Relacionamento entre domínios de negócio

```mermaid
erDiagram
    User ||--o{ Lancamento : "aponta horas"
    User ||--o{ Alocacao : "alocado em"
    User ||--o{ GestorCliente : "gerencia"
    User ||--o{ Lead : "cria"
    User ||--o{ Bloqueio : "pode ser bloqueado"
    User ||--o{ AuditLog : "gera log"

    Cliente ||--o{ Projeto : "possui"
    Cliente ||--o{ Despesa : "tem despesas"
    Cliente ||--o{ GestorCliente : "tem gestores"

    Projeto ||--o{ Lancamento : "recebe horas"
    Projeto ||--o{ Despesa : "recebe despesas"
    Projeto ||--o{ Alocacao : "tem alocações"

    Lead ||--o{ LeadEvent : "histórico"
    Lead ||--o{ Meeting : "reuniões"
    Lead ||--o{ LeadParticipant : "participantes"
    Meeting ||--o| MeetingSummary : "resumo IA"

    User {
        string role "ADMIN|GESTOR|FUNCIONARIO"
        string orgRole "ADMIN|MANAGER|USER"
        float valorHora
        string passwordHash
    }

    Lancamento {
        float horas
        float valorHora
        string status "RASCUNHO|APROVADO..."
    }

    Projeto {
        string tipoPreco "TM|FIXO"
        float horasOrcadas
    }
```

### 3.4 Fluxo de uma requisição típica (ex.: lançar horas)

```
[Funcionário]
    │
    ▼
app/lancamento-horas/page.tsx
    │  usa useLancamentos() hook
    ▼
hooks/useLancamentos.ts
    │  chama lib/api.ts → POST /api/lancamentos
    ▼
app/api/lancamentos/route.ts
    │  withAuthz() → verifica JWT + escopo
    │  validateData(lancamentoSchema) → Zod
    ▼
prisma.lancamento.create()
    │  persiste no PostgreSQL
    ▼
AuditLog (opcional via /api/audit)
```

### 3.5 Fluxo de autenticação

```
app/login/page.tsx
    │  POST { email, password }
    ▼
/api/auth/login  [withPublicSecurity + rate limit]
    │  bcrypt.compare(password, user.passwordHash)
    │  generateAccessToken + generateRefreshToken
    ▼
Cookies HTTP-only: access_token, refresh_token
    │
    ▼
UserContext carrega /api/auth/me
    │
    ▼
ProtectedRoute + AccessControl liberam páginas por role
```

### 3.6 Papel de cada pasta `src/`

| Pasta | Responsabilidade | Depende de |
|-------|-----------------|------------|
| `app/` | Rotas, páginas e handlers HTTP | `lib/`, `server/`, `components/` |
| `components/` | UI reutilizável, sem lógica de negócio pesada | `hooks/`, `contexts/`, `lib/api.ts` |
| `hooks/` | Estado remoto com React Query, cache e refetch | `lib/api.ts` |
| `contexts/` | Estado global de sessão do usuário | `/api/auth/me` |
| `lib/` | Infraestrutura transversal (auth, HTTP, validação, Prisma) | env vars, Prisma |
| `server/services/` | Regras de negócio complexas (cálculos financeiros) | `lib/prisma.ts` |
| `server/middleware/` | Autorização por escopo de dados | `lib/auth.ts` |
| `types/` | Tipos TypeScript compartilhados | — |
| `prisma/` | Schema, migrations, seed | PostgreSQL |

---

## 4. Funcionalidades

### Comercial / CRM
- Leads em Kanban (`NOVO` → `QUALIFICACAO` → … → `GANHO`/`PERDIDO`)
- Participantes por lead (OWNER / EDITOR / VIEWER)
- Eventos de interação (notas, mudanças de status, arquivos)
- Reuniões com transcrição e resumo via OpenAI
- Upload de transcrições do Microsoft Teams

### Clientes e projetos
- Cadastro com gestores responsáveis
- Projetos TM (time & material) ou FIXO
- Árvore de clientes, timeline, exportação e visão financeira
- Alocações de equipe por percentual

### RH e custos
- Funcionários CLT / PJ / Flex
- Parâmetros de custo (INSS, FGTS, 13º, férias, benefícios, overhead)
- Histórico de custo/hora por vigência
- Calculadora de valor hora na UI

### Operacional / financeiro
- Lançamento de horas (individual e em lote via Excel)
- Despesas por cliente/projeto com aprovação em lote
- Fechamentos mensais com análise de impacto
- Centros de custo e parâmetros vigentes

### Dashboards e comunicação
- Dashboard geral, CEO e executivo
- KPIs: receita, despesas, impostos (16,5%), lucro, margem por projeto
- Notícias internas (rascunho/publicado)
- Timeline de atividades e histórico

---

## 5. Arquitetura técnica

```
┌─────────────────────────────────────────────────────────┐
│  Frontend (Next.js 14 App Router + React + Tailwind)    │
│  ~33 páginas · React Query · Zod · @dnd-kit (Kanban)    │
└──────────────────────────┬──────────────────────────────┘
                           │ fetch /api/*
┌──────────────────────────▼──────────────────────────────┐
│  Backend (Next.js API Routes — ~76 endpoints)             │
│  Middleware: auth · CSRF · rate limit · CORS · RBAC       │
└──────────────────────────┬──────────────────────────────┘
                           │ Prisma ORM
┌──────────────────────────▼──────────────────────────────┐
│  PostgreSQL 15                                          │
└─────────────────────────────────────────────────────────┘
                           │
                    OpenAI API (transcrição/resumo)
```

---

## 6. Docker e infraestrutura

### Serviços (`docker-compose.yml`)

| Serviço | Imagem | Porta padrão | Função |
|---------|--------|--------------|--------|
| `postgres` | `postgres:15-alpine` | 5432 | Banco `gmw_ia` |
| `app` | build multi-stage | 3000 | Next.js produção |

### Recursos
- Health checks: PostgreSQL (`pg_isready`) e app (`/api/health`)
- Volume persistente: `postgres_data`
- Backups: pasta `./backups` montada no container
- Rede isolada: `gmw-network`
- Dockerfile multi-stage com usuário não-root (`nextjs`)
- Dev com hot-reload: `docker-compose.dev.yml`

### Variáveis principais

```env
DATABASE_URL=postgresql://gmw_user:...@postgres:5432/gmw_ia
NEXTAUTH_URL=http://localhost:3000
NEXTAUTH_SECRET=...
OPENAI_API_KEY=...
POSTGRES_PORT=5432
APP_PORT=3000
JWT_SECRET=...
ALLOWED_ORIGINS=http://localhost:3000
RATE_LIMIT_POINTS=100
RATE_LIMIT_WINDOW=60
```

### Comandos úteis

```powershell
# Subir tudo (produção)
docker-compose up -d

# Apenas banco (dev local)
$env:POSTGRES_PORT="5434"; docker-compose up postgres -d

# Dev com hot-reload
docker-compose -f docker-compose.yml -f docker-compose.dev.yml up

# Backup
.\docker\backup.ps1

# Logs
docker-compose logs -f app
```

---

## 7. Banco de dados

### Provider
PostgreSQL 15 via Prisma ORM.

### Modelos (21 entidades)

| Domínio | Modelos |
|---------|---------|
| Usuários | `User`, `ContratoFunc`, `FuncionarioRate`, `ParametrosCustos`, `Funcionario` (legado) |
| Comercial | `Lead`, `LeadParticipant`, `LeadEvent`, `Meeting`, `MeetingSummary`, `Attachment` |
| Operação | `Cliente`, `Projeto`, `Alocacao`, `FuncionarioAlocacao`, `Lancamento` |
| Financeiro | `Despesa`, `CategoriaDespesa` |
| Governança | `AuditLog`, `Bloqueio`, `Noticia`, `GestorCliente` |

### Campos importantes

**User**
- `role`: ADMIN | GESTOR | FUNCIONARIO (usado no JWT e authz)
- `orgRole`: ADMIN | MANAGER | USER (usado em leads/NextAuth)
- `passwordHash`: bcrypt
- `valorHora`, `tipoContrato`, `ehGestor`

**Lancamento**
- `horas`, `valorHora`, `valorTotal`
- `status`: RASCUNHO | SUBMETIDO | APROVADO | REPROVADO

**Projeto**
- `tipoPreco`: TM | FIXO
- `horasOrcadas`, `precoHora`, `toleranciaPercentual`

### Comandos

```bash
cd gmw_intranet
npx prisma migrate deploy    # aplicar migrations
npx prisma db push           # sync schema (dev)
npx prisma db seed           # popular dados demo
npx prisma studio            # UI visual do banco
```

### Seed (dados demo)
- 15 clientes, 62 usuários, 5 projetos
- 10 despesas, 20 lançamentos, 10 alocações
- Login dev: `admin@gmw.com` / `admin123`

---

## 8. APIs REST

Base: `/api/*` — ~76 endpoints em 20 grupos.

### Autenticação e infra

| Grupo | Endpoints | Proteção |
|-------|-----------|----------|
| `auth/` | login, refresh, logout, me | público / autenticado |
| `csrf/` | GET token | público |
| `health/` | GET status + DB ping | público |
| `client-info/` | GET IP/user-agent | público |

### Administração

| Grupo | Endpoints | Proteção |
|-------|-----------|----------|
| `admin/desbloqueio` | CRUD bloqueios | admin |
| `admin/settings` | configurações | admin |
| `admin/horas/*` | aprovar/recusar horas | admin |
| `users/*` | CRUD usuários | admin / ownership |
| `administrativo/` | visão consolidada | admin |

### Operacional

| Grupo | Endpoints | Proteção |
|-------|-----------|----------|
| `funcionarios/*` | CRUD, alocações, custo-hora | autenticado |
| `clientes/*` | CRUD, finance, timeline, export | autenticado / gestor |
| `projetos/*` | CRUD, horas, alocações, finance | authz / gestor |
| `alocacoes/*` | listagem, patch, delete | autenticado |
| `lancamentos/*` | CRUD, batch | authz |
| `lancamento-horas/*` | filtros para UI | autenticado |
| `horas/admin/*` | aprovação em lote | admin |
| `despesas/*` | CRUD, export, aprovar lote | admin |
| `fechamentos/*` | fechamento e impacto | admin |
| `centros-custo/` | centros de custo | gestor |
| `parametros-custos/vigentes` | parâmetros CLT/PJ | autenticado |

### Comercial e IA

| Grupo | Endpoints | Proteção |
|-------|-----------|----------|
| `leads/*` | CRUD, events, participants, meetings | autenticado |
| `meetings/[id]/*` | transcript, summarize | autenticado + canEditLead |
| `process-transcription` | POST processamento Teams | ⚠️ sem proteção |

### Dashboards e comunicação

| Grupo | Endpoints | Proteção |
|-------|-----------|----------|
| `dashboard/` | geral | authz (bloqueia FUNCIONARIO) |
| `dashboard/ceo` | KPIs executivos | authz |
| `dashboard/executivo` | visão executiva | authz |
| `dashboard/stats` | estatísticas | ⚠️ sem wrapper |
| `noticias/*` | CRUD + públicas | admin / público |
| `audit/` | GET/POST logs | autenticado |
| `historico/` | histórico | authz |

### Wrappers de proteção (`lib/middleware.ts`)

| Wrapper | Quem acessa |
|---------|-------------|
| `withPublicSecurity` | Público + rate limit |
| `withAuthenticatedSecurity` | Autenticado + CSRF |
| `withManagerSecurity` | ADMIN + GESTOR |
| `withAdminSecurity` | ADMIN |
| `withAuthz` | Escopo por cliente/projeto |
| `requireAuth` | Autenticação básica |

---

## 9. Camadas de segurança

### 9.1 Headers HTTP (páginas)

Arquivo: `src/middleware.ts` — aplica em páginas, **não** em `/api/*`.

- `X-Frame-Options: DENY`
- `X-Content-Type-Options: nosniff`
- `Content-Security-Policy` básica
- `X-XSS-Protection`, `Referrer-Policy`, `Permissions-Policy`
- `Strict-Transport-Security` em HTTPS

### 9.2 Autenticação JWT

Arquivo: `src/lib/auth.ts`

- Access token (1h) + refresh token (7d)
- Cookies HTTP-only (`sameSite: lax`, `secure` em prod)
- Endpoints: `/api/auth/login`, `/api/auth/refresh`, `/api/auth/logout`, `/api/auth/me`
- NextAuth coexiste em `src/lib/auth-config.ts` (rotas legadas de meetings)

### 9.3 Autorização RBAC + escopo

| Mecanismo | Arquivo | Função |
|-----------|---------|--------|
| `requireRole` | `lib/auth.ts` | Checa ADMIN/GESTOR/FUNCIONARIO |
| `withAuthz` | `server/middleware/authz.ts` | Escopo por clientes/projetos do gestor |
| `canEditLead` | `lib/rbac.ts` | OWNER/EDITOR/VIEWER por lead |
| `requireAdmin` | `lib/admin-auth.ts` | Apenas ADMIN |

**Dualidade de papéis:**

| Campo | Valores | Onde usado |
|-------|---------|------------|
| `User.role` | ADMIN, GESTOR, FUNCIONARIO | JWT, maioria das APIs |
| `User.orgRole` | ADMIN, MANAGER, USER | Leads, NextAuth |

### 9.4 CSRF

Arquivos: `lib/csrf.ts`, `lib/middleware/csrf.ts`

- Token via `GET /api/csrf`
- Validado em POST/PUT/PATCH/DELETE
- Armazenamento in-memory (TTL 1h)
- Desabilitado em localhost (dev)
- Exceções: login, refresh, health

### 9.5 Rate limiting

Arquivo: `lib/ratelimit.ts`

- In-memory por IP — default 100 req / 60s
- Configurável: `RATE_LIMIT_POINTS`, `RATE_LIMIT_WINDOW`
- Retorna HTTP 429 + `Retry-After`

### 9.6 CORS

Arquivo: `lib/cors.ts` — origens via `ALLOWED_ORIGINS`.

### 9.7 Senhas (bcrypt)

- Login: `bcrypt.compare` contra `User.passwordHash`
- Fallback `admin123` em dev para usuários sem hash (seed)
- Gap: criação de usuários via API geralmente não gera hash

### 9.8 Auditoria e bloqueios

- `AuditLog` persistido via `/api/audit` e `server/services/audit.ts`
- `Bloqueio` gerenciado em `/api/admin/desbloqueio`
- Gap: bloqueio não impede POST de lançamentos automaticamente

### 9.9 Diagrama de segurança na API

```mermaid
flowchart TD
    REQ[Requisição HTTP] --> RL[Rate Limit por IP]
    RL --> CORS[CORS]
    CORS --> CSRF{Método mutável?}
    CSRF -->|Sim| CSRFCheck[Validar token CSRF]
    CSRF -->|Não| AUTH
    CSRFCheck --> AUTH{Requer auth?}
    AUTH -->|Sim| JWT[Verificar JWT / cookie]
    AUTH -->|Não| HANDLER
    JWT --> ROLE{Checar role / escopo}
    ROLE --> ZOD[Validar body com Zod]
    ZOD --> HANDLER[Handler da rota]
    HANDLER --> PRISMA[(PostgreSQL)]
    HANDLER --> AUDIT[AuditLog opcional]
```

---

## 10. Fluxos principais

### Lançamento e aprovação de horas

```
Funcionário → lancamento-horas/page.tsx
           → POST /api/lancamentos (status: RASCUNHO/SUBMETIDO)
           → Admin/Gestor → POST /api/admin/horas/[id]/aprovar
           → status: APROVADO
           → Dashboard CEO recalcula receita/custo
```

### Pipeline comercial (leads)

```
Comercial → admin/leads (Kanban)
         → POST /api/leads
         → PATCH /api/leads/[id] (mudança de stage)
         → POST /api/leads/[id]/meetings
         → POST /api/process-transcription (upload Teams)
         → POST /api/meetings/[id]/summarize (OpenAI)
         → LeadEvent registrado automaticamente
```

### Fechamento financeiro mensal

```
Admin → POST /api/fechamentos
     → server/services/fechamento.ts
     → server/services/congelamento.ts (congela período)
     → GET /api/fechamentos/impacto (simulação)
     → Dashboard CEO reflete dados consolidados
```

### Cálculo de custo/hora

```
Admin cadastra funcionário (CLT/PJ/Flex)
     → POST /api/funcionarios
     → server/services/custos.ts
     → ParametrosCustos (INSS, FGTS, 13º, férias, overhead)
     → FuncionarioRate gerado com vigência
     → Usado em Lancamento.valorHora e Dashboard CEO
```

---

## 11. Pontos de atenção

| Área | Situação |
|------|----------|
| Senha padrão `admin123` em dev | Risco se deploy sem hash de senha |
| Dois sistemas de auth (JWT + NextAuth) | Complexidade e inconsistência |
| `role` vs `orgRole` | Papéis duplicados com semânticas diferentes |
| CSRF/rate limit in-memory | Não escala horizontalmente; reseta no restart |
| Rotas sem proteção | `/api/health`, `/api/process-transcription`, `/api/dashboard/stats` |
| Bloqueios | Modelo existe, enforcement incompleto no POST de lançamentos |
| Audit frontend vs API | UI usa mock local; API persiste no Prisma |
| Nível de risco (relatório nov/2025) | **Alto** para produção sem hardening |

---

## 12. Como executar localmente

### Pré-requisitos
- Node.js 18+
- Docker Desktop
- Git

### Desenvolvimento (recomendado quando portas 3000/5432 estão ocupadas)

```powershell
# 1. Subir PostgreSQL na porta 5434
cd Gmw-ia
$env:POSTGRES_PORT="5434"
docker-compose up postgres -d

# 2. Configurar e preparar banco
cd gmw_intranet
# .env deve conter DATABASE_URL apontando para localhost:5434 (UTF-8)
npx prisma db push
npx prisma db seed

# 3. Iniciar app
$env:PORT="3002"
npm run dev
```

### Acesso

| Item | Valor |
|------|-------|
| App | http://localhost:3002 |
| PostgreSQL | localhost:5434 |
| Login admin | `admin@gmw.com` / `admin123` |
| Prisma Studio | `npx prisma studio` |

### Produção via Docker

```powershell
Copy-Item gmw_intranet\docker\env.production.example .env
docker-compose up -d
# App disponível em http://localhost:3000
```

---

## Referências internas

- `gmw_intranet/docs/README.md` — visão geral e instalação
- `gmw_intranet/docs/FUNCIONALIDADE_TRANSCRICAO_IA.md` — IA de reuniões
- `DOCKER.md` / `README_DOCKER.md` — infraestrutura containerizada
- `RELATORIO_SEGURANCA.md` — análise de vulnerabilidades
- `RELATORIO_DASHBOARD_CEO.md` — KPIs executivos

---

*Documento gerado com base na análise do código-fonte e documentação existente no repositório.*
