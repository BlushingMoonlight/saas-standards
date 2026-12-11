# MCP-first (com modos de acesso)

MCP é a camada oficial de integração (n8n, Resend, GitHub). **Dokploy fica sem MCP** (ADR 0005, reconfirmado pelo ADR 0021: o Dokploy gratuito não tem papel só de leitura): a infra é feita no painel, com passo a passo do orquestrador. A leitura do banco é por projeto, pelo n8n dele, no molde da Maria (um usuário do Postgres só de leitura e um workflow com o "MCP Server Trigger", ADR 0009). O porquê e os modos estão no **ADR 0005**; aqui, o resumo operável.

- **Produção é leitura por padrão.** Escrita em produção passa pelo pipeline git (ADR 0003), nunca por MCP ao vivo.
- **Sessão que lê dado de cliente não recebe ferramenta de escrita em produção** (barreira contra injeção de instrução vinda do conteúdo).
- **"Leitura" é convenção, não trava técnica:** os conectores da conta aparecem em qualquer sessão (o do n8n expõe criar, editar e publicar workflows...). Vale a disciplina + o registro honesto (`mcp/registry.md`).
- **Exceção declarada:** o **Resend** é leitura/escrita em produção (envio de e-mail não passa por PR).
- **Exceção declarada:** o n8n da **Maria Luísa** aceita comandos por MCP, só numa lista fechada de workflows (ADR 0009).
- **Caminho de emergência** (no lugar de SSH): terminal web da Hostinger com 2FA.
- O código continua no git; MCP não substitui versionamento.
- **"Rascunho" do n8n:** como só há instância de produção, rascunho = workflow **inativo** na produção. Cuidado: **disparar teste pode enviar WhatsApp/e-mail de verdade.**
