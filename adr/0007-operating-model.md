# ADR 0007 — Modelo de operação (Claude Code por SaaS)

- **Status:** aceito
- **Data:** 2026-11-30

## Contexto
Jean programa tudo com Claude Code (sem PC, no iPad/Android) e quer tocar vários SaaS ao mesmo tempo, cada um independente.

## Decisão
- **Um Claude Code por SaaS**, podendo rodar em paralelo. Cada repo é independente e clonável; cada um tem um `CLAUDE.md` que **inclui** o bloco de padrões do `saas-standards` (ver `templates/CLAUDE.md`).
- **Chat (Claude aqui) = orquestrador/estrategista.** Organiza, decide o transversal, registra nos ADRs e no `BACKLOG.md`. Não escreve código de produção.
- **saas-standards = alinhamento.** Mantém as sessões paralelas coerentes.
- **Transversal é serializado:** mudança que toca o `saas-standards` ou vários SaaS passa primeiro pelo orquestrador, uma de cada vez. Trabalho dentro de um único SaaS roda em paralelo à vontade.
- **Programar é sempre no Claude Code.**

## Notas de realidade
- O **estado transversal** (roadmap, pendências) vive no `BACKLOG.md` deste repo — **não na conversa**.
- A `main` **não é protegida** (plano gratuito do GitHub): "nunca push na main" é convenção reforçada pelo `CLAUDE.md`, não trava técnica. Pra Fase 5 (autônomo), precisa virar trava técnica.
- Recursos **compartilhados** que nenhuma sessão por-SaaS enxerga sozinha: a **VPS única** (n8n, Postgres, Chatwoot, Evolution na mesma máquina) e o **formulário do site da AVX**, que passa pelo workflow 41 do RXSync. Mexer neles é transversal.

## Consequências
- + Paralelismo real sem perder o padrão.
- + Caminho natural pros agentes autônomos (ADR 0006) no futuro.
- − Exige que todo repo tenha o bloco de padrões no `CLAUDE.md` e que o transversal passe pelo `BACKLOG.md`.
