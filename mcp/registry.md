# Registro de MCPs

Nome interno `{serviço}-{escopo}`, mas o que importa é o **nome real na sessão** (um conector pode cobrir a conta inteira; o do GitHub aparece com outro rótulo). A coluna **Modo é intenção/disciplina, não trava técnica** (ver ADR 0005).

| Nome interno | Nome na sessão | Escopo | Modo | Ambiente | Status |
|---|---|---|---|---|---|
| github-main | `Claude_Outlook` (nesta sessão) | repos da operação | escrita via PR | — | conectado |
| resend | `Resend` | e-mails (cobre a conta) | leitura/escrita (exceção, ADR 0005); no Projeto da Maria, só enviar e consultar, com aprovação a cada uso (ADR 0009) | prod | conectado |
| google-agenda | `Google_Calendar` | a agenda do Jean | leitura/escrita; é por ele que a Maria marca, no Projeto (ADR 0009) | — | conectado |
| n8n-rxsync | `n8n RXSync` (conector personalizado, OAuth; ferramentas `n8n_RXSync`) | automações RXSync (36 workflows) | só ler os workflows; execuções não são abertas (têm mensagens de pacientes); a regra é nenhum workflow com "Available in MCP" | prod | conectado desde 30/11/2026 |
| n8n-rxsync-leitura | `n8n RXSync (leitura)` (o workflow 07; ferramentas `n8n_RXSync_leitura`) | banco da RXSync | só leitura (8 ferramentas), sem senha, token, chave nem hash | prod | conectado (DEC-353 do `rxsync-sistema`) |
| n8n-marialuisa | `n8n Maria Luísa` (conector personalizado, OAuth; ferramentas `n8n_Maria_Lu_sa`) | agente Maria Luísa (68 workflows) | comandos só pela lista fechada do ADR 0009 (18 com "Available in MCP" em 23/12/2026), com aprovação a cada uso; as ferramentas de escrita do conector ficam desligadas | prod | conectado desde 01/12/2026 |
| n8n-marialuisa-leitura | `n8n Maria Luísa (leitura)` (o workflow 18; ferramentas `n8n_Maria_Lu_sa_leitura`) | estado, conversas, CRM, buscas e manual dela | leitura; as duas escritas que só protegem ("Segurar a conversa" e "Proteger", ADR 0009) | prod | conectado |
| dokploy-prod | — | infra/containers | não conectar | prod | **descartado** (Jean, 30/11/2026; reconfirmado no ADR 0021, 11/12/2026): o Dokploy gratuito não tem papel só de leitura (o membro faz deploy e lê e muda variáveis), e o MCP oficial expõe cerca de 600 ferramentas sem login no modo HTTP; infra pelo painel do Dokploy, com passo a passo do orquestrador. Volta a ser estudado só se o Dokploy tiver um papel só de leitura de verdade |

Os conectores de uso pessoal do Jean na conta do Claude não são da operação e não entram neste registro.

**A leitura do banco de cada projeto** (ADR 0021) é pelo n8n dele, no molde da Maria (ADR 0009): um usuário do Postgres só de leitura e um workflow com o "MCP Server Trigger" num conector próprio `n8n {Projeto} (leitura)`; a RXSync e a Maria já têm o delas.

**Todo n8n entra como conector personalizado** (Jean, 30/11/2026), um por SaaS, com o nome `n8n {SaaS}` e a URL `/mcp-server/http` do n8n dele; não se usa o conector "n8n" do diretório, que aceita uma instância só. O conector do n8n expõe também criar, mudar, publicar e arquivar workflows: isso não é usado (escrita só pelo Git, ADR 0003).

Só entra aqui o que **existe de verdade** — nada de `supabase-rxsync` ou `postgres-avx-cliente` antes de a infra existir. Decisão de banco: ADR 0012.

Saíram: o conector de design, em 01/12/2026 (ADR 0004: o design é em HTML); o conector do Supabase, em 01/12/2026 (ADR 0012): o Jean apagou os dois projetos de lá e a conta; o conector `n8n Toada`, em 11/12/2026 (ADR 0020: o Toada foi encerrado, e o Jean o remove no Claude).
