# Nomenclatura

## Repositórios
- `{saas}` — site e app.
- `{saas}-sistema` — banco, n8n, scripts.
- Tudo minúsculo, em inglês, com hífen.

## MCPs
Nome = `{serviço}-{escopo}`. Sem nome genérico. A IA precisa saber qual é qual sem confusão.
- `n8n-rxsync`, `n8n-boora`
- `postgres-rxsync` ou `supabase-rxsync` (ver ADR 0002)
- `dokploy-prod`
- `resend-duarte`, `resend-rxsync`
- `github-main`
- `figma-global`

Registro completo e oficial em `mcp/registry.md`.

## Branches
- `main` — produção.
- `feat/...`, `fix/...`, `chore/...` — trabalho em progresso.

## Skills do Claude Code
- `{verbo}-{alvo}` em inglês: `audit-code`, `standardize-repo`, `simulate-user`.
