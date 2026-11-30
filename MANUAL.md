# Manual da operação

## O que é isto
A operação tem vários SaaS que compartilham stack e jeito de trabalhar. Este repositório guarda tudo que é comum. Cada SaaS fica no seu próprio repositório, independente e clonável.

## Repositórios (10 no total)
- `saas-standards` (este) — padrões globais. Privado.
- `{saas}` — site e app. `{saas}-sistema` — banco, n8n, scripts.

| Produto | Repos | Situação |
|---|---|---|
| RXSync | `rxsync`, `rxsync-sistema` | ativo, o mais maduro |
| Boora | `boora`, `boora-sistema` | servidor na Fase 3 |
| AVX | `avxautomacao` | só o site por enquanto |
| Central (pessoal/Pepper) | `central`, `central-sistema`, `central-backup` | **a deletar** (ver `standards/decommission.md`) |
| — | `rxsync-enterprise-evoluir` | **a remover** (projeto do Dr. André; ADR 0002, plano na #267) |

## Quem decide o quê
- **Transversal** (vários SaaS/plataforma): vira ADR em `adr/`. ADR vence DEC (ADR 0001).
- **Local** (um SaaS): fica como `DEC-NNN` no `docs/decisoes.md` do repo.
- Revisor de cada SaaS subordinado a este repositório.

## Onde trabalhar (ADR 0008)
**Orquestrador** (este chat): decide e coordena. **Claude Code por SaaS:** executa o código. **Subagentes:** paralelizam e revisam. Paralelo só sem conflito; transversal serializado.

## Fluxo de desenvolvimento
**Fluxograma → pesquisa de design → Figma → código** (`standards/fluxograma.md`). Tudo por PR, Merge só do Jean após revisor (`standards/workflow.md`). Integração por MCP, leitura em produção (`standards/mcp-first.md`). Docs em markdown padronizado (`standards/markdown.md`).

## Produtos
- **RXSync** — SaaS **multi-clínica**. Cliente ativo real: **Dra. Regina**. O **projeto do Dr. André** (demonstração sob medida) será **removido** (ADR 0002, plano na #267); o **plano Enterprise e a API ficam**.
- **Boora** — app de academia com IA personal trainer ("Dani"). Servidor na Fase 3.
- **AVX Automação** — automação residencial, **local-first** (Raspberry por cliente). Produto na Fase 3.

## Duas "Centrais" (não confundir)
- **Central** (projeto pessoal/Pepper): a ser deletada.
- **Central RXSync**: painel admin **dentro** do RXSync — **fica**.

## Estado e roadmap
O estado transversal vive no **`BACKLOG.md`** deste repo — não na conversa.
