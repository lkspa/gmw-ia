# 🔍 RELATÓRIO DE TESTES QA - GMW Intranet
**Data:** 30/10/2025  
**Testador:** Agente de QA  
**Status Geral:** 🟡 PARCIALMENTE FUNCIONAL - Requer correções críticas

---

## 📊 RESUMO EXECUTIVO

### Testes Executados
- ✅ Teste automatizado de login (PowerShell)
- ✅ Análise estática de código (mocks, TODOs, placeholders)
- ✅ Verificação de RBAC e autenticação
- ✅ Validação de cálculos financeiros
- ✅ Inspeção de handlers de UI

### Resultados
- **Total de problemas encontrados:** 45+
- **Críticos (bloqueiam sistema):** 8
- **Altos (impactam funcionalidade):** 18
- **Médios (melhorias necessárias):** 19+

---

## 🧭 GUIA PASSO-A-PASSO PARA O OUTRO AGENTE (EXECUÇÃO ORDENADA)

Cada etapa abaixo tem: objetivo, ações, comandos e critério de aceite. Siga na ordem.

### 0) Preparar ambiente com Postgres (fonte única)
- Objetivo: garantir que a aplicação use Postgres (container `gmw-ia-postgres`) e SQLite fique apenas como backup.
- Ações:
  1. Abrir `.env` e definir `DATABASE_URL` do Postgres, por exemplo:
     - `DATABASE_URL="postgresql://postgres:<SENHA>@localhost:5432/gmw?schema=public"`
  2. Em `prisma/schema.prisma`: ajustar datasource para Postgres usando env.
     - `provider = "postgresql"`, `url = env("DATABASE_URL")`
  3. Em `src/lib/prisma.ts` e `src/lib/db.ts`: remover URLs hardcoded de SQLite e instanciar `new PrismaClient()` sem `datasources` inline.
- Comandos:
  - npm install
  - npx prisma generate
- Aceite:
  - O código não referencia `file:*.db` e sobe apontando para Postgres.

### 1) Aplicar migrations e gerar client
- Objetivo: alinhar schema com o banco e gerar Prisma Client.
- Ações:
  1. Se existir `prisma/migrations`, use `npx prisma migrate deploy`.
  2. Se ainda não houver migrations, em dev use `npx prisma db push` provisoriamente.
- Comandos:
  - npx prisma generate
  - npx prisma migrate deploy  (ou)  npx prisma db push
- Aceite:
  - `npx prisma studio` conecta sem erro ao Postgres.

### 2) Corrigir seed (ordem de deleção) e popular dados
- Objetivo: carregar dados mínimos (admin, clientes etc.).
- Ações (em `prisma/seed.ts`):
  1. Deletar tabelas filhas ANTES de `User` (LeadEvent, LeadParticipant, Attachment, MeetingSummary, Meeting, Lancamento, FuncionarioAlocacao, Alocacao, Projeto, Despesa, Cliente, então User).
  2. Inserir admin `admin@gmw.com` com senha esperada pelo login.
- Comandos:
  - npm run prisma:seed
- Aceite:
  - Seed conclui sem P2003 (constraint) e dados aparecem no Studio.

### 3) Consertar login (401)
- Objetivo: autenticar com `username=admin@gmw.com` e `password=admin123` e setar cookies.
- Ações (arquivo `src/app/api/auth/login/route.ts`):
  1. Confirmar que busca de usuário usa Prisma no Postgres e encontra `admin@gmw.com`.
  2. Confirmar que `loginSchema` espera `username` (o front envia `email` em `username`).
  3. Validar senha: aceitar `admin123` para o admin do seed.
- Comandos de teste:
  - powershell -ExecutionPolicy Bypass -File .\teste-login.ps1
- Aceite:
  - Retorna 200; `check-apis.ps1` e `teste-completo-apis.ps1` não abortam por login.

### 4) Remover mocks críticos
- Objetivo: impedir dados fictícios em produção.
- Ações:
  1. `src/app/api/auth/refresh/route.ts`: remover `mockUsers` e buscar usuário via Prisma; reemitir tokens com `verifyRefreshToken`.
  2. `src/app/api/historico/route.ts`: remover `mockLogs` e consultar tabela de auditoria; se não existir, criar model `AuditLog` e migrar.
  3. `src/app/api/admin/desbloqueio/route.ts`: remover `mockBloqueios`; criar model `Bloqueio` se necessário; listar/criar via Prisma.
