# Backlog transversal da plataforma

Estado único das mudanças que cruzam SaaS. O de um SaaS só fica nas Issues daquele repo. (Ver ADR 0001/0007.)

## Roadmap
- **Fase 0 — Fundação:** `saas-standards` criado. ✅
- **Fase 0.5 — Reconciliar com a realidade + revisões Fable aplicadas.** ✅
- **Fase 1 — Limpeza:**
  1. Desativar a Central pelo checklist (`standards/decommission.md`). Não precisa MCP.
  2. **Remover por completo o Enterprise/Dr. André** (como se nunca tivesse existido): o repo `rxsync-enterprise-evoluir` + os traços no `rxsync-sistema` (workflow 42, tabelas `demo_*`, `demo/drandrepontes/` no site). **Mapear antes** o que é Dr.-André-específico vs. a API Enterprise (26-28) geral. Substitui a DEC-153.
- **Fase 2 — Conectar via MCP (leitura) + padronizar** RXSync/Boora (incluir o bloco nos `CLAUDE.md`). Validar o MCP do Dokploy/n8n no iPad antes.
- **Fase 3 — Produtos:** Boora (servidor, **piloto do Supabase**) e AVX (produto; ADR do acesso remoto à frota).
- **Fase 4 — Migração do RXSync pro Supabase** (depois do piloto do Boora): plano de re-plumbing. **Zerar = banco novo nasce só com o necessário (Dra. Regina), sem arrastar lixo do antigo.**
- **Fase 5 — Agente WhatsApp** (nome novo). Obs.: o RXSync já tem prospecção (50-54) sobre Evolution não oficial — risco de banimento.
- **Fase 6 — Agentes autônomos** (precisa de proteção técnica da `main` + modos de MCP antes).

## Fatos de infra
- **Backup:** coberto pelo backup de VPS inteira da Hostinger, restauração testada — **enquanto o dado mora na VPS.** O que for pro Supabase sai da VPS; o plano de migração define o backup do Supabase (dump guardado fora, com prazo).

## Reconciliação pendente (marcar no repo do SaaS)
- **Boora:** marcar **DEC-003 substituída por ADR-0002** (Supabase); atualizar a linha "Infraestrutura" do `CLAUDE.md` e o `docs/fase3/plano.md`. A **DEC-005** não muda.
- **RXSync:** a linha "Banco (Postgres)" do `CLAUDE.md` é afetada pelo ADR 0002. A **DEC-153** (Enterprise congelado) é **substituída**: o Enterprise/Dr. André é **removido por completo** (ver Fase 1).

## Versão do bloco `saas-standards` por repo (no `CLAUDE.md`)
| Repo | Versão do bloco |
|---|---|
| rxsync-sistema | a incluir (v2) |
| boora-sistema | a incluir (v2) |
| demais | a incluir (v2) |

## Decisões já tomadas (não reabrir)
- Idioma: legado em PT fica, inglês só pro novo.
- Supabase padrão; novo banco nasce limpo (zerar = só o necessário).
- Enterprise/Dr. André: removido por completo.
- Backup por VPS (ver Fatos de infra).

## Precisa do Jean na hora certa
- Aprovar o plano de migração do RXSync (re-plumbing) na Fase 4.
- Confirmar o blast radius do Enterprise/Dr. André antes de remover (Fase 1).
