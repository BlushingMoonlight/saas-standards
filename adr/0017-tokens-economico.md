# ADR 0017 — Tokens de IA sem desperdício

Data: 05/12/2026. Pedido do Jean: o trabalho continua bem feito e sem bug, mas sem gastar tokens à toa e mais rápido.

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
7. **A IA dos produtos** (Maria, Rúbia, Dani, mordomo): o modelo mais barato que faz bem cada tarefa, com o contexto
   enxuto (só o que a resposta precisa), e cache de prompt onde o fornecedor oferecer. Trocar de modelo só com teste
   (como o "trocar modelo" da Maria).

O que nunca se corta para economizar: a pesquisa antes (ADR 0004), a conferência antes de empurrar, o revisor no que é
de risco e os testes do que o PR toca.
