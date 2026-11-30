# Fluxo de desenvolvimento (nos repos de SaaS)

Baseado no que RXSync e Boora já fazem. Vale pros **repos de SaaS**; o próprio `saas-standards` segue o ADR 0007 (commit direto, aprovação do Jean na conversa).

- **Tudo por Pull Request, em português**, pequeno e legível no iPad. Modelo em `.github/pull_request_template.md`.
- **Nunca merge nem push direto na `main`.** Quem dá o Merge é o **Jean**, depois de um **revisor** (outro Claude). Exceção: os commits `[backup]` das Actions e o toque em `.github/backup-agora`.
- **Antes de abrir o PR:** rodar o `verificar.mjs` (ou o conferidor do repo).
- **PR em par:** quando a entrega mexe no `{saas}` e no `{saas}-sistema`, os dois PRs se citam e dizem a **ordem do Merge**.
- **Fluxograma primeiro:** PR que muda comportamento atualiza o fluxograma no mesmo PR (ver `fluxograma.md`).
- **Decisões locais** viram `DEC-NNN` em `docs/decisoes.md`; decisão que muda outra marca a antiga como substituída. Transversal é ADR (ver ADR 0001).
- **Nada que você não sabe entra como decidido:** vai pra "Questões abertas para o Jean".
- A `main` não é protegida por GitHub (plano grátis); estas regras fazem esse papel.
