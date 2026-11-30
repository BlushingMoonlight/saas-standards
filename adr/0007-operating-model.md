# ADR 0007 — Modelo de operação (Claude Code por SaaS)

- **Status:** aceito
- **Data:** 2026-11-30

## Contexto
Jean programa tudo com Claude Code (sem PC, no iPad/Android) e quer tocar vários SaaS ao mesmo tempo, cada um independente.

## Decisão
- **Um Claude Code por SaaS**, podendo rodar em paralelo. Cada repo é independente e clonável; cada um tem um `CLAUDE.md` que aponta pro `saas-standards`. Assim as sessões paralelas seguem as mesmas regras sem precisar se falar.
- **Chat (Claude aqui) = orquestrador/estrategista.** Organiza, decide o transversal, registra nos ADRs e no backlog. Não escreve código de produção.
- **saas-standards = alinhamento.** É o que mantém as sessões paralelas coerentes.
- **Transversal é serializado:** mudança que toca o `saas-standards` ou vários SaaS passa primeiro pelo orquestrador, uma de cada vez. Trabalho dentro de um único SaaS roda em paralelo à vontade.
- **Programar é sempre no Claude Code.**

## Consequências
- + Paralelismo real sem perder o padrão.
- + Caminho natural pros agentes autônomos (ADR 0006) no futuro.
- − Exige que todo repo tenha o `CLAUDE.md` apontando pro central (parte de fechar a base).
