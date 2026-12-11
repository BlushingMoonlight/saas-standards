<!--
Modelo do arquivo padrão da Maria em cada repositório de negócio (ADR 0014). Para quem cria o arquivo
`maria/conhecimento.md` no repositório de sistema de um negócio: copie a partir de "# Conhecimento da Maria" e preencha.
Só entra o que pode ser dito ao cliente.

Regras do arquivo, conferidas pela CI do negócio:

- **uma resposta por assunto;**
- **data de revisão em toda resposta**, de até 6 meses; vencida, a CI avisa e o resumo da semana lista;
- **nenhum número com R$**, nenhum "desconto", "condição especial" nem "só pra você"; preço só por marcador que exista
  na tabela;
- **as palavras e os claims da marca:** no RXSync, as palavras proibidas do CFM (as do `verificar_site.mjs` de lá); na
  AVX, os claims com a redação fechada do `CLAUDE.md` do site;
- **o modelo "alto risco"** só muda com "travado" no título do PR, como os travados daqui;
- **as perguntas reais:** um conjunto anonimizado por marca (`maria/perguntas.json`), cada uma com o assunto que deve
  responder, roda em todo PR;
- **as iscas:** perguntas de outra marca (o preço da AVX numa conversa do RXSync) que precisam dar "não é com esta
  marca".

O FAQ público de cada site sai do mesmo arquivo, das respostas com `site: sim`, por um script no repositório do site.
-->

# Conhecimento da Maria: <marca>

Versão do modelo: 1. Quem muda: só o Jean, por PR (ou o PR automático da resposta dele).

## A marca
- nome, o que é, para quem, o link oficial

## O jeito
- tipo de venda, onde fecha, até 3 perguntas (com o motivo), o que nunca perguntar,
  o registro, o sinal para a reunião ou o link, o que é escalada (seção 3.3 do `docs/planos/maria-funcionaria.md` do `marialuisa-sistema`)

## Os preços
Nunca escritos aqui. Só marcadores, que vêm da tabela oficial no Merge:
- {{preco:essencial.mensal}}, {{preco:gestao.mensal}}, {{preco:implantacao}}

## As respostas
### <assunto, em poucas palavras>
- id: R-001
- resposta: <o que a Maria pode dizer, com marcadores de preço se precisar>
- site: sim | não
- revisar em: 2027-03-04
- origem: Jean, 04/12/2026 (PR #N)

## O que ela nunca diz
- <no RXSync, as palavras proibidas do CFM; na AVX, os claims fora da redação fechada>

## Os modelos de mensagem
### cobranca-atrasada
- risco: alto
- texto: <aprovado pelo Jean>
