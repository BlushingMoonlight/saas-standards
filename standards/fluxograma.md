# O fluxograma do SaaS (regra universal)

## O que é
O mapa **completo e vivo** de tudo que faz o SaaS ser um SaaS. Da tela de login em diante, **cada elemento** — botão, campo, texto, aviso, tela — tem registrado: de onde **nasce**, pra onde **vai**, que informação **lê**, que informação **traz ou grava**, com o que **se conecta e se cruza**, e quantos **toques** até lá. Nada existe no produto sem nascer e morrer em algum lugar do fluxograma.

É a **fonte da verdade do comportamento** do SaaS — assim como o `tokens.css` é a do visual.

## Por que
Pra evitar coisa **enjambrada** no layout, tela **destoante**, ou elemento que **não se conecta** ao que precisa. Garante que tudo encaixa **antes** de gastar esforço no visual e no código.

## Regra universal
**Toda feature nova ou mudança de comportamento vai primeiro pro fluxograma.** Só depois design (pesquisa → protótipo em HTML) e por fim código.
- Descreve **fluxo, dados, conexões e toques** — não cor, fonte, ícone nem componente (isso é o design).
- **Toda alteração atualiza o fluxograma no mesmo PR.**
- Ordem canônica (ADR 0004): **Fluxograma → Pesquisa → Protótipo em HTML → Código.**

## Detalhes
- **Aprovação:** o trecho do fluxo é aprovado pelo Jean **antes** do protótipo (PR só de docs, ou na conversa); o PR do código leva o fluxograma atualizado.
- **Onde fica:** SaaS novo usa `docs/fluxo/`; o legado fica como está (RXSync em `docs/front` + `docs/mapa`, Maria Luísa em `docs/fluxo/`).
- **Limite:** correção que **não muda fluxo, dado nem toque** não mexe no fluxograma.

## Já existe nos repos
Não é overhead novo — formaliza o que já funciona: `docs/front/metodo.md` e `docs/mapa/funcionalidades.md` do RXSync (DEC-192, DEC-008) e `docs/fluxo/` da Maria Luísa.
