# Markdown — como os docs falam com as IAs

Os docs markdown (`CLAUDE.md`, `docs/`, ADRs, DECs, PRs) **são** a comunicação com as IAs conectadas — o Claude Code lê deles. Por isso, padrão único:

- **Tudo em português, legível no iPad** (o Jean trabalha só por iPad/Android). Docs curtos e escaneáveis.
- **Diagramas em Mermaid dentro do markdown** (o GitHub renderiza no iPad). Nada de imagem que o Jean não consiga abrir.
- **O que não se sabe vai pra "Questões abertas para o Jean"** no fim do doc — nunca escrito como se estivesse decidido.
- **Decisões:** local = `DEC-NNN` no topo de `docs/decisoes.md`, citada em Issues/PRs; decisão que muda outra marca a antiga como substituída. Transversal = ADR (ver ADR 0001).
- **Cada arquivo começa dizendo o que é e pra quem** (propósito no topo).
- **O `CLAUDE.md` começa com o bloco `saas-standards`** (ver `templates/CLAUDE.md`); o conteúdo local vem abaixo.
- **Nunca** dado sensível, token, senha ou chave em markdown/PR/Issue/commit.
- **Caminhos e nomes de botão** citados entre aspas e conferidos, quando o repo tiver essa checagem (RXSync).
- **PR** em PT, pequeno, com a seção "Fluxo e design" (árvore + toques) quando mexe em comportamento.

Isto formaliza o que o RXSync e a Maria Luísa já fazem — é a base pras IAs lerem todo repo do mesmo jeito.
