# ADR 0019 — O programador aberto pelo orquestrador

> **Nota de 23/12/2026:** os itens 3 (um programador por repositório) e 8 (no máximo 6 por dia) foram trocados pelo [ADR 0027](0027-varios-programadores.md). A "#2" e a "fila" das consequências são hoje a saas-standards#88 (ADR 0024).

11/12/2026 (horário de Brasília). Decisão do Jean. Vale para todos os repositórios.

## Contexto

Até 11/12, o Jean fazia o meio de campo: o orquestrador escrevia o prompt, o Jean colava numa sessão do Claude Code,
trazia a resposta de volta e o orquestrador mergeava. Cada volta dependia do Jean estar olhando.

Duas alternativas foram testadas e ficaram de fora:

- **A tarefa agendada que abre uma sessão nova** (`create_trigger` mais `fire_trigger`): a criação falhou, porque a tarefa
  herda os repositórios do ambiente da conversa, e esse ambiente ainda listava um repositório apagado.
- **O Duet como programador:** ficou só como opção; não programa para o orquestrador.

## Decisão

1. **O orquestrador abre o programador dentro da própria conversa**, como um agente do Claude Code em segundo plano, um
   por tarefa. Ele recebe um prompt completo (o objetivo, o "pronto quando" e o teto), trabalha num clone novo em
   `/home/claude/prog/<repositório>`, segue o `CLAUDE.md` do repositório, abre o PR e para.
2. **Um programador novo a cada tarefa**, para economizar tokens. O mesmo programador só continua quando é para corrigir
   o PR que ele acabou de abrir.
3. **Um programador por vez em cada repositório**, para um não pisar no trabalho do outro. Repositórios diferentes podem
   rodar em paralelo.
4. **O orquestrador é avisado quando o programador termina** e faz o resto: o revisor independente (Sonnet ou Opus pelo
   risco, nunca o Fable), a CI, o Merge, o próximo prompt da fila e uma notificação no celular do Jean.
5. **O programador não abre subagentes.** A revisão independente é sempre do orquestrador, num agente separado que não
   viu o trabalho.
6. **O Merge continua do orquestrador.** Ele pode delegar o Merge a um programador só numa tarefa de integração escrita
   (por exemplo, juntar uma pilha de PRs), com as mesmas condições: a CI verde, a ordem escrita e parar em qualquer
   decisão, dado apagado ou CI vermelha duas vezes.
7. **Para o Jean, só o que precisa dele:** uma decisão, o "pode", o ok para apagar dado, um segredo e o teste à mão. O
   orquestrador pergunta e notifica; o Jean não cola mais prompt nem traz resposta.
8. **Paradas do ciclo:** a fila daquele repositório acabou; precisa do Jean; CI vermelha duas vezes no mesmo PR; no
   máximo 6 programadores por repositório por dia.
9. **As sessões de Claude Code abertas pelo Jean** continuam valendo como antes (ele traz a resposta, o orquestrador
   junta tudo no próximo prompt), mas deixam de ser o padrão.

## Consequências

- O bloco do `CLAUDE.md` vai à v15: a sessão que programa pode ser um agente aberto pelo orquestrador, que não abre
  subagentes e deixa a revisão para ele.
- O `orquestrador/LEIA-ME.md` diz como abrir o programador e o revisor.
- Cada volta de trabalho fica no contexto do orquestrador. Quando a conversa fica grande, ele resume e continua, e o
  estado vivo mora no GitHub (a fila, o panorama e a #2), não na conversa.
