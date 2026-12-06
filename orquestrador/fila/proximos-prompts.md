# Próximos prompts: o que entra na próxima mensagem a cada sessão

O orquestrador junta isto ao próximo prompt de cada sessão e tira daqui quando mandar.

## Todas as sessões

- O ADR 0017 (tokens sem desperdício, 05/12): uma linha no próximo prompt de cada sessão.

- Desde 05/12/2026, 16h20, TODOS os repositórios estão públicos, por decisão do Jean, temporariamente (até
  terminar as etapas), para as Actions não custarem. Regra mais forte: nunca dado de cliente, telefone, e-mail, CPF,
  senha, token ou endereço que não seja público em commit, PR, Issue ou documento; exemplos sempre inventados. Os
  CLAUDE.md que dizem "privado" ficam como estão (a volta é prevista).

- A regra do ADR 0016, item 12 (conferir antes de empurrar), no fim de cada prompt.
- O item 14 do ADR 0016 (05/12, 16h34): enquanto públicos, uso normal das Actions; o rascunho na pilha e os testes só
  no topo ficam opcionais (os testes podem voltar a rodar em todo PR); o item 12 continua. Vai uma vez para cada sessão.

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

- A saída da AVX (avxautomacao-sistema#83, entrou em 05/12): host `avx-n8nwithpostgres-dbf537-187-127-49-110.sslip.io`,
  `POST /webhook/maria/saida`, credencial Header Auth `x-ml-chave` (pelo nome e pelo id); a linha da AVX em
  scripts/saida_destinos.json, o 94 gravado e o SQL que marca avx.saida como construído; o portão espera mais de 15 s.
  O telefone_hmac não serve para a AVX achar a pessoa (é com a chave da Maria): ela acha pelo ref_externa.
- A saída da RXSync (rxsync-sistema#381, entrou em 05/12): host `rxsync-n8nwithpostgres-a30144-187-127-49-110.sslip.io`,
  `POST /webhook/maria/saida`, credencial Header Auth `x-ml-chave` chamada "Saída para o RXSync (x-ml-chave)"; a chave
  sai de `SELECT rx_maria_saida_chave_nova();` no Postgres do RXSync (passo do Jean, quando ligar).
- Os eventos das clínicas (PR 17, rxsync-sistema#382) entraram, desligados.

## RXSync

- A conferência do lastmod do sitemap no verificar_site.mjs nunca funciona (o comando do git falha por um espaço mal
  escapado e o erro passa calado): consertar.
- O painel está a 57 bytes do limite de 400 KB: o próximo PR que crescer o painel tira algo para um arquivo à parte.
- As Q-RN-1 a 3 (#387) e as Q-CP4-1 a 5 (#388): o Jean ficou com as sugestões.
- Depois do CP-4: o CP-3, empilhado.

## AVX

- GEO no site da AVX, no MESMO padrão do RXSync (que se provou: os clientes chegaram pelo ChatGPT; não mexer no RXSync),
  pedido do Jean (05/12): (1) o robots.txt com os robôs de IA nomeados e liberados, como o do rxsync (OAI-SearchBot,
  ChatGPT-User, GPTBot, PerplexityBot, Claude-SearchBot, Claude-User, ClaudeBot, Google-Extended, Applebot-Extended,
  Bingbot; Bytespider barrado); (2) um bloco de perguntas frequentes na página com FAQPage em JSON-LD (o RXSync tem 19);
  (3) 13 guias práticos (o MESMO número do RXSync, que tem 13), em páginas próprias, no mesmo formato (fonte em Markdown, montados por script, sem JavaScript, rascunho fora do sitemap até publicar), respondendo às perguntas de quem procura automação residencial (os guias
  são o que a IA mais cita em perguntas de "como fazer"), um PR por guia; (4) o sitemap com lastmod. Sempre dentro do
  padrão de marca do CLAUDE.md do avxautomacao (claims fechados, sem inventar número, cliente nem certificação).
  Pesquisa antes (ADR 0004), com fontes.
- O mesmo webhook `/webhook/maria/saida` do contrato A (ref_externa = o id do contato da AVX), junto com o resto
  guardado acima.

## Toada

- (enviado em 05/12, 21h45: o site; SEM assinatura nem preço: acesso só por convite, a pessoa pede e o Jean aceita no painel, de graça; o ADR 0017; as Q-205 e Q-206)
