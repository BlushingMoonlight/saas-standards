# Inventário da IA nos projetos

Tudo o que chama a IA (Anthropic ou OpenAI) nos 6 repositórios, lido no git em 21/12/2026 (horário de Brasília), na
`main` de cada um. Só leitura: nada mudou nos projetos. As credenciais aparecem só pelo nome e pelo id do
`scripts/credenciais.json`; o valor nunca. O modelo e o "ligado" que dependem de uma chave no banco aparecem com o
valor de partida do SQL e o nome da chave: o valor de hoje está no banco, não no git.

Como ler "ligado": o workflow está ativo no arquivo (`active: true`) e nenhuma chave do banco o segura. Quando uma
chave segura, a linha diz qual.

## 1. RXSync (`rxsync-sistema` e o site `rxsync`)

O ponto único é o workflow 08 (Perguntar à IA, DEC-321): o 06, o 10 e o 13 pedem a ele. A escolha do provedor é da
`rx_ia_escolher` (`sql/178`): o Claude Sonnet 5.5 com as chaves da Central
`ia_claude_interna` (a clínica interna e a Central) ou `ia_claude_todas` (todas as clínicas), as duas nascidas em "NAO"
no `sql/168`; senão, ou com a reserva ligada, a OpenAI `gpt-5.6-luna`. O consumo de cada chamada do 08 vai à tabela
`ia_uso` (só números: chamadas, falhas e tokens por dia, origem, provedor e modelo; `sql/168`).

| Workflow e nó | Para que serve | Fornecedor | Modelo | Credencial | Ligado? | Teto de gasto (dia / mês, onde) | Onde o Jean vê o custo |
|---|---|---|---|---|---|---|---|
| 08 - Sistema - Perguntar à IA, nó "Perguntar ao Claude" | a IA principal: responde pelo 06, pelo 10 e pelo 13 | Anthropic | `claude-sonnet-5-5` (esforço médio no 06, baixo no 10 e no 13; `rx_ia_escolher`, `sql/178`) | API do Claude (RXSync) | ativo; só responde com `ia_claude_interna` ou `ia_claude_todas` em "SIM" na Central e a reserva desligada | nenhum em reais. Só o crédito da API: acabou, a reserva liga sozinha (`rx_ia_reserva_ligar`) | nenhum lugar: a `ia_uso` grava os tokens, mas nenhuma tela a mostra |
| 08 - Sistema - Perguntar à IA, nó "Perguntar à OpenAI" | a reserva do Claude, e a IA de tudo enquanto as chaves do Claude estão em "NAO" | OpenAI | `gpt-5.6-luna` | OpenAI account | ativo | nenhum em reais | Central › Métricas, "Custo de IA (assistente da Central)", só a parte do 06; o 10 e o 13 em nenhum lugar |
| 06 - Sistema - Assistente da Central, nós "Perguntar à IA (1)" a "(4)" (pelo 08) | o assistente da Central (o Jean pergunta, a IA consulta o banco pelas `rx_central_ia_*`) | Anthropic ou OpenAI (pelo 08) | o do 08 | as do 08 | ativo | nenhum em reais | Central › Métricas, "Custo de IA (assistente da Central)" (`custo_ia_mes`, `sql/109`), pelos tokens da `central_ia_pedidos` e pelo preço digitado da OpenAI |
| 10 - Atendimento - IA de atendimento, nó "Perguntar à IA" (pelo 08) | a assistente das clínicas com os pacientes | Anthropic ou OpenAI (pelo 08) | o do 08 | as do 08 | ativo | nenhum em reais; a franquia de mensagens do plano conta mensagens, não custo (`uso_mensagens`, DEC-065) | nenhum lugar em reais; Central › Métricas mostra só o total de mensagens do mês |
| 10 - Atendimento - IA de atendimento, nó "Transcrever áudio" | transcrever o áudio do paciente | OpenAI | `whisper-1` | OpenAI account | ativo | nenhum | nenhum lugar (fora da `ia_uso`) |
| 10 - Atendimento - IA de atendimento, nó "Ler documento" | ler a foto ou o PDF que o paciente manda | OpenAI | `gpt-4o-mini` | OpenAI account | ativo | nenhum | nenhum lugar (fora da `ia_uso`) |
| 13 - Atendimento - Assistente de gestão, nó "Perguntar à IA (dono)" (pelo 08) | o assistente de gestão do dono da clínica | Anthropic ou OpenAI (pelo 08) | o do 08 | as do 08 | ativo | nenhum em reais | nenhum lugar |
| 09 - Sistema - Voltar à IA, nó "Tentar o Claude" | de hora em hora, com a reserva ligada, uma chamada mínima para ver se o Claude voltou | Anthropic | `claude-haiku-5-5` | API do Claude (RXSync) | ativo; só chama com a reserva ligada | nenhum | nenhum lugar (fora da `ia_uso`) |
| 40 - Site - Mini teste, nó "OpenAI (mini teste)" | o mini teste da assistente na página inicial do site (`webhook/mini-teste-*` do `index.html`) | OpenAI | `gpt-5.6-luna` | OpenAI account | ativo | por volume, não em reais: 300 testes em 24 horas, 3 por WhatsApp, 8 por IP e 8 chamadas por teste (`rx_mini_teste_criar`, `sql/059`) | nenhum lugar em reais; os tokens ficam no `mini_teste` (`sql/156`) |
| `scripts/ia_comparar.mjs` (à mão, fora das Actions) | comparar a assistente do 10 no Sonnet, no Opus e na OpenAI, com o custo por conversa | Anthropic e OpenAI | `claude-sonnet-5-5`, `claude-opus-5-5`, `gpt-5.6-luna` | nenhuma do n8n: as variáveis `ANTHROPIC_API_KEY` e `OPENAI_API_KEY` de quem roda (chaves de teste) | só quando alguém roda | nenhum | a tabela que o próprio script imprime |

