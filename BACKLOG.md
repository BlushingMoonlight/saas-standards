# Backlog transversal da plataforma

Estado único das mudanças que cruzam SaaS. O que é de um SaaS só fica nas Issues daquele repo. (Ver ADR 0001/0007.)

## Roadmap
- **Fase 0 — Fundação:** `saas-standards` criado. ✅
- **Fase 0.5 — Reconciliar com a realidade dos repos:** ADRs corrigidos, padrões de fluxo de trabalho/fluxograma/desativação escritos. ✅
- **Fase 1 — Limpeza:**
  1. **Desativar a Central** com o checklist (`standards/decommission.md`): exportar `vida/`, revogar o token do GitHub no n8n, desligar workflows, só então apagar. **Não precisa conectar MCP antes** — é feito direto no painel do n8n/Dokploy.
  2. `rxsync-enterprise-evoluir`: definir "arquivar vs reverter" (DEC-153).
- **Fase 2 — Conectar via MCP (leitura) + padronizar** RXSync/Boora (incluir o bloco `saas-standards` nos CLAUDE.md). Validar o MCP do Dokploy/n8n no iPad antes de depender dele.
- **Fase 3 — Boora** (servidor, piloto do Supabase) e **AVX** (produto; abrir ADR do acesso remoto à frota de Raspberrys).
- **Fase 4 — Agente WhatsApp** (nome novo, não "Pepper"). Obs.: o RXSync já tem prospecção (workflows 50-54) sobre Evolution não oficial — risco de banimento; definir reuso vs novo.
- **Fase 5 — Agentes autônomos** (precisa de proteção técnica da `main` + modos de MCP antes).

## Fatos de infra (pra não reabrir)
- **Backup:** coberto pelo **backup de VPS inteira da Hostinger**, com **restauração já testada** pelo Jean. Não precisa backup específico por SaaS.

## Reconciliação pendente (marcar DEC substituída no repo)
- Boora: marcar **DEC-003 substituída por ADR-0002** (Supabase). Rever DEC-005 à luz do ADR 0003.

## Decisões abertas pro Jean
- **Idioma:** confirmar "legado PT fica, inglês só pro novo" (recomendado).
- **Migração do RXSync pro Supabase:** aprovar o plano de re-plumbing + zerar (mantendo a Dra. Regina) quando chegar a Fase 2.
