# O fluxograma do SaaS (regra universal)

## O que é
O mapa **completo e vivo** de tudo que faz o SaaS ser um SaaS. Da tela de login em diante, **cada elemento** — botão, campo, texto, aviso, tela — tem registrado: de onde **nasce**, pra onde **vai**, que informação **lê**, que informação **traz ou grava**, com o que **se conecta e se cruza**, e quantos **toques** até lá. Nada existe no produto sem nascer e morrer em algum lugar do fluxograma.

É a **fonte da verdade do comportamento** do SaaS — assim como o `tokens.css` é a fonte da verdade do visual.

## Por que (a razão da regra)
Pra evitar coisa **enjambrada** no layout, tela **destoante**, ou elemento que **não se conecta** ao que precisa. O fluxograma garante que tudo encaixa e se liga **antes** de gastar esforço no visual e no código.

## Regra universal
**Toda feature nova ou mudança de comportamento vai primeiro pro fluxograma.** Só depois pro design (pesquisa → Figma) e por fim pro código.
- O fluxograma descreve **fluxo, dados, conexões e toques** — **não** cor, fonte, ícone nem componente visual (isso é a etapa do design).
- **Toda alteração atualiza o fluxograma no mesmo PR.** Ele nunca fica desatualizado.
- Ordem canônica (liga com o ADR 0004): **Fluxograma → Pesquisa de design → Figma → Código.**

## Já existe nos repos
Isto não é overhead novo — é formalizar o que já funciona: o `docs/front/metodo.md` e o `docs/mapa/funcionalidades.md` do RXSync (DEC-192, DEC-008), e o `docs/fluxo/` + `docs/fluxo/funcionalidades.md` do Boora. A regra universal só garante que todo SaaS siga isso sempre.
