# saas-standards

Fonte única da verdade da operação. Padrões, decisões (ADRs), nomenclatura de MCPs, regras de Figma e o manual de como tudo funciona.

Este repositório é a **cabeça da operação**. Quem opera a plataforma inteira lê daqui. Cada SaaS é independente e clonável, e referencia estes padrões pelo seu próprio `CLAUDE.md`.

## Índice
- `MANUAL.md` — como a operação inteira funciona
- `standards/` — padrões de repo, nomenclatura, Figma-first, MCP-first
- `adr/` — decisões de arquitetura (Architecture Decision Records)
- `mcp/registry.md` — registro e nomes de todos os MCPs
- `skills/` — mapa das skills do Claude Code
- `templates/` — CLAUDE.md, .gitignore e README modelo pros SaaS

## Princípios
1. **Fonte única da verdade.** Decisão transversal mora aqui, versionada, nunca numa conversa.
2. **Figma antes de qualquer UI.** Nenhum código de interface sem layout aprovado.
3. **MCP antes de gambiarra.** Integração oficial é via MCP; Actions e webhooks avulsos só quando não há alternativa.
4. **Menos complexidade, nunca menos capacidade.**

## Convenção de idioma
Nomes de pastas, arquivos, branches e código em **inglês**. Conteúdo de documentação em **português**.
