# Backlog transversal da plataforma

Estado único das mudanças que cruzam SaaS. O de um SaaS só fica nas Issues daquele repo. (Ver ADR 0001/0007.)

## Roadmap
- **Fase 0 — Fundação:** `saas-standards` criado. ✅
- **Fase 0.5 — Reconciliar com a realidade + revisões Fable aplicadas.** ✅
- **Fase 1 — Limpeza.** ✅ (30/11/2026), revisão Fable feita e correções aplicadas; **fecha depois da conferência de 01/12.**
  - **Central apagada:** projeto removido no Dokploy, token "Central n8n" apagado, repos `central`, `central-sistema` e `central-backup` apagados; sem resíduos na Evolution, Chatwoot ou DNS.
  - **Projeto do Dr. André removido** (Issue #267 do RXSync, DEC-221), em 3 pares de PR: site e Política v25 (rxsync#140 + #286), workflow 42 (#287, e apagado no n8n), tabelas e funções `demo_*` (#288, `sql/107`, publicado verde). Repo `rxsync-enterprise-evoluir` apagado. O plano Enterprise e a API ficam.
  - **Conferido no banco `rxsync`:** 103 tabelas, nenhuma `demo_*`; nenhuma chave de API nem clínica do Dr. André.
  - **Docs do RXSync alinhados** (#289): `CLAUDE.md`, inventário, mapa e LGPD; Issues #89, #167 e #267 atualizadas. ✅
  - **Falta (01/12):** (a) o workflow 03 rodou às 3h13 sem aviso de falha na Central RXSync; (b) a "Cópia diária do n8n" **não** devolveu o arquivo `n8n/42 - Site - Datalog da demo.json`. (J-64 da #167.)
- **Fase 2 — Conectar via MCP (leitura) + padronizar** RXSync/Boora (incluir o bloco **v6** nos `CLAUDE.md`). Validar o MCP do Dokploy/n8n no iPad antes.
- **Fase 3 — Produtos:** Boora (servidor, **piloto do Supabase**) e AVX (produto; ADR do acesso remoto à frota). Opção: adiantar o piloto do Boora logo depois da Fase 1, em paralelo com a Fase 2.
- **Fase 4 — Migração do RXSync pro Supabase** (depois do piloto do Boora): plano de re-plumbing. **Zerar = banco novo nasce só com o necessário (Dra. Regina), sem arrastar lixo do antigo.** Decidir na hora se a Clínica Pediátrica Tudech (suspensa) vai junto.
- **Fase 5 — Agente WhatsApp** (nome novo). Obs.: o RXSync já tem prospecção (50-54) sobre Evolution não oficial — risco de banimento.
- **Fase 6 — Agentes autônomos** (precisa de proteção técnica da `main` + modos de MCP antes).

Toda fase fecha com revisão Fable (ADR 0008).

## Fatos de infra
- **Backup:** coberto pelo backup de VPS inteira da Hostinger, restauração testada — **enquanto o dado mora na VPS.** O que for pro Supabase sai da VPS; o plano de migração define o backup do Supabase (dump fora, com prazo).
- **Banco do RXSync no Adminer:** servidor `rxsync-postgres-uuzzsh`, banco **`rxsync`** (o `postgres` é o padrão vazio; o mesmo servidor tem `chatwoot`, `evolution` e `n8n`).

## Reconciliação pendente (marcar no repo do SaaS)
- **Boora:** marcar **DEC-003 substituída por ADR-0002** (Supabase); atualizar a linha "Infraestrutura" do `CLAUDE.md` e o `docs/fase3/plano.md`. A **DEC-005** não muda.
- **RXSync:** a linha "Banco (Postgres)" do `CLAUDE.md` é afetada pelo ADR 0002 (quando a migração tiver plano). A DEC-153 já foi substituída pela DEC-221. ✅

## Versão do bloco `saas-standards` por repo (no `CLAUDE.md`)
| Repo | Versão do bloco |
|---|---|
| rxsync-sistema | a incluir (v6) |
| boora-sistema | a incluir (v6) |
| demais | a incluir (v6) |

## Ideias registradas (sem prazo)
- RXSync: auditar cenários de teste com data fixa (o `29_termos_estado_pendente` "venceu" em 20/11 e quebrou a CI).
- RXSync (próximo PR no site): tirar "demonstração" do comentário do `robots.txt` e o código morto de demo em `painel_alcance.mjs`/`painel_revisitar.mjs`.

## Decisões já tomadas (não reabrir)
- Idioma: legado em PT fica, inglês só pro novo.
- Supabase padrão; banco novo nasce limpo (zerar = só o necessário).
- Projeto do Dr. André (demo): removido. Plano Enterprise e API: ficam.
- Backup por VPS (ver Fatos de infra).
- **Alinhamento perfeito:** doc nasce no estado de depois do merge (ver `standards/workflow.md`).
- **Mínimo pro Jean; merge pelo orquestrador com CI verde; revisão Fable no fim de cada fase** (ADR 0008).

## Precisa do Jean na hora certa
- Aprovar o plano de migração do RXSync (re-plumbing) na Fase 4.
