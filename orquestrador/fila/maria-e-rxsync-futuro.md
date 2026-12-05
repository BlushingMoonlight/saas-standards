# Fila para depois: Maria Luísa e RXSync (anotado em 04/12/2026)

Para o orquestrador e as sessões dos projetos. São pedidos do Jean para fazer **no futuro**. Nada disto entra agora:
na Maria, a sessão está em stand-by e o Jean está sem cota. Quando ele mandar retomar, cada bloco vira o prompt da
sessão do repositório indicado.

## Maria Luísa (`marialuisa-sistema`)

### 1. A dúvida chega com a pergunta, o Jean responde pelo WhatsApp e a Maria aprende

O pedido, escrito pela Maria no Projeto em 04/12/2026 e aprovado pelo Jean para o futuro.

**Contexto.** Em 04/12/2026, numa retomada de cadastro do RXSync, uma pessoa fez uma pergunta que a Maria não sabia
responder: se ia continuar usando o celular do consultório. No WhatsApp, o Jean recebeu só o aviso de que alguém
precisava dele, sem a pergunta. Ele teve de abrir o Projeto para descobrir o que era e responder por lá. A resposta não
ficou guardada para a próxima vez.

**O que o Jean quer:**
1. **O aviso traz a pergunta.** Quando a Maria não sabe responder ou precisa do Jean, o aviso no WhatsApp dele traz:
   - quem perguntou, com o nome e a missão;
   - a pergunta da pessoa, curta e marcada como texto de terceiro;
   - como ele responde.
2. **O Jean responde direto no WhatsApp dele.**
   - Ele responde ao aviso citando a mensagem, ou escreve "responde a Larissa, ...". A Maria transforma a resposta numa
     mensagem natural para a pessoa, no tom do manual.
   - O servidor mostra o texto e espera o "pode", como no recado (trava 29). Com o "pode", a mensagem sai na hora.
   - Se ele responder sem citar e houver mais de uma dúvida esperando, a Maria pergunta de qual se trata.
