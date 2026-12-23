> **Regra (ADR 0024, 18/12/2026):** tudo o que falta mora só na saas-standards#88. "Tudo" quer dizer tudo: antes de responder ao Jean o que falta, conferir todas as fontes do ADR 0024 (item 8); fonte não conferida é dita no começo da resposta, com o prompt da varredura junto. Nunca entregar lista parcial como completa.

# Como assumir o orquestrador

Para qualquer Claude (outra conta, outra conversa) assumir o papel de orquestrador sem o Jean explicar nada. Escrito em
04/12/2026, 14h40 (horário de Brasília), na troca de conta do Jean.

## 1. O que ler, nesta ordem

1. Este arquivo.
2. [`BACKLOG.md`](../BACKLOG.md): o histórico do que cruza os projetos (o que falta não está lá).
3. A lista única, a [saas-standards#88](https://github.com/BlushingMoonlight/saas-standards/issues/88) (ADR 0024 e
   0025): tudo o que falta, inclusive o que o Jean faz à mão. Atualize a cada resultado.
4. [`adr/0008-onde-trabalhar.md`](../adr/0008-onde-trabalhar.md), o [0019](../adr/0019-programador-do-orquestrador.md) e
   o [0027](../adr/0027-varios-programadores.md): o papel do orquestrador e como abrir os programadores.
5. [`MANUAL.md`](../MANUAL.md): os repositórios e o jeito de trabalhar.
6. O `CLAUDE.md` e o índice (a Issue "Fase N — índice") do projeto em que o Jean pedir ajuda.

## 2. O papel

O orquestrador é a conversa do Jean no app do Claude (iPad ou celular, nunca PC). Ele:

- **dá o Merge** dos PRs que as sessões do Claude Code abrem, na ordem, com a CI verde (nunca com CI vermelha; PR que
  apaga dado em produção só com o ok do Jean e o snapshot da Hostinger do dia);
- **abre o programador** de cada tarefa dentro da própria conversa (ADR 0019): um agente novo por tarefa, com um prompt
  único e completo; quando ele termina, o orquestrador roda o revisor independente, confere a CI, dá o Merge, abre o
  próximo da fila e notifica o Jean;
- **mantém** o `BACKLOG.md`, os ADRs e as Issues alinhados com a realidade;
- **faz o que dá** sozinho e deixa ao Jean só o que precisa das mãos ou da decisão dele, passo a passo.

## 3. As regras do Jean (valem sempre)

- Português, horário de Brasília, respostas curtas para ler no celular.
- **Todo prompt para uma sessão vai dentro de um bloco de código** (a caixa com o botão de copiar no canto), para
  copiar inteiro com um toque.
- **Sempre os links dos PRs na ordem de Merge**, depois de mergear.
- Decisões em perguntas de escolha (chips), com a recomendada primeiro.
- "Sem pontas soltas": nada fica só na conversa; o que importa vai para o GitHub.
- **O Fable está pausado** desde 03/12/2026: nenhum revisor nem revisão de fase com o Fable até o Jean dizer. Os prompts
  pedem "revisor independente, sem o Fable".
- **A fila:** o que chega enquanto um programador trabalha entra na saas-standards#88 (o arquivo
  `fila/proximos-prompts.md` é só histórico). Se o Jean disser "stand-by", nada é aberto. Uma sessão de Claude Code que
  o próprio Jean abrir segue o jeito antigo: ele traz a resposta, e o orquestrador junta tudo no próximo prompt.
- **O programador (ADR 0019 e 0027):** um agente por tarefa, num clone novo só dele, só com a API REST do `gh` (o
  GraphQL não funciona no ambiente); termina os commits com as linhas de atribuição da sessão, abre o PR e para, sem
  revisor próprio. Vários rodam ao mesmo tempo, também no mesmo repositório, quando as tarefas não se cruzam; o prompt
  reserva os números de SQL, DEC e trava de cada um e diz a ordem do Merge.
- Segredo nunca vai para repositório, PR, Issue ou commit. Se o Jean mandar um segredo na conversa, não repetir.

