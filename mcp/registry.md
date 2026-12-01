# Registro de MCPs

Nome interno `{serviço}-{escopo}`, mas o que importa é o **nome real na sessão** (um conector Supabase cobre a conta inteira; o do GitHub aparece com outro rótulo). A coluna **Modo é intenção/disciplina, não trava técnica** (ver ADR 0005).

| Nome interno | Nome na sessão | Escopo | Modo | Ambiente | Status |
|---|---|---|---|---|---|
| github-main | `Claude_Outlook` (nesta sessão) | repos da operação | escrita via PR | — | conectado |
| figma-global | `Figma` | design | leitura/escrita | design | conectado |
| resend | `Resend` | e-mails (cobre a conta) | leitura/escrita (exceção, ADR 0005) | prod | conectado |
| supabase | `Supabase` | bancos (cobre a conta) | leitura (disciplina) | prod | conectado, 0 projetos |
| n8n-rxsync | `n8n RXSync` (conector personalizado, OAuth) | automações RXSync | leitura (nenhum workflow com "Available in MCP") | prod | a conectar |
| dokploy-prod | — | infra/containers | não conectar | prod | **descartado** (Jean, 30/11/2026): o MCP oficial não tem login e exporia a VPS inteira; infra pelo painel do Dokploy, com passo a passo do orquestrador |

Só entra aqui o que **existe de verdade** — nada de `supabase-rxsync`, `n8n-boora` ou `postgres-avx-cliente` antes de a infra existir. Decisão de banco: ADR 0002.
