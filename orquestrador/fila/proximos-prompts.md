# Próximos prompts: o que entra na próxima mensagem a cada sessão

O orquestrador junta isto ao próximo prompt de cada sessão e tira daqui quando mandar.

## Todas as sessões

- A regra do ADR 0016, item 12 (conferir antes de empurrar), no fim de cada prompt.
- O item 13 do ADR 0016: pilha de PRs com todos em rascunho menos o topo, e as conferências pesadas só em PR que não é
  rascunho (mudar os workflows de CI do repositório num PR). Vai uma vez para cada sessão (RXSync, Maria, Toada, AVX).

## AVX (decisões do Jean, 05/12/2026)

1. O teste na casa do Jean não é etapa do projeto nem código: ele testa como testa a Maria. A sessão diz "pode
   testar X" quando uma parte estiver pronta, e o retorno dele vira PR. Sai de etapas, planos e Issues tudo o que trata
   a "casa de teste" como entrega (o contrato e o termo de entrega a si mesmo pelo gov.br, DEC-126; montar a Central e
   fazer a entrega a si mesmo; a lista de compras como etapa). DEC nova.
2. No teste dele não entra Raspberry Pi: o Home Assistant num container no projeto `avx` do Dokploy. O produto dos
   clientes não muda (a Central local, DEC-004). A sessão escreve como o HA no Dokploy fala com as peças da casa dele
   (os Shelly por MQTT ou websocket de saída, broker no projeto `avx`; o que só funciona na rede local precisa de quê;
   sem porta aberta no roteador), o passo a passo para o Jean montar pelo iPad e o que o código precisa para rodar
   igual nos dois.
3. Os nomes AVX são famílias de produto (já no prompt de 05/12, 12h22): se a sessão ainda não recebeu, vai junto.

## Maria

- O #135 (ligar as entradas da RXSync) está em conflito: o #136 e o #137 (painel de TV) usaram a DEC-281, a DEC-282 e o
  sql/092. Merge da main na branch, renumerar no #135 e empurrar. A cadeia da RXSync (#351 a #371) já entrou.

## RXSync

- Depois do conserto urgente da Rúbia: nada da cadeia falta; o #323 (Asaas) é o último, quando o token sair.

## Toada

- O #115 (o par do site) está em conflito pela numeração das DECs; o toada#31 e o #32 já entraram (site publicado pela
  Action, verde). Resolver como o #112 e deixar a doc no estado de depois do Merge.
