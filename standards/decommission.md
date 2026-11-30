# Desativar um projeto/SaaS (checklist)

Apagar repo não desliga o que roda fora dele. Ordem obrigatória; nada destrutivo sem o Jean confirmar:

1. **Exportar o que se quer guardar** (ex.: a pasta `vida/` da Central, o último dump e a chave de decifração). **Diga para onde vai** — o Jean não tem PC (ex.: outro repo privado, ou download no iPad).
2. **Desativar workflows e Actions agendados** (n8n e GitHub) — senão passam a dar erro diário.
3. **Revogar segredos e tokens.** **Antes, confirme se são exclusivos:** exclusivo → revoga; **compartilhado com outro SaaS (ex.: RXSync) → rotaciona**, não revoga (revogar derrubaria produção). Apagar o repo não revoga token guardado no n8n.
4. **Remover o projeto e os volumes no Dokploy.** A VPS é **compartilhada** com o RXSync — confira o nome do projeto e **nunca toque nos volumes do RXSync.**
5. **Resíduos fora do Dokploy:** a instância/número de WhatsApp na Evolution (revogar token não desconecta a instância), caixa no Chatwoot se houver, registro de DNS/domínio.
6. **Desligar o GitHub Pages** se o repo for público.
7. **Verificar no dia seguinte:** confirmar que **não chegou push ~03h no `central-backup`** e que não há erro — antes de arquivar.
8. **Arquivar os repos por 30 dias; só depois deletar.**
9. **Fechar:** tirar o projeto do `MANUAL.md` (atualizar a contagem de repos) e marcar concluído no `BACKLOG.md`.

## Caso Central (projeto pessoal/Pepper) — a morrer
- Repos: `central`, `central-sistema`, `central-backup`.
- O push diário vem do workflow "03 - Backup diário" do **n8n da Central** (dump ~03h Brasília pro `central-backup`). Desativar esse workflow ou parar o projeto no Dokploy já corta — **não precisa MCP**.
- Há um **token do GitHub do Jean dentro desse n8n** (commits como `BlushingMoonlight`): checar se é exclusivo antes de revogar.
- `central-sistema/vida/` tem **dados pessoais do Jean**: exportar antes.

## NÃO confundir: "Central RXSync" FICA
A "Central RXSync" (`rxsync.com.br/central/`, workflows 04/05/06, tabelas `central_*`, Action `central.yml`) é o painel admin **dentro** do RXSync e **fica**. "Remover a Central" dado a um Claude Code no `rxsync-sistema` pode atingir a coisa errada — sempre especificar qual.
