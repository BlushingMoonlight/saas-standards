# ADR 0002 — Supabase vs Postgres

- **Status:** aceito
- **Data:** 2026-11-30 (revisado 2026-11-30)

## Contexto
Dúvida: usar Supabase ou Postgres para os bancos. O Claude acessa e roda SQL nos dois via MCP.

## Decisão
- **SaaS cloud (RXSync, Boora e futuros): Supabase é o padrão.** Auth, realtime, studio e MCP nativo. Vale padronizar.
- **AVX é local-first:** cada cliente de automação roda **unicamente Postgres local** no Raspberry. Nada de banco cloud no cliente — quebraria o princípio local-first.

Resumo: **Supabase padrão na nuvem; Postgres puro e local no Raspberry do AVX.**

## Consequências
- + Padrão único e claro pros SaaS cloud; menos decisão caso a caso.
- + AVX continua 100% local e independente de internet pro banco.
- − Dois mundos coexistem (Supabase cloud vs Postgres local); a nomenclatura de MCP (`supabase-rxsync` vs `postgres-avx-cliente`) tem que deixar explícito qual é qual.
