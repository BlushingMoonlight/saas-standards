# ADR 0015 — Tarefas do Jean: uma lista só

- **Status:** substituído pelo ADR 0024 (18/12/2026): as tarefas do Jean passaram para a lista única, a saas-standards#88
- **Data:** 2026-12-04

## Contexto

O que o Jean faz à mão (um ok, uma chave, um passo no Dokploy, uma mensagem, uma revisão) ficava espalhado: nas linhas do
`BACKLOG.md`, nas Issues de cada repositório (a #167 do RXSync, o índice da Maria, o do Toada, o da AVX), nas questões
abertas e no fim das respostas das sessões. Não havia um lugar só para ele ver tudo, e o orquestrador montava a lista de
cabeça.

## Decisão

1. **A lista única é a Issue "Tarefas do Jean"** deste repositório ([saas-standards#2](https://github.com/BlushingMoonlight/saas-standards/issues/2)):
   uma caixa de marcar por tarefa, agrupada por quando (hoje, amanhã, dia marcado, sem data), com o projeto no começo e
   o link do PR ou da Issue de onde ela veio. O Jean marca pelo iPad.
2. **Só o orquestrador escreve nela.** As sessões do Claude Code não mantêm lista própria das tarefas do Jean: no fim de
   cada resultado, escrevem "O que o Jean faz à mão" (só o obrigatório, passo a passo), e o orquestrador põe na lista.
3. **Os detalhes ficam no projeto.** A tarefa na lista é curta e aponta para o PR, a Issue ou o documento do projeto,
   onde está o passo a passo. As Issues de projeto que já guardavam tarefas do Jean (a rxsync-sistema#167, os índices
   de cada projeto (o Toada foi encerrado em 11/12/2026, ADR 0020)) continuam como o detalhe daquele projeto, escritas pela sessão dele, e não são a lista: toda
   tarefa que estiver nelas entra também na saas-standards#2. O "não mantém lista própria" do item 2 quer dizer isto:
   nenhuma lista nova, e nenhuma tarefa do Jean só no projeto.
   A lista agrupa por quando; o passo a passo dentro de cada tarefa segue agrupado por lugar (ADR 0008).
4. **Fechar uma tarefa:** o Jean marca; o orquestrador confere (no GitHub, no conector ou com o Jean) e registra no
   projeto no próximo prompt ou PR. Tarefa que deixa de existir sai da lista com uma linha dizendo por quê.
5. A seção do `BACKLOG.md` que antes listava o que "Precisa do Jean" passa a ser só contexto ("Pendências
   transversais"); as tarefas dela foram para a saas-standards#2.
6. **Agenda (Jean, 05/12/2026; refeito em 09/12/2026):** a lista e o Google Agenda do Jean andam sincronizados. Cada
   tarefa com data é **um evento só dela** (nunca um evento por dia com várias tarefas dentro), com "[Tarefa]" no
   começo do título, o horário de Brasília (`America/Sao_Paulo`), um lembrete de 10 a 15 minutos, o passo a passo
   curto e o link da saas-standards#2 na descrição. O orquestrador escolhe o dia e o horário e põe as tarefas sem data
   da lista em horários livres. Quando a data muda, o evento muda; quando a tarefa sai, o evento sai. **Tarefa feita
   com atraso:** quando o Jean faz, o evento vai para o dia e a hora em que foi feita de verdade; tarefa não feita vai
   para a frente. O passado fica sem marca de feito. O orquestrador faz isso sempre que mexe na lista (ele não roda
   sozinho fora das conversas).
7. O bloco do `saas-standards` (`templates/CLAUDE.md`, v10) ganha a linha "Tarefas do Jean", e todos os repositórios
   recebem o bloco v10.

8. **Conferência (Jean, 09/12/2026, depois de a aprovação do site novo da AVX ficar parada sem aviso):** entra na
   lista também o que espera o Jean nos planos e nas questões dos projetos (aprovar uma prancheta, responder uma
   Q-NNN, um ok de texto), não só o que as sessões mandam no "O que o Jean faz à mão". Quando o Jean pergunta o que
   falta, o orquestrador relê a lista e os planos (`docs/planos/` e as questões abertas de cada projeto) antes de
   responder. Todo dia de trabalho começa com a lista conferida contra os planos: o que acabou sai, o que mudou de
   projeto (como o fechamento da AVX) sai ou muda no mesmo dia, e a lista fica só com o que está aberto, em quatro
   partes: esta semana, depois, antes de liberar ao público e o que se repete.

```mermaid
flowchart TD
    S[Sessão do Claude Code termina um trabalho] -->|"O que o Jean faz à mão"| O[Orquestrador]
    Q[Questão aberta, ok de PR, janela, lembrete] --> O
    O -->|escreve a tarefa curta, com o link| L["Issue saas-standards#2: Tarefas do Jean"]
    L -->|o Jean abre no iPad| J[Jean faz e marca]
    J --> C{Orquestrador confere}
    C -->|feito| R[Registra no projeto: prompt, PR ou Issue]
    C -->|faltou algo| L
```

## Consequências

- Um lugar só para o Jean; nenhuma tarefa dele fica só na conversa.
- Mais um passo para o orquestrador a cada resultado de sessão (copiar as tarefas para a lista).
- As sessões deixam de criar listas novas de tarefas do Jean nos repositórios delas.
