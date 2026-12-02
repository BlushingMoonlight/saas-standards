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

## Como ler e escrever no Figma sem estourar o limite (01/12/2026)
O MCP do Figma conta as leituras (captura de tela, contexto do design, estrutura): no plano Starter são pouquíssimas por mês. A documentação diz que a escrita fica fora desse limite, mas **na prática, em 01/12/2026, a primeira escrita pelo MCP no plano Starter foi recusada pelo limite** (toada-sistema#98, DEC-112). Por isso:
- **Escrever pelo MCP**: no Starter, não conte com isso; a decisão de como desenhar está abaixo.
- **Ler pela API REST**, com o `scripts/figma_ler.mjs` deste repositório (copiado para o `scripts/` de cada projeto que desenha): com o assento Full, o Figma deixa 10 leituras por minuto no Starter. O script grava a captura (PNG) e a estrutura (JSON) de cada tela pedida. O token pessoal do Figma (só leitura de arquivo) fica nas variáveis do ambiente do Claude Code, como `FIGMA_TOKEN`; nunca no repositório.
- **Conferir o código** pelas capturas do Playwright do próprio HTML, que não gastam o Figma.
- As leituras pelo MCP ficam para quando a API REST não dá conta (raro).
- O Jean ficou no plano Starter (01/12/2026): um arquivo por seção (3 páginas por arquivo) e o modo escuro em variáveis à parte.
- Se um dia o volume pedir, o plano Professional com assento Full dá 200 leituras por dia pelo MCP.

## Consequências
- + Itera no Figma (barato) em vez de no código (caro) — mata o retrabalho das 30 mudanças.
- + Uma fonte de tokens só.
- − Um passo a mais antes de codar layout novo.
