# ADR 0001 — Fonte única da verdade

- **Status:** aceito
- **Data:** 2026-11-30

## Contexto
A operação tem vários SaaS que compartilham stack e jeito de trabalhar. O maior risco não é técnico — é complexidade desnecessária e falta de uma fonte única para decisões transversais. Informação solta em conversas some e não versiona.

## Decisão
O repositório `saas-standards` (privado) é a fonte única da verdade: padrões, ADRs, nomenclatura de MCPs, regras de Figma e o manual da operação. Cada SaaS continua independente e clonável, e referencia os padrões pelo seu próprio `CLAUDE.md`. O revisor de cada SaaS fica subordinado a este repositório.

## Consequências
- + Uma cabeça só pra operação; decisões rastreáveis.
- + Repos dos SaaS seguem independentes e clonáveis sozinhos.
- − Exige disciplina: toda mudança transversal passa por aqui antes.
