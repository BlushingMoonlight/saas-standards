# CLAUDE.md — {saas}

<!-- bloco-saas-standards v2 — início (copiado do saas-standards; não editar à mão). ADICIONADO no topo do CLAUDE.md do repo; o conteúdo local continua abaixo. -->
Este repositório segue os padrões de `saas-standards` (fonte única da verdade).
**Em conflito entre este bloco e o conteúdo local abaixo, o bloco vence** (ex.: banco = Supabase, não Postgres).

- **Fluxograma primeiro:** toda feature nova **ou mudança de comportamento** passa pelo fluxograma antes do design. Depois: pesquisa → Figma → código. O fluxograma é fluxo/dados/conexões/toques, não visual.
- **Git é a única via de escrita em produção;** MCP é leitura/rascunho.
- **Tudo por PR em português; Merge só do Jean após revisor; nunca push na `main`.**
- **Transversal é ADR; local é DEC; ADR vence DEC.**
- **Banco:** Supabase nos SaaS cloud; Postgres local no AVX.
- **Recurso compartilhado ou qualquer "Central": pare e pergunte.** A VPS é única (n8n, Postgres, Chatwoot, Evolution juntos) e o formulário da AVX passa pelo workflow 41 do RXSync. Há "Central" (projeto a deletar) e "Central RXSync" (painel admin que **fica**) — nunca aja numa "Central" sem confirmar qual.
<!-- bloco-saas-standards v2 — fim -->

## Específico deste SaaS
(o conteúdo local do repo continua aqui, sem ser substituído)
