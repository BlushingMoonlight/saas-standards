# Estrutura padrão dos repositórios

## `{saas}-sistema` (banco, n8n, scripts; público, sem dado de terceiro, ADR 0016)
```
{saas}-sistema/
├── .github/           # workflows e templates
├── .gitignore         # obrigatório em TODOS
├── CLAUDE.md          # bloco saas-standards + conteúdo local
├── README.md
├── docs/              # documentação (inclui o fluxograma/mapa)
├── n8n/               # um arquivo por workflow
├── scripts/           # verificar.mjs, publicação, etc.
└── sql/               # migrações numeradas
```

## `{saas}` (público: site e app)
Hospeda o site (GitHub Pages), o **`tokens.css`** e os protótipos de design. Não tem `n8n/` nem `sql/`. Esqueleto próprio (páginas, `assets/`, `scripts/verificar_site.mjs`, `.github/`).

## Idioma
- **Legado e sistemas atuais ficam em português.** RXSync e Maria Luísa são todos em PT e o `verificar.mjs` **exige** (workflows `NN - Área - Nome`, nós, tabelas, scripts). **Nada existente se renomeia** — quebraria scripts e Actions.
- Inglês só pra coisa **nova e neutra** (estrutura do `saas-standards`, prefixos de branch). Em dúvida, seguir o estilo do repo onde você está.

## Regras
- `.gitignore` em todos. Pastas extras do produto são permitidas, documentadas no README do repo. Cada repo clonável e entendível sozinho.
