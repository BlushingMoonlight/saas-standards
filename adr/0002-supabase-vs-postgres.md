# ADR 0002 — Supabase vs Postgres

- **Status:** aceito
- **Data:** 2026-11-30

## Contexto
Dúvida: migrar do Postgres (no Dokploy) para Supabase, ou conectar o Postgres atual ao Claude via MCP. O Claude pode acessar e rodar SQL nos dois.

## Decisão
Não é uma decisão única global — depende de onde o dado precisa morar:
- **AVX é local-first** (um Raspberry por cliente). O banco tem que ser local; Supabase cloud quebraria o princípio. Fica Postgres local (ou Supabase self-hosted) no cliente.
- **SaaS cloud** (RXSync, Boora): Supabase é uma opção boa (auth, realtime, studio, MCP nativo).
- **Não migrar só por causa de acesso:** se o Claude acessa o Postgres do Dokploy via MCP e faz tudo que faria no Supabase, não há motivo pra migrar.

## Consequências
- + Cada caso usa o banco certo pela necessidade de localidade.
- − Dois modelos de banco coexistem; a nomenclatura de MCP (`postgres-*` vs `supabase-*`) precisa deixar claro qual é qual.