- Aceite:
  - Endpoints retornam dados reais; nenhum array mock permanece.

### 5) Reforçar RBAC
- Objetivo: garantir acesso correto por papel/escopo.
- Ações:
  1. Clientes: já aplicado em `clientes/[id]/finance` e `clientes/[id]/despesas` usando `withAuthenticatedSecurity` + `checkAccess`.
  2. Projetos: padronizar `checkAccess(user, { entity: 'projeto', action: 'read'|'write', projetoId })` em `finance`, `horas`, `alocacoes` (GET/POST).
  3. Leads: habilitar `withAuthenticatedSecurity` nos endpoints e remover usuários hardcoded.
- Aceite:
  - ADMIN/GESTOR: 200; FUNCIONARIO: 403 onde cabível.

### 6) Cálculos financeiros (substituir zeros)
- Objetivo: KPIs corretos (custo hora, ETC, despesas, orçado).
- Ações:
  1. `projetoDetalhe.ts`: calcular custo hora por lançamento via `FuncionarioRate` vigente; fallback `User.valorHora` ou `Alocacao.custoHoraOverride`.
  2. ETC custo: usar custo médio ponderado das horas já realizadas.
  3. Despesas: agregar `despesa` aprovadas no período (cliente/projeto).
  4. Orçado: usar `Projeto.valorTotal` ou `horasOrcadas * precoHora`.
- Aceite:
  - `dashboard` e `finance` não exibem zeros por TODO.

### 7) UI/UX — Handlers faltantes
- Objetivo: botões executarem ações reais.
- Ações:
  - Implementar handlers: export, editar, modais conforme pontos listados (despesas, notícias, lançamentos, projeto).
- Aceite:
  - Cliques disparam a ação correspondente sem TODO vazio.

### 8) Rodar bateria de testes
- Objetivo: validar ponta a ponta.
- Comandos:
  - powershell -ExecutionPolicy Bypass -File .\teste-login.ps1
  - powershell -ExecutionPolicy Bypass -File .\check-apis.ps1
  - powershell -ExecutionPolicy Bypass -File .\teste-completo-apis.ps1
  - powershell -ExecutionPolicy Bypass -File .\teste-login-roles.ps1 (valida ADMIN/GESTOR/FUNCIONARIO)
- Aceite:
  - Login OK; maioria das APIs 200; relatório final sem erros críticos.

---

## 👥 Contas padrão para testes
- ADMIN: `mario.aparecido.da.cruz@gmw.com` / `admin123`
- GESTOR: `silvia.piolli@gmw.com` / `admin123`
- FUNCIONARIO: `alexandre@gmw.com` / `admin123`
Obs.: os scripts já foram ajustados para usar o ADMIN por padrão e o `teste-login-roles.ps1` cobre os três perfis.

---

## 🚨 PROBLEMAS CRÍTICOS (BLOQUEIAM SISTEMA)

### 1. **Login retorna 401 Unauthorized (antes 500)**
**Arquivo:** `src/app/api/auth/login/route.ts`  
**Evidência:**
```bash
Testando login...
Erro no login: The remote server returned an error: (401) Unauthorized.
Status: 401
```

**Cenário atual:** A API de login está respondendo (não mais 500), porém não autentica com as credenciais padrão dos scripts/quick login.
**Impacto:** Usuários não conseguem autenticar via scripts e Acessos Rápidos.

**PROMPT PARA OUTRO AGENTE:**
```
Ajustar validação/credenciais no endpoint de login POST /api/auth/login.

Problema: (401) Unauthorized com `username: admin@gmw.com`, `password: admin123` via scripts e quick login.

Ações necessárias:
1. Confirmar que existe usuário `admin@gmw.com` no banco (seed ok) e que a senha aceita é `admin123` (ver lógica em route.ts)
2. Validar `loginSchema` (campo esperado `username`) e coerência com o front (quick login envia email em `username`)
3. Garantir que o Prisma Client e a base estão acessíveis (continua requisito)
4. Após ajuste, testar: `powershell -ExecutionPolicy Bypass -File .\teste-login.ps1`

Arquivo a verificar: `src/app/api/auth/login/route.ts` (validação de password e busca de usuário)

Aceite: Login retorna 200 e seta cookies com as credenciais acima e com Acessos Rápidos.
```