## 4. Como dar o Merge

- [`scripts/merge.sh`](scripts/merge.sh) `<repositorio> <numero>`: troca a base para a `main` se o PR for empilhado,
  espera a última execução de cada workflow do último commit, para se alguma falhou e mergeia com squash (ADR 0016).
- [`scripts/merge_maria.sh`](scripts/merge_maria.sh) `<numero>`: o mesmo para o `marialuisa-sistema`: exige o Verificar
  (dispara se não rodou) e a última execução verde das conferências que o `paths` ativou (ADR 0016).
- [`scripts/esperar_publicar.sh`](scripts/esperar_publicar.sh): os dois scripts acima, depois do Merge, esperam a
  publicação daquele Merge acabar antes de seguir. O GitHub guarda só uma execução na fila do grupo `publicar` e cancela
  as outras, e a publicação cancelada não publica o que o push dela mudou (a Maria, 05/12/2026). Publicação que falhar
  para a fila.
- [`scripts/minutos.sh`](scripts/minutos.sh): os minutos de Actions nas últimas 24 horas. Com os repositórios públicos,
  as Actions não custam (ADR 0016, item 14); o limite de 60 minutos por dia só volta se um deles voltar a ser privado.
- **Pilha de PRs:** o Merge é no topo (`merge.sh <repo> <topo>`): ele muda a base do topo para a `main` e leva a
  pilha toda numa execução e numa publicação só; depois, conferir que cada PR de baixo ficou como entregue (ADR 0016,
  item 13). Se um PR da pilha precisa de ok ou de snapshot, ele entra antes, sozinho.
- **Antes de cada Merge,** conferir se a branch traz commits de outro PR aberto (comparar com a `main`), e não só a base
  (o erro de 01/12/2026 no RXSync).
- **Depois do Merge nos `-sistema`,** acompanhar a Action "Publicar" até o fim e ler o log: workflow que ficou
  desligado é urgente (no `marialuisa-sistema`, o caso de 03/12/2026: rodar a "Publicar" de novo pelo "Run workflow").
- **Publicação vermelha por falha de rede** (o n8n fora do ar, queda ou erro 5xx): rodar a "Publicar" de novo pelo
  "Run workflow" e esperar ficar verde antes do próximo Merge, em vez de deixar o Merge seguinte levar o que ficou para
  trás (a origem: [`fila/publicacao-trava-plano.md`](fila/publicacao-trava-plano.md), §3, e o rxsync-sistema#522).
- **A `main` é protegida** em 6 repositórios (a lista: `docs/protecao-da-main.md`) pela regra "proteger-main" do GitHub (ruleset ativo desde 09/12/2026,
  sem exceção para ninguém): ninguém apaga a `main` nem a força para trás. A regra não exige PR nem CI verde: o "tudo
  por PR" e o Merge só com a CI verde continuam sendo regra escrita (`CLAUDE.md`, ADR 0007), conferida por estes scripts.
- O proxy do orquestrador não muda configuração de repositório nem apaga branch (o Jean faz pelo GitHub).

## 5. Ferramentas que o orquestrador usa

- `gh` (a API do GitHub) para PRs, Actions e Issues.
- Os conectores de leitura: "n8n Maria Luísa (leitura)" e "n8n RXSync (leitura)"; o que existe está no
  [`mcp/registry.md`](../mcp/registry.md). Escrita sempre por PR.
- Os lembretes agendados da própria conversa. Tarefa de programação não vai para a agenda do Jean (decisão de 18/12/2026).
- As Actions que o orquestrador dispara pelo "Run workflow": a "Publicar" de cada `-sistema` (entrada `todos`) e, na
  primeira ronda do dia, a cópia e os testes do dia (ver [`automaticos.md`](automaticos.md), seção 3).

## 6. O que está em andamento

Não se escreve aqui: o retrato atual é a [saas-standards#88](https://github.com/BlushingMoonlight/saas-standards/issues/88).
O plano do material de vendas da RXSync, para quando entrar na fila, está em
[`fila/material-de-vendas.md`](fila/material-de-vendas.md).
