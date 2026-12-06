# Desativar um projeto/SaaS (checklist)

Apagar repo não desliga o que roda fora dele. Ordem obrigatória; nada destrutivo sem o Jean confirmar:

1. **Exportar o que se quer guardar** (ex.: dados pessoais, o último dump e a chave de decifração). **Diga para onde vai** — o Jean não tem PC (ex.: Google Drive, outro repo privado).
2. **Desativar workflows e Actions agendados** (n8n e GitHub) — senão passam a dar erro diário.
3. **Revogar segredos e tokens.** **Antes, confirme se são exclusivos:** exclusivo → revoga; **compartilhado com outro SaaS (ex.: RXSync) → rotaciona**, não revoga (revogar derrubaria produção). Apagar o repo não revoga token guardado no n8n.
4. **Remover o projeto e os volumes no Dokploy.** A VPS é **compartilhada** com o RXSync — confira o nome do projeto e **nunca toque nos volumes do RXSync.**
5. **Resíduos fora do Dokploy:** a instância/número de WhatsApp na Evolution (revogar token não desconecta a instância), caixa no Chatwoot se houver, registro de DNS/domínio.
6. **Desligar o GitHub Pages** se o repo for público (apagar o repo também derruba o Pages).
7. **Verificar no dia seguinte** que nada voltou a rodar nem deu erro.
8. **Arquivar os repos por 30 dias; só depois deletar** — a não ser que o Jean decida apagar direto (registrar a decisão).
9. **Fechar:** tirar o projeto do `MANUAL.md` (atualizar a contagem de repos) e marcar concluído no `BACKLOG.md`.

## Quando o projeto inteiro morre (zerar de uma vez)
Se o projeto é descartado por completo, pode remover o **projeto inteiro no Dokploy de uma vez** (passo 4), em vez de desativar workflow por workflow (passo 2). Mas remover o container **NÃO** faz, sozinho:
- **garantir o que importa** (passo 1);
- **revogar tokens** (passo 3) — PAT do GitHub, OpenAI, Evolution vivem no **provedor**; o container morto não os revoga;
- **resíduos fora do Dokploy** (passo 5) — Evolution, Chatwoot, DNS.
Confirme o **nome do projeto** (nunca o do RXSync) antes de remover.

## Casos concluídos
- **Central (projeto pessoal/Pepper), 30/11/2026:** backup pessoal no Google Drive; projeto removido no Dokploy; token "Central n8n" apagado; repos `central`, `central-sistema` e `central-backup` apagados direto (sem os 30 dias, decisão do Jean), o que derrubou junto o Pages do `central`; **sem resíduos fora do Dokploy** (não tinha número na Evolution, caixa no Chatwoot nem domínio próprio, confirmado pelo Jean).
- **Projeto de um ex-cliente (RXSync), 30/11/2026:** Issue #267 / DEC-221 do `rxsync-sistema`; repo `rxsync-enterprise-evoluir` apagado direto.

## NÃO confundir: "Central RXSync" FICA
A "Central RXSync" (`rxsync.com.br/central/`, workflows 04/05/06, tabelas `central_*`, Action `central.yml`) é o painel admin **dentro** do RXSync e **fica**.
