# ADR 0025: Zerar a fila (o achado miúdo não vira item)

- **Estado:** aceito em 19/12/2026, pelo Jean.
- **Muda:** o ADR 0018 (o achado novo não vai mais para as Pendências do PR) e o ADR 0024 (o que entra na #88).

## Contexto

Em dois meses de trabalho, a lista do que falta só cresceu. Em 19/12/2026, a primeira varredura completa (ADR 0024) juntou 181 itens na saas-standards#88, a maioria miúda: uma frase velha num documento, uma contagem errada, um teste a mais, uma sugestão de revisor. A causa é o próprio fluxo: cada PR que entra deixa duas ou três pendências anotadas, e o revisor acrescenta outras. A fila se alimenta sozinha e nunca zera.

## Decisão

1. **O achado miúdo se resolve no próprio PR, ou morre.** Frase ou contagem desatualizada, comentário velho, nome trocado, link quebrado, teste pequeno que falta no que o PR mexeu: a sessão corrige ali mesmo, dentro do teto de 1 hora. Se não couber, não é anotado em lugar nenhum.
2. **Só vira item da #88 o que importa:** um defeito de verdade (algo que funciona errado para alguém), cliente esperando, dinheiro, segurança, dado de terceiro, lei ou uma decisão do Jean. "Seria bom", refino, padronização sem dor, sugestão de estilo do revisor e ideia sem prazo não entram.
3. **As Pendências do PR** listam só o que passa no item 2. Se não houver nada, a seção diz "Nenhuma". O revisor aponta o miúdo como "menor"; o orquestrador decide na hora se manda corrigir no mesmo PR ou descarta, e não abre item por ele.
4. **Nada novo até zerar:** enquanto a #88 tiver item aberto do programador que passa no item 2, nenhuma função nova começa, fora o que for cliente ou dinheiro, ou o que o Jean pedir por nome. O painel da Maria pelo WhatsApp (marialuisa-sistema DEC-495), aprovado em 19/12/2026, é exceção.
5. **O corte de 19/12/2026:** os itens abertos da #88 que não passam no item 2 saem da lista, com a lista do que saiu no fim da Issue. Os itens em espera por decisão do Jean vão a ele como sim ou não; o "não" tira o item.

## Consequências

- A #88 passa a guardar poucas dezenas de itens, todos que importam, e pode zerar.
- Algum miúdo some sem ser feito. É o custo aceito: o que importar volta como defeito.
- O bloco do `templates/CLAUDE.md` muda a linha do "Começo, meio e fim"; cada repositório recebe a linha nova no próximo PR que mexer no `CLAUDE.md`.
