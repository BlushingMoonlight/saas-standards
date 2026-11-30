# Desativar um projeto/SaaS (checklist)

Apagar repo não desliga o que roda fora dele. Ordem obrigatória; nada destrutivo sem o Jean confirmar:

1. **Exportar o que se quer guardar** (ex.: a pasta `vida/` da Central com dados pessoais do Jean; o último dump e a chave de decifração).
2. **Desativar workflows e Actions agendados** (no n8n e no GitHub) — senão passam a dar erro diário.
3. **Revogar segredos e tokens** que viviam ali: PAT do GitHub, OpenAI, WhatsApp/Evolution, Resend, VAPID. Apagar o repo **não** revoga um token guardado no n8n.
4. **Remover o projeto e os volumes no Dokploy.**
5. **Desligar o GitHub Pages** se o repo for público.
6. **Arquivar os repos por 30 dias; só depois deletar.**

## Caso Central (projeto pessoal/Pepper) — a morrer
- Repos: `central`, `central-sistema`, `central-backup`.
- O push diário vem do workflow "03 - Backup diário" do **n8n da Central** (dump ~03h Brasília pro `central-backup`). Desativar esse workflow ou parar o projeto no Dokploy já corta o backup — **não precisa conectar MCP antes**.
- Há um **token do GitHub do Jean dentro desse n8n** (os commits saem como `BlushingMoonlight`): revogar.
- `central-sistema/vida/` tem **dados pessoais do Jean**: exportar antes.

## NÃO confundir: "Central RXSync" FICA
A "Central RXSync" (`rxsync.com.br/central/`, workflows 04/05/06, tabelas `central_*`, Action `central.yml`) é o **painel admin dentro do RXSync** e **não** é a Central a ser deletada. Uma instrução "remover a Central" dada a um Claude Code no `rxsync-sistema` pode atingir a coisa errada — sempre especificar qual.