Sem IA própria, mas perto dela: o chat do site (`assets/chat-maria.js` → o workflow 45 - Site - Chat da Maria) só
grava o pedido e o entrega à Maria; quem responde é a IA da Maria (o 21 → o 06 dela, na marca RXSync, seção 2). O 07
(Leitura do orquestrador) é um servidor MCP de leitura, sem modelo. As Actions do `rxsync-sistema` e do `rxsync` não
chamam IA.

## 2. Maria Luísa (`marialuisa-sistema` e o painel de TV `marialuisa-painel`)

O ponto único é o workflow 06 (Perguntar à IA): toda conversa e todo papel passam por ele, menos o Batch (o 70, o 71,
o 76 e o 83 mandam e leem o lote direto na Anthropic) e a transcrição (o 20). O modelo vem da tabela `ml.modelos`, pela
linha do papel (`ml.modelo_do_papel`, `sql/062`; sem linha, o 06 para); o que está abaixo é o de partida dos SQL, e o
Jean pode ter trocado pelo "trocar modelo" (o 79 e o 80, trava 63). Cada chamada entra no diário com o custo em reais
(`ml.registrar_ia`, o Batch pela `ml.registrar_ia_lote`, o áudio pela `ml.registrar_transcricao`), e o 06 corta pela
`ml.verba_livre` antes de chamar.

**O teto que vale para todas as linhas desta seção** (menos onde a linha diz outra coisa): R$ 40 por dia e R$ 600 por
mês, somando a Anthropic e a OpenAI, o áudio incluído (`ml.verba`, `sql/131_teto_da_ia_maior.sql`; DEC-343; trava 62).
Ao bater, o 06 devolve "teto de verba" e avisa uma vez por corte (DEC-422, trava 128).

