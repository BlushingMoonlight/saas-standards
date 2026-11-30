# Registro de MCPs

Nome interno = `{serviço}-{escopo}`. Mas o **nome real na sessão** pode diferir (um conector Supabase cobre a conta inteira, o do GitHub aparece com outro rótulo). Atualizar sempre que algo for conectado.

| Nome interno | Nome na sessão | Escopo | Modo | Ambiente | Status |
|---|---|---|---|---|---|
| github-main | (rótulo do GitHub) | repos da operação | escrita via PR | — | conectado |
| figma-global | Figma | design | leitura/escrita | design | conectado |
| resend | Resend | e-mails (cobre a conta) | leitura/escrita | prod | conectado |
| supabase | Supabase | bancos (cobre a conta) | leitura (padrão) | prod | conectado, 0 projetos |
| n8n-rxsync | a definir | automações RXSync | leitura/rascunho | prod | a conectar |
| dokploy-prod | a definir | infra/containers | — | prod | a validar no iPad |

Regras: produção é **leitura por padrão** (ADR 0005). Só entra aqui o que **existe de verdade** — nada de `supabase-rxsync`, `n8n-boora` ou `postgres-avx-cliente` antes de a infra existir. Decisão de banco: ADR 0002.
