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

## "Tudo" quer dizer tudo (regra do Jean, 18/12/2026, 23h49)

7. **Quando o Jean pede "tudo o que falta"**, a resposta é a #88 inteira e mais nada fica de fora: não existe "só o
   desta etapa", "só a fila", "o resto está no brainstorm". Antes de responder, o orquestrador confere que a #88 está
   em dia com todas as fontes abaixo; se alguma fonte não foi conferida desde a última varredura, ele diz isso **no
   começo** da resposta, com o nome da fonte, e manda o prompt da varredura na mesma resposta. Nunca apresenta uma lista
   parcial como se fosse completa.
8. **As fontes que a varredura cobre (todas, sempre):**
   - no `saas-standards`: a #88; o `BACKLOG.md` inteiro; o `MANUAL.md`; o `orquestrador/brainstorm.md` inteiro; o
     `orquestrador/panorama.md`; todos os arquivos de `orquestrador/fila/` e `orquestrador/pesquisas/`; o que um ADR
     deixa "a fazer";
   - em cada repositório ativo: as Issues abertas; os PRs abertos; o `docs/questoes-abertas.md`; o
     `docs/onde-paramos.md`; os `docs/planos/`; as Pendências dos PRs mergeados; os "Pontos de atenção" do `docs/mapa/`;
   - as decisões do Jean nas conversas com o orquestrador, que entram na #88 no mesmo dia.
9. **Quando a varredura roda:** sempre que o Jean pedir "tudo", e no mínimo uma vez por semana. O resultado vai para a
   #88 (o que está aberto entra; o que já saiu sai, com o PR ou a DEC), e cada fonte que guardava pendência passa a
   apontar para a #88.
10. **Regra para as sessões:** pendência nova nunca nasce fora da #88. A sessão escreve as Pendências no PR, e o
    orquestrador as leva para a #88 no Merge; quem escrever "fica para depois" num documento sem item na #88 está
    criando uma pendência escondida, e a revisão bloqueia.

> **Nota de 19/12/2026:** o ADR 0025 diz o que entra na #88: só o que importa (defeito, cliente, dinheiro, segurança, dado de terceiro, lei ou decisão do Jean). O miúdo se corrige no PR ou é descartado.