| Workflow e nó | Para que serve | Fornecedor | Modelo (papel) | Credencial | Ligado? | Teto de gasto (dia / mês, onde) | Onde o Jean vê o custo |
|---|---|---|---|---|---|---|---|
| 06 - Sistema - Perguntar à IA, nó "Perguntar ao Claude" | a IA de toda conversa e todo papel | Anthropic | o da linha do papel em `ml.modelos` | API do Claude (Maria Luísa) | ativo | R$ 40 / R$ 600 (`sql/131`) | painel de TV ("Verba do mês": o gasto de hoje, o teto do dia e o mês) |
| 06 - Sistema - Perguntar à IA, nó "Perguntar à OpenAI" | a reserva: quando o crédito da Anthropic acaba ou o Claude falha | OpenAI | a `reserva` da linha do papel: `gpt-6.2-sol` (maria, diretora, supervisora, analista) ou `gpt-6-luna` (pesquisadora, revisora, mordomo) | OpenAI (áudio e reserva) | ativo; só com a reserva ligada (`ml.estado_geral.ia_reserva`) | R$ 40 / R$ 600 (`sql/131`) | painel de TV |
| 17 - Comandos - Ordens do Jean (WhatsApp), 6 nós "Perguntar à IA (06)…" | entender a ordem e a pergunta do Jean, a leitura, a pesquisa e a consulta | Anthropic (pelo 06) | papel maria: `claude-sonnet-5-5` | a do 06 | ativo | R$ 40 / R$ 600 | painel de TV |
| 21 - Conversas - Responder, nó "Perguntar à IA (06)" | escrever a resposta ao contato | Anthropic (pelo 06) | papel maria: `claude-sonnet-5-5` | a do 06 | ativo | R$ 40 / R$ 600 | painel de TV |
| 24 - Conversas - Revisar a resposta, nó "Perguntar ao juiz (06)" | o juiz da Revisora, por sorteio | Anthropic (pelo 06) | papel revisora: `claude-haiku-5-5` (`sql/067`) | a do 06 | ativo | R$ 40 / R$ 600 | painel de TV |
| 24 - Conversas - Revisar a resposta, nó "Pedir a reescrita (06)" | reescrever a resposta reprovada | Anthropic (pelo 06) | papel maria: `claude-sonnet-5-5` | a do 06 | ativo | R$ 40 / R$ 600 | painel de TV |
| 31 - Avisos - Resumo, nó "Agrupar os temas (06)" | agrupar os temas do resumo do dia e da semana | Anthropic (pelo 06) | papel maria: `claude-sonnet-5-5` | a do 06 | ativo; só para quem pediu resumo | R$ 40 / R$ 600 | painel de TV |
| 40 - Parecer - Montar parecer, nó "Perguntar à IA (06)" | escrever o parecer do orçamento | Anthropic (pelo 06) | papel maria: `claude-sonnet-5-5` | a do 06 | ativo | R$ 40 / R$ 600 | painel de TV |
| 70 - Empresa - Pesquisar leads, nós "Perguntar à Pesquisadora (06)" e "Mandar o lote ao Batch" | a Pesquisadora: a ficha dos leads | Anthropic (pelo 06 e pelo Batch) | papel pesquisadora: `claude-haiku-5-5`, Batch | API do Claude (Maria Luísa) | ativo; só trabalha com a cerca ligada pelo Jean (trava 60) e, na AVX, com o `avx.prospeccao` ligado | R$ 40 / R$ 600 e, dentro deles, a verba da cerca e a parte de cada negócio (30% AVX, 70% RXSync; `ml.verba_do_negocio`, `sql/222`) | painel de TV |
| 71 - Empresa - Ler as pesquisas, nós "Consultar o lote" e "Ler os resultados" | ler o lote da Pesquisadora no Batch (o custo pela metade entra no diário) | Anthropic | o do lote (pesquisadora) | API do Claude (Maria Luísa) | ativo; só com lote aberto | o mesmo do 70 | painel de TV |
| 72 - Empresa - Supervisionar, nó "Perguntar à Supervisora (06)" | a Supervisora decide a exceção (resolver, pausar, escalar) | Anthropic (pelo 06) | papel supervisora: `claude-opus-5-5` | a do 06 | ativo; só na missão da empresa | R$ 40 / R$ 600 | painel de TV |
| 76 - Empresa - Diretora, nós "Perguntar à Diretora (06)", "Mandar o pedido ao Batch", "Consultar o lote" e "Ler o resultado" | a Diretora: o plano da semana | Anthropic (Batch e 06) | papel diretora: `claude-opus-5-5`, Batch | API do Claude (Maria Luísa) | ativo; no máximo 4 pedidos por semana (6 com as sondagens) | R$ 40 / R$ 600 e a verba de cada negócio | painel de TV |
| 83 - Empresa - Analista, nós "Perguntar à Analista (06)", "Mandar o pedido ao Batch", "Consultar o lote" e "Ler o resultado" | a Analista: a leitura dos sinais da noite | Anthropic (Batch e 06) | papel analista: `claude-opus-5-5`, Batch | API do Claude (Maria Luísa) | ativo; uma rodada por dia, entre 2h e 6h | R$ 40 / R$ 600 | painel de TV |
| 80 - Empresa - Testar o modelo, nó "Perguntar ao modelo (06)" | rodar o conjunto de testes do papel antes de uma troca de modelo | Anthropic ou OpenAI (pelo 06) | o modelo em teste (`ml.modelo_da_troca`) | a do 06 | ativo; só com uma troca pedida pelo 79 | R$ 40 / R$ 600 (entra como "teste_de_troca") | painel de TV (no gasto; não conta como passagem) |
| 98 - API - Chat do site da AVX, nó "Perguntar à IA (06)" | a Maria no chat do site da AVX e o mordomo da demonstração | Anthropic (pelo 06) | papel maria: `claude-sonnet-5-5`; papel mordomo: `claude-haiku-5-5` (`sql/226`), até 600 tokens de saída | a do 06 | **desligado**: o `avx.chat_site` e o `avx.mordomo_demo` nascem desligados (travas 136 e 137) e o site está com o `ENDERECO` vazio no `assets/chat/chat.js` | R$ 40 / R$ 600 e a parte do chat, que para na metade do teto do dia (R$ 20; trava 136) | painel de TV; o teto do chat vai ao registro técnico e ao e-mail técnico |
| 20 - Conversas - Receber mensagem, nó "Transcrever o áudio" | transcrever o áudio que chega | OpenAI | `gpt-transcribe` | OpenAI (áudio e reserva) | ativo | R$ 40 / R$ 600 (o áudio entra no teto, `sql/068`, DEC-239) | painel de TV |
| 05 - Sistema - Voltar à IA, nó "Tentar o Claude" | com a reserva ou a parada ligada, uma chamada mínima para ver se o Claude voltou | Anthropic | `claude-haiku-5-5` | API do Claude (Maria Luísa) | ativo; só com a reserva ou a parada ligada | olha a verba antes (`ml.verba_livre_agora`), mas a chamada não entra no diário | nenhum lugar |
| 05 - Sistema - Voltar à IA, nó "Tentar a OpenAI" | o mesmo, para ver se a OpenAI voltou | OpenAI | `gpt-6-luna` | OpenAI (áudio e reserva) | ativo; só com a parada ligada | o mesmo do nó acima | nenhum lugar |
| `testes/ensaio/*.mjs` com `ENSAIO_IA=openai` (à mão, fora das Actions) | o ensaio com a conversa na OpenAI de verdade (sem isso, tudo falso) | OpenAI | o do pedido do ensaio | nenhuma do n8n: a `OPENAI_API_KEY` de quem roda | só quando alguém roda | nenhum | nenhum lugar |

