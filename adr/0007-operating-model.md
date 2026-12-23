# ADR 0007 — Modelo de operação (Claude Code por SaaS)

> **Nota de 23/12/2026:** três pontos abaixo mudaram. A `main` é protegida contra apagar e forçar (nota no fim). O formulário da AVX vai direto à Maria (ADR 0014), e não passa mais pela RXSync. O `saas-standards` também muda só por PR: nunca push na `main`.

- **Status:** aceito (o Merge da rodada diária no `marialuisa-sistema`: ver o ADR 0008)
- **Data:** 2026-11-30

## Contexto
Jean programa tudo com Claude Code (sem PC, iPad/Android) e quer tocar vários SaaS ao mesmo tempo.

## Decisão
- **Um Claude Code por SaaS**, em paralelo. Cada repo independente e clonável; cada um **inclui o bloco de padrões** no seu `CLAUDE.md` (ver `templates/CLAUDE.md`).
- **O orquestrador = a sessão aberta no `saas-standards`.** Organiza, decide o transversal, registra nos ADRs e no `BACKLOG`, e **não desenvolve em repo de SaaS**: só confere, dá o merge com a CI verde, corrige CI vermelha e faz os ajustes de alinhamento depois do merge (ADR 0008).
- `saas-standards` = alinhamento das sessões paralelas.
- **Transversal é serializado:** mudança que toca o `saas-standards` ou vários SaaS passa pelo orquestrador, uma de cada vez. Trabalho dentro de um SaaS roda em paralelo.
- **Programar é sempre no Claude Code.**

## Notas de realidade
- Estado transversal vive no `BACKLOG.md`, não na conversa.
- A `main` **não é protegida**: todos os repositórios são públicos para sempre (decisão do Jean de 11/12/2026, ADR 0016), e o plano grátis do GitHub permitiria a proteção, mas ela não está ligada. "Nunca push na main" é convenção reforçada pelo `CLAUDE.md`, não trava técnica. Pra fase de autônomos, virar trava (a tarefa está na saas-standards#2, ADR 0015).
- Recursos **compartilhados**: a VPS única e o Dokploy. Cada projeto tem os próprios serviços (ADR 0011); o formulário da AVX ainda passa pelo workflow 41 do RXSync até a migração do ADR 0011. Mexer na VPS é transversal.
- **O próprio `saas-standards` é só documentação:** o orquestrador commita direto na `main`, com aprovação do Jean na conversa. O `workflow.md` (PR + revisor) vale pros repos de **SaaS**, não pra este.

## Consequências
- + Paralelismo real sem perder o padrão.
- + Caminho pros agentes autônomos no futuro.
- − Exige o bloco nos `CLAUDE.md` e o transversal pelo `BACKLOG`.

## Nota de 19/12/2026 (a proteção da `main`)
A nota "a `main` **não é protegida**" acima ficou para trás: desde 09/12/2026 os 6 repositórios têm a regra "proteger-main" do GitHub (ruleset ativo na branch padrão, sem exceção para ninguém), que barra apagar a `main` e forçá-la para trás. A regra não exige PR, revisão nem CI verde: o "nunca push na `main`" e o Merge só com a CI verde continuam convenção do `CLAUDE.md` e do `standards/workflow.md`. Conferido pela API (`repos/BlushingMoonlight/<repo>/rulesets`) em 19/12/2026.
