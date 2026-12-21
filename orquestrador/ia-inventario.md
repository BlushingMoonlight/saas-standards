# Inventário do que usa IA (API da Anthropic e da OpenAI)

Para o Jean e para o orquestrador. Item 191 da saas-standards#88 (aqui fica o detalhe; a lista é a #88).
Feito em 21/12/2026, lendo o código da `main` de `rxsync-sistema`, `rxsync`, `marialuisa-sistema`, `marialuisa-painel`,
`avxautomacao` e `saas-standards`.

**Como ler "ligado":** todos os workflows citados estão com `active: true` na cópia do n8n no git. O que liga ou desliga
de verdade é o touch point (Maria) ou a chave da Central (RXSync). Na RXSync, as chaves foram conferidas no banco em
21/12 (leitura). Na Maria, o estado dos touch points é o que os documentos dizem; **não foi conferido no ar**.

Fora daqui: o Claude do app e do Claude Code (plano do Jean, não é chamada de API dos produtos).

## Tetos e onde ver o custo (as siglas das tabelas)

| Sigla | O que é | Onde está escrito |
|---|---|---|
| **M** | Teto da Maria: **R$ 40 por dia e R$ 600 por mês**, um só para tudo dela, Anthropic mais OpenAI | `ml.verba`; `sql/131`; DEC-343; trava 62; `docs/produto/operar.md`, seção 6 |
| **M+C** | M e, por dentro dele, a verba da cerca da empresa (mês e dia, dita no "bora trabalhar"); com a AVX na cerca, 30% AVX e 70% RXSync | `ml.cerca`; `docs/fluxo/empresa.md`; `docs/fluxo/prospeccao-avx.md` |
| **M+S** | M e, no chat do site, a metade do teto do dia (R$ 20), mais limites por conversa, endereço e dia | `sql/218`; DEC-456; trava 136 |
| **R** | **Sem teto em reais.** Só os limites de volume ditos na linha | |
| **Vê M** | Painel de TV (gasto do dia e do mês contra o teto), "Ler estado" (hoje e mês) e e-mail quando o teto corta. Por uso ou papel, só no banco (`ml.diario`) | `sql/245`; DEC-431; `docs/fluxo/painel.md` |
| **Vê nada** | Nenhuma tela mostra o custo | |

## Maria Luísa (`marialuisa-sistema`)

Modelos (tabela `ml.modelos`, muda pelo comando "trocar modelo"):

| Papel | Modelo | Reserva (OpenAI) |
|---|---|---|
| maria (conversa, ordens, resumo, parecer) | `claude-opus-5-5`, esforço médio (DEC-358, conferido em 10/12) | `gpt-6.2-sol` |
| diretora, supervisora, analista | `claude-opus-5-5` | `gpt-6.2-sol` |
| pesquisadora, revisora, mordomo | `claude-haiku-5-5` | `gpt-6-luna` |

Credenciais: **CM** = "API do Claude (Maria Luísa)"; **OM** = "OpenAI (áudio e reserva)".

