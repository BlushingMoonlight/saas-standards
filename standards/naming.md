# Nomenclatura

## Idioma
Legado em português fica (ver `repo-structure.md`). Inglês só pro novo e neutro.

## Repositórios
- `{saas}` — site e app. `{saas}-sistema` — banco, n8n, scripts. Minúsculo, com hífen.

## MCPs
Nome interno `{serviço}-{escopo}`, mas o registro guarda o **nome real na sessão** (ver `mcp/registry.md`). Ex.: `n8n-rxsync`, `n8n-{saas}` (só depois que a infra existir), `figma-global`.

## Branches
- `main` (produção), `feat/...`, `fix/...`, `chore/...`. As sessões do Claude Code criam branches com nome automático (`ccr-...`, `claude/...`): são aceitos assim.

## Workflows do n8n (padrão dos repos)
`NN - Área - Nome`, arquivo com o mesmo nome; nós em português começando pelo que fazem ("Ler cadastro").

## Skills do Claude Code
`{verbo}-{alvo}` em inglês: `audit-code`, `standardize-repo`, `simulate-user`.
