# Manual da operação

## O que é isto
A operação tem vários SaaS (RXSync, Boora, AVX) que compartilham a mesma stack, o mesmo jeito de trabalhar e o mesmo GitHub. Este repositório guarda tudo que é comum. Cada SaaS fica no seu próprio repositório, independente e clonável.

## Estrutura dos repositórios
- `saas-standards` (este) — padrões globais. Privado. Usado por quem opera a plataforma inteira.
- `{saas}` — site e app de cada produto (público quando fizer sentido).
- `{saas}-sistema` — banco, n8n, scripts e documentos de cada produto (privado).

Cada `{saas}-sistema` segue o esqueleto padrão em `standards/repo-structure.md` e tem um `CLAUDE.md` que aponta pra cá.

## Quem decide o quê
- **Decisão transversal** (afeta vários SaaS): vira um ADR em `adr/`, aprovado antes de aplicar.
- **Decisão local** (só um SaaS): fica no repositório daquele SaaS.
- **Revisor de cada SaaS** fica subordinado às regras daqui.

## Fluxo de desenvolvimento
1. Mudança visual → primeiro no Figma, com antes/depois, aprovada. Só então vira código.
2. Integração/controle → via MCP, com o nome do registro em `mcp/registry.md`.
3. Mudança que toca vários repos → passa primeiro por este repositório e pelo revisor global.

## Produtos
- **RXSync** — SaaS para clínica/consultório (Clínica Evoluir). Repos: `rxsync`, `rxsync-sistema`.
- **Boora** — SaaS. Repos: `boora`, `boora-sistema`.
- **AVX Automação** — automação residencial com mordomo IA e digital twin 3D. Repo atual: `avxautomacao` (só o site; o produto está na Fase 3 do roadmap).

## Roadmap
0. **Fundação** — este repositório. ✅
1. **Limpeza** — remover a Central (3 repos) e reverter o `rxsync-enterprise-evoluir` ao padrão.
2. **Conectar + padronizar** — tudo via MCP; aplicar o padrão único no RXSync e no Boora.
3. **AVX** — o produto de automação (3 módulos: Cliente, Mordomo IA, Admin).
4. **Agente de WhatsApp** — vendas + secretária.
5. **Agentes autônomos** — desenvolvimento autônomo, conquistado aos poucos.
