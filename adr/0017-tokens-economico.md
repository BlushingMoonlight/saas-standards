# ADR 0017 — Tokens de IA sem desperdício

Data: 05/12/2026 (itens 8 a 12 em 07/12/2026). Pedido do Jean: o trabalho continua bem feito e sem bug, mas sem gastar tokens à toa e mais rápido.

## Decisão

Vale para as sessões de Claude Code de todos os projetos e para o orquestrador:

1. **Ler só o necessário:** procurar com `grep`/`rg` e ler o trecho que importa, não o arquivo inteiro; não reler o que
   já foi lido na mesma sessão sem motivo.
2. **Um revisor independente por pilha, não por PR:** o revisor lê a pilha inteira uma vez, quando o topo fica pronto.
   PR que muda só documento ou texto não precisa de revisor próprio (entra na revisão da pilha). O que é travado, apaga
   dado, mexe em segurança, em dinheiro ou em dado de saúde continua com revisor próprio.
3. **Agentes em paralelo só quando economizam tempo de verdade** (trabalho grande e independente); nunca para tarefa
   pequena.
4. **Testes:** antes de cada push, rodar o que o PR toca (item 12 do ADR 0016); a suíte inteira só no topo da pilha.
5. **Relatórios curtos:** o que entrou, os links em ordem de Merge e o que o Jean faz à mão. Sem narrar cada passo.
6. **Sem retrabalho por dúvida:** quando faltar uma decisão do Jean, perguntar no relatório em vez de fazer duas
   versões.
7. **A IA dos produtos** (Maria, Rúbia; a Dani saiu com o Toada, encerrado em 11/12/2026, ADR 0020): o modelo mais barato que faz bem cada tarefa, com o contexto
   enxuto (só o que a resposta precisa), e cache de prompt onde o fornecedor oferecer. Trocar de modelo só com teste
   (como o "trocar modelo" da Maria).

8. **O contexto fixo pequeno** (decisão do Jean de 07/12/2026, pela pesquisa em `orquestrador/pesquisas/tokens.md`):
   o `CLAUDE.md` de cada repositório fica abaixo de 200 linhas e só com regra que vale sempre; histórico ("Onde
   paramos"), listas longas (tabelas, colunas) e passo a passo saem para documentos lidos sob demanda, com um ponteiro.
   Corte só com a prova de que nada muda: as mesmas tarefas fixas, em sessão nova, com o mesmo modelo, antes e depois,
   com as respostas comparadas; o que mudar a resposta volta.
9. **Decisões por índice:** cada repositório gera sozinho um índice curto das DEC (e das travas) vigentes, com o número,
   uma linha e onde está; as sessões leem o índice e buscam o trecho, nunca o `decisoes.md` inteiro. As decisões
   substituídas não entram no índice.
10. **Cache de prompt de verdade na IA dos produtos:** o texto fixo (instruções, manual, conhecimento) vai primeiro e
    igual em toda chamada, com o ponto de cache no fim dele, e a parte que muda (a conversa) depois. Conferir pelos campos
    `cache_creation_input_tokens` e `cache_read_input_tokens` da resposta; o nó nativo do n8n que põe o cache na
    mensagem do usuário não serve (relato de 27/10/2026), e no lugar entra a chamada direta com `cache_control`.
11. **Revisor pelo risco:** o revisor independente do PR simples roda no Sonnet; o do que é travado, apaga dado, mexe
    em segurança, dinheiro, lei ou dado de saúde, no Opus. O ensaio completo (como o da empresa da Maria) roda uma vez,
    no fim; depois de cada correção, só os casos afetados.
12. **Sessões curtas:** o orquestrador começa uma conversa nova por dia (ou ao fechar um assunto grande), a partir do
    `BACKLOG.md` e da fila, com uma nota de passagem; nas sessões, `/clear` entre assuntos sem ligação.

O que nunca se corta para economizar: a pesquisa antes (ADR 0004), a conferência antes de empurrar, o revisor no que é
de risco e os testes do que o PR toca.
