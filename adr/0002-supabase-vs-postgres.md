# ADR 0002 — Banco: Supabase padrão, Postgres local no AVX

- **Status:** aceito
- **Data:** 2026-11-30 (revisado após ler os repos)

## Contexto (realidade lida nos repos)
- **RXSync:** Postgres próprio no Dokploy (Hostinger-SP), sem porta pública, 103 tabelas, 106 migrações pelo workflow 00, auth própria, segredos no banco. Hospedagem na Política de Privacidade (v24, aceita no painel).
- **Boora:** servidor ainda não existe (Fase 3 dele); a DEC-003 especifica Postgres no Dokploy.
- Supabase conectado: **zero projetos**.
- O RXSync já tem um "Plano de zerar" próprio (`docs/planos/2026-11-18-zerar.md`, #283).

## Decisão (do Jean)
- **Supabase é o padrão de banco dos SaaS cloud.** Substitui a **DEC-003 do Boora**.
- **AVX local-first:** só Postgres local no Raspberry.
- **Boora é o piloto** (servidor novo, começa direto no Supabase).

## O que "zerar" quer dizer
**Zerar = o banco novo (Supabase) nasce só com o necessário** (ex.: a Dra. Regina), **sem arrastar o lixo do banco antigo**. Começar organizado e revisado. **Não é apagar o banco antigo** — é não migrar o desnecessário. O banco antigo segue existindo até a desativação do serviço.

## Enterprise / Dr. André: removido por completo
O projeto Enterprise do Dr. André é **removido por completo, como se nunca tivesse existido** (decisão do Jean, 30/11/2026) — **não entra em preservação**. Isto **substitui a DEC-153** ("congelado"). Blast radius a mapear antes de remover: o repo `rxsync-enterprise-evoluir`, o workflow 42, as tabelas `demo_*`, a `demo/drandrepontes/` do site, e conferir se a API Enterprise (26-28) é exclusiva do Dr. André ou capacidade geral. Ver Fase 1 no BACKLOG.

## Atenção — migração não é só trocar o banco
- **Re-plumbing do RXSync:** schema, ~33 automações, auth própria, workflow 00; LGPD, região, rollback. Plano/ADR de migração dedicado antes de executar.
- **A favor:** Supabase é Postgres, então o workflow 00 e a credencial do n8n seguem válidos, só trocando a conexão.
- Backup antes de mudança grande = dump guardado fora da VPS, com retenção definida.
- Política de Privacidade (v24): mudar hospedagem implica versão nova e reaceite.
- Postgres sem porta pública; Supabase exposto → o plano trata **RLS e chaves**.

## Consequências
- + Banco novo limpo e organizado; padrão único na nuvem.
- + AVX 100% local.
- − Migração do RXSync é re-plumbing real; tem plano próprio.
