# ADR 0001 — Fonte única da verdade

- **Status:** aceito
- **Data:** 2026-11-30

## Contexto
A operação tem vários SaaS que compartilham stack e jeito de trabalhar. O maior risco não é técnico — é complexidade desnecessária e falta de uma fonte única para decisões transversais. Informação solta em conversas some e não versiona.

## Decisão
O repositório `saas-standards` (privado) é a fonte única da verdade: padrões, ADRs, nomenclatura de MCPs, regras de Figma e o manual da operação. Cada SaaS continua independente e clonável, e referencia os padrões pelo seu próprio `CLAUDE.md`. O revisor de cada SaaS fica subordinado a este repositório.

## Precedência entre ADR e DEC
Cada SaaS tem seu próprio registro de decisões local (`docs/decisoes.md`, formato `DEC-NNN`). Regra:
- Em assunto **transversal** (vale pra vários SaaS ou pra plataforma), o **ADR vence a DEC**.
- Todo ADR que contradiz uma DEC existente obriga a marcar, no repo afetado, aquela DEC como "substituída por ADR-000X".
- Decisão **local** (um SaaS só) continua como DEC e não vira ADR.

Pendências já identificadas: o ADR 0002 substitui a **DEC-003 do Toada**; os ADRs 0002/0003 revisam o que a **DEC-005 do Toada** e o `CLAUDE.md` do RXSync assumem.

## Consequências
- + Uma cabeça só pra operação; decisões rastreáveis.
- + Repos dos SaaS seguem independentes e clonáveis sozinhos.
- − Exige disciplina: toda mudança transversal passa por aqui antes, e marca a DEC substituída no repo afetado.
