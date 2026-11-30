# Backlog transversal da plataforma

Estado único das mudanças que cruzam SaaS. O de um SaaS só fica nas Issues daquele repo. (Ver ADR 0001/0007.)

## Roadmap
- **Fase 0 — Fundação:** `saas-standards` criado. ✅
- **Fase 0.5 — Reconciliar com a realidade + 2ª revisão Fable aplicada.** ✅
- **Fase 1 — Limpeza:**
  1. Desativar a Central pelo checklist (`standards/decommission.md`). Não precisa MCP.
  2. `rxsync-enterprise-evoluir`: **arquivar (DEC-153, #267), aguardando o Dr. André.**
- **Fase 2 — Conectar via MCP (leitura) + padronizar** RXSync/Boora (incluir o bloco nos `CLAUDE.md`). Validar o MCP do Dokploy/n8n no iPad antes.
- **Fase 3 — Produtos:** Boora (servidor, **piloto do Supabase**) e AVX (produto; ADR do acesso remoto à frota).
- **Fase 4 — Migração do RXSync pro Supabase** (depois do piloto do Boora validar): plano de re-plumbing + zerar mantendo a Dra. Regina.
- **Fase 5 — Agente WhatsApp** (nome novo). Obs.: o RXSync já tem prospecção (50-54) sobre Evolution não oficial — risco de banimento.
- **Fase 6 — Agentes autônomos** (precisa de proteção técnica da `main` + modos de MCP antes).

## Fatos de infra
- **Backup:** coberto pelo backup de VPS inteira da Hostinger, restauração testada — **enquanto o dado mora na VPS.** O que for pro Supabase sai da VPS; o plano de migração define o backup do Supabase (o dump do "backup antes de zerar" é guardado fora, com prazo).

## Reconciliação pendente (marcar no repo do SaaS)
- **Boora:** marcar **DEC-003 substituída por ADR-0002** (Supabase); atualizar a linha "Infraestrutura" do `CLAUDE.md` e o `docs/fase3/plano.md` (hoje "n8n, Postgres e Dokploy"). A **DEC-005** (cópia diária + publicar) **não muda** — é o mesmo que o ADR 0003 confirma.
- **RXSync:** a linha "Banco (Postgres)" do `CLAUDE.md` é afetada pelo **ADR 0002**; o ADR 0003 não muda nada lá. A **DEC-153** (Enterprise congelado) é tocada pelo ADR 0002 (preservação dos dados do Dr. André ao zerar).

## Versão do bloco `saas-standards` por repo (no `CLAUDE.md`)
| Repo | Versão do bloco |
|---|---|
| rxsync-sistema | a incluir (v2) |
| boora-sistema | a incluir (v2) |
| demais | a incluir (v2) |

## Decisões já tomadas (não reabrir)
- Idioma: legado em PT fica, inglês só pro novo.
- Supabase padrão; RXSync migra zerando (mantém Dra. Regina).
- Backup por VPS (ver Fatos de infra).

## Precisa do Jean na hora certa
- Aprovar o plano de migração do RXSync (re-plumbing + zerar) na Fase 4, com a lista de preservação (inclui o destino dos dados do Enterprise/Dr. André).
