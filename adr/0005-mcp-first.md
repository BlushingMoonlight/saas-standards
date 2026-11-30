# ADR 0005 — MCP-first

- **Status:** aceito
- **Data:** 2026-11-30 (revisado 2026-11-30)

## Contexto
Hoje muita coisa está centralizada no GitHub e em Actions/webhooks. O Claude pode controlar serviços direto via MCP.

## Decisão
MCP é a camada oficial de integração. Priorizar conectar Dokploy, n8n, Postgres/Supabase, Resend, GitHub e Figma via MCP. Código permanece no GitHub. Detalhe em `standards/mcp-first.md`.

## Consequências
- + Controle direto e fluido, menos gambiarra.
- − Exige nomenclatura rígida de MCPs pra IA não se perder.

## Notas
- **SSH direto na VPS: descartado.** O Dokploy via MCP cobre o que seria feito por SSH. Menos superfície, menos risco.
