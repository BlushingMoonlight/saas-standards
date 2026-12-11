# ADR 0016 — GitHub Actions econômico

- **Status:** aceito (decisão do Jean, 05/12/2026, 01h03)
- **Data:** 2026-12-05

## Contexto

Em 05/12/2026 os minutos do GitHub Actions incluídos na conta (US$ 25,09 no mês) acabaram em 5 dias, e o GitHub
parou a CI e a publicação de todos os repositórios privados. O gasto: rxsync US$ 11,77 (os testes de tela),
rxsync-sistema 5,54, marialuisa-sistema 3,69, toada-sistema 1,57, avxautomacao-sistema 1,20, outros 1,32. O Jean pôs um
cartão e um orçamento, e pediu para economizar o máximo possível, como padrão de todos os projetos.

## Decisão

Todo repositório segue estas regras. A sessão de cada projeto aplica no PR que mexe em `.github/workflows/` e confere
num PR de economia uma vez por projeto; o orquestrador cobra no Merge.

1. **Cancelar o que ficou velho:** todo workflow de PR tem `concurrency` por branch com `cancel-in-progress: true`.
   A publicação na `main`, a cópia diária e o backup não cancelam (só enfileiram).
2. **Rodar só o que importa:** `paths` em todo workflow pesado. Os testes de tela (Playwright) só rodam quando o PR
   mexe em tela, estilo ou script de tela; os testes do banco, só com `sql/`, `testes/` ou `n8n/`; um PR só de
   `docs/` roda só a conferência leve. **A conferência leve de cada repositório (`verificar.yml` ou `conferir.yml`)
   não tem `paths` e roda em todo PR:** é a execução sempre presente. Quando o pesado fica no mesmo workflow do leve,
   o filtro é por job (um job que olha o que mudou e `if:` no pesado), nunca `paths` no workflow inteiro. Se um dia a
   proteção da `main` for ligada, o check obrigatório é só o leve ou um job de resumo (`if: always()`, `needs:` dos
   outros) que aceita "skipped". No `marialuisa-sistema`, a régua da rodada diária (ADR 0008) roda em todo PR
   enquanto o ADR 0008 exigir.
3. **O leve antes do pesado:** num mesmo workflow, o pesado tem `needs:` do leve; se o leve falhar, o pesado não roda.
4. **Limite de tempo:** todo job tem `timeout-minutes` (o mínimo que cabe com folga).
5. **Cache:** dependências e navegadores do Playwright em cache (`actions/cache` ou o `cache:` do `setup-node`).
6. **Rotinas agendadas no mínimo necessário:** nada mais frequente que de hora em hora sem decisão do Jean; vigias
   e conferências "no ar" de preferência no horário de uso; cada rotina diz no topo por que tem aquela frequência.
7. **Só o runner padrão:** `ubuntu-latest`. macOS e Windows custam muito mais e precisam de decisão do Jean.
8. **Artefatos curtos:** `retention-days` de 1 a 3, salvo quando o PR precisa mostrar capturas por mais tempo.
9. **Sem disparo repetido:** os scripts do orquestrador e das sessões não disparam de novo uma conferência que já
   rodou no mesmo commit, nem a que o `paths` não ativou; o Merge olha só a última execução de cada workflow
   (`orquestrador/scripts/merge.sh` e `merge_maria.sh`).
10. **Orçamento e revisão:** a conta tem um orçamento mensal de Actions com alerta em 75% e parada no limite. O
    orquestrador olha o gasto por repositório pelo menos uma vez por semana, numa conversa com o Jean, e registra no `BACKLOG.md`; repositório que passar
    de 30% do orçamento ganha uma revisão de economia.
11. O bloco do `saas-standards` (`templates/CLAUDE.md`) passa à v11 com a linha "GitHub Actions econômico", e todos
    os repositórios recebem o bloco v11.

12. **Conferir antes de empurrar** (05/12/2026, pedido do Jean): a sessão roda na própria máquina, antes de cada
    push, as mesmas conferências que a CI vai rodar naquele PR (o `verificar`, os conferidores de n8n e SQL e o teste
    que o PR toca). Só empurra com tudo passando. Push que ainda vai falhar não sai: cada falha manda um e-mail ao
    Jean e gasta minutos à toa. Teste que depende da hora, do dia ou da rede é corrigido para não depender (relógio
    fixo no teste), nunca deixado vermelho.

13. **Pilha de PRs: a CI roda só no topo** (05/12/2026, pedido do Jean; em menos de 24 horas a pilha de 21 PRs do
    RXSync rodou a conferência 127 vezes, cerca de 650 minutos, porque cada push embaixo da pilha refaz a CI de todos
    os de cima). Numa pilha, todos os PRs abrem como **rascunho** (draft), menos o do topo; as conferências pesadas só
    rodam em PR que não é rascunho (`if: github.event.pull_request.draft == false`, com o gatilho
    `types: [opened, synchronize, reopened, ready_for_review]`). A conferência leve pode rodar em todos. O orquestrador
    dá o Merge no topo, que leva a pilha inteira para a `main` numa execução e numa publicação só, e o GitHub marca os
    de baixo como entregues. Um PR que precisa entrar sozinho antes (o ok do Jean, um SQL que apaga dado) sai do
    rascunho só quando for a vez dele.

14. **Os repositórios são públicos para sempre** (desde 05/12/2026; para sempre por decisão do Jean de 11/12/2026), e as Actions não
    custam: a economia extrema fica suspensa. Continuam valendo o item 12 (conferir antes de empurrar: evita o e-mail
    de falha ao Jean), o `concurrency`, o `timeout-minutes` e o cache. Ficam opcionais o rascunho na pilha e os testes
    só no topo (item 13): os testes pesados podem voltar a rodar em todo PR, e as rotinas agendadas podem voltar à
    frequência que for útil. O Merge no topo da pilha continua (é mais rápido). Se um repositório
    voltar a privado um dia, os itens 1 a 13 voltam inteiros para ele.

## Consequências

- Menos minutos por mês e a CI parando menos por falta de orçamento.
- Um teste pesado pode deixar de rodar num PR que o afetaria por um caminho fora do `paths`; por isso os testes
  completos rodam também na `main` uma vez por dia, no horário da cópia diária, quando houve Merge no dia: cada
  projeto diz no PR de economia qual workflow faz isso, e a falha abre uma Issue no repositório (o orquestrador lê).
- Agendamentos acima de "de hora em hora" que já existem (o `no-ar.yml` da Maria, a cada 30 minutos) passam pela
  decisão do Jean no PR de economia de cada projeto, com o motivo no topo do workflow.
