# Manual da operação

## O que é isto
A operação tem vários SaaS que compartilham stack e jeito de trabalhar. Este repositório guarda tudo que é comum. Cada SaaS fica no seu próprio repositório, independente e clonável.

## Repositórios (8 no total: este, os dois da RXSync, o da AVX, o da Maria Luísa, o da Korda e o da Dinâmica de Corrida)
- `saas-standards` (este) — padrões globais. Privado.
- `{saas}` — site e app. `{saas}-sistema` — banco, n8n, scripts.

| Produto | Repos | Situação |
|---|---|---|
| RXSync | `rxsync`, `rxsync-sistema` | ativo, o mais maduro |
| AVX | `avxautomacao` | só o site no ar, com a Maria recebendo os contatos; o `avxautomacao-sistema` foi apagado em 09/12/2026, no fim do encerramento |
| Maria Luísa (agente secretária, uso pessoal) | `marialuisa-sistema` | criado em 01/12/2026; a parte do papel (Fase 5 adiantada) |
| Korda (volantes de competição) | `korda` | criado em 16/12/2026, público; só o site, no padrão do site da AVX; produto em especificação e simulação; ainda sem `-sistema` |
| Dinâmica de Corrida (app Android pessoal do Jean) | `dinamica-corrida` | criado em 17/12/2026, privado (a sessão só cria privados; o Jean pode torná-lo público); app Android que grava os sensores do celular e o GPS na corrida e exporta um `.zip` para a IA treinadora dele; **sem servidor, sem banco, sem n8n**, sem Dokploy nem VPS; dados de saúde nunca no repositório; build e instalador (APK) pelo GitHub Actions; sem `-sistema` |

Apagados em 30/11/2026 (Fase 1): a Central (`central`, `central-sistema`, `central-backup`) e o `rxsync-enterprise-evoluir` (projeto de um ex-cliente, DEC-221 do RXSync). Encerrado em 11/12/2026: o Toada (`toada` e `toada-sistema`, com o projeto `toada` do Dokploy), por decisão do Jean (ADR 0020); quem apaga é o Jean.

## Quem decide o quê
- **Transversal** (vários SaaS/plataforma): vira ADR em `adr/`. ADR vence DEC (ADR 0001).
- **Local** (um SaaS): fica como `DEC-NNN` no `docs/decisoes.md` do repo.
- Revisor de cada SaaS subordinado a este repositório.

## Onde trabalhar (ADR 0008)
**Orquestrador** (este chat): decide e coordena. **Claude Code por SaaS:** executa o código. **Subagentes:** paralelizam e revisam. Paralelo só sem conflito; transversal serializado.

## Fluxo de desenvolvimento
**Fluxograma → pesquisa de design → protótipo em HTML → código** (`standards/fluxograma.md`). Tudo por PR; o Merge é do orquestrador, depois do revisor e com a CI verde (PR que apaga dado em produção espera o ok do Jean) (`standards/workflow.md`, ADR 0008). Integração por MCP, leitura em produção; o Dokploy fica sem MCP e a infra é feita pelo Jean no painel, com passo a passo do orquestrador (`standards/mcp-first.md`, ADR 0005 e 0021); o banco de cada projeto é lido pelo n8n dele, num conector de leitura no molde da Maria. Docs em markdown padronizado (`standards/markdown.md`).

## Produtos
- **RXSync** — SaaS **multi-clínica**. Cliente ativo real: **a CLI-904**. O projeto de um ex-cliente saiu por inteiro (DEC-221: site, workflow 42 e as `demo_*` no `sql/107`); o **plano Enterprise e a API ficam**.
- **AVX Automação** — automação residencial, **local-first** (Raspberry por cliente). Produto na Fase 3.
- **Korda** — volantes de competição com tela e botões (designs GT e Fórmula, sem e com tela), um volante só com kit por carro: FuelTech, VW MQB e BMW G20 no lançamento; Ford e Porsche logo depois (`korda`, DEC-001 a DEC-008).

## "Central" (não confundir)
A Central pessoal/Pepper foi apagada. A **Central RXSync** é o painel admin **dentro** do RXSync e **fica**.

## Estado e roadmap
O estado transversal vive no **`BACKLOG.md`** deste repo — não na conversa.