O painel de TV (`marialuisa-painel`) não chama IA: só mostra os totais, com a caixa "Verba do mês" (o gasto de hoje, o
teto do dia, o gasto e a verba do mês). O 18 (Leitura do Projeto) é um servidor MCP de leitura, sem modelo; o 08
(Pesquisar na internet) usa a SerpAPI, não a IA. As Actions do `marialuisa-sistema` não chamam IA.

## 3. AVX (`avxautomacao`)

Sem IA própria (ADR 0018, DEC-221 da AVX). O site tem dois pontos que chegariam à IA da Maria, os dois desligados:

| Onde | Para que serve | Fornecedor | Modelo | Credencial | Ligado? | Teto de gasto | Onde o Jean vê o custo |
|---|---|---|---|---|---|---|---|
| `assets/chat/chat.js` (o atalho do chat) → o workflow 98 da Maria | a conversa com a Maria no site | Anthropic, pela Maria | o do 98 (seção 2) | nenhuma no site | **desligado**: `ENDERECO = ''` | o do 98 | o do 98 |
| `assets/app/mordomo.js` (a seção "A casa viva") → o workflow 98 da Maria | o mordomo da demonstração do app | Anthropic, pela Maria | o do 98 (papel mordomo) | nenhuma no site | **desligado**: usa o endereço do `chat.js`, vazio; sem ele, responde pelo intérprete local, sem IA (DEC-242) | o do 98 | o do 98 |

