# Panorama de todos os projetos (08/12/2026, 14h15)

O que é: o retrato de onde está cada projeto, para nenhuma ponta ficar solta e para qualquer sessão (ou um
orquestrador novo) retomar sem ler conversa antiga. Atualizado pelo orquestrador; a lista de tarefas do Jean é a
saas-standards#2, e as ideias para depois ficam em `orquestrador/brainstorm.md`.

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

## AVX — 75%

- **No ar:** a Evolution sem gravar as conversas (#103), o fechamento (#104), os 13 guias, o portão, o painel técnico.
- **Prontos para o Merge (pares, CI verde):** avxautomacao-sistema#105 e avxautomacao#53 (os 3 PDFs refeitos, pelas
  respostas do Jean de 07/12), depois avxautomacao-sistema#106 e avxautomacao#54 (a economia de tokens do mordomo e o
  CLAUDE.md enxuto).
- **Esperando casa de cliente:** o Headscale, a Evolution da AVX (com as variáveis sem gravar), o DNS, o Asaas PJ, o
  número do mordomo, a Maria na AVX.

## Transversal (saas-standards)

- **Feito em 07 e 08/12:** a proteção contra segredos nos 6 repositórios privados, o ADR 0017 (contexto pequeno, índice
  de decisões, cache de verdade, revisor pelo risco, sessões curtas), a pesquisa de tokens
  (`orquestrador/pesquisas/tokens.md`), os três repositórios antigos fora da sessão do orquestrador.
- **Regra do Merge:** só uma pilha com a ordem completa da sessão; nunca reapontar PRs empilhados.

## Agenda

- 08/12, 14h10: Dokploy e GitHub com o orquestrador (o fuso do Toada, a Central no iPad, o MCP do Dokploy, a
  verificação em dois passos, a proteção da main, a selfie do Asaas; e a credencial da OpenAI do Toada).
- Todo dia, 10h41: a rodada diária da Maria (tarefa agendada).
- 14/12, 10h10: a segunda etapa (o motor white label, o Ofício, a entrada padrão e o brainstorm).
- 21/12, 10h10: o Chatwoot fora do site da RXSync.
- 30/12, 11h30: barbearia.
- Sem data, depende de evento: a primeira rodada da Maria (quando chegar "O Claude voltou"); o Asaas em produção
  (quando sair o token).
