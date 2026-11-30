# ADR 0002 — Banco: Supabase padrão, Postgres local no AVX

- **Status:** aceito
- **Data:** 2026-11-30 (revisado após ler os repos)

## Contexto (realidade lida nos repos)
- **RXSync:** Postgres próprio no Dokploy (Hostinger-SP), sem porta pública, 103 tabelas, 106 migrações pelo workflow 00, auth própria, segredos no banco. Hospedagem na Política de Privacidade (v24).
- **Boora:** servidor ainda não existe (Fase 3 dele); a DEC-003 especifica Postgres no Dokploy.
- Supabase conectado: **zero projetos**.
- Obs.: o RXSync tem um "Plano de zerar" (#283), mas ele é sobre **pendências/Issues, não sobre banco** — não confundir com o "zerar" deste ADR.

## Decisão (do Jean)
- **Supabase é o padrão de banco dos SaaS cloud.** Substitui a **DEC-003 do Boora**.
- **AVX local-first:** só Postgres local no Raspberry.
- **Boora é o piloto** (servidor novo, começa direto no Supabase).

## O que "zerar" quer dizer
**Zerar = o banco novo (Supabase) nasce só com o necessário** (ex.: a Dra. Regina), **sem arrastar o lixo do banco antigo**. Começar organizado e revisado. **Não é apagar o banco antigo** — é não migrar o desnecessário.

## Projeto do Dr. André: removido por completo (NÃO o plano Enterprise)
O **projeto do Dr. André** (a demonstração sob medida) é removido por completo (decisão do Jean, 30/11/2026). Substitui a DEC-153 ("congelado").
- **O plano Enterprise e a API FICAM** (workflows 26-28, `api_chaves`, `rx_plano_enterprise`, Central › API): são **capacidade geral** do RXSync, não do Dr. André (Issue #267). **"Enterprise" ≠ "Dr. André".**
- O que **sai**: o repo `rxsync-enterprise-evoluir`, o workflow 42, as tabelas/funções `demo_*`, a `demo/drandrepontes/` do site, os cenários de teste.
- **O plano já existe:** executar a **Issue #267** do `rxsync-sistema` (inventário + 3 pares de PR com ordem de Merge), refazendo o rastreio na `main`.
- **"Como se nunca tivesse existido" não é literal:** o SQL já aplicado e as DECs/auditorias antigas **não se editam** (histórico imutável). Some o funcional; o histórico fica.

## Atenção — migração não é só trocar o banco
- **Re-plumbing do RXSync:** schema, ~33 automações, auth própria, workflow 00; LGPD, região, rollback. Plano/ADR dedicado antes de executar.
- **A favor:** Supabase é Postgres, então o workflow 00 e a credencial do n8n seguem válidos, só trocando a conexão.
- Backup antes de mudança grande = dump guardado fora da VPS, com retenção definida.
- Política de Privacidade (v24): mudar hospedagem implica versão nova e reaceite.
- Postgres sem porta pública; Supabase exposto → o plano trata **RLS e chaves**.

## Consequências
- + Banco novo limpo e organizado; padrão único na nuvem.
- + AVX 100% local.
- − Migração do RXSync é re-plumbing real; tem plano próprio.
