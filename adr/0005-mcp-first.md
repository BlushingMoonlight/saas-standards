# ADR 0005 — MCP-first (com modos de acesso)

- **Status:** aceito
- **Data:** 2026-11-30 (revisado após ler os repos)

## Contexto
MCP é a camada oficial de integração. Mas a `N8N_API_KEY` dá **controle total** do n8n, e o conteúdo do banco é **texto de terceiros** (mensagens de paciente, e-mails) — risco de injeção de instrução numa sessão que também tenha ferramenta de escrita.

## Decisão
- Priorizar MCP pra Dokploy, n8n, Supabase, Resend, GitHub, Figma. O código continua no git.
- **Produção é leitura por padrão.** Escrita em produção passa pelo pipeline git (ADR 0003), nunca por MCP ao vivo.
- **Sessão que lê dado de cliente não recebe ferramenta de escrita em produção.**
- **Isto é convenção, não trava técnica:** os conectores da conta aparecem em qualquer sessão (o Supabase expõe `execute_sql`, `apply_migration`, `create_project`...). Vale a disciplina + o registro honesto. O **Resend é exceção declarada** (escrita em prod).
- **Caminho de emergência** (no lugar de SSH): terminal web da Hostinger com 2FA.
- Os nomes do `registry` são rótulos nossos; o **nome real na sessão pode diferir** (um conector Supabase cobre a conta inteira). O registro diz o nome real.

## Consequências
- + Acesso fluido sem abrir produção pra escrita cega.
- − "Leitura" é disciplina, não trava: exige registro honesto e cuidado (ver `mcp/registry.md`).