O formulário do site vai ao workflow 95 da Maria, sem IA. As Actions da AVX não chamam IA.

## 4. `saas-standards`

Nenhum uso de IA: nem workflow, nem script, nem Action chama a Anthropic ou a OpenAI. Aqui ficam as regras:
[ADR 0018](../adr/0018-ia-claude-principal.md) (o Claude é a IA principal, uma chave por projeto, o modelo pelo risco e
pelo custo, a falha nunca calada) e [ADR 0017](../adr/0017-tokens-economico.md) (o uso econômico dos tokens e o
cache). Nenhum dos dois diz um teto em reais. O orquestrador roda no app do Claude do Jean (o plano dele, não a API) e
lê os bancos pelos servidores MCP de leitura (o 07 da RXSync e o 18 da Maria), sem modelo no n8n.

## 5. Os totais

Contei como "lugar" cada nó que chama o fornecedor de verdade (o nó HTTP), e não quem pede pelo 06 ou pelo 08.

| Fornecedor | Lugares no n8n | Quais |
|---|---|---|
| Anthropic | 13 nós em 8 workflows | RXSync: 08 "Perguntar ao Claude", 09 "Tentar o Claude" (2). Maria: 06 "Perguntar ao Claude", 05 "Tentar o Claude", 70 "Mandar o lote ao Batch", 71 "Consultar o lote" e "Ler os resultados", 76 e 83 "Mandar o pedido ao Batch", "Consultar o lote" e "Ler o resultado" (11) |
| OpenAI | 7 nós em 6 workflows | RXSync: 08 "Perguntar à OpenAI", 10 "Transcrever áudio" e "Ler documento", 40 "OpenAI (mini teste)" (4). Maria: 06 "Perguntar à OpenAI", 05 "Tentar a OpenAI", 20 "Transcrever o áudio" (3); a reserva de todos os papéis da Maria é o nó do 06 |

Fora do n8n, chamados só à mão: o `scripts/ia_comparar.mjs` do `rxsync-sistema` (Anthropic e OpenAI) e o ensaio da
Maria com `ENSAIO_IA=openai` (OpenAI), os dois com a chave de quem roda.

Quem pede pelo ponto único (sem nó próprio de IA): na RXSync, o 06, o 10 e o 13 (pelo 08); na Maria, o 17, o 21, o 24,
o 31, o 40, o 70, o 72, o 76, o 80, o 83 e o 98 (pelo 06).

### As credenciais

