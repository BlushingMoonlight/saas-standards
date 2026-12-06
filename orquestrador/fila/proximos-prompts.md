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
- Q-133, resposta do Jean (05/12, 16h): o protótipo do painel de TV NÃO foi aprovado: "muito simples, feinho". O que ele
  quer, para um protótipo novo em HTML (pesquisa → protótipo → aprovação, ADR 0004):
  1. mais tridimensional: não seis quadrados num retângulo; uma cena 3D que gira sozinha na TV e se mexe o tempo todo;
  2. o fluxo de informação entre os agentes em tempo real, visível: de onde vem, para onde vai, a cadeia inteira (sem
     o conteúdo, só o movimento);
  3. o que cada agente está fazendo agora (o tipo de atividade, sem nome de contato nem dado de terceiro, trava 70);
  4. além dos números, gráficos (barra, linha, área, medidor; nunca pizza) e as metas de cada frente (quem pôs, a
     meta, onde está), bem esmiuçados;
  5. referência dele: "parece um Power BI": pesquisar painéis de centro de comando, Power BI, Grafana, painéis 3D de
     operação (Three.js, partículas de fluxo), com fontes e datas, antes do protótipo.
  O que continua: só leitura, sem nada para tocar, só totais e tipos (trava 70), dados inventados no protótipo.
  Pesquisa adiantada pelo orquestrador (05/12), para a sessão aprofundar:
  - o padrão do mercado para agentes: um mapa dos agentes em que cada chamada de um ao outro vira uma ligação na
    hora (New Relic, "Agents Service Map", fev/2026); a cadeia de ações como grafo vivo, não lista (Gravitee); o fluxo
    da esquerda para a direita com os totais no cabeçalho (Redpanda, ago/2026); o grafo que cresce enquanto os
    agentes trabalham (GitKraken, out/2026);
  - o 3D: Three.js com nós que pulsam e partículas andando pelas ligações (NeuAIs Observatory); a 3d-force-graph
    (Three.js + d3-force-3d) para o grafo; partículas proporcionais ao volume (sFlow-RT particle, jt-gelflow);
  - a TV: número grande, barra e linha (Geckoboard); versão só para a TV, sem excesso (Klipfolio); fonte e
    tamanho pela distância (digitalsignage.com, Extron); 1920×1080, atualização em menos de 30 s.

## RXSync

- Contratos da Maria (marialuisa-sistema, relatório de 05/12, 16h28), para a próxima rodada:
  A. o webhook `/webhook/maria/saida` (POST, cabeçalho `x-ml-chave`; corpo só com versao, evento_id, tipo
     "pessoa.saiu", ocorrido_em, ref_externa = CLI-NNN, pessoa.telefone_hmac, dados.motivo "pare" ou "esquecer";
     respostas 2xx / 401 / 400 / 409; repetido pelo evento_id é ignorado; acha pela ref ou pelo HMAC, tira da fila
     maria_saida e para de mandar eventos dela, sem apagar o cadastro);
  B. o PR 17: os eventos das clínicas pela maria_saida, desligados na maria_eventos (onboarding.parado 21/22: etapa,
     dias_parado; teste.acabando 25: termina_em, plano; whatsapp.caiu/voltou 23; cliente.golive 23: golive_em, plano;
     cliente.cancelamento 29: motivo_escolhido; cliente.parou rotina nova: dias_sem_uso; cobranca.atrasada 31: dias,
     link_pagamento oficial), pessoa = o dono, nunca a assistente nem paciente; a Política v30 e os Termos v12 pedem o
     ok do Jean.

- SEO (Search Console, 05/12): quase todo clique é da busca "rxsync" (gente que ouviu falar, provavelmente pelo
  ChatGPT); as buscas genéricas já aparecem na posição ~10 sem clique: "lembrete de consulta", "mensagem de
  confirmação de consulta", "agenda de pacientes", "painel de consultas", "cfm whatsapp", "rxsync preço". Pedir:
  pesquisa e guias/textos para essas buscas (um PR por guia); descobrir por que 8 páginas estão fora do índice; o
  Search Console dizia "No referring sitemaps detected" (o Jean enviou o sitemap.xml e pediu a indexação dos 6 guias
  novos e de /guias/ em 05/12); conferir robots.txt, canonical e o sitemap com os guias.

- Repositórios públicos (decisão do Jean: ficam públicos): tirar dos arquivos ATUAIS (não do histórico) o nome de
  clientes e ex-clientes: "Dr. André"/"Dr. André Pontes" (cerca de 100 citações: docs/decisoes.md, docs/planos/,
  docs/projeto-1-gestao-inteligente.md, docs/api.md, o CLAUDE.md e os SQL já aplicados, que não se editam: nesses,
  nada) e a "Tudech", trocando por "um cliente antigo" ou o código (CLI-NNN); a Dra. Regina pelo código CLI-904; e o
  e-mail pessoal do Gmail do sql/005 (aplicado: não se edita; só registrar). Um PR só de documentos, com a lista do
  que trocou; sem reescrever histórico.
