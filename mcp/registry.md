# Registro de MCPs

Nome interno `{serviço}-{escopo}`, mas o que importa é o **nome real na sessão** (um conector Supabase cobre a conta inteira; o do GitHub aparece com outro rótulo). A coluna **Modo é intenção/disciplina, não trava técnica** (ver ADR 0005).

| Nome interno | Nome na sessão | Escopo | Modo | Ambiente | Status |
|---|---|---|---|---|---|
| github-main | `Claude_Outlook` (nesta sessão) | repos da operação | escrita via PR | — | conectado |
| figma-global | `Figma` | design | leitura/escrita | design | conectado |
| resend | `Resend` | e-mails (cobre a conta) | leitura/escrita (exceção, ADR 0005) | prod | conectado |
| supabase | `Supabase` | bancos (cobre a conta) | leitura (disciplina) | prod | conectado, 0 projetos |
| n8n-rxsync | a definir | automações RXSync | leitura/rascunho | prod | a conectar |
| dokploy-prod | a definir | infra/containers | — | prod | a validar no iPad |

Só entra aqui o que **existe de verdade** — nada de `supabase-rxsync`, `n8n-boora` ou `postgres-avx-cliente` antes de a infra existir. Decisão de banco: ADR 0002.
