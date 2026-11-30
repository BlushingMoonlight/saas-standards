# Fluxo de desenvolvimento (nos repos de SaaS)

Baseado no que RXSync e Boora já fazem. Vale pros **repos de SaaS**; o próprio `saas-standards` segue o ADR 0007 (commit direto, aprovação do Jean na conversa).

- **Tudo por Pull Request, em português**, pequeno e legível no iPad. Modelo em `.github/pull_request_template.md`.
- **Nunca merge nem push direto na `main`.** Quem dá o Merge é o **Jean**, depois de um **revisor** (outro Claude) e **com a CI verde**. Exceção: os commits `[backup]` das Actions e o toque em `.github/backup-agora`.
- **Antes de abrir o PR:** rodar o `verificar.mjs` (ou o conferidor do repo) e a bateria de testes.
- **PR em par:** quando a entrega mexe no `{saas}` e no `{saas}-sistema`, os dois PRs se citam e dizem a **ordem do Merge**.
- **Fluxograma primeiro:** PR que muda comportamento atualiza o fluxograma no mesmo PR (ver `fluxograma.md`).
- **Decisões locais** viram `DEC-NNN` em `docs/decisoes.md`; decisão que muda outra marca a antiga como substituída. Transversal é ADR (ver ADR 0001).
- **Nada que você não sabe entra como decidido:** vai pra "Questões abertas para o Jean".
- A `main` não é protegida por GitHub (plano grátis); estas regras fazem esse papel.

## Alinhamento perfeito (nenhuma doc atrasada)
A documentação nunca fica um passo atrás do que está no ar. Por isso:

1. **O PR descreve o mundo como ele fica DEPOIS do merge.** Tudo que o PR muda (`CLAUDE.md`, mapa, inventário, LGPD, contagens, "Onde paramos") é escrito no estado final: "saiu", "foi apagado", "concluída". Nunca "aberto", "vai sair", "em andamento" sobre o próprio PR.
2. **Trabalho em vários PRs:** cada PR deixa os docs certos para o momento depois do *seu* merge; o **último** PR fecha tudo (tira a tarefa da fila, atualiza contagens, encerra os pontos de atenção).
3. **O que não dá pra pré-escrever** (Issues, índice, tarefas do Jean) é atualizado **logo depois do merge, na mesma sessão**. O trabalho só termina quando o fechamento foi feito.
4. **Coisa que o Jean faz à mão** (n8n, Dokploy, Adminer) entra na tarefa dele com a conferência de "feito", e a doc só diz "feito" depois da conferência.
5. **O orquestrador confere o alinhamento depois de cada merge** (repo, Issues e `saas-standards`) antes de dar a etapa por fechada. Divergência vira correção na hora, não pendência.