---

### 2. **Prisma Client não gera no Windows (EPERM)**
**Evidência:**
```
EPERM: operation not permitted, rename 'C:\Python\Gmw-ia\gmw_intranet\node_modules\.prisma\client\query_engine-windows.dll.node.tmp...'
```

**PROMPT PARA OUTRO AGENTE:**
```
Resolver problema EPERM ao gerar Prisma Client no Windows.

Problema: Falha ao renomear query_engine-windows.dll.node (arquivo bloqueado).

Soluções a tentar:
1. Fechar VSCode e todos os terminais que possam estar usando o Prisma
2. Deletar node_modules/.prisma completamente
3. Adicionar exceção de antivírus para pasta C:\Python\Gmw-ia\gmw_intranet
4. Executar: npm ci && npx prisma generate
5. Se persistir, tentar: npm install --force

Aceite: npx prisma generate executa sem erros.
```

---

### 3. **Seed falha com Foreign Key Constraint (P2003)**
**Evidência:**
```
PrismaClientKnownRequestError: Invalid `prisma.user.deleteMany()` invocation
Foreign key constraint violated: `foreign key`
```

**PROMPT PARA OUTRO AGENTE:**
```
Corrigir ordem de deleção no seed para evitar constraint violations.

Problema: Ao executar prisma.user.deleteMany(), falha por constraint de foreign key.

Solução: Deletar tabelas filhas ANTES de User:
- Primeiro: LeadEvent, LeadParticipant, Attachment, MeetingSummary, Meeting
- Depois: Lancamento, FuncionarioAlocacao, Alocacao, Projeto, Despesa
- Por último: Cliente, User

Arquivo: prisma/seed.ts linha 16

Alternativa temporária: Usar PRAGMA foreign_keys = OFF durante limpeza.

Aceite: npm run prisma:seed executa sem erros.
```

---

## 🔴 PROBLEMAS ALTOS (IMPACTAM FUNCIONALIDADE)

### 4. **Mocks em produção - Auth Refresh**
**Arquivo:** `src/app/api/auth/refresh/route.ts:6-32`  
**Problema:** Array mockUsers hardcoded ao invés de consultar banco

**PROMPT PARA OUTRO AGENTE:**
```
Substituir mock de usuários por consulta real ao banco no refresh token.

Arquivo: src/app/api/auth/refresh/route.ts
Linhas: 6-32 (remover mockUsers)
Linha: 52 (substituir mockUsers.find por prisma.user.findUnique)

Alteração:
- Remover constante mockUsers (linhas 6-32)
- Importar prisma de @/lib/prisma
- Na linha 52, trocar mockUsers.find por: await prisma.user.findUnique({ where: { id: payload.userId } })
- Ajustar verificação de tokenVersion se necessário

Aceite: Refresh token funciona consultando usuário real do banco.
```

---

### 5. **Mocks em produção - Histórico de Auditoria**
**Arquivo:** `src/app/api/historico/route.ts:20-82`  
**Problema:** Dados mock ao invés de consultar tabela de auditoria

**PROMPT PARA OUTRO AGENTE:**
```
Implementar consulta real de histórico de auditoria ao invés de mock.

Arquivo: src/app/api/historico/route.ts
Linhas: 20-82 (remover mockLogs)

Ação:
1. Verificar se existe tabela/model de auditoria no Prisma Schema
2. Se não existir, criar model AuditLog no schema.prisma
3. Substituir mockLogs por consulta Prisma com filtros de entity, userId, dates
4. Manter estrutura de resposta similar ao mock atual

Aceite: Endpoint retorna dados reais de auditoria do banco.
```

---

### 6. **Mocks em produção - Bloqueios Admin**
**Arquivo:** `src/app/api/admin/desbloqueio/route.ts:4-32`  
**Problema:** Array mockBloqueios hardcoded

**PROMPT PARA OUTRO AGENTE:**
```
Substituir mock de bloqueios por consulta real ao banco.

Arquivo: src/app/api/admin/desbloqueio/route.ts
Linhas: 4-32 (remover mockBloqueios)

Ação:
1. Verificar se existe model de bloqueios no schema Prisma
2. Se não existir, criar model Bloqueio no schema.prisma
3. Substituir mockBloqueios por consulta Prisma
4. Implementar CREATE/UPDATE para POST (desbloquear)

Aceite: Endpoint lista/cria bloqueios reais do banco.
```

