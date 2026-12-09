# Panorama de todos os projetos (08/12/2026, 14h15)

O que é: o retrato de onde está cada projeto, para nenhuma ponta ficar solta e para qualquer sessão (ou um
orquestrador novo) retomar sem ler conversa antiga. Atualizado pelo orquestrador; a lista de tarefas do Jean é a
saas-standards#2, e as ideias para depois ficam em `orquestrador/brainstorm.md`.

## Merges de 08/12, 22h40 a 23h10

- Toada: toada-sistema#159 e toada#57 (o código de barras), publicados; a sessão abre o par dos nutrientes e para
  (continua na conta Pro).
- Maria: #181 a #186, na ordem da pilha, publicados.
- AVX: #106 e #54 (o mordomo) fechados sem Merge, pela decisão de 08/12; o #105 e o #53 (os PDFs) esperam o plano.

## Amanhã cedo, 09/12 (organizado em 08/12, 21h30)

1. **A assistente que não responde (as duas clínicas, o mesmo sintoma).** A Dra. Regina religou no almoço e a Rúbia
   não age; a Larissa (Dermatovet, em teste) fez o teste e a conversa conta no painel, sem resposta. O workflow 10 não
   tem erro desde 05/12 (ele só guarda as execuções com erro): ele não está sendo chamado ou escolhe não responder
   (a pausa, as 12 horas depois de a clínica responder, o número, o saldo da OpenAI). Primeiro da lista.
2. **O Reservio da Dra. Regina:** o #417 (o rebase e o N1 da outra conta), a revisão do orquestrador e o Merge;
   depois, o critério de religar com ela. Saber quantos pacientes receberam confirmação de consulta que não existia
   mais (a Elaine e a Amanda, em 07/12) e se ela quer mandar um aviso a eles; a consulta desmarcada no Reservio tem de
   cancelar a confirmação que ainda vai sair.
3. **A conversa da Rúbia (a queixa da Dra. Regina de 07/12):** apresentar-se primeiro, responder em sequência, não
   repetir "A equipe foi avisada" nem responder "Entendi" a um bom-dia; o caso das receitas e do link da Memed passa à
   clínica com o contexto. Conferir que o #403 cobre tudo, ou acrescentar.
4. **A Larissa:** a resposta do Google Agenda (a tela era a do Reservio) e o resultado do item 1.
5. **A Nayana:** as fotos da agenda de papel, quando ela mandar (a planilha da importação), e o e-mail dela.
6. Depois: a fila da RXSync, os 12 PRs prontos, o Dokploy às 9h40, a Maria de volta ao Claude e o plano da AVX.

## RXSync — 96%

- **No ar:** o painel, a Central, o cadastro progressivo até o CP-4, o chat do site ligado à Maria, os Termos v12, o
  número do WhatsApp escolhido antes do código (#414 e rxsync#212).
- **Incidente aberto (prioridade):** a agenda da Dra. Regina (CLI-904) fora de sincronia com o Reservio. Entraram o
  #415 e o #416; o revisor do orquestrador achou o B1 a B3, consertados no #417 (outra conta), e depois o N1 (a
  cancelada que a equipe exclui volta). O #417 espera o rebase e o N1 da outra conta; depois, nova revisão do
  orquestrador e o Merge. A assistente da Dra. Regina está pausada por ela; religar só com o critério do #417 (contagem
  "igual" duas vezes, consultas no Postgres, número conferido com a clínica e teste junto).
- **Prontos, esperando a fila única da sessão (uma base só, cada PR sobre o anterior):** #403 (a Rúbia), #401 e #402
  (avisos sem senha), #400 (os nomes, #265, com a aprovação do Jean), #404 e rxsync#205 (CP-5), #405 e rxsync#206
  (resumo do contrato), #409 e rxsync#208, #410 (indicação 1 e 2, desligadas), #408 (medir o cache), #406 e #407 (o
  índice e o CLAUDE.md enxuto).
- **Segurados para o Jean ler:** #411 e rxsync#209 (Termos v13 e Política v32), #412 e rxsync#210 (Política v33),
  #413 e rxsync#211 (CP-7, depois do #412).
