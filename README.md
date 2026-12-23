# saas-standards

Fonte única da verdade da operação. Padrões, decisões (ADRs), nomenclatura de MCPs, regras de design e o manual de como tudo funciona.

Este repositório é a **cabeça da operação**. Quem opera a plataforma inteira lê daqui. Cada SaaS é independente e clonável, e inclui o bloco de padrões no seu próprio `CLAUDE.md`.

## Índice
- `MANUAL.md` — como a operação inteira funciona
- `BACKLOG.md` — estado transversal (roadmap, pendências, decisões)
- `standards/` — `fluxograma.md`, `workflow.md`, `markdown.md`, `repo-structure.md`, `naming.md`, `mcp-first.md`, `decommission.md`
- `adr/` — decisões de arquitetura (0001 a 0027)
- `mcp/registry.md` — registro dos MCPs (com o nome real na sessão)
- `skills/` — backlog de skills do Claude Code
- `templates/` — bloco de CLAUDE.md, `.gitignore` e README modelo, o modelo do conhecimento da Maria e os kits de entrada
- `docs/protecao-da-main.md` — a proteção da `main` dos repositórios públicos (o que está ligado e o desenho que não foi adotado)

## Princípios
1. **Fonte única da verdade.** Decisão transversal mora aqui, versionada, nunca numa conversa.
2. **Fluxograma antes do design; protótipo em HTML antes do código.**
3. **Git é a única via de escrita em produção; MCP é leitura/rascunho.**
4. **Menos complexidade, nunca menos capacidade.**

## Idioma
Documentação em português. Código: legado e sistemas atuais ficam em **português** (o `verificar.mjs` exige); inglês só pra coisa nova e neutra. Ver `standards/repo-structure.md`.