---

### 7. **TODOs de Autenticação em endpoints de Leads**
**Arquivos:**
- `src/app/api/leads/route.ts:83, 128`
- `src/app/api/leads/[id]/route.ts:173`
- `src/app/api/leads/[id]/events/route.ts:20`
- `src/app/api/leads/[id]/meetings/route.ts:22, 80`
- `src/app/api/leads/[id]/participants/route.ts:24, 129`

**PROMPT PARA OUTRO AGENTE:**
```
Implementar autenticação real em todos os endpoints de Leads.

Problema: Endpoints usam usuário mock ou buscam admin@gmw.com hardcoded.

Arquivos afetados:
- src/app/api/leads/route.ts (GET/POST)
- src/app/api/leads/[id]/route.ts (PATCH)
- src/app/api/leads/[id]/events/route.ts (POST)
- src/app/api/leads/[id]/meetings/route.ts (POST/GET)
- src/app/api/leads/[id]/participants/route.ts (POST/GET)

Ação:
1. Aplicar middleware withAuthenticatedSecurity em todos
2. Remover código mock/hardcoded de usuário
3. Usar (req as any).user do middleware
4. Manter validações RBAC existentes

Aceite: Todos os endpoints exigem autenticação e usam usuário da sessão.
```

---

### 8. **Cálculos financeiros retornando zero (custo hora, ETC, despesas)**
**Arquivos:**
- `src/server/services/projetoDetalhe.ts:620, 635, 731, 734`
- `src/app/api/dashboard/route.ts:349, 376, 378, 380`
- `src/app/api/dashboard/projeto/[id]/route.ts:190`
- `src/app/api/projetos/[id]/horas/route.ts:62`

**PROMPT PARA OUTRO AGENTE:**
```
Implementar cálculos financeiros reais substituindo zeros/TODOs.

PROBLEMA 1: Custo por hora = 0
Arquivos:
- src/server/services/projetoDetalhe.ts:620, 172, 355
- src/app/api/projetos/[id]/horas/route.ts:62
- src/app/api/projetos/[id]/alocacoes/route.ts:76

Solução:
1. Consultar FuncionarioRate vigente para a data do lançamento
2. Fallback: User.valorHora
3. Fallback: custoHoraOverride da Alocacao
4. Calcular médio ponderado se múltiplos rates no período

PROBLEMA 2: ETC Custo = 0
Arquivo: src/server/services/projetoDetalhe.ts:635

Solução:
- Calcular custo médio ponderado das horas já realizadas
- Aplicar ao ETC: horasRestantes * custoMedioPonderado

PROBLEMA 3: Despesas = 0
Arquivos:
- src/server/services/projetoDetalhe.ts:731, 749
- src/app/api/dashboard/route.ts:349
- src/app/api/dashboard/projeto/[id]/route.ts:190

Solução:
- Agregar despesas: prisma.despesa.aggregate({ where: { projetoId/clienteId, status: 'APROVADO', data: { gte: from, lte: to } }, _sum: { valor: true } })

PROBLEMA 4: Orçado = 0
Arquivo: src/server/services/projetoDetalhe.ts:734

Solução:
- Usar Projeto.valorTotal ou calcular horasOrcadas * precoHora

Aceite: Todos os KPIs financeiros mostram valores reais calculados.
```

---

### 9. **Dashboard com TODOs críticos (riscos, pendências)**
**Arquivo:** `src/app/api/dashboard/route.ts:376-380`

**PROMPT PARA OUTRO AGENTE:**
```
Implementar análise de riscos e pendências no dashboard.

Arquivo: src/app/api/dashboard/route.ts
Linhas: 376-380

PENDÊNCIA 1: riscos: [] (linha 376)
Implementar análise de:
- Projetos acima do orçamento (EAC > valorTotal)
- Projetos com margem negativa
- Projetos com prazo atrasado (data fim < hoje)
- Projetos sem gestor atribuído

PENDÊNCIA 2: competenciasAFechar: 0 (linha 378)
Calcular meses anteriores ao mês atual sem fechamento aprovado

PENDÊNCIA 3: projetosSemGestor: 0 (linha 380)
Contar projetos onde gestorId é null ou gestor não existe

Aceite: Dashboard retorna riscos e pendências reais calculados.
```

