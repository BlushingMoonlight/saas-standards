# ADR 0002 — Banco: Supabase padrão, Postgres local no AVX

- **Status:** aceito
- **Data:** 2026-11-30 (revisado após ler os repos)

## Contexto (realidade lida nos repos)
- **RXSync:** Postgres próprio no Dokploy (Hostinger-SP), sem porta pública, 103 tabelas, 106 migrações pelo workflow 00, auth própria, 33 workflows na credencial "Postgres RXSync", segredos no banco. Hospedagem declarada na Política de Privacidade (versionada e aceita no painel, hoje v24).
- **Boora:** servidor ainda não existe (Fase 3 dele); a DEC-003 especifica Postgres no Dokploy.
- Supabase conectado: **zero projetos**.
- O RXSync já tem um "Plano de zerar" próprio (`docs/planos/2026-11-18-zerar.md`, #283).

## Decisão (do Jean)
- **Supabase é o padrão de banco dos SaaS cloud.** Substitui a **DEC-003 do Boora**.
- **AVX local-first:** só Postgres local no Raspberry.
- Na migração, os dados são **"zerados" mantendo só o cliente ativo real (Dra. Regina)**. Destrutivo e definitivo → **backup confirmado → lista do que preservar aprovada pelo Jean → só então zera.**
- **Boora é o piloto** (servidor novo, começa direto no Supabase).

## Preservação e pendências
- "Zerar mantendo só a Dra. Regina" afeta o **Enterprise do Dr. André** (DEC-153: congelado, não encerrado — tabelas `demo_*`, workflow 42, API 26-28). O destino desses dados **entra explícito na lista de preservação**, e isto marca a DEC-153 como tocada por este ADR.
- Conferir relação com o **"Plano de zerar" (#283)**: o plano de migração diz se este ADR o estende, confirma ou substitui.

## Atenção — não é só trocar o banco
- **Re-plumbing do RXSync:** schema, ~33 automações, auth própria, workflow 00; LGPD (Dra. Regina e pacientes), região, rollback. Entra num **plano/ADR de migração dedicado** antes de executar.
- **Backup de migração = dump guardado fora da VPS, com retenção definida** (o backup rotativo da Hostinger expira depois que o Postgres sair da VPS).
- A Política de Privacidade é versionada e aceita no painel (v24): mudar hospedagem implica **versão nova e reaceite**.
- Postgres hoje **sem porta pública**; o Supabase é exposto por natureza → o plano trata **RLS e chaves**.
- **A favor:** Supabase é Postgres, então o workflow 00 e a credencial do n8n seguem válidos, só trocando a conexão.

## Consequências
- + Padrão único de banco na nuvem; o Boora começa limpo.
- + AVX 100% local.
- − Migração do RXSync é re-plumbing real, com LGPD e rollback; tem plano próprio.
