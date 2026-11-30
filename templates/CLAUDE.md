# CLAUDE.md — {saas}

<!-- bloco-saas-standards v6 — início (copiado do saas-standards; não editar à mão). ADICIONADO no topo do CLAUDE.md do repo; o conteúdo local continua abaixo. -->
Este repositório segue os padrões de `saas-standards` (fonte única da verdade).
**Em conflito entre este bloco e o conteúdo local abaixo, o bloco vence** (ex.: fluxo, PR, revisão, merge).

- **Fluxograma primeiro:** toda feature nova **ou mudança de comportamento** passa pelo fluxograma antes do design. Depois: pesquisa → Figma → código. O fluxograma é fluxo/dados/conexões/toques, não visual.
- **Git é a única via de escrita em produção;** MCP é leitura/rascunho.
- **Tudo por PR em português, com revisor independente; nunca push na `main`.** Quem dá o merge é o **orquestrador** (sessão do `saas-standards`), com a CI verde; PR que apaga dado em produção precisa do ok do Jean antes. Esta sessão abre o PR e para; não mergeia.
- **Alinhamento perfeito:** o PR escreve a doc no estado de **depois do merge** ("saiu", "concluída", nunca "aberto" sobre si mesmo); o último PR de um trabalho fecha tudo; Issues e índice são atualizados logo depois do merge.
- **Transversal é ADR; local é DEC; ADR vence DEC.**
- **Banco:** o **destino** é Supabase (ADR 0002). **Até a migração deste repo acontecer por plano aprovado, o banco atual segue valendo** — não migre nem adapte por conta própria.
- **Recurso compartilhado: pare e pergunte.** A VPS é única (n8n, Postgres, Chatwoot, Evolution juntos) e o formulário da AVX passa pelo workflow 41 do RXSync. A "Central RXSync" é o painel admin do RXSync e **fica** (a antiga Central pessoal já foi apagada).
<!-- bloco-saas-standards v6 — fim -->

## Específico deste SaaS
(o conteúdo local do repo continua aqui, sem ser substituído)

---

## Variante para repo PÚBLICO
Repo público com GitHub Pages publica o próprio `CLAUDE.md`. Nele, use o mesmo bloco v6 trocando **só** a última linha por:

- **Recurso compartilhado: pare e pergunte.** Qualquer coisa que não seja só deste site (servidor, automações, banco, formulários que chamam o sistema) é transversal; confira no repositório privado do sistema antes de mexer.

(Sem descrever a infraestrutura; o resto igual.)
