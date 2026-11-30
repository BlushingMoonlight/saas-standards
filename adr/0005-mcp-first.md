# ADR 0005 — MCP-first (com modos de acesso)

- **Status:** aceito
- **Data:** 2026-11-30 (revisado após ler os repos)

## Contexto
MCP é a camada oficial de integração. Mas a `N8N_API_KEY` dá **controle total** do n8n (todas as credenciais), e o conteúdo do banco é **texto de terceiros** (mensagens de paciente, e-mails recebidos) — risco de injeção de instrução numa sessão que também tenha ferramenta de escrita.

## Decisão
- Priorizar MCP pra Dokploy, n8n, Supabase, Resend, GitHub, Figma. O código continua no git.
- **Produção é leitura por padrão.** Escrita em produção passa pelo pipeline git (ADR 0003), nunca por MCP ao vivo.
- **Sessão que lê dado de cliente não recebe ferramenta de escrita em produção** (barreira contra injeção vinda do conteúdo).
- **Caminho de emergência** no lugar de SSH: terminal web da Hostinger com 2FA. (SSH dedicado via MCP: descartado.)
- Os nomes do `mcp/registry.md` são rótulos nossos; o nome que a sessão vê pode diferir, e **um conector Supabase cobre a conta inteira**. O registro tem que dizer o nome real na sessão.

## Consequências
- + Acesso fluido sem abrir produção pra escrita cega.
- − Exige disciplina de modos e um registro honesto do que existe de verdade.
