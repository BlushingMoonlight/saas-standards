# ADR 0004 — Design: fluxo → pesquisa → Figma → código

- **Status:** aceito
- **Data:** 2026-11-30 (reescrito com o Jean)

## Contexto
Os SaaS já seguem "primeiro o fluxo, depois o design" (RXSync DEC-192, Toada). O design mora em código: `tokens.css` é fonte única e protótipos em HTML com captura Playwright travam PR. O Figma não substitui esse método — **encaixa** nele.

## Decisão — o fluxo de toda tela/mudança visual
1. **Fluxograma** de botões, ações e mecanismos do SaaS (sem visual), separado — como já é.
2. **Pesquisa de design profunda** (referências, concorrentes, tendências, acessibilidade, o "design perfeito" pro SaaS), escrita no repositório com as fontes e a data de cada uma.
3. **Layout no Figma**, onde acontecem as idas e vindas — as ~30 mudanças até ficar redondo — **antes** de virar código.
4. **Só então o código.**

Regras:
- `tokens.css` continua a **fonte única** de cor/tamanho/espaço. O Figma desenha o layout; os tokens mandam nos valores.
- **Tudo passa pelo padrão, inclusive o que já existe** (o Jean, 01/12/2026; substitui a regra antiga "o que já foi aprovado em HTML não se refaz"):
  - **Toada:** as telas do protótipo em HTML passam pela pesquisa profunda e pelo Figma antes de virarem as telas reais; o HTML atual é ponto de partida, não a versão final;
  - **RXSync:** o site e o painel são redesenhados por inteiro, com pesquisa profunda e Figma;
  - **AVX:** o site novo, o App AVX e o painel técnico nascem no padrão, depois do fluxograma da Fase 1;
  - **Maria Luísa:** não tem tela; a etapa do Figma só existe se um dia houver.
- Cada SaaS tem o seu arquivo no Figma, e cada tela no Figma aponta para o trecho do fluxograma de onde veio.
- Exceção à etapa Figma: conserto pequeno, sem mudança de layout, pode ir direto.

## Consequências
- + Itera no Figma (barato) em vez de no código (caro) — mata o retrabalho das 30 mudanças.
- + Uma fonte de tokens só.
- − Um passo a mais antes de codar layout novo.
