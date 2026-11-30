# ADR 0008 — Onde trabalhar: orquestrador, Claude Code, subagentes

- **Status:** aceito
- **Data:** 2026-11-30 (revisado em 30/11: mínimo pro Jean, revisão Fable por fase e merge delegado)

## Contexto
Jean programa só por iPad/Android, sem PC. Pergunta onde cada trabalho acontece e como usar agentes em paralelo sem conflito. E quer o mínimo de tarefas pra ele.

## Decisão — três superfícies, cada uma no que faz melhor
- **Orquestrador (o chat aberto no `saas-standards`):** decide, mantém os padrões/ADRs/`BACKLOG`, coordena o transversal, confere e **mergeia** os PRs, confere o alinhamento depois de cada merge e roda agentes de revisão. Não desenvolve feature; só escreve código pra **corrigir uma CI vermelha** num PR.
- **Claude Code por SaaS (ADR 0007):** o desenvolvimento acontece aqui. Clona o repo, lê o todo, roda `verificar.mjs`/testes/scripts, itera e abre PR. Um por SaaS, em paralelo.
- **Subagentes:** cada sessão pode abrir subagentes pra paralelizar (executar, pesquisar) e pra **revisão independente** antes do merge — o padrão "executa + confere".

## O mínimo possível pro Jean
- **Tudo que o orquestrador ou o Claude Code conseguem fazer, eles fazem:** merge (ver `standards/workflow.md`), atualizar Issues e tiques, documentos, `saas-standards`, conferir CI, ler banco/logs que estiverem ao alcance, preparar os prompts.
- **Ao Jean só sobra o que exige as mãos ou a decisão dele:** o que só se faz em painel sem acesso do Claude (Dokploy, n8n, Adminer, configurações de conta), as decisões de produto, de negócio e jurídicas, e o ok antes de PR que apaga dado em produção.
- Quando sobrar algo pro Jean, vem **passo a passo, pronto pra executar**, agrupado por lugar.

## Revisão Fable no fim de toda fase
- **Toda fase do `BACKLOG` termina com uma revisão independente feita por um agente no modelo Fable**, só leitura, procurando pontas soltas.
- **A fase só é marcada como fechada depois dessa revisão** e das correções que ela apontar.

## Regras
- **Paralelo só onde não há conflito:** SaaS diferentes, ou tarefas independentes no mesmo repo. **Transversal é serializado** (ADR 0007).
- **Merge:** pelo orquestrador, com CI verde, revisor sem bloqueio e conferência; vermelho é corrigido antes. Isto é merge **delegado pelo Jean e conferido**, não os agentes autônomos da última fase (ADR 0006).
- **Custo:** vários Opus em paralelo gastam rápido; usar paralelo onde economiza tempo de verdade.

## Consequências
- + Cada trabalho na ferramenta certa; paralelismo seguro; o Jean só entra onde é insubstituível.
- + Nenhuma fase fecha sem um olhar independente.
- − A trava humana do merge vira conferência do orquestrador; por isso a exceção do dado apagado em produção fica com o Jean.
