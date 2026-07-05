# Relatório de Teste de Regressão — GMW-IA

**Data:** 05/07/2026  
**Ambiente:** Windows · Node v22 · Vitest 3.2.4  
**Código-fonte:** `D:\Python\Gmw-ia\gmw_intranet`  
**Servidor:** `http://localhost:3012` (Next.js dev)  
**Banco:** `gmw-postgres` Docker porta 5434 (container healthy, host sem conexão TCP)

---

## Resumo executivo

| Tipo | Arquivos | Testes | Passou | Falhou | Ignorado |
|------|----------|--------|--------|--------|----------|
| **White box** | 4 | 24 | **24** | 0 | 0 |
| **Black box** | 1 | 9 | **8** | 0 | 1 |
| **Total regressão** | 5 | 33 | **32** | 0 | 1 |

**Resultado geral:** ✅ **APROVADO** (com ressalva de infraestrutura no banco)

---

## 1. White box (caixa branca)

Testes com **conhecimento interno** do código — funções, schemas, regras de negócio isoladas.

### Arquivos

| Arquivo | Módulo testado | Casos |
|---------|----------------|-------|
| `tests/whitebox/validations.test.ts` | Schemas Zod (`login`, `user`, `cliente`, `projeto`, `lancamento`) | 8 |
| `tests/whitebox/rbac.test.ts` | Permissões de leads (`canViewLead`, `canEditLead`, `canDeleteLead`) | 8 |
| `tests/whitebox/http.test.ts` | Helpers `ok()` / `fail()` | 2 |
| `tests/whitebox/custos.test.ts` | Cálculos CLT/PJ (`custoHora`, `gerarBreakdownCusto`) | 6 |

### O que foi validado

- **Validações:** login rejeita campos vazios; senha mínima 6 chars; email válido; datetime ISO em lançamentos
- **RBAC:** ADMIN vê tudo; USER só edita como OWNER/EDITOR; mapeamento JWT → orgRole
- **Custos:** encargos CLT > PJ; fórmula de horas/mês (40h → 173,33h); breakdown coerente
- **HTTP:** respostas padronizadas `{ success, data }` e `{ success: false, error }`

### Comando

```powershell
cd D:\Python\Gmw-ia\gmw_intranet
npm run test:run -- tests/whitebox
```

---

## 2. Black box (caixa preta)

Testes **sem conhecimento interno** — apenas HTTP contra endpoints públicos/protegidos.

### Arquivo

`tests/blackbox/regression-api.test.ts` — 9 casos

| # | Teste | Resultado | Observação |
|---|-------|-----------|------------|
| 1 | `GET /api/health` retorna JSON GMW | ✅ | Status 503 (DB disconnected) — JSON válido |
| 2 | `GET /api/health` DB connected | ⏭️ Skip | PostgreSQL inacessível do host Windows |
| 3 | `GET /api/noticias/publicas` sem auth | ✅ | Responde sem token |
| 4 | `POST /api/auth/login` payload vazio | ✅ | Retorna 4xx com `{ success }` |
| 5 | `GET /api/clientes` sem auth | ✅ | 401/403 |
| 6 | `GET /api/projetos` sem auth | ✅ | 401/403 |
| 7 | `GET /api/leads` sem auth | ✅ | 401/403 |
| 8 | `GET /api/dashboard` sem auth | ✅ | 401/403 |
| 9 | `GET /login` retorna HTML | ✅ | Página de login carrega |

### Comando

```powershell
cd D:\Python\Gmw-ia\gmw_intranet
$env:GMW_BASE_URL='http://localhost:3012'
npm run test:run -- tests/blackbox
```

---

## 3. Infraestrutura durante os testes

| Componente | Status |
|------------|--------|
| `gmw-postgres` (Docker) | ✅ Healthy na porta 5434 |
| Next.js dev (porta 3012) | ✅ Respondendo |
| Conexão host → PostgreSQL | ❌ `P1001 Can't reach database server at localhost:5434` |
| Porta 3002 | ⚠️ Outro serviço (não é GMW) |

### Impacto

- Testes blackbox de **autenticação e rotas protegidas** passaram (middleware JWT funciona sem DB)
- Teste de **health com DB connected** foi ignorado
- Login com credenciais reais e CRUD não testados (dependem do banco)

---

## 4. Testes pré-existentes (fora do escopo desta execução)

| Arquivo | Status conhecido |
|---------|------------------|
| `tests/projetoDetalhe.spec.ts` | ⚠️ 1 falha pré-existente (arredondamento `123.455`) |
| `tests/rbac-e2e.spec.ts` | Excluído (requer Playwright) |

---

## 5. Scripts legados (PowerShell)

Scripts na raiz do repositório para testes manuais:

| Script | Tipo | Descrição |
|--------|------|-----------|
| `teste-regressao-completo.ps1` | Black box | Infra + frontend + login + APIs |
| `teste-autenticacao.ps1` | Black box | Login e rotas autenticadas |
| `teste-completo-apis.ps1` | Black box | Bateria de endpoints |
| `teste-login-roles.ps1` | Black box | Login por papel (admin/gestor/func) |
| `check-apis.ps1` | Black box | Verificação rápida de APIs |

> **Nota:** scripts legados usam `http://localhost:3000` por padrão.

---

## 6. Como executar a suíte completa

```powershell
# 1. Subir PostgreSQL
cd D:\Python\Gmw-ia
$env:POSTGRES_PORT='5434'
docker compose up postgres -d

# 2. Subir app (escolher porta livre)
cd gmw_intranet
$env:PORT='3012'
npm run dev -- -p 3012

# 3. Rodar regressão
$env:GMW_BASE_URL='http://localhost:3012'
npm run test:run -- tests/whitebox tests/blackbox
```

---

## 7. Recomendações

1. **Corrigir conectividade Docker → host** no Windows para habilitar testes blackbox com DB
2. **Padronizar porta** — `.env` aponta 3002, mas GMW roda em 3012
3. **Corrigir** `tests/projetoDetalhe.spec.ts` (arredondamento half-up)
4. **Adicionar** testes blackbox de login com credenciais seed quando DB estiver OK
5. **CI/CD:** integrar `npm run test:run -- tests/whitebox tests/blackbox` no pipeline

---

## 8. Estrutura de testes criada

```
gmw_intranet/
├── vitest.config.ts
├── tests/
│   ├── setup.ts
│   ├── whitebox/
│   │   ├── validations.test.ts
│   │   ├── rbac.test.ts
│   │   ├── http.test.ts
│   │   └── custos.test.ts
│   └── blackbox/
│       └── regression-api.test.ts
```

---

*Relatório gerado automaticamente após execução da suíte de regressão.*
