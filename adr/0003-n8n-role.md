# ADR 0003 — Papel do n8n

- **Status:** aceito
- **Data:** 2026-11-30

## Contexto
Há intenção de parar de usar o n8n como cola pra tudo e reverter gambiarras. Mas o agente de WhatsApp (Fase 4) depende de n8n pra trabalho assíncrono.

## Decisão
O n8n não some. Papel dele, restrito: **assíncrono** — filas, webhooks de entrada, delays humanos, restrição de horário, tarefas agendadas. Lógica síncrona e CRUD saem do n8n e viram MCP direto ou código do app.

## Consequências
- + n8n com papel claro, não como gambiarra.
- − Exige limpar os workflows atuais (Fase 1) antes de reconstruir certo.
