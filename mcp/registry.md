# Registro de MCPs

Nome interno `{serviço}-{escopo}`, mas o que importa é o **nome real na sessão** (um conector pode cobrir a conta inteira; o do GitHub aparece com outro rótulo). A coluna **Modo é intenção/disciplina, não trava técnica** (ver ADR 0005).

| Nome interno | Nome na sessão | Escopo | Modo | Ambiente | Status |
|---|---|---|---|---|---|
| github-main | `Claude_Outlook` (nesta sessão) | repos da operação | escrita via PR | — | conectado |
| figma-global | `Figma` | design | escrita pelo MCP; leitura pela API REST (`scripts/figma_ler.mjs`, ADR 0004) | design | conectado; plano Starter (o MCP lê pouquíssimo por mês) |
| resend | `Resend` | e-mails (cobre a conta) | leitura/escrita (exceção, ADR 0005) | prod | conectado |
| supabase | `Supabase` | bancos (cobre a conta) | — | — | **sai** (ADR 0012, 01/12/2026): os projetos `toada` e `marialuisa` foram pausados pelo orquestrador em 01/12/2026; o Jean os apaga no painel do Supabase (o conector não apaga projeto) e depois tira o conector |
| n8n-rxsync | `n8n RXSync` (conector personalizado, OAuth; ferramentas `n8n_RXSync`) | automações RXSync | leitura (nenhum workflow com "Available in MCP"; execuções não são abertas: têm mensagens de pacientes) | prod | conectado em 30/11/2026, leitura testada (32 workflows, nenhum exposto) |
| n8n-toada | `n8n Toada` (conector personalizado, OAuth; ferramentas `n8n_Toada`) | automações Toada | leitura (nenhum workflow exposto) | prod (teste, dados inventados) | conectado em 01/12/2026, leitura testada (vazio: 0 workflows, 0 credenciais) |
| n8n-marialuisa | `n8n Maria Luísa` (conector personalizado, OAuth; ferramentas `n8n_Maria_Lu_sa`) | agente Maria Luísa | leitura; comandos só a lista fechada de 6 do ADR 0009, quando existirem | prod | conectado em 01/12/2026, leitura testada (vazio: 0 workflows, 0 credenciais) |
| n8n-avx | `n8n AVX` (conector personalizado, OAuth; ferramentas `n8n_AVX`) | automações AVX (formulário do site; depois o mordomo) | leitura (nenhum workflow exposto) | prod | conectado em 01/12/2026, leitura testada (vazio; dono `n8n@avxautomacao.com.br`) |
| dokploy-prod | — | infra/containers | não conectar | prod | **descartado** (Jean, 30/11/2026): o MCP oficial não tem login e exporia a VPS inteira; infra pelo painel do Dokploy, com passo a passo do orquestrador |

**Todo n8n entra como conector personalizado** (Jean, 30/11/2026), um por SaaS, com o nome `n8n {SaaS}` e a URL `/mcp-server/http` do n8n dele; não se usa o conector "n8n" do diretório, que aceita uma instância só. O conector do n8n expõe também criar, mudar, publicar e arquivar workflows: isso não é usado (escrita só pelo Git, ADR 0003).

Só entra aqui o que **existe de verdade** — nada de `supabase-rxsync` ou `postgres-avx-cliente` antes de a infra existir. Decisão de banco: ADR 0012.
