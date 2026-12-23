# Fluxo de desenvolvimento (nos repos de SaaS)

Baseado no que RXSync e Maria Luísa já fazem. Vale para todos os repositórios, o `saas-standards` inclusive (ele não tem CI nem `verificar.mjs`: o que vale nele é o PR e o revisor).

- **Tudo por Pull Request, em português**, pequeno e legível no iPad. Modelo em `.github/pull_request_template.md`.
- **Nunca push direto na `main`.** Exceção: os commits `[backup]` das Actions e o toque em `.github/backup-agora`.
- **Antes de abrir o PR:** rodar o `verificar.mjs` (ou o conferidor do repo) e a bateria de testes, e abrir um **revisor** independente.
- **PR em par:** quando a entrega mexe no `{saas}` e no `{saas}-sistema`, os dois PRs se citam e dizem a **ordem do Merge**.
- **Fluxograma primeiro:** PR que muda comportamento atualiza o fluxograma no mesmo PR (ver `fluxograma.md`).
- **Decisões locais** viram `DEC-NNN` em `docs/decisoes.md`; decisão que muda outra marca a antiga como substituída. Transversal é ADR (ver ADR 0001).
- **Nada que você não sabe entra como decidido:** vai pra "Questões abertas para o Jean".
- A `main` é protegida em todos os repositórios pela regra "proteger-main" do GitHub (ativa desde 09/12/2026, sem exceção): ninguém apaga a `main` nem a força para trás. A regra não exige PR nem CI verde; o "nunca push na `main`" e o Merge com a CI verde seguem sendo estas regras escritas.

## Quem dá o merge (decisão do Jean, 30/11/2026)
- **O orquestrador dá o merge**, na ordem certa, depois de: (1) conferir o PR (escopo, guardrails, alinhamento); (2) revisor independente sem bloqueio; (3) **CI verde**.
- **CI vermelha:** o orquestrador investiga e corrige (no próprio PR, com revisor, nunca na `main`) até ficar verde. Não mergeia vermelho.
- **Única exceção — PR que apaga dado em produção** (`DROP`, exclusão de dados, `sql/` destrutivo): antes do merge, o orquestrador pede o ok do Jean e a confirmação de que o **snapshot da Hostinger é do dia**.
- Depois de todo merge: conferir o "Publicar" (quando houver) e o alinhamento (seção abaixo), e avisar o Jean do que entrou.

## Alinhamento perfeito (nenhuma doc atrasada)
A documentação nunca fica um passo atrás do que está no ar. Por isso:

1. **O PR descreve o mundo como ele fica DEPOIS do merge.** Tudo que o PR muda (`CLAUDE.md`, mapa, inventário, LGPD, contagens, "Onde paramos") é escrito no estado final: "saiu", "foi apagado", "concluída". Nunca "aberto", "vai sair", "em andamento" sobre o próprio PR.
2. **Trabalho em vários PRs:** cada PR deixa os docs certos para o momento depois do *seu* merge; o **último** PR fecha tudo (tira a tarefa da fila, atualiza contagens, encerra os pontos de atenção).
3. **O que não dá pra pré-escrever** (Issues, índice, tarefas do Jean) é atualizado **logo depois do merge, na mesma sessão**. O trabalho só termina quando o fechamento foi feito.
4. **Coisa que o Jean faz à mão** (n8n, Dokploy, Adminer) entra na tarefa dele com a conferência de "feito", e a doc só diz "feito" depois da conferência.
5. **O orquestrador confere o alinhamento depois de cada merge** (repo, Issues e `saas-standards`) antes de dar a etapa por fechada. Divergência vira correção na hora, não pendência.

## Datas
Toda data escrita em doc, DEC, ADR, Issue ou PR é a do **horário de Brasília** (America/Sao_Paulo), não a UTC do GitHub: um merge às 22h de 30/11 é "30/11", mesmo que o GitHub mostre 01/12.
