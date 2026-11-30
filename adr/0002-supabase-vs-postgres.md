# ADR 0002 — Banco: Supabase padrão, Postgres local no AVX

- **Status:** aceito
- **Data:** 2026-11-30 (revisado após ler os repos)

## Contexto (realidade lida nos repos)
- **RXSync:** Postgres próprio no Dokploy (Hostinger-SP), **sem porta pública**, 103 tabelas, 106 migrações aplicadas pelo workflow 00, auth própria (`painel_sessoes` etc.), 33 workflows na credencial "Postgres RXSync", segredos no banco (`config_segredos`). Declarado na Política de Privacidade/LGPD (Hostinger-SP).
- **Boora:** servidor ainda não existe (é a Fase 3 dele), mas a **DEC-003** especifica Postgres no Dokploy.
- A conta Supabase conectada tem **zero projetos**.

## Decisão
- **Supabase é o padrão de banco dos SaaS cloud** (RXSync, Boora e futuros). Isto **substitui a DEC-003 do Boora**.
- **AVX é local-first:** só **Postgres local** no Raspberry do cliente. Nada de cloud no cliente.
- **Na migração pro Supabase, os dados são "zerados", mantendo só o cliente ativo real (Dra. Regina).** Operação **destrutiva e definitiva** → **backup confirmado primeiro → lista do que preservar aprovada pelo Jean → só então zera.** Nunca sem backup.
- O **Boora é o piloto** (servidor não existe ainda → começa direto no Supabase).

## Atenção — não é só trocar o banco
Zerar os dados tira o risco da migração de dados, mas **não** tira o re-plumbing do RXSync: o schema, as ~33 automações do n8n, a auth própria e o sistema de migração (workflow 00). Se o motivo real for dar acesso SQL ao Claude (o Postgres não tem porta pública), há alternativas além de migrar. Tudo isso entra num **plano/ADR de migração dedicado** antes de executar.

## Consequências
- + Padrão único de banco na nuvem; o Boora começa limpo.
- + AVX 100% local e independente de internet.
- − Migração do RXSync é trabalho real de re-plumbing, não só de dados; precisa de plano próprio com LGPD (Dra. Regina e pacientes), região e rollback.