- **Esperando data:** o Chatwoot fora do site (#394 e rxsync#200) em 21/12; o Asaas em produção (#323) quando sair o
  token de produção (apaga dado: o ok do Jean e o snapshot do dia).
- **Próximo trabalho, depois da fila e do #417 (decidido em 08/12):** a IA das clínicas passa da OpenAI para a API do
  Claude (os créditos do Ultra), com a OpenAI de reserva, como na Maria. O Sonnet por padrão; um agente compara o
  consumo e as respostas do Sonnet, do Opus e da OpenAI antes. Entra primeiro na clínica interna. A Política e tudo o
  que cita a OpenAI ficam no mesmo padrão. A OpenAI tem uns US$ 2, que dão umas 2 semanas.
- **Pedido de cliente (08/12, a Larissa, Dermatovet):** ligar o Google Agenda como o Reservio (hoje só existe exportar o
  arquivo, em Agenda › ⋯ Mais). Fluxo primeiro e pesquisa (a verificação do Google para o acesso à agenda), depois
  da fila e do #417, junto com a troca para o Claude.
- **Erro visto em 08/12:** a Central › Leads não sabe que a Maria já falou com o lead (o IGO, a Clínica Morada e o HUB
  MEDICAL ficaram "Sem resposta" depois do contato dela, e o IGO já tinha dito não). O evento da Maria precisa mudar o lead
  na Central sozinho; e o resumo da Maria conta esses como "deixou o telefone". Entra no prompt da RXSync e da Maria.
- **Para o Jean decidir:** a #265 (o padrão dos nomes e as Q-NOM-1 a 3, sugestões: deixar, sim, sim).
- **Clientes:** a Dra. Regina (o incidente acima); a Nayana (PneumoSono) criou a conta e vai conectar o número da
  clínica; a Larissa (Dermatovet) está terminando o cadastro sozinha (sem mensagem da Maria).

## Maria — 95%

- **No ar:** os 9 consertos de 07/12 (#172 a #180), as chaves da RXSync (#171), o "Segurar a conversa" no Projeto
  (exceção no ADR 0009), a agenda do Jean (ML_AGENDA_ICAL).
- **Prontos para o Merge (pilha #181 → #186, CI verde):** a busca que se renova (bug D), o "pode" no meio da frase
  (bug E), o "pode me chamar amanhã" (Q-141), o índice das decisões, o CLAUDE.md enxuto e o cache de prompt de verdade.
- **Esperando:** sair da reserva da OpenAI (os US$ 200 do Ultra caíram em 08/12; ela volta sozinha na conferência de
  hora em hora e manda o e-mail "O Claude voltou"); depois, a primeira rodada da empresa (os 6 "Só testar" e o "bora
  trabalhar", Brasil, R$ 40 no mês e R$ 3 por dia).
- **Para o Jean:** colar as instruções novas do Projeto (o arquivo de 07/12) e, se quiser, encerrar no Projeto a
  missão 10 (a retomada da Larissa).
- **Segunda etapa (14/12, no brainstorm):** os avisos com contexto, a mesma pessoa com outro número, a regra de não
  incomodar (com a prospecção) e a agenda de papel pela foto.

## Toada — 90%

- **Sessão nova, na outra conta Claude Pro** (a antiga fica parada). Entraram até o PR 22.
- **Prontos para o Merge:** toada-sistema#159 e toada#57 (o PR 21b, o código de barras).
- **Próximos, sem depender do Jean:** os PRs 23 e 24 (as ideias e os nutrientes) e as pendências pequenas.
- **Parados até o Jean:** o 19b (a credencial "OpenAI (Toada)" no n8n e as J3, J8, J10 e J11, sugestões no relatório
  de 07/12), o 20 (as Q-016 e Q-064), o workflow 31 (a mesma credencial), os 25 e 26 (as chaves VAPID e o fuso do n8n).
- **Antes do primeiro usuário:** a restauração do backup testada, o e-mail do domínio do Toada, as questões jurídicas
  do Jean, as revisões profissionais (CRN, CREF, médico e advogado), o teste no iPhone e no iPad.

## AVX — encerrada, fica só o site (decisão do Jean, 08/12, 21h28)

- **Fica:** o site público (`avxautomacao`), os 13 guias, a Política, os Termos, o Search Console e o Analytics,
  intactos; a repaginação (o site novo da DEC-161, aprovado e ainda não construído) vira o trabalho que sobra; a Maria
  atendendo quem chega pelo site.
- **Sai tudo o resto:** o App AVX, o painel técnico, a Central, o servidor (o portão e o túnel), o mordomo, o banco
  `avx`, e o projeto da AVX inteiro no Dokploy (o n8n, a Evolution e o Headscale), sem dependência de VPS; a demonstração
  do App e os protótipos do App e do painel no site; os ADRs 0010 e 0013 ficam sem uso; o #106 e o #54 fechados; as
  chaves, os segredos e o conector "n8n AVX" apagados; as tarefas da AVX na #2 e na agenda.
- **Encerramento da AVX (09/12/2026):** os passos 4 a 6 entraram (avxautomacao-sistema#114 a #116, avxautomacao#58); a remessa terminou sem envio (nenhum contato guardado); a Maria publica o conhecimento pelo site, com a chave nova; o Jean fez o passo 5 às 15h02 (o projeto `avx` do Dokploy, o conector "n8n AVX" e o resto, sem mexer em nada fora dele). O Jean apagou o avxautomacao-sistema às 15h04: a AVX fica só com o site e a Maria.
- **A instalação:** quando aparecer cliente, o Jean instala do jeito dele, só o Home Assistant com a Nabu Casa, e um
  projeto pequeno à parte faz o layout; cada projeto independente, sem nada no servidor.
- **A ficha do site:** sem o n8n da AVX, vai direto para a Maria (um webhook público no n8n dela, só para a ficha da
  AVX, com a origem conferida e o limite por hora; exceção ao ADR 0014, que o orquestrador registra), e o pedido do
  titular fica pelo e-mail de privacidade.
- **A ordem:** o plano amanhã, depois da fila da RXSync, para o Jean aprovar (apaga dado: o ok dele e o snapshot do
  dia); primeiro a ficha nova na Maria, depois o site sem o que sai, por último o Dokploy (à mão, com o passo a passo).
  Os 3 PDFs (#105 e #53) só ficam se não prometerem o App nem o mordomo.

## Transversal (saas-standards)

- **Feito em 07 e 08/12:** a proteção contra segredos nos 6 repositórios privados, o ADR 0017 (contexto pequeno, índice
  de decisões, cache de verdade, revisor pelo risco, sessões curtas), a pesquisa de tokens
  (`orquestrador/pesquisas/tokens.md`), os três repositórios antigos fora da sessão do orquestrador.
- **Regra do Merge:** só uma pilha com a ordem completa da sessão; nunca reapontar PRs empilhados.

## Agenda

- 08/12, 14h10: Dokploy e GitHub com o orquestrador (o fuso do Toada, a Central no iPad, o MCP do Dokploy, a
  verificação em dois passos, a proteção da main, a selfie do Asaas; e a credencial da OpenAI do Toada).
- Todo dia, 10h41: a rodada diária da Maria (tarefa agendada).
- 14/12, 10h10: a segunda etapa (os upgrades, o motor white label e a entrada padrão).
- 21/12, 10h10: o Chatwoot fora do site da RXSync.
- 30/12, 11h30: barbearia.
- Sem data, depende de evento: a primeira rodada da Maria (quando chegar "O Claude voltou"); o Asaas em produção
  (quando sair o token).


## Toada até sexta, 11/12/2026 (decidido em 09/12)

O Jean precisa do Toada inteiro com os amigos usando na sexta (base, musculação, corrida/caminhada/bike e evolução; a voz fica fora). Quatro sessões do Claude Code em paralelo, cada uma com a sua faixa de números; o orquestrador mescla um PR por vez e elas rebaseiam o seguinte.

| Sessão | Entrega | DEC | sql | Q | Workflows |
| --- | --- | --- | --- | --- | --- |
| Toada (A) | 1. Base (PRs 20 a 26) | 208 a 229 | 037 a 044 | 274 a 279 | os da base |
| Toada B | 2. Musculação | 230 a 249 | 045 a 052 | 280 a 284 | 40, 41, 44 |
| Toada C | 3. Corrida, caminhada e bike (a Polar por último) | 250 a 269 | 053 a 060 | 285 a 289 | 42, 43, 45, 47, 48, 49, 63 |
| Toada D | 4. Evolução | 270 a 289 | 061 a 068 | 290 a 294 | 60, 61, 62, 64, 65, 66 |
| Toada E | O site de apresentação (3D, conceitual; DEC-151) | 290 a 299 | nenhum | 295 a 299 | nenhum |
| Toada F | A Polar (saiu da C) | 300 a 309 | 069 a 072 | 300 a 304 | 43, 45, 47, 48, 49 (a C fica com 42 e 63) |
| Toada G | Os testes de ponta a ponta e o roteiro do Jean | 310 a 314 | nenhum | 305 a 309 | nenhum |

As tarefas do Jean para isso estão na #2 e na agenda (a seção 7 da Dani em 09/12, o fuso e as chaves VAPID em 10/12, a Polar, o teste no iPhone e no iPad em 10/12 à noite, o convite em 11/12 de manhã). A entrega é sexta de manhã, no celular de cada amigo, marcada há um mês: não desmarca.
