# ADR 0018 — Começo, meio e fim

> **Nota de 23/12/2026:** o item 2 mudou pelo [ADR 0025](0025-zerar-a-fila.md): o achado miúdo se corrige no próprio PR ou é descartado; só o que importa vai para as Pendências do PR e para a saas-standards#88.

Data: 10/12/2026. Pedido do Jean: o trabalho estava se estendendo sem fim. Cada tarefa abria outras três, cada prompt
levava duas ou três horas, e o que o cliente esperava (a resposta a uma clínica, pedida em 09/12 à tarde) ficava para
depois por mais de 24 horas.

## Decisão

Vale para o orquestrador e para as sessões de Claude Code de todos os projetos:

1. **Toda tarefa nasce com o fim escrito:** o prompt diz o que é entregue e quando está pronto ("pronto quando ...").
   Chegou lá, a sessão para e responde, mesmo que veja mais coisa para melhorar.
2. **O que aparece no caminho vai para a fila, não para o trabalho de agora.** Achado novo que não impede o fim
   combinado é anotado (na fila do orquestrador ou nas Pendências do PR) e não vira PR, agente nem pergunta nesta
   rodada. Só entra na hora o que é urgente de verdade: segurança, dado de paciente ou de terceiro, cliente parado
   (sem atendimento) ou dinheiro.
3. **Prompt pequeno, com teto de 1 hora:** no máximo 3 itens, e que caiba em 1 hora de sessão. O que passar disso vira
   o próximo prompt, na ordem da fila. **O teto é duro** (pedido do Jean, 10/12 às 19h14, depois de uma sessão de 4
   horas): perto de 1 hora, a sessão para onde estiver, abre o PR com o que está pronto e conferido (ou diz o que fez,
   se não deu PR) e lista o que faltou, para o orquestrador pôr na fila. Nunca passa de 1 hora para terminar.
4. **O cliente vem antes da melhoria:** quando um cliente espera uma resposta ou uma ação, ela sai com o que já existe.
   A melhoria de sistema que surgir por causa dele vai para a fila, a não ser que sem ela a resposta fique errada.
5. **A sessão não espera a CI longa para responder:** abre o PR, diz o que falta rodar e para; o orquestrador acompanha
   a CI e dá o Merge.
6. **O que mais come tempo fica de fora da rodada:** uma rodada de revisor por PR (o bloqueio é corrigido e o mesmo
   revisor confere de novo, sem revisores novos); só os testes do que mudou (o completo e o ensaio longo ficam para a
   CI ou para o fim da pilha); nada de esperar a CI, a publicação ou a resposta de alguém dentro da sessão.
7. **O orquestrador corta antes de mandar:** junta o que está pendente, mas manda só o que cabe no item 3, e não abre
   frente nova com o Jean sem perguntar se é agora ou na fila.

## Consequências

- Menos PRs grandes e menos rodadas de revisor por prompt; a fila cresce, mas cada item tem dono e ordem.
- O bloco do `CLAUDE.md` passou à v12 com uma linha sobre isto, e à v13 com o teto duro de 1 hora (10/12); cada repositório atualiza o bloco no próximo PR dele.
