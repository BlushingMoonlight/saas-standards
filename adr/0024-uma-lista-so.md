# ADR 0024 — Uma lista só para tudo o que falta

- **Status:** aceito (decisão do Jean, 18/12/2026, 23h48); substitui o ADR 0015 (a lista separada das tarefas do Jean)
- **Data:** 2026-12-18

## Contexto

O que faltava fazer ficava espalhado: a fila (saas-standards#88), as tarefas do Jean (saas-standards#2), o
`BACKLOG.md`, o `orquestrador/brainstorm.md` (a tabela da seção 7.8 e a "segunda etapa"), os arquivos de
`orquestrador/fila/`, as questões abertas, os planos e as Issues de cada repositório. Em 18/12/2026, ao pedir "tudo o que
falta", o Jean recebeu uma lista que deixava itens de fora, porque eles moravam em lugares que a fila não cobria.

## Decisão

1. **A lista única é a Issue saas-standards#88.** Tudo o que falta, de todos os projetos, mora só nela: o que é do
   programador, o que é do Jean (a seção "Tarefas do Jean", no topo) e o que está em espera por decisão dele. O que não
   está na #88 não está em aberto.
2. **A saas-standards#2 foi fechada** e o conteúdo dela passou para a seção "Tarefas do Jean" da #88.
3. **Nenhum outro lugar guarda pendência.** O `BACKLOG.md`, o `brainstorm.md`, os arquivos de `orquestrador/fila/` e
   `orquestrador/pesquisas/`, as questões abertas, os planos e as Issues de projeto guardam só contexto, detalhe e
   histórico. Pendência achada em qualquer um deles entra na #88 no mesmo dia, com o link de onde veio.
4. **Só o orquestrador escreve na #88.** As sessões terminam cada resultado com "O que o Jean faz à mão" e com as
   Pendências do PR; o orquestrador leva tudo para a #88 logo depois do Merge e tira dela o que saiu.
5. **Quando o Jean pede "tudo o que falta"**, a resposta sai da #88, inteira, numerada, sem esconder nada em "segunda
   etapa" ou "depois".
6. O bloco do `saas-standards` (`templates/CLAUDE.md`) aponta para a #88 no lugar da #2; os repositórios recebem o bloco
   novo no próximo PR de cada um.
