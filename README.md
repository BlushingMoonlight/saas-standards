# saas-standards

Fonte única da verdade da operação. Padrões, decisões (ADRs), nomenclatura de MCPs, regras de Figma e o manual de como tudo funciona.

Este repositório é a **cabeça da operação**. Quem opera a plataforma inteira lê daqui. Cada SaaS é independente e clonável, e inclui o bloco de padrões no seu próprio `CLAUDE.md`.

## Índice
- `MANUAL.md` — como a operação inteira funciona
- `BACKLOG.md` — estado transversal (roadmap, pendências, decisões abertas)
- `standards/` — `fluxograma.md`, `workflow.md`, `repo-structure.md`, `naming.md`, `figma-first.md`, `mcp-first.md`, `decommission.md`, `factory-reset.md`
- `adr/` — decisões de arquitetura (0001 a 0007)
- `mcp/registry.md` — registro dos MCPs (com o nome real na sessão)
- `skills/` — backlog de skills do Claude Code
- `templates/` — bloco de CLAUDE.md, `.gitignore` e README modelo

## Princípios
1. **Fonte única da verdade.** Decisão transversal mora aqui, versionada, nunca numa conversa.
2. **Fluxograma antes do design; Figma antes do código.**
3. **Git é a única via de escrita em produção; MCP é leitura/rascunho.**
4. **Menos complexidade, nunca menos capacidade.**

## Idioma
Documentação em português. Código: o legado e os sistemas atuais ficam em **português** (como já são, e o `verificar.mjs` exige); inglês só pra coisa nova e neutra. Ver `standards/repo-structure.md`.
