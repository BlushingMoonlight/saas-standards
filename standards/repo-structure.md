# Estrutura padrão de um repositório `{saas}-sistema`

Esqueleto (derivado do RXSync e do Boora):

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

## Idioma
- **Legado e sistemas atuais ficam em português.** RXSync e Boora são todos em PT e o `verificar.mjs` **exige** (workflows `NN - Área - Nome`, nós, tabelas, scripts). **Nada existente se renomeia** — renomear quebraria scripts e Actions.
- Inglês só pra coisa **nova e neutra** onde é convenção (estrutura do próprio `saas-standards`, prefixos de branch `feat/`, `fix/`). Em dúvida, seguir o estilo do repo onde você está.

## Regras
- `.gitignore` em todos (o Boora e o antigo Central estavam sem).
- Pastas extras específicas do produto são permitidas, documentadas no README do repo.
- Cada repo precisa ser clonável e entendível sozinho.
