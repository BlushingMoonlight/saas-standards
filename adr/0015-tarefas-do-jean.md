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
   onde está o passo a passo. Uma Issue de projeto que já era lista de tarefas do Jean (a rxsync-sistema#167) continua
   como o detalhe daquele projeto e não é a lista: o que estiver nela entra também na saas-standards#2.
4. **Fechar uma tarefa:** o Jean marca; o orquestrador confere (no GitHub, no conector ou com o Jean) e registra no
   projeto no próximo prompt ou PR. Tarefa que deixa de existir sai da lista com uma linha dizendo por quê.
5. **Lembretes:** tarefa com dia e hora ganha também um lembrete agendado na conversa do orquestrador.
6. O bloco do `saas-standards` (`templates/CLAUDE.md`, v10) ganha a linha "Tarefas do Jean", e todos os repositórios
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
