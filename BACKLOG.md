# Backlog transversal da plataforma

Estado único das mudanças que cruzam SaaS. O de um SaaS só fica nas Issues daquele repo. (Ver ADR 0001/0007.)

## Roadmap
- **Fase 0 — Fundação:** `saas-standards` criado. ✅
- **Fase 0.5 — Reconciliar com a realidade + revisões Fable aplicadas.** ✅
- **Fase 1 — Limpeza:**
  1. Desativar a Central pelo checklist (`standards/decommission.md`). Não precisa MCP.
  2. **Remover o projeto do Dr. André** (a demonstração sob medida) executando a **Issue #267** do `rxsync-sistema` (plano pronto: inventário + 3 pares de PR). **Sai:** repo `rxsync-enterprise-evoluir`, workflow 42, `demo_*`, `demo/drandrepontes/`. **O plano Enterprise e a API 26-28 FICAM.** Histórico (SQL aplicado, DECs) não se edita. Substitui a DEC-153.
- **Fase 2 — Conectar via MCP (leitura) + padronizar** RXSync/Boora (incluir o bloco **v3** nos `CLAUDE.md`). Validar o MCP do Dokploy/n8n no iPad antes.
- **Fase 3 — Produtos:** Boora (servidor, **piloto do Supabase**) e AVX (produto; ADR do acesso remoto à frota).
- **Fase 4 — Migração do RXSync pro Supabase** (depois do piloto do Boora): plano de re-plumbing. **Zerar = banco novo nasce só com o necessário (Dra. Regina), sem arrastar lixo do antigo.**
- **Fase 5 — Agente WhatsApp** (nome novo). Obs.: o RXSync já tem prospecção (50-54) sobre Evolution não oficial — risco de banimento.
- **Fase 6 — Agentes autônomos** (precisa de proteção técnica da `main` + modos de MCP antes).

## Fatos de infra
- **Backup:** coberto pelo backup de VPS inteira da Hostinger, restauração testada — **enquanto o dado mora na VPS.** O que for pro Supabase sai da VPS; o plano de migração define o backup do Supabase (dump fora, com prazo).

## Reconciliação pendente (marcar no repo do SaaS)
- **Boora:** marcar **DEC-003 substituída por ADR-0002** (Supabase); atualizar a linha "Infraestrutura" do `CLAUDE.md` e o `docs/fase3/plano.md`. A **DEC-005** não muda.
- **RXSync:** a linha "Banco (Postgres)" do `CLAUDE.md` é afetada pelo ADR 0002. A **DEC-153** é substituída (projeto do Dr. André removido). Ao executar a #267, atualizar também o índice **#89** e o "Onde paramos" do `CLAUDE.md`, que ainda dizem "esperando o Dr. André".

## Versão do bloco `saas-standards` por repo (no `CLAUDE.md`)
| Repo | Versão do bloco |
|---|---|
| rxsync-sistema | a incluir (v3) |
| boora-sistema | a incluir (v3) |
| demais | a incluir (v3) |

## Decisões já tomadas (não reabrir)
- Idioma: legado em PT fica, inglês só pro novo.
- Supabase padrão; banco novo nasce limpo (zerar = só o necessário).
- **Projeto do Dr. André (demo): removido. Plano Enterprise e API: ficam.**
- Backup por VPS (ver Fatos de infra).

## Precisa do Jean na hora certa
- Aprovar o plano de migração do RXSync (re-plumbing) na Fase 4.
- Antes de remover o projeto do Dr. André (#267): decidir o que guardar do `rxsync-enterprise-evoluir` (o `docs/escopo.md` é a fonte da numeração do Projeto 1), se guarda escopos/respostas do questionário, e a nova versão da Política de Privacidade.