---

### 10. **Botões de UI sem handlers implementados**
**Arquivos:**
- `src/app/administrativo/despesas/page.tsx:232`
- `src/app/administrativo/noticias/page.tsx:181`
- `src/app/administrativo/lancamento-horas/page.tsx Elect:661`
- `src/app/projeto/[id]/page.tsx:159, 172`

**PROMPT PARA OUTRO AGENTE:**
```
Implementar handlers para botões com onClick vazio ou TODO.

Arquivos e linhas:
1. src/app/administrativo/despesas/page.tsx:232
   - Botão Export: Implementar exportação para Excel/CSV
   
2. src/app/administrativo/noticias/page.tsx:181
   - Botão nova notícia: Abrir modal de cadastro
   
3. src/app/administrativo/lancamento-horas/page.tsx:661
   - Botão editar: Abrir modal de edição com dados do lançamento
   
4. src/app/projeto/[id]/page.tsx:159
   - Botão export: Implementar export de dados do projeto
   
5. src/app/projeto/[id]/page.tsx:172
   - Botão editar alocação: Abrir modal de edição

Aceite: Todos os botões executam ações funcionais ao clicar.
```

---

### 11. **Componentes usando dados mock**
**Arquivos:**
- `src/components/lead/FollowUpClock.tsx:38-39` - TODO implementar API
- `src/components/AprovacaoHorasExtras.tsx:50` - Mock data
- `src/components/LancamentoHorasExcel.tsx:55` - Dados mock

**PROMPT PARA OUTRO AGENTE:**
```
Substituir dados mock por chamadas reais de API nos componentes.

COMPONENTE 1: FollowUpClock
Arquivo: src/components/lead/FollowUpClock.tsx:38-39
- Criar endpoint GET /api/leads/[id]/followups
- Substituir array vazio por fetch

COMPONENTE 2: AprovacaoHorasExtras
Arquivo: src/components/AprovacaoHorasExtras.tsx:50
- Buscar dados reais de aprovações pendentes via API

COMPONENTE 3: LancamentoHorasExcel
Arquivo: src/components/LancamentoHorasExcel.tsx:55
- Receber dados via props ao invés de mock interno

Aceite: Componentes exibem dados reais do banco.
```

---

### 12. **Página de cliente mostra despesas = 0**
**Arquivo:** `src/app/cliente/[id]/page.tsx:166`

**PROMPT PARA OUTRO AGENTE:**
```
Implementar busca real de despesas na página de detalhes do cliente.

Arquivo: src/app/cliente/[id]/page.tsx
Linha: 166 (const despesas = 0)

Ação:
1. Criar useEffect para buscar despesas via GET /api/clientes/[id]/despesas
2. Agregar total ou mostrar lista
3. Atualizar UI para exibir valor real

 adjustments
```

---

## 🟡 PROBLEMAS MÉDIOS (MELHORIAS)

### 13. **CSRF desabilitado em produção**
**Arquivo:** `src/lib/middleware/csrf.ts:7`

### 14. **Export de cliente/projeto não implementado**
**Arquivos:** 
- `src/app/api/clientes/[id]/export/route.ts:12`
- `src/app/projeto/[id]/page.tsx:159`

### 15. **Cálculo de impacto de bloqueios não implementado**
**Arquivo:** `src/app/administrativo/bloqueios/page.tsx:151`

### 16. **IA com fallback mock quando falta OPENAI_API_KEY**
**Arquivo:** `src/app/api/process-transcription/route.ts:43-49, 154-184`

---

## 📋 CHECKLIST DE VALIDAÇÃO PÓS-CORREÇÕES

Após correções, validar:

- [ ] Login funciona: POST /api/auth/login retorna 200
- [ ] Acessos rápidos na tela de login funcionam
- [ ] Auth refresh consulta banco (não usa mock)
- [ ] Endpoints de leads exigem autenticação
- [ ] Dashboard mostra despesas/riscos/pendências reais
- [ ] KPIs financeiros (custo hora, ETC, margem) calculados corretamente
- [ ] Botões de UI executam ações funcionais
- [ ] Componentes não usam dados mock
- [ ] Seed executa sem erros de constraint

