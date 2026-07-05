# GMW-IA

Monorepo do sistema **GMW Intranet** — gestão operacional, comercial e financeira da GMW IT Consultoria.

## Estrutura

| Pasta | Descrição |
|-------|-----------|
| `gmw_intranet/` | Aplicação Next.js (submódulo Git) |
| `docker/` | Scripts de backup, restore e start |
| `docker-compose.yml` | PostgreSQL + Next.js em produção |

## Documentação

- [Documentação completa do projeto](DOCUMENTACAO_PROJETO.md)
- [Docker — guia rápido](README_DOCKER.md)
- [Relatório de testes de regressão](RELATORIO_TESTE_REGRESSAO.md)

## Início rápido

```powershell
# Subir PostgreSQL
$env:POSTGRES_PORT="5434"
docker compose up postgres -d

# App (dentro do submódulo)
cd gmw_intranet
npm install
npx prisma db push && npx prisma db seed
npm run dev
```

## Submódulo

```powershell
git submodule update --init --recursive
```

Repositório da aplicação: https://github.com/lkspa/gmw_intranet
