# Registro de MCPs

Nome interno `{serviço}-{escopo}`, mas o que importa é o **nome real na sessão** (um conector Supabase cobre a conta inteira; o do GitHub aparece com outro rótulo). A coluna **Modo é intenção/disciplina, não trava técnica** (ver ADR 0005).

| Nome interno | Nome na sessão | Escopo | Modo | Ambiente | Status |
|---|---|---|---|---|---|
| github-main | `Claude_Outlook` (nesta sessão) | repos da operação | escrita via PR | — | conectado |
| figma-global | `Figma` | design | leitura/escrita | design | conectado |
| resend | `Resend` | e-mails (cobre a conta) | leitura/escrita (exceção, ADR 0005) | prod | conectado |
| supabase | `Supabase` | bancos (cobre a conta, organização "Team", plano grátis) | leitura (disciplina) | prod | conectado; 2 projetos em São Paulo (sa-east-1), criados em 01/12/2026: `toada` (ref `uswkzmlrlhialtynklfw`) e `marialuisa` (ref `iznxsqoacyvxzygzyinj`) |
| n8n-rxsync | `n8n RXSync` (conector personalizado, OAuth; ferramentas `n8n_RXSync`) | automações RXSync | leitura (nenhum workflow com "Available in MCP"; execuções não são abertas: têm mensagens de pacientes) | prod | conectado em 30/11/2026, leitura testada (32 workflows, nenhum exposto) |
| dokploy-prod | — | infra/containers | não conectar | prod | **descartado** (Jean, 30/11/2026): o MCP oficial não tem login e exporia a VPS inteira; infra pelo painel do Dokploy, com passo a passo do orquestrador |

**Todo n8n entra como conector personalizado** (Jean, 30/11/2026), um por SaaS, com o nome `n8n {SaaS}` e a URL `/mcp-server/http` do n8n dele; não se usa o conector "n8n" do diretório, que aceita uma instância só. O conector do n8n expõe também criar, mudar, publicar e arquivar workflows: isso não é usado (escrita só pelo Git, ADR 0003).

Só entra aqui o que **existe de verdade** — nada de `supabase-rxsync`, `n8n-toada` ou `postgres-avx-cliente` antes de a infra existir. Decisão de banco: ADR 0002.
