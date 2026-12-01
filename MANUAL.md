# Manual da operação

## O que é isto
A operação tem vários SaaS que compartilham stack e jeito de trabalhar. Este repositório guarda tudo que é comum. Cada SaaS fica no seu próprio repositório, independente e clonável.

## Repositórios (6 no total)
- `saas-standards` (este) — padrões globais. Privado.
- `{saas}` — site e app. `{saas}-sistema` — banco, n8n, scripts.

| Produto | Repos | Situação |
|---|---|---|
| RXSync | `rxsync`, `rxsync-sistema` | ativo, o mais maduro |
| Boora | `boora`, `boora-sistema` | servidor na Fase 3; o nome está sendo revisto (os domínios principais e um app "Boora" já existem) |
| AVX | `avxautomacao`, `avxautomacao-sistema` | o site no ar; o sistema (privado, criado em 01/12/2026) começa pelo fluxograma na Fase 3 |
| Maria Luísa (agente secretária, uso pessoal) | `marialuisa-sistema` | criado em 01/12/2026; a parte do papel (Fase 5 adiantada) |

Apagados em 30/11/2026 (Fase 1): a Central (`central`, `central-sistema`, `central-backup`) e o `rxsync-enterprise-evoluir` (projeto do Dr. André, DEC-221 do RXSync).

## Quem decide o quê
- **Transversal** (vários SaaS/plataforma): vira ADR em `adr/`. ADR vence DEC (ADR 0001).
- **Local** (um SaaS): fica como `DEC-NNN` no `docs/decisoes.md` do repo.
- Revisor de cada SaaS subordinado a este repositório.

## Onde trabalhar (ADR 0008)
**Orquestrador** (este chat): decide e coordena. **Claude Code por SaaS:** executa o código. **Subagentes:** paralelizam e revisam. Paralelo só sem conflito; transversal serializado.

## Fluxo de desenvolvimento
**Fluxograma → pesquisa de design → Figma → código** (`standards/fluxograma.md`). Tudo por PR; o Merge é do orquestrador, depois do revisor e com a CI verde (PR que apaga dado em produção espera o ok do Jean) (`standards/workflow.md`, ADR 0008). Integração por MCP, leitura em produção; o Dokploy fica sem MCP e a infra é feita pelo Jean no painel, com passo a passo do orquestrador (`standards/mcp-first.md`, ADR 0005). Docs em markdown padronizado (`standards/markdown.md`).

## Produtos
- **RXSync** — SaaS **multi-clínica**. Cliente ativo real: **Dra. Regina**. O projeto do Dr. André saiu por inteiro (DEC-221: site, workflow 42 e as `demo_*` no `sql/107`); o **plano Enterprise e a API ficam**.
- **Boora** — app de academia com IA personal trainer ("Dani"). Servidor na Fase 3.
- **AVX Automação** — automação residencial, **local-first** (Raspberry por cliente). Produto na Fase 3.

## "Central" (não confundir)
A Central pessoal/Pepper foi apagada. A **Central RXSync** é o painel admin **dentro** do RXSync e **fica**.

## Estado e roadmap
O estado transversal vive no **`BACKLOG.md`** deste repo — não na conversa.
