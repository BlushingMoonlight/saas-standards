# ADR 0003 — n8n e o pipeline de produção

- **Status:** aceito
- **Data:** 2026-11-30 (reescrito após ler os repos)

## Contexto
Uma versão anterior deste ADR mandava "aposentar as GitHub Actions e editar o n8n ao vivo por MCP". Ao ler o RXSync, isso estava **errado**: as Actions são **CI/CD de verdade**, não gambiarra.
- `conferir.yml`: roda em todo PR (o `verificar.mjs`, incluindo invariantes de privacidade — ex.: a prospecção nunca cita tabela de paciente).
- `publicar.yml`: publica **só no Merge do Jean**, com prova OIDC de que roda na `main`, em ordem fixa (workflow 00 → SQL → demais workflows).
- `backup.yml`: cópia diária do n8n pro git (detecta divergência).
- `central.yml`: alimenta o painel Central RXSync (feature real).
O Boora segue o mesmo padrão (DEC-005).

## Decisão
1. **Git é a única via de escrita em produção.** PR → conferência → Merge do Jean → publicação automática. As Actions **ficam**.
2. **O MCP do n8n serve pra ler, depurar execuções, disparar testes e editar em rascunho/instância de teste** — nunca pra editar produção ao vivo.
3. **Em divergência entre a versão viva no n8n e a versão no git, o git vence.** A cópia diária existe justamente pra detectar divergência.
4. **Papel funcional do n8n** continua: automação assíncrona, filas, webhooks, agendado.
5. Editar workflow segue o fluxo real: pedir cópia nova (`.github/backup-agora`) → editar a cópia → PR.

## Consequências
- + Mantém o gate de PR, os testes e a trilha de auditoria num sistema com dado de saúde.
- + Uma via de escrita só.
- − O MCP do n8n é poder de leitura/rascunho, não de deploy (documentado no `mcp-first.md`).
