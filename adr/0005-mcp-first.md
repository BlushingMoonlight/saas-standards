# ADR 0005 — MCP-first (com modos de acesso)

- **Status:** aceito (o item "Dokploy fica sem MCP" alterado pelo ADR 0021, 11/12/2026: leitura sem a API do Dokploy)
- **Data:** 2026-11-30 (revisado após ler os repos)

## Contexto
MCP é a camada oficial de integração. Mas a `N8N_API_KEY` dá **controle total** do n8n, e o conteúdo do banco é **texto de terceiros** (mensagens de paciente, e-mails) — risco de injeção de instrução numa sessão que também tenha ferramenta de escrita.

## Decisão
- Priorizar MCP pra n8n, Resend, GitHub. O código continua no git.
- **Dokploy fica sem MCP** (Jean, 30/11/2026): o servidor MCP oficial não tem login próprio; usá-lo do iPad exigiria expô-lo na internet com a chave que controla a VPS inteira. A infra (raramente muda: um SaaS novo, uma mudança grande) é feita pelo Jean no painel do Dokploy, com passo a passo curto escrito pelo orquestrador. **Desde o ADR 0021:** o orquestrador **lê** o estado (serviços, registros, memória, disco) pelo conector `Dokploy (leitura)`, um serviço próprio que fala com o Docker por um porteiro que só aceita leitura; a API e o MCP oficial do Dokploy continuam fora.
- **Produção é leitura por padrão.** Escrita em produção passa pelo pipeline git (ADR 0003), nunca por MCP ao vivo.
- **Sessão que lê dado de cliente não recebe ferramenta de escrita em produção.**
- **Isto é convenção, não trava técnica:** os conectores da conta aparecem em qualquer sessão (o do n8n expõe criar, editar e publicar workflows...). Vale a disciplina + o registro honesto. O **Resend é exceção declarada** (escrita em prod).
- **Caminho de emergência** (no lugar de SSH): terminal web da Hostinger com 2FA.
- Os nomes do `registry` são rótulos nossos; o **nome real na sessão pode diferir** (um conector pode cobrir a conta inteira). O registro diz o nome real.

## Consequências
- + Acesso fluido sem abrir produção pra escrita cega.
- − "Leitura" é disciplina, não trava: exige registro honesto e cuidado (ver `mcp/registry.md`).
