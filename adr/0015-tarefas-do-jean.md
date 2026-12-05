# ADR 0015 — Tarefas do Jean: uma lista só

- **Status:** aceito (decisão do Jean, 04/12/2026, 22h35)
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
   como a toada-sistema#85) continuam como o detalhe daquele projeto, escritas pela sessão dele, e não são a lista: toda
   tarefa que estiver nelas entra também na saas-standards#2. O "não mantém lista própria" do item 2 quer dizer isto:
   nenhuma lista nova, e nenhuma tarefa do Jean só no projeto.
   A lista agrupa por quando; o passo a passo dentro de cada tarefa segue agrupado por lugar (ADR 0008).
4. **Fechar uma tarefa:** o Jean marca; o orquestrador confere (no GitHub, no conector ou com o Jean) e registra no
   projeto no próximo prompt ou PR. Tarefa que deixa de existir sai da lista com uma linha dizendo por quê.
5. A seção do `BACKLOG.md` que antes listava o que "Precisa do Jean" passa a ser só contexto ("Pendências
   transversais"); as tarefas dela foram para a saas-standards#2.
6. **Agenda (Jean, 05/12/2026):** toda tarefa com dia vira também um evento no Google Agenda do Jean, com "[Tarefa]" no começo do título, o horário de Brasília (`America/Sao_Paulo`), um lembrete de 10 a 15 minutos e o link da saas-standards#2 na descrição. Tarefas do mesmo dia e do mesmo assunto ficam num evento só. Quando a data muda, o orquestrador muda o evento; quando a tarefa sai ou é feita, o evento sai ou fica no passado. O orquestrador faz isso sempre que mexe na lista (ele não roda sozinho fora das conversas).
7. O bloco do `saas-standards` (`templates/CLAUDE.md`, v10) ganha a linha "Tarefas do Jean", e todos os repositórios
   recebem o bloco v10.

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