| Credencial (nome) | Id | Tipo | Fornecedor | Projeto | Workflows |
|---|---|---|---|---|---|
| API do Claude (RXSync) | `Jktt96mOpy3LAwvV` | `anthropicApi` | Anthropic | RXSync | 08, 09 |
| API do Claude (Maria Luísa) | `8rUtPxIDA87ow5Vv` | `httpHeaderAuth` | Anthropic | Maria Luísa (o chat e o mordomo da AVX passam por ela) | 05, 06, 70, 71, 76, 83 |
| OpenAI account | `k67qvlMn7T67gGpV` | `openAiApi` | OpenAI | RXSync | 08, 10, 40 |
| OpenAI (áudio e reserva) | `bYjOseVJUz0QM7em` | `openAiApi` | OpenAI | Maria Luísa | 05, 06, 20 |

Uma chave por projeto em cada fornecedor, como pede o ADR 0018: nenhuma credencial é dividida entre a RXSync e a
Maria. A AVX e o `saas-standards` não têm credencial de IA.

## 6. O que não tem teto ou não mostra custo

Só o que apareceu no git. Nada disto mudou nos projetos; o que virar trabalho entra na saas-standards#88 pelo orquestrador (ADR 0024).

1. **A RXSync não tem teto em reais em nenhum uso.** O 08 (as clínicas, o assistente de gestão e a Central), o 10
   (o áudio e o documento) e o 40 (o mini teste) não somam reais nem cortam por gasto. O único freio do 08 é o crédito
   da API do Claude acabar (aí a OpenAI assume, também sem teto); o do 40 é por volume (300 testes por dia, 8 chamadas
   por teste); o da clínica é a franquia de mensagens do plano. A Maria tem o teto no banco (a `ml.verba`, trava 62) e
   a RXSync, não. A auditoria de 18/11/2026 (`rxsync-sistema`, `docs/auditorias/2026-11-18-pente-fino-camada-6-servicos.md`,
   item 21) pede o limite de gasto mensal na OpenAI; o git não diz se foi feito, e não há o mesmo para a Anthropic.
2. **O custo da IA das clínicas e do assistente de gestão não aparece em lugar nenhum.** A tabela `ia_uso` grava os
   tokens de cada chamada do 08 por origem, provedor e modelo, mas nenhuma tela a lê. A Central › Métricas mostra só o
   "Custo de IA (assistente da Central)", e diz ela mesma que "o atendimento das clínicas não entra".
3. **O "Custo de IA (assistente da Central)" usa só o preço da OpenAI.** A conta (`custo_ia_mes`, `sql/109`) multiplica
   todos os tokens do 06 pelo preço da OpenAI digitado à mão; desde a DEC-321, com a `ia_claude_interna` ou a
   `ia_claude_todas` em "SIM", quem responde ao 06 é o Claude Sonnet 5.5, com outro preço.
4. **Na RXSync, o áudio e o documento do 10 (`whisper-1` e `gpt-4o-mini`), o mini teste do 40 e a chamada do 09 ficam
   fora da `ia_uso`.** Só o que passa pelo 08 é contado.
5. **Na Maria, a chamada mínima do 05 não entra no diário** (o "Tentar o Claude" e o "Tentar a OpenAI"): ele olha a
   verba antes, mas o custo da chamada não é somado nem aparece no painel de TV. É pequeno (uma chamada curta por
   rodada, só com a reserva ou a parada ligada).
6. **Os scripts à mão não têm teto nem registro:** o `ia_comparar.mjs` da RXSync e o ensaio da Maria com
   `ENSAIO_IA=openai` gastam na chave de quem roda, fora do diário e da `ia_uso`.
7. **Nenhum documento do `saas-standards` diz um teto de gasto da IA para todos os projetos**: o ADR 0018 e o ADR 0017
   tratam do fornecedor, do modelo e do cache, não de quanto se pode gastar. O teto que existe é local, da Maria
   (DEC-343).