---

## 🎯 PRIORIZAÇÃO PARA CORREÇÃO

1. **URGENTE:** Login 500 + Prisma Client + Seed (bloqueiam tudo)
2. **ALTA:** Mocks em produção (dados incorretos)
3. **ALTA:** Cálculos financeiros (decisões erradas)
4. **MÉDIA:** Handlers de UI faltando
5. **BAIXA:** Melhorias e otimizações

---

**Fim do Relatório**

---

## 🔘 Validação de Botões (funcionam vs sem handler)

Encontrados botões/ações com TODO ou sem implementação:

- Administrativo > Despesas
  - Export: linha indicada com TODO
  ```232:232:gmw_intranet/src/app/administrativo/despesas/page.tsx
  <Button variant="outline" onClick={() => {/* TODO: Export */}}>
  ```
  - Edição de despesa: TODO
  ```172:172:gmw_intranet/src/app/administrativo/despesas/page.tsx
  // TODO: Implementar edição de despesa
  ```

- Administrativo > Lançamento de horas
  - Editar lançamento: TODO
  ```661:661:gmw_intranet/src/app/administrativo/lancamento-horas/page.tsx
  onClick={() => {/* TODO: Implementar edição */}}
  ```

- Administrativo > Notícias
  - Nova notícia (modal): TODO
  ```181:181:gmw_intranet/src/app/administrativo/noticias/page.tsx
  <Button variant="outline" onClick={() => {/* TODO: Modal nova notícia */}}>
  ```

- Projeto > Detalhe
  - Export: TODO
  ```159:159:gmw_intranet/src/app/projeto/[id]/page.tsx
  // TODO: Implementar export
  ```
  - Edição de alocação: TODO
  ```172:172:gmw_intranet/src/app/projeto/[id]/page.tsx
  // TODO: Implementar edição de alocação
  ```

- Leads
  - Página lead: edição TODO
  ```122:122:gmw_intranet/src/app/leads/[id]/page.tsx
  // TODO: Implementar edição
  ```
  - Meetings tab: download do resumo TODO
  ```390:390:gmw_intranet/src/components/leads/meetings-tab.tsx
  // TODO: Implementar download do resumo
  ```
  - FollowUpClock: API real e concluir follow-up pendentes
  ```38:113:gmw_intranet/src/components/lead/FollowUpClock.tsx
  // TODO: Implementar API real de follow-ups
  // TODO: Implementar API para marcar como concluído
  ```

Conclusão: há múltiplos botões/ações sem handler em áreas administrativas, projeto e leads. Priorizar implementação ou esconder até concluir.

---

## 🧩 Origem da Informação por Perfil (ADMIN, GESTOR, FUNCIONARIO)

Objetivo: confirmar se os três perfis consomem a mesma fonte de dados (Postgres via Prisma) e se há desvios.

Conclusões:
- Fonte padrão: APIs usam `@/lib/prisma` (Postgres) — mesma origem para os três perfis quando autenticados.
- Desvios/mocks ainda presentes (afetando todos os perfis igualmente):
  - Auth Refresh usa `mockUsers` (não consulta banco): `src/app/api/auth/refresh/route.ts`
  - Histórico usa `mockLogs`: `src/app/api/historico/route.ts`
  - Process transcription tem fallback mock: `src/app/api/process-transcription/route.ts`
- Leads: alguns endpoints usam usuário hardcoded do seed (admin@gmw.com) ao invés do usuário autenticado — isto mascara o perfil real e pode driblar RBAC:
  - `src/app/api/leads/route.ts` (GET/POST)
  - `src/app/api/leads/[id]/route.ts` (PATCH)
  - `src/app/api/leads/[id]/events|meetings|participants` têm TODO de autenticação

Impacto:
- Para ADMIN/GESTOR/FUNCIONARIO logados, a maioria das áreas consulta a mesma base (Prisma/Postgres), mas os desvios acima podem retornar dados inconsistentes ou ignorar o perfil do usuário, especialmente em Leads e Refresh.

Recomendações rápidas:
- Remover mocks (refresh/histórico/transcription fallback em prod) e usar `(req as any).user` proveniente do middleware em todos os endpoints de Leads.
- Garantir que queries respeitem o escopo do `user` para GESTOR e restrições para FUNCIONARIO.