| Workflow e nó | Para que serve | Fornecedor e modelo | Credencial | Ligado? | Teto | Custo |
|---|---|---|---|---|---|---|
| 06 "Perguntar ao Claude" | porta única da IA de texto | Anthropic, o do papel | CM | sim | M | Vê M |
| 06 "Perguntar à OpenAI" | reserva quando o Claude falha ou o crédito acaba | OpenAI, a reserva do papel | OM | sim, só na falha | M | Vê M |
| 05 "Tentar o Claude" | ver se o Claude voltou | Anthropic, `claude-haiku-5-5` | CM | sim, só com reserva ou IA parada | nenhum (16 tokens) | Vê nada |
| 05 "Tentar a OpenAI" | ver se a OpenAI voltou | OpenAI, `gpt-6-luna` | OM | sim, só com a IA parada | nenhum (16 tokens) | Vê nada |
| 20 "Transcrever o áudio" | áudio de contato vira texto | OpenAI, `gpt-transcribe` | OM | sim | M (conta, mas não barra) | Vê M |
| 21 "Perguntar à IA (06)" (o 23 "Perguntar à IA (21)" passa por aqui) | responder e lembrar contatos | pelo 06, maria | CM / OM | sim, por papel: `jean.*`, `rxsync.*`, `avx.*` | M | Vê M |
| 17 "Perguntar à IA (06)" (6 nós: ordem, leitura, pesquisa, consulta, segunda consulta, resposta) | ordens do Jean pelo WhatsApp | pelo 06, maria | CM / OM | sim | M | Vê M |
| 24 "Perguntar ao juiz (06)" | a Revisora confere cerca de 40% das respostas | pelo 06, revisora | CM / OM | sim | M | Vê M |
| 24 "Pedir a reescrita (06)" | reescrever a resposta reprovada | pelo 06, maria | CM / OM | sim | M | Vê M |
| 31 "Agrupar os temas (06)" | temas do resumo da semana | pelo 06, maria | CM / OM | sim (`geral.resumo_semana`, ligado em 06/12) | M | Vê M |
| 40 "Perguntar à IA (06)" | escrever o parecer | pelo 06, maria | CM / OM | sim, quando há parecer | M | Vê M |
| 70 "Mandar o lote ao Batch" e "Perguntar à Pesquisadora (06)" | ficha do lead | Anthropic Batch ou pelo 06, pesquisadora | CM | só com a cerca ligada (nenhuma aprovada até 14/12) | M+C | Vê M |
| 71 "Consultar o lote" e "Ler os resultados" | buscar o Batch da 70 | Anthropic Batch | CM | só com pesquisa pedida | custo no 70 | Vê M |
| 72 "Perguntar à Supervisora (06)" | exceções da conversa da empresa | pelo 06, supervisora | CM / OM | só nas missões da empresa | M+C | Vê M |
| 76 "Mandar o pedido ao Batch", "Consultar o lote", "Ler o resultado", "Perguntar à Diretora (06)" | plano da semana | Anthropic Batch ou pelo 06, diretora | CM | só com a cerca ligada | M+C | Vê M |
| 83 "Mandar o pedido ao Batch", "Consultar o lote", "Ler o resultado", "Perguntar à Analista (06)" | análise das conversas | Anthropic Batch ou pelo 06, analista | CM | só com a cerca ligada | M+C | Vê M |
| 80 "Perguntar ao modelo (06)" | testar uma troca de modelo | pelo 06, o modelo em teste | CM / OM | só com troca pedida | M | Vê M |
| 98 "Perguntar à IA (06)" | chat do site da AVX e mordomo da demonstração | pelo 06, maria ou mordomo | CM / OM | **desligado** (`avx.chat_site`, `avx.mordomo_demo`; #88, item 23) | M+S | Vê M |

## RXSync (`rxsync-sistema`)

Chaves em 21/12: `ia_claude_interna` e `ia_claude_todas` em SIM (o Claude é o principal); reserva desligada.

Credenciais: **CR** = "API do Claude (RXSync)"; **OR** = "OpenAI account".

| Workflow e nó | Para que serve | Fornecedor e modelo | Credencial | Ligado? | Teto | Custo |
|---|---|---|---|---|---|---|
| 08 "Perguntar ao Claude" | porta da IA do 06, 10 e 13 | Anthropic, `claude-sonnet-5-5` | CR | sim | R | só tokens em `ia_uso` (banco) |
| 08 "Perguntar à OpenAI" | reserva | OpenAI, `gpt-5.6-luna` | OR | sim, só na falha | R | só tokens em `ia_uso` |
| 09 "Tentar o Claude" | ver se o Claude voltou | Anthropic, `claude-haiku-5-5` | CR | sim, só com a reserva | nenhum (16 tokens) | Vê nada |
| 10 "Perguntar à IA" | atende o paciente no WhatsApp | pelo 08 | CR / OR | sim, por clínica | R: franquia de mensagens (padrão 5.000 por mês), que só corta com `limitar_franquia = SIM` | só tokens em `ia_uso` |
| 10 "Transcrever áudio" | áudio do paciente vira texto | OpenAI, `whisper-1` | OR | sim | R, sem limite próprio | Vê nada |
| 10 "Ler documento" | ler foto ou PDF do paciente | OpenAI, `gpt-4o-mini` | OR | sim, onde o plano tem o recurso | R: arquivo até 8 MB | Vê nada |
| 13 "Perguntar à IA (dono)" | assistente de gestão | pelo 08 | CR / OR | sim | R: perguntas por dia por clínica (20 no Essencial e teste, 60 nos outros; `sql/173`) | só tokens em `ia_uso` |
| 06 "Perguntar à IA (1 a 4)" | assistente da Central | pelo 08 (o Claude com esforço médio) | CR / OR | sim (`tela_assistente`) | R: 100 perguntas por dia e 10 por minuto (`sql/061`) | Central › Métricas (sem o preço, ver abaixo) |
| 40 "OpenAI (mini teste)" | "Teste a assistente" no site | OpenAI, `gpt-5.6-luna` | OR | sim | R: 5 mensagens e 8 chamadas por teste; 3 testes por WhatsApp e 8 por IP em 24h; 300 por dia | Vê nada |

Script à mão: `scripts/ia_comparar.mjs` chama as duas APIs com chaves de teste do ambiente, fora de qualquer teto.

## Sites, painel e padrões

| Repositório | Uso de IA |
|---|---|
| `rxsync` | nenhuma chamada direta: o mini teste vai ao 40 e a Central mostra o custo |
| `marialuisa-painel` | nenhuma IA: só mostra o gasto da Maria |
| `avxautomacao` | `assets/chat/chat.js` e `assets/app/mordomo.js` falariam com o 98 da Maria; o endereço do `chat.js` está vazio (desligado). Sem credencial de IA |
| `saas-standards` | nenhum workflow, script ou Action chama as APIs |

Os ensaios da Maria (`testes/ensaio/`) só chamam a OpenAI de verdade se alguém passar `ENSAIO_IA=openai` e uma chave.
Nenhuma GitHub Action dos seis repositórios chama as APIs.

## Total por fornecedor

Contagem de nós do n8n que chamam a API direto (quem passa pelo 06 ou pelo 08 não conta de novo). O repositório não
guarda o valor gasto.

| Fornecedor | Maria | RXSync | Total |
|---|---|---|---|
| Anthropic | 11 (05, 06, 70, 71, 76, 83) | 2 (08, 09) | 13 |
| OpenAI | 3 (05, 06, 20) | 4 (08, 10 duas vezes, 40) | 7 |

## Credenciais

| Fornecedor | Nome no n8n | Id | Projeto |
|---|---|---|---|
| Anthropic | API do Claude (Maria Luísa) | `8rUtPxIDA87ow5Vv` | Maria (e, por ela, o site da AVX) |
| Anthropic | API do Claude (RXSync) | `Jktt96mOpy3LAwvV` | RXSync |
| OpenAI | OpenAI (áudio e reserva) | `bYjOseVJUz0QM7em` | Maria |
| OpenAI | OpenAI account | `k67qvlMn7T67gGpV` | RXSync |

Pela #88 (item 17), os dois n8n usam o saldo da mesma conta da OpenAI. Pelo ADR 0018, o Claude é pago pelos créditos
do plano do Jean.

## O que não tem teto ou não mostra custo

1. **RXSync não tem teto em reais**, nem por dia nem por mês, para nenhum uso. O teto da Maria não a cobre.
2. **Central › Métricas não mostra o custo em reais:** `preco_mil_tokens_entrada` e `_saida` estão em 0 (conferido em 21/12). Além
   disso, o cartão cobre só o assistente da Central, e o preço pedido é o "da OpenAI", com o Central rodando no Claude.
3. **O consumo das clínicas e do assistente de gestão** (`ia_uso`) está só no banco, em tokens, sem tela e sem reais.
4. **Fora de qualquer contagem:** o áudio (10), a leitura de documento (10) e o mini teste do site (40).
5. **O mini teste público usa a mesma credencial da OpenAI dos pacientes.** A chave só do site, com limite, que está em
   `rxsync-sistema/docs/decisoes.md`, não aparece no workflow.
6. **Maria: o áudio (20) entra na conta do teto, mas o 20 não confere o teto antes de transcrever.**
7. **As chamadas de teste do 05 e do 09** não entram em conta nenhuma (são de 16 tokens).
8. **Limite nas contas dos fornecedores:** os documentos dizem que a OpenAI tem limite na conta e que o Console da
   Anthropic fica sem forma de pagamento (trava 27), mas o repositório não registra a conferência de nenhum dos dois.
9. **Documento atrasado:** `marialuisa-sistema/docs/produto/operar.md`, seção 6, diz que o painel de TV mostra só o gasto
   da empresa de agentes; o `sql/245` (DEC-431) já mostra o da IA inteira.
