# ADR 0002 — Banco: Supabase padrão, Postgres local no AVX

- **Status:** substituído pelo ADR 0012 (01/12/2026: o Supabase saiu; o banco mora no projeto de cada um, no Dokploy)
- **Data:** 2026-11-30 (revisado após ler os repos)

## Contexto (realidade lida nos repos)
- **RXSync:** Postgres próprio no Dokploy (Hostinger-SP), sem porta pública, 103 tabelas, migrações pelo workflow 00 (até o `sql/107` em 30/11/2026), auth própria, segredos no banco. Hospedagem na Política de Privacidade (v25, aceita no painel).
- **Toada:** servidor ainda não existe (Fase 3 dele); a DEC-003 especifica Postgres no Dokploy.
- Supabase conectado: **zero projetos**.
- Obs.: o RXSync tem um "Plano de zerar" (#283), mas ele é sobre **pendências/Issues, não sobre banco** — não confundir com o "zerar" deste ADR.

## Decisão (do Jean)
- **Supabase é o padrão de banco dos SaaS cloud.** Substitui a **parte do banco da DEC-003 do Toada** (aplicado na DEC-093; como o Supabase fica montado, nas DEC-095 a DEC-101). O n8n continua no Dokploy, e o Dokploy fica sem MCP (ADR 0005).
- **AVX local-first:** só Postgres local no Raspberry. A linha "Banco" do bloco v6 (destino Supabase) vale para os SaaS cloud; no `avxautomacao-sistema`, o conteúdo local do `CLAUDE.md` registra esta exceção.
- **Toada é o piloto** (servidor novo, começa direto no Supabase).

## O que "zerar" quer dizer
**Zerar = o banco novo (Supabase) nasce só com o necessário** (ex.: a CLI-904), **sem arrastar o lixo do banco antigo**. Começar organizado e revisado. **Não é apagar o banco antigo** — é não migrar o desnecessário.

## Projeto de um ex-cliente: removido (NÃO o plano Enterprise)
**Executado em 30/11/2026** (DEC-221 do RXSync, Issue #267, PRs rxsync#140 e rxsync-sistema#286 a #288): saiu a demonstração do site, o workflow 42 e as 5 tabelas e 8 funções `demo_*` (`sql/107`), sem exportar os dados; o repo `rxsync-enterprise-evoluir` foi apagado.
- **O plano Enterprise e a API FICAM** (workflows 26-28, `api_chaves`, `rx_plano_enterprise`, Central › API). **"Enterprise" ≠ "um ex-cliente".**
- O histórico (SQL aplicado, DECs, auditorias) não se edita: some o funcional, o registro fica.

## Atenção — migração não é só trocar o banco
- **Re-plumbing do RXSync:** schema, as 32 automações, auth própria, workflow 00; LGPD, região, rollback. Plano/ADR dedicado antes de executar.
- **A favor:** Supabase é Postgres, então o workflow 00 e a credencial do n8n seguem válidos, só trocando a conexão.
- Backup antes de mudança grande = dump guardado fora da VPS, com retenção definida.
- Política de Privacidade (v25): mudar hospedagem implica versão nova e reaceite.
- Postgres sem porta pública; Supabase exposto → o plano trata **RLS e chaves**.

## Consequências
- + Banco novo limpo e organizado; padrão único na nuvem.
- + AVX 100% local.
- − Migração do RXSync é re-plumbing real; tem plano próprio.
