# ADR 0001 — Fonte única da verdade

> **Nota de 23/12/2026:** este repositório é **público**, como os outros (decisão do Jean de 11/12/2026, ADR 0016, item 14); o "(privado)" abaixo é o de origem.

- **Status:** aceito
- **Data:** 2026-11-30

## Contexto
A operação tem vários SaaS que compartilham stack e jeito de trabalhar. O maior risco não é técnico — é complexidade desnecessária e falta de uma fonte única para decisões transversais. Informação solta em conversas some e não versiona.

## Decisão
O repositório `saas-standards` (privado) é a fonte única da verdade: padrões, ADRs, nomenclatura de MCPs, regras de design e o manual da operação. Cada SaaS continua independente e clonável, e referencia os padrões pelo seu próprio `CLAUDE.md`. O revisor de cada SaaS fica subordinado a este repositório.

## Precedência entre ADR e DEC
Cada SaaS tem seu próprio registro de decisões local (`docs/decisoes.md`, formato `DEC-NNN`). Regra:
- Em assunto **transversal** (vale pra vários SaaS ou pra plataforma), o **ADR vence a DEC**.
- Todo ADR que contradiz uma DEC existente obriga a marcar, no repo afetado, aquela DEC como "substituída por ADR-000X".
- Decisão **local** (um SaaS só) continua como DEC e não vira ADR.

Pendências identificadas na criação (já resolvidas): o ADR 0002 substituiu a parte do banco da **DEC-003 do Toada** (DEC-093); a **DEC-005 do Toada** não mudou; o `CLAUDE.md` do RXSync foi alinhado na DEC-222.

## Consequências
- + Uma cabeça só pra operação; decisões rastreáveis.
- + Repos dos SaaS seguem independentes e clonáveis sozinhos.
- − Exige disciplina: toda mudança transversal passa por aqui antes, e marca a DEC substituída no repo afetado.