- Cadastro progressivo: quem já começou o cadastro antigo (o Jean citou 2 clínicas reais) segue no conectar.html e
  no onboarding.html até o CP-5; pedir que o CP-5 diga com nome o que acontece com quem está no meio (continua de onde
  parou, sem pedir de novo o que já deu, sem perder nada), com um teste para isso, e que a retomada (CP-6) trate essas
  clínicas primeiro.

- URGENTE, conferir primeiro: num print da Dra. Regina (05/12), a Rúbia mandou HOJE, sem o paciente escrever, "Você
  ainda gostaria de agendar a consulta? Posso verificar as opções para atendimento presencial ou por telemedicina."
  numa conversa parada desde ontem (a do arquivo que ela não abriu). Isso é a retomada que saiu (DEC-272) ou um
  lembrete/fila (workflow 11 ou 14). Descobrir pela hora se foi antes ou depois do #373 (15h43) e, se foi depois,
  conserto urgente: a Rúbia nunca puxa conversa sozinha.
- A frieza: a mesma conversa mostra a Rúbia fria e repetitiva (a mesma pergunta presencial/telemedicina 3 vezes).
- A Rúbia (a IA de atendimento das clínicas), pedido do Jean (05/12, 20h25): (1) nunca dizer que não consegue abrir
  arquivo, PDF, foto ou áudio ("mostra incapacidade"): ao receber um arquivo, agir como uma recepcionista que recebe
  um papel: agradecer de forma natural ("Recebi, obrigada!"), seguir a conversa e deixar o arquivo para a equipe ver
  (o "Precisam de você" em Hoje do #373 continua), sem anunciar limitação; (2) a Rúbia está artificial: trazer para
  ela a naturalidade já construída na Maria (a pesquisa "Conversa humana na venda da Maria" e o caderno de vendas,
  adaptados a uma recepção de clínica: frases curtas, balões, uma pergunta por vez, sem repetir, tom da clínica),
  com pesquisa antes (ADR 0004: atendimento humano por WhatsApp em clínicas, com fontes) e respeitando a linguagem
  do CFM. Não negar ser assistente virtual se perguntarem.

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

## Toada (pausado por escolha do Jean em 05/12; prioridade agora é Maria e RXSync)

- O SITE DO TOADA (pedido do Jean, 05/12, 21h22): um site público de apresentação no repositório `toada` (GitHub
  Pages), no MESMO padrão dos sites do RXSync e da AVX: SEO e GEO (robots.txt com os robôs de IA nomeados e liberados,
  FAQPage e Organization/SoftwareApplication em JSON-LD, sitemap com lastmod, guias práticos em páginas próprias no
  formato do rxsync, um PR por guia), página que explica direito o que o Toada é, para quem, como funciona e por quê,
  tudo pesquisado (fontes e datas; ADR 0004), com as exceções e os limites ditos (dado de saúde, 14 a 17 anos, a Dani
  não é nutricionista nem profissional de educação física e não promete resultado: docs/pesquisa/regulacao.md e
  linguagem do CONFEF/CFN). Por enquanto só no endereço do GitHub Pages, sem domínio. O app (fechado até o PR 20)
  continua fora do índice; o site e o app convivem no mesmo repositório sem se misturar. Fluxo primeiro (a árvore e
  os toques do site), depois o protótipo em HTML para o Jean aprovar, depois o código.
  O design do site segue o método do Toada inteiro (o CLAUDE.md, a Fase 2, DEC-039): o fluxo manda; os tokens de
  `assets/design/tokens.css` como única fonte de cor, fonte, espaço e tempo; o `verificar_design.mjs`; uma ação
  principal por tela; capturas em 390 e 820 px, claro e escuro, com os estados; pesquisa de design de sites de apps de
  treino e saúde (os melhores do mercado, com fontes) antes do protótipo; o layout pensado para o que o Toada é.
  O site leva à conta no mesmo padrão que já existe (a entrada pelo e-mail e o código, o cadastro do Começo); a
  assinatura pelo Asaas (o plano já previsto na Fase 3); e o painel do administrador (o do Jean, PRs 12 a 16).
  DECISÃO do Jean (05/12): UM PLANO SÓ, que libera tudo de uma vez (sem níveis nem recursos por plano); registrar como
  DEC e conferir se algum documento previa mais de um plano.

- Entraram o #115, o toada#37, o toada#33 a #36 (o toada#36 entrou antes da pilha do sistema por engano do
  orquestrador: o app segue fechado, sem efeito). A pilha do sistema (#118 a #126 e o topo #128) espera: o Merge do
  #128 parou porque o orçamento de Actions acabou (as conferências não rodaram). Quando voltar: Merge do #128.
- O conector do n8n do Toada não aparece na sessão: ver se precisa religar.
- Q-196 e Q-197 com o Jean (lista dele). O PR 11a só depois delas.
- O próximo: o administrador (PRs 12 a 16), empilhado em cima do #128.
