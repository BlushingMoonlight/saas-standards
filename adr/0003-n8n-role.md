# ADR 0003 — Papel do n8n

- **Status:** aceito
- **Data:** 2026-11-30 (revisado 2026-11-30)

## Contexto
O n8n não morre. Hoje os workflows são versionados no GitHub e movidos por **GitHub Actions** (ex: a maquinaria da Central). Dúvida: como fica a relação GitHub × n8n × MCP.

## Decisão
1. **Papel do n8n:** assíncrono — filas, webhooks de entrada, delays, horário comercial, tarefas agendadas. Lógica síncrona e CRUD saem do n8n (viram MCP direto ou código do app).
2. **GitHub = versionamento.** Os workflows do n8n continuam exportados pro repo `{saas}-sistema/n8n/` como fonte versionada (histórico, backup, clonável).
3. **MCP = controle ao vivo.** Rodar, editar e publicar workflow é via **MCP do n8n**, não mais via GitHub Actions. As Actions que sincronizavam/publicavam (gambiarra) são aposentadas.

## Consequências
- + Fonte versionada no git, operação fluida por MCP, sem Actions de cola.
- − Exige conectar cada n8n via MCP com nome próprio (`n8n-rxsync`, `n8n-boora`...) e limpar as Actions antigas.
