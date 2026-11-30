# ADR 0008 — Onde trabalhar: orquestrador, Claude Code, subagentes

- **Status:** aceito
- **Data:** 2026-11-30

## Contexto
Jean programa só por iPad/Android, sem PC. Pergunta onde cada trabalho acontece e como usar agentes em paralelo sem conflito.

## Decisão — três superfícies, cada uma no que faz melhor
- **Orquestrador (o chat aberto no `saas-standards`):** decide, mantém os padrões/ADRs/`BACKLOG`, coordena o transversal, roda agentes de revisão. **Não escreve código de produção.**
- **Claude Code por SaaS (ADR 0007):** o código acontece aqui. Clona o repo, lê o todo, roda `verificar.mjs`/testes/scripts, itera e abre PR. Um por SaaS, em paralelo.
- **Subagentes:** cada sessão pode abrir subagentes pra paralelizar (executar, pesquisar) e pra **revisão independente** antes do merge — o padrão "executa + confere" (ex.: a revisão Fable).

## Regras
- **Paralelo só onde não há conflito:** SaaS diferentes, ou tarefas independentes no mesmo repo. **Transversal é serializado** (ADR 0007).
- **Quem dá o merge é o Jean, depois do revisor** (`standards/workflow.md`). Auto-merge autônomo é a última fase (ADR 0006).
- **Custo:** vários Opus em paralelo gastam rápido; usar paralelo onde economiza tempo de verdade.

## Consequências
- + Cada trabalho na ferramenta certa; paralelismo seguro.
- − Exige disciplina de não misturar os papéis.
