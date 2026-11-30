# MCP-first

MCP é a camada oficial de integração. Priorizar controlar tudo direto pelo Claude via MCP: Dokploy, n8n, Postgres/Supabase, Resend, GitHub, Figma.

- O que der pra controlar por MCP, controla por MCP.
- Reduzir ao máximo Actions do n8n e gambiarras de webhook.
- **Exceção legítima do n8n:** trabalho assíncrono — filas, webhooks de entrada, delays, horário comercial, tarefas agendadas. Isso continua no n8n (ver ADR 0003).
- Código continua no GitHub. MCP é pra controle e operação, não substitui versionamento.
