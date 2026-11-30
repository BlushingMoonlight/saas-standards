# ADR 0004 — Design: fluxo → pesquisa → Figma → código

- **Status:** aceito
- **Data:** 2026-11-30 (reescrito com o Jean)

## Contexto
Os SaaS já seguem "primeiro o fluxo, depois o design" (RXSync DEC-192, Boora). O design mora em código: `tokens.css` é fonte única e protótipos em HTML com captura Playwright travam PR. O Figma não substitui esse método — **encaixa** nele.

## Decisão — o fluxo de toda tela/mudança visual
1. **Fluxograma** de botões, ações e mecanismos do SaaS (sem visual), separado — como já é.
2. **Pesquisa de design** (referências, tendências, o "design perfeito" pro SaaS).
3. **Layout no Figma**, onde acontecem as idas e vindas — as ~30 mudanças até ficar redondo — **antes** de virar código.
4. **Só então o código.**

Regras:
- `tokens.css` continua a **fonte única** de cor/tamanho/espaço. O Figma desenha o layout; os tokens mandam nos valores.
- O que já foi aprovado em HTML (ex.: protótipos do Boora) **não se refaz**.
- Exceção à etapa Figma: conserto pequeno, sem mudança de layout, pode ir direto.

## Consequências
- + Itera no Figma (barato) em vez de no código (caro) — mata o retrabalho das 30 mudanças.
- + Uma fonte de tokens só.
- − Um passo a mais antes de codar layout novo.
