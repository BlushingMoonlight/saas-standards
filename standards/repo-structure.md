# Estrutura padrão de um repositório `{saas}-sistema`

Esqueleto obrigatório, derivado do que já existe no RXSync e no Boora:

```
{saas}-sistema/
├── .github/           # workflows e templates
├── .gitignore         # obrigatório em TODOS
├── CLAUDE.md          # aponta pros padrões do saas-standards
├── README.md          # o mínimo pra clonar e entender sozinho
├── docs/              # documentação do produto
├── n8n/               # workflows exportados
├── scripts/           # automações e utilitários
└── sql/               # schema e migrações
```

## Regras
- Nomes de pastas, arquivos, branches e código em **inglês**. Documentação em **português**.
- `.gitignore` em todos (o Boora e o antigo Central estavam sem).
- Pastas extras específicas do produto são permitidas, mas documentadas no README do próprio repo.
- Cada repo precisa ser clonável e entendível sozinho, sem depender deste central.

## Pendências de padronização (Fase 2)
Pastas atuais em português a renomear para inglês quando a padronização rodar: `instalacao/` → `setup/`, `conhecimento/` → `knowledge/`.