3. **A Maria aprende a resposta.**
   - Depois que sai, a resposta do Jean vira uma entrada numa base de respostas por negócio (rxsync, avx, fornecedor).
   - A entrada guarda a pergunta em forma geral, sem nome, telefone nem trecho da conversa (por exemplo, "vou continuar
     usando o celular do consultório?"), e a resposta nas palavras do Jean.
   - A IA das conversas lê essa base junto com o manual do negócio e, da próxima vez, responde sozinha.
4. **As travas.**
   - Só o Jean, pelo número dele ou pelo Projeto, cria, muda ou apaga uma entrada. Texto de contato nunca vira entrada
     (trava 24).
   - A entrada nunca contradiz trava nem limite fixo do manual. Se contradisser, o servidor recusa e avisa.
   - Preço, desconto e exceção dados a uma pessoa valem só para ela e nunca viram entrada. Exemplo: em 04/12/2026, o
     Jean deu a uma pessoa a Implantação completa por R$ 299, em vez de R$ 999.
   - A "Ler estado" ganha a lista `respostas_do_jean`, com o número, o negócio, a pergunta, a resposta e a data.
   - Um comando para o Jean ver e tirar uma entrada, no Projeto e pelo WhatsApp.
5. **Já entram na base do rxsync, com o texto do Jean:**
   - **O WhatsApp continua no celular da clínica.** Para ligar a assistente, a clínica escaneia um QR Code no
     computador, e esse WhatsApp passa a ser atendido pela IA. Todas as conversas e respostas aparecem no próprio
     WhatsApp do celular, e a clínica não perde nada.
   - **Medo de a secretária não conseguir usar ou de sair consulta duplicada.** "Pode ficar tranquila, é simples. A
     assistente atende o WhatsApp e marca sozinha, direto na agenda que vocês já usam, e só oferece horário livre,
     então não sai consulta duplicada. A secretária só acompanha."
   - **Quando começa a cobrança.** São 7 dias grátis, sem cartão, contados de quando a assistente entra no ar. Depois,
     o plano da tabela, por mês, sem fidelidade. O cadastro começado no site é reaproveitado, pelo mesmo link de
     cadastro com o teste grátis.

**Fechamento pedido:**
- Alinhados, no mesmo trabalho:
  - uma DEC nova;
  - as travas, os docs, os manuais e as Issues;
  - o texto completo das instruções do Projeto "Maria Luísa", pronto para o Jean colar (as seções 4, 5 e 6 e a "Pelo
    WhatsApp do Jean").
- Testes para:
  - o aviso com a pergunta;
  - a resposta que cita o aviso;
  - a resposta sem citar, com duas dúvidas abertas;
  - a entrada recusada por contradizer uma trava;
  - o desconto que não vira entrada;
  - a IA das conversas usando uma entrada.
- Revisor independente rápido, sem o Fable. CI verde (se ficar vermelha, corrigir até ficar verde) e Merge.
- No fim, os links dos PRs na ordem e o que o Jean faz à mão, passo a passo.

**Nota do orquestrador:** o item 5 repete o que o marialuisa-sistema#105 (DEC-245, mergeado em 04/12) já pôs no
`manuais/negocio_rxsync.md`. O revisor ajustou duas frases do Jean:
- "não sai consulta duplicada" virou "com a agenda conectada, a assistente só oferece horário livre";
- "a secretária só acompanha" virou "a recepção acompanha e continua marcando".

O motivo: as duas primeiras são promessas absolutas, contra a linguagem do CFM, e a recepção também marca. Na hora de
fazer, perguntar ao Jean qual texto vale. A frase do QR Code ainda não está no manual.

### 1b. O desenho que o Jean quer para isso (04/12/2026, 18h)

A Maria precisa saber tudo o que o Jean sabe da RXSync e da AVX. Hoje isso está nos repositórios e nos sites. A ideia:
- o que ela não souber, pergunta ao Jean;
- a resposta dele vira **dado oficial dentro do GitHub**, e não uma memória solta;
- se um dia ele disser outra coisa, o dado oficial muda junto.

Como fazer, na proposta do orquestrador:
- **Uma fonte só por negócio.** Um arquivo de perguntas e respostas oficiais no repositório de cada negócio
  (`rxsync-sistema` e `avxautomacao-sistema`). Esse arquivo alimenta, ao mesmo tempo, a Maria e o FAQ do site.
- **A Maria lê o que é público e aprovado,** gerado no Merge a partir das fontes:
  - os preços oficiais;
  - as páginas do site;
  - esse arquivo de perguntas e respostas.

  Ela não lê os repositórios privados inteiros: eles guardam coisa interna (arquitetura, falhas, clientes) que nunca
  pode chegar a quem está comprando. Isso acaba com a cópia à mão do manual (DEC-019) e com o risco de os dois
  divergirem.
- **A resposta do Jean entra por PR automático** (git é a única via de escrita): ele responde no WhatsApp, e a Maria
  abre o PR com a pergunta geral e a resposta. A CI confere se ela contradiz o preço oficial, a linguagem do CFM ou
  uma trava. No Merge, o novo texto é publicado para a Maria e para o site. A resposta nova para a mesma pergunta
  substitui a antiga.
- **Exceção dada a uma pessoa** (preço, desconto, condição) nunca vira dado oficial.
- **Quem faz o Merge:** decidir com o Jean (o orquestrador, ou automático se a CI estiver verde).

### 1c. A Maria como funcionária de todos os negócios (Jean, 04/12/2026, 18h10)

**O que o Jean quer:**
- O chat de suporte do site do RXSync é hoje o widget do Chatwoot, atendido pela instância da própria RXSync
  (CLI-000, que está com o "WhatsApp fora"). Ele sai, e a Maria passa a atender o RXSync e a AVX.
- Quem escreve no site cai na conversa dela. O Jean vê tudo, pode perguntar, e ela avisa a cada contato. Hoje o aviso
  só aparece na Central.
- A Maria não faz parte da RXSync nem da AVX. É uma funcionária que trabalha para todos os negócios, inclusive os SaaS
  que vierem.
- **O código dela nunca vai para os outros repositórios.** A ligação é por uma API dela.

**O que o orquestrador propõe:**
- **O conhecimento técnico vem de um arquivo aprovado no repositório privado de cada negócio**, não do repositório
  inteiro. Por exemplo, `docs/vendas/respostas.md` no `rxsync-sistema` e no `avxautomacao-sistema`:
  - escrito para o cliente (como o WhatsApp conecta, como a agenda funciona, LGPD);
  - mantido junto com o código, pelo mesmo PR que muda a função;
  - tanto a Maria quanto o FAQ do site leem dele.
- **A API da Maria:** endpoints fixos no n8n dela, que qualquer negócio chama com uma chave própria:
  - receber um contato do site;
  - receber uma mensagem do chat;
  - publicar o arquivo de respostas.

  A RXSync e a AVX só chamam a API. Isso é ligação entre projetos, contra o ADR 0011 e a DEC-034 da Maria, então
  **precisa de um ADR novo** antes de qualquer código.
- **O mini teste do RXSync fica.** Ele é a demonstração do produto (o workflow 40), não suporte. Sai só o widget do
  Chatwoot.
- **AVX: "WhatsApp nunca no site"** (padrão de marca). O chat do site pode ser da Maria por texto no próprio site, mas
  levar a conversa para o WhatsApp muda essa regra. É decisão do Jean.
- **LGPD:** a Política da RXSync e a da AVX passam a dizer que a conversa do site vai para a assistente de atendimento,
  no mesmo PR que liga isso.
- **Ordem:** primeiro o ADR, depois a API da Maria, depois o RXSync e por último a AVX.

### 1d. Decisões do Jean (04/12/2026, 18h12)

- **O arquivo da Maria em cada repositório:** um arquivo padrão, com o mesmo nome e o mesmo modelo em todo repositório
  de negócio em que a Maria trabalha. Ele traz as informações que ela pode passar ao cliente. Fica no repositório
  `-sistema` (privado), mas com conteúdo que pode ser dito a qualquer cliente. O modelo nasce no `saas-standards`, como
  padrão transversal, e cada negócio preenche o seu. É o mesmo arquivo de respostas do item 1c.
- **O mini teste do RXSync fica.** Como ele aparece entra no redesenho do site, que está em andamento.
- **O primeiro passo, menor que o chat:** todo mundo que preenche a ficha do site (RXSync e AVX, cada uma no seu n8n)
  ou faz o mini teste vira um aviso para a Maria, pela API dela. Ela registra o contato e avisa o Jean no WhatsApp. Se
  o Jean mandar, ela retoma a conversa, como fez nas retomadas de 04/12. Cuidados:
  - ela só procura quem deixou telefone;
  - a Política de cada site precisa dizer isso;
  - na AVX, o "WhatsApp nunca no site" continua valendo, porque o contato é feito pela Maria depois e não aparece no
    site.
- Ponto a confirmar com o Jean: ele citou as fichas "cadastradas no n8n e o Scambal" (pode ser o Chatwoot).

### 1e. O projeto inteiro (Jean, 04/12/2026, 18h15) e a pesquisa

O Jean quer tudo de uma vez, como um projeto só que vai abrindo PRs até terminar, sem nada cair do ar:
- o chat do site;
- as fichas dos dois sites;
- o mini teste;
- a base oficial de respostas.

A pesquisa que valida o desenho, com a ordem de 12 PRs e as decisões dele, está em
[`maria-funcionaria-pesquisa.md`](maria-funcionaria-pesquisa.md). As decisões abertas estão no fim dela. Antes do
primeiro prompt, perguntar ao Jean.

### 1f. Respostas do Jean (04/12/2026, 18h30) e o que entra no projeto

- **Um número só para todos os negócios.** Se o número cair, o Jean escaneia o QR com um chip novo e tudo continua do
  mesmo ponto. O histórico já fica no banco dela, não no WhatsApp. Isso precisa ser automático:
  - a tela ou o comando de "trocar o número";
  - a instância nova assume o lugar da antiga;
  - os contatos ativos recebem um aviso curto do número novo;
  - um chip reserva fica pronto.
- **As regras mudam para permitir o desenho:** um ADR novo, que altera o ADR 0011 e o "só para uso do Jean".
- **LGPD:** o Jean aceita o risco nas formalidades (por exemplo, sem termo de operador por empresa). **Os Termos e as
  Políticas continuam descrevendo o que acontece de verdade.** O orquestrador não escreve compromisso que o sistema não
  cumpre (por exemplo, "se identifica como IA na primeira mensagem" sem que isso aconteça). Texto verdadeiro sugerido:
  "o atendimento pode ser feito por uma assistente virtual (IA), que diz que é IA quando perguntada".
- **A API completa desde o primeiro PR:** o contrato inteiro desenhado no ADR, com todos os eventos e respostas
  (ficha, mini teste, chat, mensagem, publicar o conhecimento, trocar o número, consultar o estado do lead), mesmo que
  uma parte seja ligada depois.
- **Feito como o mercado faz, escrito para o Claude:** cada plano traz uma seção "como o mercado faz", com o padrão e a
  fonte, para as sessões seguirem sem inventar (vibe coding policiado pela documentação).
- **A escrita mais humana** (análise do orquestrador das conversas de 03 e 04/12):
  - nome da pessoa só na primeira mensagem;
  - reagir ao que a pessoa disse antes de responder;
  - "a gente" no lugar de "a equipe do RXSync";
  - nada de parágrafo de folheto;
  - variar a abertura;
  - corrigir no máximo uma vez, curto;
  - não pedir reunião logo na primeira dúvida;
  - exemplos reais de conversas do Jean no manual;
  - pontuação e acentuação de WhatsApp, não de redação (pedido do Jean, 18h35):
    - sem ponto final;
    - poucas vírgulas;
    - às vezes começa com letra minúscula;
    - às vezes um acento a menos ("ta", "nao", "voce" de vez em quando, nunca em tudo);
    - "pra", "tá", "né";
    - a imperfeição varia de mensagem para mensagem, sem padrão fixo;
  - o que nunca fica imperfeito: preço, nome da pessoa, link, data e horário.
- **Os avisos ao Jean precisam ter utilidade:** o aviso que não diz qual é o problema, a frase da pessoa e o que
  responder não deve existir. Todo aviso traz isso, e ele responde ali mesmo (item 1).
- **Defeito visto em 04/12:** na missão 6, contato 26, a segunda mensagem da abertura foi "descartada", e o "Posso
  ajudar?" da clínica ficou "sem_resposta_ia" desde as 9h08. Procurar a causa.

### 1g. Como a Maria se divide (Jean, 04/12/2026, 18h45) e onde ela pode entrar (estudo, sem fazer agora)

Uma Maria só, que sabe tudo de todas as frentes, mas com **quatro papéis bem separados**:
1. **Secretária pessoal do Jean:** recados, lembretes, agenda, orçamentos pessoais.
2. **Contratada pela RXSync:** atende o site, as fichas e o mini teste, retoma os cadastros, apoia os clientes.
3. **Contratada pela AVX:** o mesmo para a AVX, no tom de concierge.
4. **A empresa dela:** prospecção e venda como serviço (busca o cliente, manda mensagem, faz follow-up, vende, fecha,
   manda o link). É ela que presta esse serviço para a RXSync, para a AVX e para os negócios futuros. Melhora sozinha
   com o tempo: anota o que acontece e propõe melhorias, e o código só muda por PR feito pelo Claude Code, com o ok do
   Jean (já é o desenho da Analista e do "travado").

Regra de organização: cada papel tem o seu manual, os seus dados, as suas permissões e as suas travas. Nada de um
papel vaza para outro. O Jean pergunta qualquer coisa de qualquer papel, no Projeto ou pelo WhatsApp.

Onde mais ela pode entrar (lista inicial do orquestrador, a estudar):
- **Nas empresas:**
  - onboarding do cliente novo (a implantação da RXSync, o passo a passo e a cobrança dos dados que faltam);
  - suporte de primeiro nível aos clientes;
  - cobrança amigável e aviso de atraso;
  - retenção (o cliente que parou de usar, o que pediu para cancelar);
  - pós-venda e indicação;
  - pesquisa de satisfação;
  - agenda de reuniões do Jean com os clientes;
  - parceiros e arquitetos da AVX;
  - fornecedores e compras da AVX (orçamentos de equipamentos).
- **No pessoal:** contas e vencimentos, compras e orçamentos, agenda, lembretes, triagem de mensagens.
- **Na empresa dela:** escolher o nicho e a cidade, o relatório semanal ao Jean, testar abertura e roteiro, e vender
  para os SaaS futuros.

Próximo passo, quando o Jean mandar: uma pesquisa sobre as funções que um funcionário de IA cobre bem em empresa
pequena, para priorizar a lista.

### 1h. A Maria pede as próprias melhorias, e o Claude Code faz uma vez por dia (Jean, 04/12/2026, 18h49)

**O pedido do Jean:**
- A Maria já devia ter retomado sozinha os cadastros parados, como fez com a Nayana e a Larissa (item 10 do plano).
- Ela identifica uma melhoria e registra o pedido no GitHub.
- Uma vez por dia, o Claude Code lê os pedidos novos e monta o projeto estruturado, do jeito que o Jean e o
  orquestrador fazem: fluxo, passo a passo e PRs. Depois, ou faz, ou deixa pronto para o ok do Jean.
- Ela avisa no WhatsApp, em primeira pessoa, como uma funcionária: "hoje eu pedi isto e isto".
- Poucas travas que obriguem o Jean a entrar no meio. Ele quer que tudo seja a Maria.
- O painel da TV segue os mesmos princípios.

**Como fazer, na proposta do orquestrador:**
- **O pedido vira uma Issue** no `marialuisa-sistema`, com a etiqueta "pedido da Maria" e um modelo fixo: o que viu,
  a prova (números, sem dado de terceiro), o que propõe e o risco. O n8n dela usa um token do GitHub que só cria
  Issue. Uma Issue é melhor que um arquivo, porque tem fila, conversa, estado e ligação com o PR.
- **Uma tarefa agendada do Claude Code, uma vez por dia:** lê as Issues novas, junta as parecidas, escreve o plano e
  abre os PRs com o revisor independente.
- **Dois níveis, em vez de travas que param tudo:**
  - **Baixo risco:** texto do manual, tom, exemplos, roteiro, resumo. Entra sozinho com a CI verde e o revisor sem
    bloqueio.
  - **Alto risco:** o que manda mensagem para mais gente, dinheiro e preço, dado pessoal, apagar dado, as travas
    técnicas. Fica pronto e espera o ok do Jean, com um toque no WhatsApp.

  As travas que protegem o próprio Jean (banimento, pedido de parar, preço errado) continuam, mas como conferência
  automática na CI e na Revisora, não como uma parada que exige ele.
- **O resumo do dia no WhatsApp, em primeira pessoa:** o que ela pediu, o que entrou sozinho, o que espera o ok dele.
- **O painel da TV:** mostra os pedidos dela e o que entrou, com os mesmos princípios (só leitura, os números do
  diário de bordo).
- **Pendente:** quem dá o Merge automático (hoje é o orquestrador; o ADR 0008 muda se a tarefa agendada passar a
  mergear o baixo risco).

### 1i. A visão do Jean: ecossistema, CEO e touch points (04/12/2026, 18h57)

- O `saas-standards` é o ecossistema. As empresas e os sites participam dele, e a Maria opera o ecossistema.
- O Jean é o CEO: decide a direção e o que a Maria cuida. Ela executa as funções que ele liga e não decide a
  estratégia.
- **Touch points:** os controles do Jean, para ligar, desligar e mudar a direção. Fora deles, ele olha de longe, e o
  barco navega sozinho.
- No mercado, isso se chama "human on the loop": o humano supervisiona e corrige o rumo, mas não aprova cada passo.
  O nome da empresa nascida assim é "AI-native".
- **A fazer no plano:**
  - Juntar os touch points num lugar só e com o mesmo nome. Hoje são os comandos (bora trabalhar, pausar, verba e
    meta, aprovar ou vetar o plano, trocar o modelo, ligar ou desligar cada papel e cada empresa), os avisos úteis, os
    resumos e o painel da TV.
  - Cada função nova da Maria nasce como um touch point de ligar e desligar.

### 1j. Onde a Maria entra já, por estar perto (04/12/2026, 19h)

São os mesmos eventos pela mesma API: cada um é só um tipo de evento a mais e um touch point para ligar e desligar.
1. **RXSync, o onboarding parado.** A clínica em "Aguardando dados" que não preencheu o formulário (o 21 e o 25):
   a Maria ajuda a terminar.
2. **RXSync, o teste grátis acabando.** Hoje o 25 avisa 2 dias antes: a Maria conversa para converter.
3. **RXSync, o WhatsApp da clínica que caiu** (o 23, a vigia): a Maria fala com a clínica e explica como reconectar
   com 1 toque. É o caso da Dra. Regina.
4. **RXSync, o check-in depois do go-live** (dia 3 e dia 30): "tá tudo certo?" e, depois, pedir indicação.
5. **RXSync, o pedido de cancelar ou a clínica que parou de usar:** uma conversa de retenção, sem desconto (o desconto
   continua com o Jean).
6. **RXSync, a cobrança atrasada** (o 31): um lembrete amigável, com o texto aprovado pelo Jean (alto risco: é
   dinheiro).
7. **AVX:** a ficha vira contato de concierge e reunião marcada; os pedidos de orçamento a fornecedores, com a missão
   de orçamento que já existe.

**O painel da TV:** mostra tudo isso em números (por empresa e por função: quantos leads, retomadas, conversões, quantos
esperam o Jean, os pedidos dela). Não mostra o texto das conversas, porque a TV fica à vista (trava 70, só totais). O
ajuste fino continua no Projeto e no WhatsApp.

### 1k. Para onde caminha o ecossistema (pesquisa de 04/12/2026)

A pesquisa está em [`futuro-ai-native-pesquisa.md`](futuro-ai-native-pesquisa.md). O que ela muda no plano da Maria:
- **A rodada diária nunca alcança os testes, a CI, as travas e os registros que medem a Maria.** Fica uma lista de
  pastas permitidas, um limite de mudanças por dia e um jeito rápido de desfazer.
- **Uma régua fixa de 20 a 50 casos reais** (falhas reais da Maria e iscas) roda em todo PR.
- **O texto das Issues que a Maria abre é dado de terceiro,** porque nasce das conversas: nunca vira instrução para o
  Claude Code.
- **O revisor de IA é filtro, não garantia** (pega de 43% a 57% dos erros). No baixo risco, o Merge automático só com
  a régua e as conferências fixas verdes. Mais adiante, um revisor de outro fornecedor junto.
- **A Meta lançou o próprio agente de WhatsApp para empresas,** e ele é concorrente da RXSync. Vale um estudo à parte.

### 2. Outros pontos da Maria

- **Avisos técnicos demais.** O "revisora reteve" e o "um contato quer seguir com você" deviam trazer o que a pessoa
  pediu e o que o Jean precisa decidir. O item 1 resolve a maior parte.
- **Cópia diária do n8n** falhou em 04/12, às 14h35, no passo "Conferir as publicações no n8n". As conversas não foram
  afetadas. Ver a causa quando a sessão voltar.
- **IA na reserva:** a "Ler estado" mostrou `ia_reserva: true` em 04/12, à tarde. Conferir se os créditos do Claude do
  mês acabaram (as conversas vão pela OpenAI até virar o mês).

## RXSync (`rxsync-sistema` e `rxsync`)

- **Programa de indicação (decisão do Jean, 04/12/2026, 19h30):**
  - **A recompensa:**
    - o cliente que indica ganha **1 mês grátis** quando o indicado passa pelos 7 dias de teste e paga a primeira
      mensalidade;
    - os meses grátis **acumulam sem limite**;
    - o indicado ganha **15% de desconto no primeiro mês**.
  - **A fazer:**
    - um link ou código de indicação por clínica, guardado no cadastro do indicado;
    - o mês grátis lançado no Asaas, na próxima cobrança, só depois de o pagamento do indicado ser confirmado pelo 30;
    - os 15% aplicados na primeira cobrança do indicado;
    - as regras escritas nos Termos e na página do site, junto com os preços oficiais;
    - a Central mostra quem indicou quem e os meses a receber;
    - a Maria oferece o link de indicação no check-in do 30º dia (item 1j).
  - **Regras a decidir com o Jean no plano:**
    - sem autoindicação (o mesmo CNPJ, CPF ou telefone não vale);
    - o indicado que pede o estorno nos 7 dias para desistir cancela o mês grátis;
    - o mês grátis vale também para quem paga o plano anual?

- **Cadastro novo também por e-mail ao Jean.** Hoje o aviso de "vendas" (o workflow 20, cadastro novo) vai só para a
  Central e para a notificação do aparelho. Três leads (CLI-912 a 914) chegaram sem o Jean saber.
- **Ficha contraditória na Central.** A PneumoSono (CLI-913) e a Dermatovet (CLI-914) mostram o selo "Lead sem aceite"
  e, no "Caminho da clínica", "Aceite dos Termos ✓" com data (01/12 e 02/12). Ver qual dos dois está errado.
- **A Implantação por R$ 299** foi oferecida à Dermatovet em 04/12 e depois corrigida na conversa (três correções
  seguidas). Ela escolheu o Essencial sem a implantação, então não há nada a registrar na Central.
- **O Jean instala a Central como app no iPad** e liga as notificações, para receber os avisos de vendas (os passos
  foram passados no chat de 04/12).

## AVX, para o próximo prompt da sessão (anotado em 04/12/2026, 20h15)

- **Q-201:** não há link de anúncio. O Jean compra os interruptores e as tomadas direto do fornecedor na China. A ficha
  técnica sai das peças na mão ou das especificações que o fornecedor manda; a sessão pede ao Jean só as medidas que
  faltarem.
- **Asaas de produção ativo** (Jean, 04/12/2026): o rxsync-sistema#323 pode entrar hoje, com o ok e o snapshot.


- **Q-130 respondida (Jean, 04/12, 21h10):** a Pesquisadora lê só a primeira página do site da empresa e só os fatos da empresa. Registrar como DEC no primeiro PR da onda 2.

- **AVX DEC-189 (Jean, 04/12, 21h15):** fica a cautela: a Maria não comenta o caso, não promete prazo e não entra no mérito. Registrar no próximo PR da AVX. **DEC-190:** a sessão da Maria troca o "litoral de Santa Catarina" do manual dela pelo que o site diz sobre onde a AVX atende (vai no próximo prompt da Maria).

- **RXSync, cadastro em duas etapas (Jean, 04/12, 22h42):** hoje a pessoa desiste na criação da conta porque já pede muita coisa. Proposta: criar a conta só com o essencial (nome, e-mail, telefone e senha) e só depois, já dentro, preencher o resto. Fazer pelo método: fluxograma primeiro (o caminho, os toques, onde cada dado entra, o que a retomada da Maria muda), pesquisa do jeito certo (cadastro progressivo, quanto cada campo derruba a conversão, o que o SaaS de clínica faz no Brasil, LGPD e aceite dos Termos no começo), protótipo em HTML e só então o código. A pesquisa está em `orquestrador/fila/cadastro-progressivo-rxsync-pesquisa.md` (04/12). Vai no próximo prompt da sessão do RXSync.

- **Auditoria das tarefas do Jean (ADR 0015), no próximo prompt de cada sessão (RXSync, Maria, Toada; a AVX quando sair do stand-by):** achar no repositório todo lugar que guarda tarefa do Jean (Issues de índice e de tarefas, `docs/questoes-abertas.md`, "O Jean faz" em planos e PRs abertos, o `CLAUDE.md` local); conferir que cada tarefa viva está na saas-standards#2 (mandar ao orquestrador as que faltam); tirar ou marcar como feitas as que já aconteceram; trocar "a lista do Jean" por "o detalhe; a lista é a saas-standards#2"; e, se algum fluxo do projeto citava a lista antiga (fluxograma, LEIA-ME, modelo de PR), ajustar no mesmo PR, com DEC.

- **Retomada do cadastro do RXSync (Jean, 04/12, 23h40):** a Maria manda WhatsApp para todos os que pararam, com ou sem o aceite, como ele já tinha decidido; o Jean aceita o risco, já explicado, de a Meta bloquear o número da Maria, que é o de todos os negócios. Registrar como DEC no plano do cadastro progressivo, com o risco escrito; o e-mail vai a todos pelo legítimo interesse.

- **Lead novo é prioridade máxima (Jean, 04/12, 23h33):** todo lead novo, de qualquer origem (cadastro começado, pedido de demonstração, mini teste, formulário da AVX, WhatsApp, indicação), cai na Maria e ela avisa o Jean na hora, com o nome, a empresa, a origem e o que a pessoa pediu. Os dois pedidos de demonstração do RXSync de 13/11 (Ailanna, IGO) e 03/12 (Ari, HUB MEDICAL) ficaram sem contato porque só caíam na Central. Até a API da Maria ligar: o RXSync manda e-mail ao Jean na hora a cada pedido de demonstração, cadastro e mini teste (o 41/20/40), como ponte. E a Central junta tudo numa visão só de leads (os pedidos, os cadastros parados, os mini testes), com o que a Maria já fez com cada um. Vai no próximo prompt do RXSync (prioridade antes do resto) e no da Maria (o evento "lead novo" com o aviso imediato ao Jean, sempre ligado).

- **Venda consultiva, não de estagiária (Jean, 04/12, 23h39):** a Maria não abre com link, teste, reunião ou o Jean. Primeira mensagem em balões curtos (oi, quem é, o contexto, uma pergunta aberta). Depois conduz como vendedora experiente: uma pergunta curta por vez para entender a clínica e a dor (quem responde o WhatsApp, fora do horário, recepção sobrecarregada, faltas, remarcação, o sistema que usa), escuta e usa as palavras da pessoa; só com a dor clara mostra como resolve; teste ou conversa com o Jean só quando a pessoa demonstra interesse, como próximo passo natural; sem despejar recursos nem preço sem pergunta. Passar para o `manuais/vendas.md` e os manuais das marcas no próximo prompt da sessão da Maria, com casos no conjunto de testes do papel Maria. Origem: os lotes 28 e 29 (Ari e Ailanna), que saíram robóticos mesmo com o tom novo da onda 2.

- **Maria, a abertura em balões (pedido do Jean, 04/12, 23h45):** hoje a primeira mensagem de uma missão, o recado e a rodada nova saem num balão só. Pedido pronto do Projeto: cada linha vira um balão, com o "digitando..." e uma pausa proporcional, na ordem; os balões de um mesmo envio nunca são descartados por mensagem que chegue no meio (o caso do contato 25 em 04/12; a DEC-173 vale só para a resposta da IA); se a pessoa responder no meio, os que faltam saem e a resposta é tratada depois; a trava 35 e a conferência de saída valem para o envio inteiro; testes do envio normal, da resposta automática no meio e do lote recusado; DEC nova e o projeto.md ("Esses textos saem numa mensagem só"). O Merge é do orquestrador. **E poucas perguntas:** na venda consultiva, no máximo 2 ou 3 perguntas na conversa toda, escolhidas para achar a dor, nunca um interrogatório; quando a pessoa já disse o bastante, a Maria para de perguntar e propõe. Vai no próximo prompt da sessão da Maria, com a venda consultiva.

- **O caderno de vendas da Maria (Jean, 04/12, 23h47):** um histórico do que se aprende em venda, para a IA de vendas ficar cada vez melhor. No `marialuisa-sistema`: `docs/vendas/aprendizados.md`, só se acrescenta, uma lição por item: data, de onde veio (correção do Jean, conversa real, número da Analista, pesquisa), a situação, o que estava errado, a regra nova, um exemplo antes e depois (inventado, sem dado de terceiro) e onde a regra foi parar. Toda lição vira, no mesmo PR: a regra no `manuais/vendas.md` (ou no manual da marca), um caso no conjunto de testes do papel Maria e, quando der, uma medida para a Analista acompanhar (respondeu, avançou, perdeu). A Maria pode propor lições pelas Issues (a rodada diária, ADR 0014); só o Jean aprova. As lições de 02 a 04/12 entram como as primeiras: nada de mensagem robótica que despeja tudo de uma vez; a abertura sem link, teste, reunião, Jean ou IA; venda consultiva; no máximo 2 ou 3 perguntas certeiras e, entendida a dor, propor; escrever como gente (sem ponto final, pouca vírgula, "pra/tá/né"), com preço, nome, link e data sempre exatos; pedir desculpa pela demora sem inventar motivo; nunca falar de bloqueio, Meta ou risco do número; corrigir um erro uma vez só, sem três correções seguidas (o caso da Implantação de R$ 299); a pesquisa de vendas de 02/12 e as lições das reuniões do Jean. Vai no próximo prompt da sessão da Maria.

- **Ajuste fino da Central e do painel do RXSync (Jean, 04/12, 23h51):** uma conferência interna, não pesquisa na internet: passar o fluxograma, a árvore e as telas da Central e do painel pelas regras do `docs/front/metodo.md` (uma ação principal por tela, o que precisa de ação antes, o raro longe do uso diário, no máximo 2 níveis, nada semanal escondido em "Mais", o mesmo nome em todo lugar, toques até cada tarefa comum) e achar o que dá para juntar, simplificar, renomear ou tirar. Sem revolução: só ajuste fino. Entrega: um relatório em `docs/auditorias/` com a lista ranqueada (o ajuste, a tela, o ganho em toques ou em clareza, o risco), sem mudar nada; o Jean aprova os itens e aí vêm os PRs pelo método (fluxo, encaixe, protótipo quando muda layout, código). Repetir de tempos em tempos (sugestão: a cada fase fechada). Vai no próximo prompt do RXSync, depois do lead novo e do cadastro progressivo.

- **Lição do caderno de vendas: o lado humano (Jean, 04/12, 23h53):** na venda, as pessoas contam um pouco da vida e das dificuldades. A Maria precisa de jogo de cintura: acolher o que a pessoa contou antes de voltar ao negócio, comentar com naturalidade, lembrar depois (nota no CRM, sem dado sensível), um toque leve de simpatia, sem forçar e sem ser descarada, para a pessoa sentir "que gente boa". Limites: nunca inventar vida, história ou experiência própria (ela não nega ser IA, DEC-007); nada de bajulação nem de usar a dificuldade da pessoa para empurrar a venda; quando a pessoa está num momento difícil, a venda espera. Casos de teste: a pessoa desabafa no meio; conta uma conquista; pede desculpa pela demora dela. Vai no caderno de vendas, no próximo prompt da Maria.

- **Aviso de IA (Jean, 05/12, 00h05):** a Política de Uso da Anthropic, em vigor desde 12/11/2026, exige que agentes que conversam com o público avisem que são IA, no mínimo no começo de cada conversa (anthropic.com/legal/aup, conferido pelo orquestrador). O orquestrador explicou o risco (a conta na Anthropic, a mesma do Claude Code) e propôs um aviso leve na primeira mensagem ("a Maria, a assistente virtual da RXSync"). O Jean decidiu não avisar por enquanto: a Maria segue dizendo que é IA quando perguntada (DEC-007, DEC-214). Registrar como DEC no próximo prompt da Maria, com o risco escrito; rever antes da chave do Claude entrar (segunda, 07/12, 16h30).

- **A pesquisa "Conversa humana na venda da Maria" (05/12):** `orquestrador/fila/conversa-humana-maria-pesquisa.md`, com os 7 ajustes finos priorizados, o que não mudar e os limites. Vai para o caderno de vendas e o `vendas.md`, com casos de teste, no próximo prompt da Maria.

- **Lição do caderno de vendas: área que talvez não atendemos (Jean, 05/12, 00h07):** quando a pessoa é de uma área que a RXSync talvez não atenda (ou a AVX, num serviço fora do comum), a Maria não diz que não atende: diz que vai ver com o Jean e o avisa na hora (a pergunta ao Jean da DEC-259), porque muitas vezes ele dá um jeito. Caso de teste no papel Maria. Vai no próximo prompt da Maria.

- **RXSync, os guias do site (Jean, 05/12, 00h30):** 6 de 12 publicados em 28/10 (1 a 6); faltam os 6 planejados em `docs/front/guias.md` do rxsync-sistema: 7 secretária virtual, IA ou pessoa remota; 8 pacientes que mandam áudio; 9 LGPD e dados de pacientes no WhatsApp da recepção; 10 calculadora de faltas; 11 lista de espera e encaixe; 12 como escolher um sistema de atendimento pelo WhatsApp. Um PR por guia no `rxsync` (DEC-172), com as fontes e as regras da lista (sem prometer, sem assunto clínico), e o "Revisado em" dos 6 publicados vence em 28/04/2027. Vai no próximo prompt do RXSync, depois do que está na fila.

- **Economia do GitHub Actions (05/12):** os minutos incluídos acabaram em 5 dias (US$ 25,09: rxsync 11,77, rxsync-sistema 5,54, marialuisa-sistema 3,69, toada-sistema 1,57, avxautomacao-sistema 1,20). O Jean pôs cartão e um orçamento de Actions (US$ 5; sugerido 30). No próximo prompt do RXSync (os dois repositórios) e do Toada: concurrency com cancel-in-progress, paths para os testes pesados (os de tela do rxsync só quando mexe em tela), timeout-minutes, a frequência das rotinas agendadas e a conta de minutos economizados. A Maria já recebeu. O `merge_maria.sh` já não dispara de novo o que rodou (saas-standards#5).

- **Lição do caderno de vendas: quando a pessoa diz que não precisa mais (05/12, 08h15, a Ailanna):** depois de 3 semanas sem resposta nossa, ela respondeu "não estou precisando mais", e a Maria só agradeceu. Regra: agradecer, deixar a porta aberta ("se mudar alguma coisa, me chama por aqui") e, uma vez só e de leve, perguntar o que resolveu (aprendizado para o Jean), sem insistir. **E um dado errado:** a origem dos dois leads ficou "indicacao_jean", quando era "pedido de demonstração no site"; a sessão confere a origem que o Projeto grava nas missões. Vai no próximo prompt da Maria.
