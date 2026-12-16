# Brainstorm do Jean: o que já foi definido

Para o orquestrador e para o Jean. Guarda as ideias e as definições das conversas de brainstorm, para não precisar
conversar de novo sobre o que já foi decidido. Não é plano nem ADR: quando uma ideia virar trabalho, ela sai daqui
para um plano, um ADR ou uma DEC, com o link de volta. O que está em aberto fica marcado como **em aberto**.

Atualizado em 16/12/2026, 18h40. O que está em aberto, de todos os projetos, fica na lista central (saas-standards#88). O Toada foi encerrado em 11/12/2026 (ADR 0020) e saiu deste documento.

## 1. A ordem do trabalho

- **Primeira etapa (agora):** fechar a RXSync, a Maria Luísa e a AVX, bem feitos, no padrão.
- **Regra do Jean (06/12):** o que é brainstorm (mudança pesada, empresa nova, padrão novo que mexe nos projetos em andamento) fica para a segunda etapa; agora só o que fecha a primeira.
- **Segunda etapa (depois):** o motor white label e a entrada padrão (seções 3 e 5). Revisão marcada para 14/12/2026, 10h10,
  e só começa se a primeira etapa tiver fechado. Também no `BACKLOG.md`, seção "Segunda etapa".

## 2. O ecossistema (a holding)

- **O Jean é o dono e o conselho** de todas as empresas. Decide os limites (verba, regras, o que liga e desliga).
- **A Maria Luísa** é a funcionária de todas as empresas e toca a empresa de agentes dela, que prospecta para os
  negócios. Fala com os negócios só pela API dela; o código dela nunca entra no repositório de um negócio.
- **As empresas:**
  - **RXSync:** atendimento com IA para clínicas (e, no futuro, o motor white label de agendamento e atendimento);
  - **AVX:** automação residencial, no mundo físico;
- **Cada negócio novo** nasce ligado à API da Maria e pode virar frente da empresa de agentes.

## 3. O motor white label (segunda etapa)

- Um motor neutro de agenda e atendimento por WhatsApp com IA, para qualquer área (salão, estética automotiva e as
  que vierem). Cada área é uma marca ligada ao motor pelo mesmo padrão; a RXSync vira só mais uma marca.
- **Caminho:** copiar a RXSync, neutralizar a cópia, virar a RXSync para o motor e apagar a antiga, sem deixar código
  velho (como na Fase 4). Os nomes internos atuais (`rxsync`, `rx_*`) podem ficar.
- **O site da RXSync fica intocado:** endereços, conteúdo, guias, sitemap, robots.txt e Google Analytics não mudam;
  só mudam, por trás, os endereços do servidor. Endereço público que mudar, só com redirecionamento 301 e com o ok do
  Jean. É o site que traz clientes pelo Google e pelo ChatGPT.
- **Cada área tem o seu site,** criado separadamente a partir de um modelo, no padrão de SEO e GEO da RXSync, com
  domínio, Termos e Política próprios. **Definido (16/12):** um site por nicho, como especialista; ninguém de fora sabe
  que o motor é o mesmo; todas as marcas na mesma empresa e no mesmo CNPJ (muda só a fachada). Áreas previstas: salão
  de beleza, cabeleireiro, estética automotiva e outras.
- **Vender a RXSync de hoje para um salão:** não. As palavras, a assistente, o contrato e a marca são de saúde.
- **Meta:** com o motor pronto, uma área nova sai em um dia (o site do modelo, a configuração da marca e as ligações).
- **Primeiro passo:** a análise de viabilidade e tamanho saiu em 16/12/2026
  ([`pesquisas/motor-white-label.md`](pesquisas/motor-white-label.md)), e o Jean respondeu todas as questões dela no
  mesmo dia.
- **O ADR** (muda a independência entre projetos, ADR 0011) é o [ADR 0023](../adr/0023-motor-white-label.md), aceito
  em 16/12/2026, sem data para começar: **um código e uma instalação para todas as marcas** (o site é um por nicho; o
  sistema é um para todo mundo). A RXSync é clonada para um repositório e um projeto novos, o motor é construído lá, a
  RXSync é plugada nele e o projeto antigo e o `rxsync-sistema` são apagados por último; até lá, a RXSync segue em
  paralelo. A separação dos dados (inclusive os de saúde) é pelo banco, como condição obrigatória; o critério de saúde
  decide as regras de cada marca. Cerca de 46 a 66 sessões de 1 hora.

## 5. Painel e Central (o vocabulário de todas as empresas)

- **O painel é do cliente.** É onde o cliente de cada empresa usa o produto (a clínica, o morador, o escritório).
- **A Central é do dono.** É onde o Jean administra a empresa: clientes, pedidos, falhas, cobrança, ajustes.
- **Cada empresa tem a sua Central,** no mesmo padrão: a do RXSync (a "Central RXSync", que já existe), a da AVX (o painel técnico) e a da Maria (hoje o Projeto, a leitura e o painel de TV).
- **Tudo o mais padronizado possível:** os mesmos nomes, a mesma organização, as mesmas telas onde a função é a mesma
  (entrar, falhas, pedidos, ajustes, aparelhos), para o Jean nunca se perder entre uma e outra.
- **Definido (06/12):** a Central única é a do motor white label. A RXSync (que continua sendo a RXSync), o salão, a
  estética automotiva e as próximas áreas dividem a mesma Central, porque são o mesmo motor. As outras empresas (AVX,
  Maria) têm cada uma a sua Central, no mesmo padrão.
- **Vocabulário fixo:** **Central** é a do dono e dos administradores; **painel** é o do cliente ou usuário (a clínica
  no RXSync, o morador na AVX). Não se chama de "aplicativo" enquanto não estiver nas lojas.
- **A entrada padrão (decidido pelo Jean em 06/12; feito na segunda etapa, a partir de 14/12):** as telas e o método de entrar são exatamente
  iguais em todas as Centrais e em todos os painéis, com dois kits prontos para copiar: o **kit da Central** (dono e
  administradores) e o **kit do painel** (clientes e usuários). Cada kit tem as telas em HTML, o workflow do n8n e o
  SQL, no `saas-standards` (`templates/`), e um SaaS novo copia em vez de escrever do zero. Mesmo método, mesma
  recuperação de acesso, mesmo "lembrar este aparelho", mesmo jeito de definir quem é o dono (nada de e-mail
  escondido num segredo do GitHub). Vira um ADR, com pesquisa antes (e-mail com código, senha com segundo fator ou
  passkey). Cada empresa adota os kits depois, na segunda etapa. Polido ao máximo. Vale também para a AVX: a Central dela (o painel técnico) e o painel do morador (o App AVX) trocam a entrada de hoje pelos kits.
  **O primeiro passo saiu (15/12):** a pesquisa (`orquestrador/pesquisas/entrada-padrao.md`), o fluxo
  (`templates/entrada/fluxo.md`) e o ADR 0022, aceito pelo Jean com as sugestões (15/12). O próximo passo é o protótipo em HTML.

### 5.1 A criação de conta padrão: todo cadastro é um lead (06/12)

- **Toda criação de conta e todo login capturam o lead,** em todas as empresas: quem começou a criar conta fica salvo,
  mesmo que pare no meio, e a Maria fica sabendo (pela API dela). É uma função padrão dos kits de entrada, não algo de
  cada empresa.
- **O modelo é o cadastro progressivo da RXSync** (pesquisado a fundo e aplicado no CP-1 a CP-6): a conta nasce com o
  mínimo (nome, e-mail e WhatsApp, um aceite e um código no e-mail) e o resto é pedido depois, dentro do painel, quando
  faz sentido. **A conferir na segunda etapa:** se esse modelo serve de fato a todas as empresas (a AVX é por convite do titular da casa), e o que muda em cada uma.
- **Depois da conta, é uma árvore:** cada plataforma pede os dados dela. As marcas do motor white label variam pouco
  entre si (a clínica, o salão, a estética automotiva); a AVX é outra coisa (a casa, os moradores, as peças).

### 5.2 Os fluxogramas e os organogramas (06/12)

- Cada empresa já tem a sua árvore e os seus fluxos (`docs/fluxo/arvore.md` e `docs/fluxo/` na AVX e na
  Maria; `docs/mapa/` na RXSync).

## 6. A hierarquia das IAs (06/12)

- **O Jean** decide os limites de tudo.
- **Duas IAs:** a **Maria Luísa** (prospecção e gestão, para todas as empresas) e o **motor de atendimento** (a IA que
  conversa com os clientes de cada marca do motor white label: a RXSync, o salão, a estética automotiva...).
- **A Maria não manda no motor:** trabalha para ele pela API, só no que o Jean liga (touch points) e na lista fechada de
  comandos. Se a IA da Maria errar, o atendimento das marcas continua de pé.
- **O motor é uma empresa só, com vários sites:** um banco, com os dados de cada marca separados por dentro, inclusive
  a saúde (decidido em 16/12, ADR 0023: o RLS, a marca em cada consulta e o teste da separação). Uma Central para todas
  as marcas dele, num subdomínio do `duartecavalheiro.com`.
- A AVX fica fora do motor, com a sua Central.

### 6.1 As portas entre a Maria e as empresas (06/12)

- **Uma Maria só, com três papéis:** a secretária do Jean (responde por ele quando ele não está), a funcionária de cada
  empresa (age dentro de cada uma como representante do Jean) e a empresa de agentes (o departamento que prospecta).
  A empresa de agentes não tem API própria: usa as mesmas portas.
- **A API da Maria (uma só):** por onde as empresas avisam a Maria (lead, ficha, cliente que sumiu, cobrança). É a
  comunicação que já existe.
- **A API de cada empresa para a Maria (uma por empresa, no mesmo padrão):** por onde a Maria age dentro da empresa
  (liberar teste, marcar reunião, corrigir cadastro, responder um cliente pelo Jean). Hoje só existe o começo (o
  "pare" e o "esquecer"). A RXSync (o motor), a AVX e as próximas têm.
- **Segurança:** cada ação nasce desligada e o Jean liga uma por uma (touch point); dinheiro e apagar dado pedem o
  "pode" dele; tudo fica registrado. A Maria age como representante do Jean, nunca acima dele.

### 6.2 A Maria só conversa (06/12)

- **Sem botões nem comandos para o Jean:** ele fala do jeito dele e ela traduz para o mecanismo (os touch points e a
  lista de comandos ficam por dentro, invisíveis). O dia a dia ela faz direto; só pede um "sim", em frase normal, para
  dinheiro, apagar dado e mensagem para muita gente. A aprovação do app do Claude fica só nesses casos (os comandos
  separados em dois grupos no conector). Mexe nas travas: segunda etapa.
- **Quando não sabe fazer:** ela diz, registra o pedido sozinha e, se precisar de código, o pedido entra sozinho na fila
  do orquestrador, que manda o prompt à sessão dela; o Jean só fica sabendo quando estiver pronto ou quando tiver de
  decidir.
- **Responder qualquer pergunta, sem programar cada uma:** uma consulta livre, só de leitura, sobre visões preparadas
  do banco (um usuário que só lê, sem o texto de terceiros fora do lugar, com limite de tempo e tamanho); ela escreve a
  consulta e responde em português. Ela só responde o que está guardado (ex.: o DDD à parte, se for útil). As
  perguntas sobre as empresas passam pela porta de leitura de cada empresa (6.1).

## 7. Padronizações para a segunda etapa (sugestões do orquestrador, 06/12)

Além da entrada padrão (seção 5), para tudo ficar igual entre as empresas:
1. **Credencial sempre com id** em todo workflow e uma lista `scripts/credenciais.json` em todo repositório, com a
   regra de cada credencial só no serviço dela (a lição de um incidente de credencial de 06/12).
2. **Conferidores que comparam conteúdo, não texto** (a lição da cópia diária da Maria de 06/12), num módulo comum.
3. **Termos e Política com versão automática:** sem chave de ligar na Central, o e-mail de 30 dias sai sozinho e o
   envio fica registrado (o que a RXSync está fazendo agora vira o padrão de todas).
4. **Alarmes iguais:** falha de sistema só por e-mail e na Central; WhatsApp só o que vem de pessoa; mesma tela de
   Falhas e o mesmo jeito de marcar como resolvida.
5. **E-mails com o mesmo molde** (cabeçalho, rodapé, tom), cada empresa com a sua marca.
6. **Telas comuns da Central iguais:** entrar, Falhas, Pedidos, Ajustes, Aparelhos, Registro.
7. **O modelo de site** (SEO, GEO, os 13 guias, FAQPage, robots.txt, sitemap) num template para copiar.
8. **O registro do aceite e a exclusão de conta (LGPD)** no mesmo desenho em todas.
9. **O painel de custo de IA** igual em todas as Centrais.
10. **A conferência de que o n8n está no ar** e a cópia diária iguais em todos os repositórios.

## 7.1 O que virou decisão hoje (06/12) e onde está

Para não reabrir: estas já valem e estão escritas no lugar certo.
- **A empresa da Maria decide tudo:** a região Brasil, a Diretora escolhe as cidades, os planos valem na hora e o Jean
  só veta (marialuisa-sistema DEC-304 e DEC-305). Ficam com o Jean: a verba, o teto do dia e a aprovação ao ligar.
- **O aviso de IA na primeira mensagem:** ligado na RXSync; em duas semanas a Maria compara a taxa de resposta e sugere
  ligar na AVX (DEC-306).
- **Sem número de reserva da Maria:** o Jean emite outro na BR DID em um clique (DEC-307).
- **Alarme de sistema só por e-mail;** pelo WhatsApp do Jean só o que vem de pessoa e o trabalho do negócio (DEC-300 e
  DEC-301).
- **A rodada diária da Maria:** todo dia às 10h41, pela tarefa agendada (DEC-299).
- **Termos da RXSync sem chave de ligar:** a versão vale sozinha e o e-mail de 30 dias sai sozinho (pedido em 06/12 à
  sessão da RXSync).
- **A Evolution da AVX não grava as conversas** (a Q-213; pedido em 06/12 à sessão da AVX).
- **A agenda do Jean:** o que está no passado foi feito; o que não foi é remarcado para a frente; tarefas com "[Tarefa]".
- **Tudo que o Jean copia** vai numa caixa própria, com o botão de copiar.

## 7.2 Os repositórios como projeto aberto (06/12)

Decisão do Jean: partir do princípio de que **todos os repositórios são públicos para sempre**, como projetos open
source, com tudo o que isso pede de segurança e de documentação.
- **Agora (já estão públicos):** a varredura de segredos e a proteção no push ligadas em todos (em 06/12 estavam
  desligadas no saas-standards, no rxsync-sistema, no marialuisa-sistema, no marialuisa-painel e no
  avxautomacao-sistema; o proxy não deixa o orquestrador mudar, então é passo do Jean).
- **Segunda etapa:** a licença de cada repositório (ou "todos os direitos reservados", que também é uma escolha), o
  SECURITY.md (como avisar uma falha), um README para quem chega de fora em cada repositório, a proteção da `main` por
  regra do GitHub, o Dependabot, a revisão das Actions para PR de fork (a rodada diária já trata), a varredura do
  histórico inteiro e a regra de que nenhum documento diz algo interno que não possa ser lido por qualquer pessoa.

## 7.3 Upgrades futuros (anotados em 07/12)

- **RXSync, imagens na página inicial do site:** pôr imagens com bom gosto, dentro da estrutura e participando do
  layout (não enfeite solto), em lugares estratégicos; cada imagem com um porquê escrito (o que ela prova ou explica
  naquele ponto da página de venda: promessa, prova, como funciona, preço, perguntas, chamada final). Pesquisa de
  referências primeiro (ADR 0004), protótipo em HTML para o Jean aprovar no iPad, e só então o código; o visual Âncora
  e as regras do site valem (tokens, sem sombra de cartão, leve no celular, texto alternativo, sem foto de pessoa real
  sem licença, "Imagem ilustrativa" quando for banco de imagens).
- **RXSync, mostrar o painel da clínica como software:** a página de venda mostrar o painel de verdade (as telas de
  Hoje, Agenda, Pacientes, o "Precisa de você"), como os softwares de mercado fazem: capturas reais com dados
  inventados, um tour curto ou uma demonstração interativa sem servidor, para a clínica ver o que vai usar no dia a
  dia, e não só a conversa no WhatsApp. Junto com o item das imagens: pesquisa de referências de páginas de SaaS
  (como mostram o produto), protótipo em HTML e só então o código.
- **Maria, os avisos ao Jean como uma pessoa contando (08/12):** o Jean não tem o banco de dados na cabeça, então
  todo aviso traz o contexto: quem é a pessoa, de onde ele a conhece ou o que já aconteceu (a última conversa numa
  frase), só então a novidade, o que ela vai fazer e o que ele precisa decidir; sem fórmula de sistema ("como a pessoa
  escreveu", "(ficha)", "do jeito da marca"). Caso que confundiu o Jean: o aviso de 08/12 às 13h40 sobre a Larissa, da
  Dermatovet, que refez o cadastro com outro número (o certo: "A Larissa, da Dermatovet, aquela da semana passada,
  voltou no site agora e começou o cadastro, desta vez com outro número... Não vou mandar nada, deixo ela terminar.").
- **Maria, a mesma pessoa com outro número (08/12):** a trava do #174 compara só pelo número; procurar também pelo
  e-mail e pelo nome com a empresa, juntar o número novo ao contato existente, não abrir conversa nova e responder com o
  histórico de antes.
- **Maria, não incomodar (08/12, regra do Jean):** cadastro no site sem mensagem na hora, só uma 24 horas depois se
  não terminou, e nada mais sem resposta; quem já é lead, terminou ou conversou nas últimas 2 semanas não recebe
  abordagem nova; missão encerrada só responde. Na prospecção: nada mais onde só um robô respondeu; depois de "não é
  comigo" ou "sem interesse", no máximo um pedido de encaminhamento; sem resposta, uma retomada só. O prompt pronto está
  na conversa do orquestrador de 08/12, 14h.
- **RXSync e Maria, os leads em sincronia (08/12):** a Central › Leads não fica sabendo quando a Maria fala com o
  lead. O IGO diagnóstico, a Clínica Morada e o HUB MEDICAL ficaram em "Sem resposta" com o alerta de 24 horas depois
  do contato dela, e o IGO já tinha dito que não tinha interesse. O certo: o evento da Maria (contatou, respondeu, perdeu,
  ganhou) muda o lead na Central sozinho ("Em conversa", "Encerrados" com o motivo), e "Já respondi" fica só para o
  contato que o Jean faz por fora. O resumo da Maria também não conta como "deixou o telefone" quem ela já contatou.
- **RXSync, trazer a agenda do Google (08/12, pedido da Larissa, Dermatovet; decidido pelo Jean em 10/12):** sem
  integração com o Google Agenda (nada de marcar nem ler lá, nada de autorização do Google). Só a migração, padrão para
  todas as clínicas: a importação da agenda (Agenda › Ajustes da agenda › Integração e planilhas) passa a aceitar o
  arquivo `.ics` que o Google Agenda exporta (e o do Outlook e do iPhone, que é o mesmo formato), no molde da DEC-093
  (lido no aparelho, prévia, sem duplicar, desfazer em 7 dias); as consultas sem telefone entram sem lembrete, e a
  prévia diz isso. Depois, a agenda mora só na RXSync. A partir de 14/12; para oferecer à Larissa.
- **AVX, o site novo em código (aprovado em 09/12, sem o App AVX):** mantém a pasta `material/` com os mesmos
  endereços (os links vão aos instaladores pelo WhatsApp, como o `material/instalador/` do AVX-CamLift, 10/12); só o
  visual pode mudar. Desde 10/12: o código do site novo nasce já com a área do instalador (`/instaladores/`) e a página do
  AVX-CamLift (`/instaladores/camera-retratil/`), com o fluxo (#59) e a prancheta (#60) aprovados; o código fica para
  14/12, decisão do Jean.
- **RXSync, a IA das clínicas no Claude (08/12):** trocar a OpenAI pela API do Claude, com a OpenAI de reserva, como
  na Maria. Um agente compara antes o Sonnet, o Opus e a OpenAI nas respostas e no consumo (o Sonnet por padrão); entra
  primeiro na clínica interna; a Política e tudo o que cita a OpenAI no mesmo padrão.
- **RXSync, ligar o programa de indicação (10/12):** já está desenhado, aprovado e feito, mas desligado (chave
  `indicacao_ligada`, DEC-287, DEC-297 a DEC-299): o link e o código de cada clínica em Conta › Indicar uma clínica, a
  conta criada pelo link, 15% na primeira mensalidade de quem chega e o mês grátis sozinho para quem indicou, só depois
  dos 7 dias e do pagamento confirmado. Em 14/12: conferir de ponta a ponta no Asaas de testes, conferir se o caminho no
  painel está fácil de achar e ligar a chave. Os Termos v13 (Anexo V) já cobrem.

## 7.5 O que ficou de 10/12 para 14/12

O detalhe de cada item está em `orquestrador/fila/proximos-prompts.md`. Regra de 10/12 (ADR 0018 e a preferência do
Jean): começo, meio e fim; no máximo 3 itens por prompt; prompt para a Maria usa só o roteiro e o conhecimento testados.

- **Maria, a correção grande** (mais de 20 defeitos vistos com a Lívia, a Thaísa e a Larissa), em ordem de custo para o
  Jean: (1) o lead do site vira conversa e CRM sozinho, com o número, um aviso só; (2) as travas de aprovação (a marca
  "precisa do Jean" que não sai e não tem comando, a revisão que segura resposta certa, a aprovação por número de
  lote, a resposta descartada sem aviso, a resposta em dobro); (3) a autonomia (responde o que sabe sem "vou
  confirmar", responde a pergunta feita, diz com clareza o que não faz, conduz pelo roteiro sem esperar ordem); (4) o
  ritmo (resposta imediata, só o tempo de digitar entre balões; a fila lê a resposta do contato); (5) os comandos
  (soltar diferente de pausar, trocar o roteiro de missão em andamento, saída para o Jean em toda trava que não
  protege terceiro). Teste de aceite: um lead do site chega ao link do teste grátis sem nenhuma mensagem do Jean.
- **Maria, o aviso de IA sai inteiro** (decisão do Jean): o balão "assistente virtual" e a medição; fica só não negar
  ser IA quando perguntada a sério.
- **Maria, já feito em 10/12:** a trava dos 6 meses saiu (DEC-342, marialuisa-sistema#198); a rodada diária recriada
  pela tela "Scheduled" (sem os conectores do n8n, que a tela não oferece: o Merge de risco alto fica com o
  orquestrador).
- **RXSync, o próximo prompt** (3 itens): todas as clínicas no Claude já, sem esperar o aceite (decisão do Jean, ciente
  do risco); a clínica de teste do zero (a lista do que é de teste, a clínica nova com o dono jean@rxsync.com.br; o
  apagar só depois do ok e do snapshot); a varredura de sobras no repositório (só a lista).
- **RXSync, a Regina:** o WhatsApp dela desconectou às 14h20 de 10/12; conferir a reconexão e as mensagens do
  intervalo. O contador do assistente (bug do #436) conferido às 17h40.
- **RXSync, a Larissa:** o #429 entra quando ela disser sim (até 24/12).
- **RXSync, ligar a indicação** (seção 7.3).
- **SEO e GEO:** reenviar o sitemap no Bing (22 páginas); olhar o Search Console e o Bing na segunda; os títulos dos
  guias só em janeiro, com mais dados; o IndexNow na fila. Google Ads: o volume de compra do nicho RXSync é pequeno
  (centenas por mês), canal secundário.
- **AVX:** o mercado de automação no Google (Brasil): o alto padrão existe e é disputado (clique até R$ 100), Balneário
  Camboriú tem busca própria, o arquiteto não busca no Google; falta rodar por Santa Catarina.
- **saas-standards:** o bloco v12 (ADR 0018) entra em cada repositório no próximo PR dele.

## 7.5 O que ficou de 10/12 para o dia 14 (ADR 0018: começo, meio e fim)

**Maria (o maior bloco; a lista completa, item por item, está em `orquestrador/fila/proximos-prompts.md`, "As falhas
da Maria vistas em 10/12", de (a) a (s5)):** o dia mostrou que ela tem proteção demais e autonomia de menos. O
conserto, num prompt só, na ordem do que mais custa ao Jean:
1. **A entrada:** lead dos sites (chat, formulário, criar conta, mini teste) entra no CRM com o número e a conversa
   abre na hora, um aviso só.
2. **As travas de aprovação:** a marca "precisa do Jean" sai sozinha quando ele já respondeu (e ganha um comando); a
   revisão não segura resposta que está no conhecimento; aprovar é um "pode", nunca "aprovo o lote N"; nada de
   resposta em dobro nem descartada sem aviso.
3. **A autonomia:** responde direto o que está no conhecimento (nada de "vou confirmar"), responde a última coisa
   que o contato escreveu e diz com clareza o que o produto não faz.
4. **O ritmo (regra do Jean):** resposta imediata; entre balões, só o tempo de digitar a linha; a fila antiga é
   cancelada quando o contato responde.
5. **Os comandos:** soltar e pausar separados; trocar o briefing de uma missão em andamento; travas com saída para
   o Jean (menos as que protegem o terceiro).
6. **O aviso de IA sai inteiro** (decisão do Jean: o balão "assistente virtual" e a medição, DEC-306); fica só o
   limite fixo de nunca negar ser IA quando perguntada a sério.
- **Decisão do Jean (10/12, 18h09): a Maria é autônoma, e o Jean manda sem trava.** O que o Jean ordena ela faz, sem
  pedir aprovação a cada passo e sem trava contra ele; com o cliente, ela segue o roteiro testado sozinha. Revisar no
  dia 14: a aprovação a cada uso do Projeto (ADR 0009), as aprovações de lote, as travas que barram ordens do Jean e a
  revisão que segura respostas. Ficam só os limites que protegem o terceiro por lei (quem pediu para sair, não negar
  ser IA quando perguntada a sério), apresentados ao Jean para ele confirmar um por um.
- **Teste de aceite:** um lead do site chega ao link do teste grátis numa conversa boa, sem nenhuma mensagem do Jean.
- **Antes do prompt:** ler com o Jean os prints das conversas de 10/12 (Lívia, Thaísa, Larissa, madeireiras) e
  decidir, pelos fatos, se a conversa fica no Opus 5.5 ou volta ao Sonnet.
- **Já feito em 10/12:** a trava dos 6 meses saiu (marialuisa-sistema#198, DEC-342); a rodada diária foi recriada pela
  tela "Scheduled" (só o `marialuisa-sistema`; sem os conectores do n8n, o Merge de risco alto fica com o
  orquestrador).

**RXSync:**
- O próximo prompt (3 itens): todas as clínicas no Claude sem esperar o aceite (decisão do Jean, ciente do risco); a
  clínica de teste do zero (a lista do que é de teste, a clínica nova com o dono jean@rxsync.com.br; apagar só depois
  do ok e do snapshot); a varredura de sobras (o Gmail desconhecido do `sql/005`).
- A Larissa (CLI-914): o #429 entra quando ela disser sim (até 24/12); a missão dela abriu em 10/12, 18h05.
- A Regina (CLI-904): conferir o contador (o lembrete das 17h40) e as mensagens depois que ela reconectar o WhatsApp
  (desconectou em 10/12, 14h20).
- Ligar o programa de indicação (seção 7.3).
- Já feito em 10/12: o bug do limite do assistente (#436), a importação .ics (#437, rxsync#220) com as 3 respostas do
  Jean (#439, rxsync#222), o resumo semanal (#438, rxsync#221), a página da v15 (rxsync#219), o aceite da Regina
  (#427), o Claude ligado nas duas chaves.

**Site e mercado (RXSync e AVX):**
- Bing: o sitemap reenviado e os 20 endereços pedidos; olhar o Desempenho na segunda; IndexNow na fila.
- Google: os guias já na primeira página; os títulos dos guias que aparecem sem clique, só em janeiro, com mais dados.
- Palavras-chave: as buscas de compra da RXSync são poucas (algumas centenas por mês); o canal é a Maria e os guias, e
  o Google Ads só pequeno, em "confirmação de consulta pelo whatsapp". Na AVX, rodar de novo só Santa Catarina e
  Balneário Camboriú/Itajaí (o Brasil inteiro mostrou o mercado de alto padrão disputado e nenhuma busca de arquiteto).

**O jeito de trabalhar (ADR 0018, já em vigor):** prompt com o fim escrito, no máximo 3 itens; achado novo vai para
a fila; cliente esperando vem antes; a sessão abre o PR e para; prompt para a Maria só com o objetivo e os fatos, pelo
roteiro testado, nunca para onde já tem coisa rodando. O bloco do `CLAUDE.md` passa à v12 no próximo PR de cada
repositório.

## 7.6 O refino visual e o método, da RXSync e depois da AVX (12/12)

**O pedido do Jean (12/12):** o site, o painel e a Central da RXSync já são bons, mas ainda têm cara de amador no
acabamento. O Jean quer o acabamento de um produto de big tech, pensado por meses, que passe confiança, cuidado,
seriedade médica e simplicidade. **Não é revolução: é ajuste fino do design atual (o Âncora).** Os mesmos textos, as
mesmas seções, a mesma ordem, os mesmos endereços e as mesmas funções; nada que mude o que o Google, o Analytics ou
o Ads leem. Tudo a partir de pesquisa, nada deduzido. Depois da RXSync, a AVX do mesmo jeito.

**Junto com a aplicação (12/12):** retrabalhar o método separado em fluxograma, design e layout
(`docs/front/metodo.md` e o `docs/fluxo/` de cada projeto), conferindo tela por tela se o fluxo segue as diretrizes
de experiência (simplicidade, quantidade de toques, uma ação principal). O que não seguir vira ajuste no mesmo passo.

**A pesquisa e a proposta ficaram prontas em 12/12, em PRs ainda abertos:** o documento
`docs/front/refino-visual.md` (rxsync-sistema#477), as pranchetas antes e depois (rxsync#244) e as capturas no ramo
`capturas-refino-visual` do rxsync-sistema. Os dois PRs entram na etapa 0, com o documento já com as respostas do plano
enxuto. Nada no ar mudou.

- **O que a pesquisa achou:** a impressão de cuidado vem de simplicidade, consistência e familiaridade; erro pequeno
  derruba a confiança (Stanford Web Credibility, NN/g, Baymard, Apple HIG, Material, Carbon, WCAG, GOV.UK).
- **O diagnóstico:** a página inicial é a que mais destoa (24 tamanhos de letra, 14 raios, cores fora do Âncora);
  o painel e a Central estão quase no ponto.
- **As cerca de 25 modificações:**
  - **10 regras do visual,** mudadas uma vez no Âncora: escala de 8 tamanhos de letra; só a Inter; título numa cor
    só; raios padronizados; selo de estado com canto pequeno; borda suave nas listas; animações mais curtas; sombra
    só no que flutua; margem para o foco; aviso de cookies em faixa fina no pé.
  - **5 defeitos de verdade:** na inicial, o cartão "Resposta em segundos" sobre o nome da conversa e o aviso de
    cookies sobre o botão principal; no painel, o botão flutuante "Assistente de gestão" sobre o conteúdo; na
    Central, o valor em reais quebrando a 390 px e cinco contadores vermelhos ao mesmo tempo.
  - **3 pontos fora das diretrizes de fluxo:** 9 botões principais na inicial com 5 nomes; 3 chamadas em cada guia
    com 2 nomes; o estado do WhatsApp repetido no Hoje.
  - **7 decisões ou conferências** (as perguntas abaixo e as telas ainda não desenhadas: Agenda, Pacientes, Preços,
    Contratar e as fichas da Central; a conferência do painel a 1280 px).

**As 10 perguntas que a pesquisa trouxe (respondidas no plano enxuto, abaixo):**
1. A Figtree sai e tudo fica em Inter? Sugestão: sim.
2. O título da página inicial numa cor só? Sugestão: sim.
3. Cartão sem sombra, e sombra leve só no que flutua? Sugestão: sim.
4. Na Central, só o contador do Hoje vermelho? Sugestão: sim.
5. O aviso de cookies vira faixa fina no pé? Sugestão: sim, depois de conferir o consentimento do Analytics.
6. Fundo cinza bem claro atrás dos cartões do painel? Sugestão: não, por enquanto.
7. A seção escura "Segurança" da inicial entra na etapa 1? Sugestão: sim.
8. Conferência automática de SEO e de velocidade antes de cada página? Sugestão: sim.
9. Unificar o nome do botão de chamada (hoje são 5)? É mudança de texto, decisão separada. Sugestão: sim.
10. Conta de demonstração num concorrente para ver o painel por dentro? Sugestão: sim, se for fácil.

**O plano enxuto (decidido pelo Jean em 12/12, 20h22):** só os acabamentos necessários, os que são bons e fáceis;
o que é só "encheção" saiu. Sem deixar lixo de programação: o que o refino substituir sai no mesmo passo.

- **Fica (o Âncora, uma vez, vale para o site, o painel e a Central):** a escala de 8 tamanhos de letra; só a Inter
  (a Figtree sai, com os arquivos dela); o título da inicial numa cor só; os raios padronizados (o selo de estado
  junto); a borda suave nas listas; as animações mais curtas; a sombra só no que flutua; a margem para o foco não
  ficar coberto.
- **Fica (os defeitos de verdade):** o cartão "Resposta em segundos" sobre o nome da conversa; o aviso de cookies
  sobre o botão principal (corrige só a sobreposição; o aviso, o texto e o consentimento ficam como estão); o botão
  flutuante "Assistente de gestão" sobre o conteúdo; o valor em reais quebrando a 390 px na Central; só o contador do
  Hoje vermelho na Central; o estado do WhatsApp repetido no Hoje.
- **Fica (a proteção):** um conferidor automático que compara, antes e depois de cada página, o que o Google, o
  Analytics e o Ads leem (título, descrição, canonical, dados estruturados, eventos) e a velocidade (LCP e CLS). É o
  que garante o SEO; entra na CI e fica.
- **Fica (a limpeza):** a paleta e os tamanhos próprios do `<style>` da inicial passam para o Âncora; o CSS que deixar
  de ser usado sai; no fim, as pranchetas do refino (`_pranchetas/` do rxsync) e o ramo `capturas-refino-visual`
  saem, e o documento `docs/front/refino-visual.md` fica no estado de depois.
- **Fica (o método):** em cada etapa, a conferência do fluxo da tela contra as diretrizes (simplicidade, toques, uma
  ação principal), já dentro da etapa; no fim, o `docs/front/metodo.md` atualizado com o que mudou.
- **Saiu:** o fundo cinza do painel; a faixa nova do aviso de cookies (mexeria no consentimento e na LGPD); unificar o
  nome do botão de chamada e as chamadas dos guias (é mudança de texto, fora do refino); a conta de demonstração num
  concorrente; o teste com 5 pessoas; a linha de base do Analytics à parte (o conferidor já protege); a pesquisa
  complementar; as pranchetas das telas que faltavam (as regras vêm do Âncora, e cada etapa confere as telas dela).
- **As perguntas:** respondidas assim (1 sim, 2 sim, 3 sim, 4 sim, 5 só a sobreposição, 6 não, 7 sim, com as mesmas
  regras, 8 sim, 9 e 10 fora).

| Etapa | O quê | Claudeadas | O refino chega a |
|---|---|---|---|
| 0 | O conferidor de SEO e velocidade, e o Âncora refinado (a Figtree sai) | 1 | 14% |
| 1 | A página inicial (os defeitos, a seção "Segurança", a paleta própria para o Âncora) | 2 | 43% |
| 2 | As outras páginas e o modelo dos guias (os 16 de uma vez) | 1 | 57% |
| 3 | O painel (o botão flutuante, o Hoje), depois do código do arrastar para remarcar | 2 | 86% |
| 4 | A Central, a limpeza final e o método atualizado | 1 | 100% |

**O que cada etapa entrega e quando está pronta** (cada etapa é um PR por repositório, em par quando mexe no site e
no mapa, com a ordem do Merge escrita; a CI verde e a revisão do orquestrador antes do Merge):

- **Etapa 0 (1 claudeada):**
  - no rxsync: o conferidor (`scripts/`, chamado pelo `verificar_site.mjs` e pela CI) que guarda, por página, o
    título, a descrição, o canonical, os dados estruturados, os eventos do Analytics e do Ads, e mede o LCP e o CLS,
    e recusa o PR que mudar qualquer um deles ou piorar a velocidade além de uma margem fixa;
  - o `assets/ancora/tokens.css` com as regras que ficam, e a Figtree fora (os arquivos dela, as referências e o
    `@font-face`);
  - no rxsync-sistema: o #477 com as respostas do plano enxuto e a decisão nova (DEC), e o mapa;
  - pronta quando o site no ar não muda nada que o conferidor guarda, e as páginas só ficam com o Âncora novo.
- **Etapa 1 (2 claudeadas):** a página inicial: a paleta e os tamanhos próprios do `<style>` dela passam para o
  Âncora; o cartão "Resposta em segundos" e o aviso de cookies sem tapar nada; a seção "Segurança" com as mesmas
  regras; o fluxo da página conferido contra as diretrizes; o conferidor verde antes e depois.
- **Etapa 2 (1 claudeada):** as outras páginas (Preços, Contratar e as demais) e o modelo dos guias (os 16 montados
  de novo pelo montador); o conferidor verde em cada uma.
- **Etapa 3 (2 claudeadas):** o painel (`painel/fonte/`, montado pelo montador): o botão flutuante sem cobrir
  conteúdo, o estado do WhatsApp sem repetir no Hoje, o resto pelo Âncora; os testes de tela, o limite de 400 KB e a
  lista de caminhos; entra **depois** do código do arrastar para remarcar, que também mexe no painel.
- **Etapa 4 (1 claudeada):** a Central (`central/fonte/`): o valor em reais sem quebrar a 390 px, só o contador do
  Hoje vermelho, o resto pelo Âncora; a limpeza final: o CSS sem uso, as pranchetas do refino em `_pranchetas/` e o
  ramo `capturas-refino-visual` fora, o `docs/front/refino-visual.md` e o `docs/front/metodo.md` no estado de depois,
  o catálogo e o mapa.

**O estado (13/12):** concluído. As etapas 0 a 4 entraram em 12 e 13/12 (rxsync#244 a #250 e rxsync-sistema#477 a
#487, DEC-367); o estado do WhatsApp repetido no Hoje ficou como está, por decisão do Jean (o tour aponta para ele).

São 7 claudeadas (uns 8 PRs), boas para o Duet. Depois, a AVX pelo mesmo caminho, só com o que valer para ela. Na
fila do orquestrador: saas-standards#88.

**Na RXSync inteira, até 100% (estimativa de 12/12):** cerca de 17 a 19 claudeadas: 2 para fechar o que estava aberto
(o Asaas e a indicação; os pacotes C e D da #265), 8 a 10 das maiores (o código do arrastar para remarcar, o Reservio
#220, a nota fiscal depois do contador, o pacote E) e as 7 do refino.


## 7.7 O acabamento visual da AVX (13/12)

**O pedido do Jean (13/12):** o mesmo caminho da RXSync (7.6), agora para o site da AVX (`avxautomacao`, o único
repositório da AVX; o padrão de marca do `CLAUDE.md` de lá é a fonte única e não muda): a pesquisa, o método (o fluxo de
cada página), o resumo, o plano, as fraquezas, o corte do que for "encheção" e só então as etapas. Mesmos textos, mesmas
seções, mesmo SEO, GEO, Analytics e Ads; nada deduzido; nenhum resto de código.

**A pesquisa (13/12):** o site já está bem mais perto do ponto que a RXSync estava: o Início usa 6 tamanhos de letra e
um raio, nada rola para o lado, o CLS é 0 em tudo (até em rede lenta) e o foco aparece em tudo. As referências do
segmento (Savant, Josh.ai, Crestron, Bang & Olufsen, Loxone) usam o mesmo vocabulário da AVX: o ganho vem de tirar os
erros pequenos, não de peça nova (fontes: web.dev, WCAG 2.2, Apple HIG, NN/g, Baymard).

**O método (13/12):** contado no navegador, a 390 e a 1024 px: uma ação principal em todas as páginas; a chamada do
Início acima da dobra; a ordem de página de venda (sem o preço, que saiu pela DEC-234); o formulário com 7 campos, 3
obrigatórios; 5 toques do Início, de um guia ou de um PDF até o formulário enviado (o simulador, opcional, 8 a 9). Dentro
das diretrizes; os pontos fora entram abaixo.

**As 18 mudanças:**
- **Defeitos (10):**
  1. o botão "Iniciar Projeto" no fim dos 13 guias com contraste 3,99:1 e sublinhado (a regra dos links do texto passa
     por cima dele);
  2. a Política e os Termos com folha de estilo fora dos tokens, letra de 11 px e 11 tamanhos, fora do conferidor de
     design;
  3. no simulador, o campo com foco atrás da barra fixa do fim (WCAG 2.4.11), e o mesmo risco com o aviso de cookies
     aberto;
  4. o "Marcar a reunião" do material com 39 px de altura a 390 px;
  5. a 7. três desalinhamentos (o passo 4 do "Como funciona", as "Normas e métodos" do rodapé, o "FG Sky Tower" do
     portfólio);
  8. o logo do rodapé numa cor mais apagada que o do topo;
  9. o "Neste guia" no celular sem mostrar que abre;
  10. o caminho "Guias / título" quebrando com a barra solta no começo da linha.
- **Refinamentos (7):**
  11. a foto do topo em versões por tamanho de tela (352 KB para qualquer tela; LCP de 2,6 s no celular em rede lenta),
      com o mesmo endereço de reserva e o mesmo texto alternativo;
  12. o texto longo dos guias e dos documentos legais de peso 300 para 400;
  13. títulos sem palavra sozinha na última linha;
  14. o "−" e o "+" do simulador maiores;
  15. o formulário numa coluna só, com Estado e Cidade lado a lado;
  16. o "Montar meu projeto" da seção do formulário vira link, como o "Pedir proposta direto" (texto e lugar iguais);
  17. o "Excluir ambiente" no fim do grupo dos ambientes (texto e confirmação iguais).
- **Proteção (1):** 18. o mesmo conferidor de SEO e velocidade da etapa 0 da RXSync, na CI do `avxautomacao`.
- **O que não mexe:** a paleta, a Inter, a régua, os claims, o aviso de cookies, o foco, os raios e as marcas dos títulos.

**As 9 perguntas (respondidas pelo Jean em 13/12: segue as sugestões):**
1. O texto longo de 300 para 400? Sim.
2. O ponto vermelho do "Legal." na Política e nos Termos sai? Sai.
3. O texto alternativo da foto do topo diz "Sala de estar", mas a foto é um quarto: corrigir? Sim.
4. A seta para baixo no lugar do "+" das perguntas e do "Neste guia"? Sim.
5. O mesmo conferidor de SEO da RXSync? Sim.
6. No celular, o caminho dos guias só "‹ Guias"? Sim.
7. O link de cada PDF já escolhe o tipo do pedido ("Outro" no CamLift, "Parceria Arquiteto / Designer" no dos
   arquitetos)? Sim, num PR à parte (muda o comportamento do formulário e o repositório da Maria, que recebe o pedido).
8. Estado e Cidade com "(opcional)", como o Telefone? Sim.
9. Nos 13 guias, a chamada antes das Fontes, sem mudar o texto? Sim.

**Fora do acabamento, para a fila (#88):** a origem do pedido se perde quando a pessoa vem de um guia ou passa pelo
simulador; dá para pedir proposta pelo simulador com 0 aparelhos (o resumo vai vazio).

**As fraquezas do primeiro plano (13/12), já consertadas no plano enxuto:** a Política e os Termos mudam de versão a
cada mudança do arquivo (o visual vai pela folha de estilo, e o ponto do "Legal." sai por ela, sem tocar no documento);
o texto alternativo da foto é lido pelo Google (entra de propósito, gravado no conferidor, e a descrição do PR diz que é
a única mudança de SEO); a foto em vários tamanhos (o mesmo endereço de reserva, o mesmo tamanho e texto alternativo, e
ela continua a primeira a carregar); a chamada antes das Fontes é a única mudança de ordem (sem mudar texto; o conferidor
confere os títulos); o material vira PDF (gerado de novo, nada cortado, de 5 a 10 páginas); a etapa 1 com 15 itens
passaria de 1 hora (dividida); o tipo do pedido pelo link pode não precisar da Maria (a sessão confere antes); a origem do
pedido que se perde vale mais que vários ajustes e mexe no mesmo lugar (entra junto).

**O plano enxuto (decidido pelo Jean em 13/12):** só os acabamentos necessários; sem resto de código (o que o
acabamento substituir sai no mesmo passo; as capturas da pesquisa não entram no repositório).

- **Fica (os defeitos):** 1 a 10, com o "Neste guia" mostrando que abre pela seta (só nele) e o caminho dos guias no
  celular só "‹ Guias".
- **Fica (os refinamentos que resolvem algo medido):** 11 (a foto, pelo LCP de 2,6 s), 12 (o peso 400 no texto longo),
  15, 16 e 17 (o formulário numa coluna, o segundo botão como link e o "Excluir ambiente" longe do "Ver resumo", achados
  pelo método), o "(opcional)" em Estado e Cidade e a chamada dos guias antes das Fontes.
- **Fica (a proteção):** 18, o conferidor de SEO e velocidade na CI, que fica.
- **Fica (fora do visual, junto do link):** o tipo do pedido pelo link de cada PDF, a origem do pedido que se perde
  (vindo de um guia ou do simulador) e o pedido com 0 aparelhos recusado.
- **Saiu:** 13 (título sem palavra sozinha; não está nas regras do sistema de design, como o mesmo ajuste saiu da
  RXSync); 14 (o "−" e o "+" do simulador maiores: só entra se algum estiver abaixo de 44 px, e aí é defeito); a seta no
  lugar do "+" das perguntas (o "+" é padrão conhecido; a seta fica só no "Neste guia", onde resolve o defeito 9).

| Etapa | O quê | Claudeadas | O acabamento chega a |
|---|---|---|---|
| 0 | O conferidor de SEO e velocidade (gravado da `main` antes de qualquer mudança) e as regras nos tokens e no `verificar_design.mjs` (o peso 400 no texto longo, a Política e os Termos dentro dos tokens e do conferidor, pela folha de estilo) | 1 | 33% |
| 1 | As páginas e o material: os defeitos 3 a 8 e o 2 visível, a foto (11), o formulário (15, 16, "(opcional)"), o texto alternativo, os PDFs gerados de novo | 1 | 66% |
| 2 | Os guias e o simulador: os defeitos 1, 9 e 10, a chamada antes das Fontes, o "Excluir ambiente" (17); o tipo do pedido pelo link do PDF, a origem que se perde e o pedido com 0 aparelhos (com PR na Maria só se os campos que ela recebe mudarem) | 1 | 100% |

**O que cada etapa entrega:** um PR no `avxautomacao` (e, na etapa 2, o par na Maria se precisar), com a CI verde, as
capturas de antes e depois em 390, 820 e 1024 px no artefato, o conferidor dizendo "tudo igual" (fora o texto
alternativo, gravado de propósito na etapa 1), o `DECISOES.md` com a decisão e o `docs/fluxo/` no estado de depois; a
revisão do orquestrador antes do Merge.

**O estado (13/12):** concluído. As etapas 0 a 2 entraram em 13/12 (avxautomacao#78 a #80, DEC-238); a Política foi
para a v10, com a origem da visita guardada só na aba.

São 3 claudeadas (uns 3 ou 4 PRs).

## 7.8 A RXSync em operação: problemas, correções e melhorias (aberta em 14/12)

Com a RXSync pronta, esta seção junta o que o Jean e o orquestrador forem vendo no uso de verdade: o que trava uma
clínica, o que está errado e o que pode melhorar na operação. É só anotação: cada item vira trabalho pela fila
(saas-standards#88), por PR, e sai daqui com o link quando entrar. O que trava uma clínica esperando entra na hora (ADR
0018). Os exemplos não levam nome, telefone nem e-mail de ninguém. **Desde 14/12, 23h36:** o estado de cada item e a ordem do trabalho ficam na lista central ([saas-standards#88](https://github.com/BlushingMoonlight/saas-standards/issues/88)); aqui fica só o detalhe. O Jean decidiu fazer tudo já, em ondas, sem esperar sexta.

**Do primeiro uso de uma clínica em teste com agenda de papel (14/12):**

| # | O que se viu | O estado |
|---|---|---|
| 1 | Dá para ir ao ar com a agenda vazia (sem médico e sem consulta lançada): a assistente ofereceria horários que no papel já estão ocupados, o maior medo da clínica | **em aberto**: conferir se o painel impede conectar o WhatsApp sem médico; se não impede, desenhar o fluxo de "ir ao ar" |
| 2 | A Maria deixou sem resposta duas mensagens da clínica pronta para começar ("sem resposta da IA"), e o Jean teve que entrar com um recado | **em aberto**: descobrir por quê; cliente esperando vem primeiro |
| 3 | O aviso de teste novo diz que o próximo passo é só conectar o WhatsApp; para quem não tem agenda no sistema, o passo certo é cadastrar o médico e lançar as consultas antes | **em aberto** |
| 4 | Não existe importação de agenda de papel | **decidido pelo Jean (14/12): não precisa**; a clínica lança em Agenda › Nova consulta, e, se forem muitas, manda as fotos e a equipe lança |
| 5 | A Maria se contradisse sobre lançar a agenda para a clínica (ofereceu, voltou atrás e ofereceu de novo em poucos minutos) e falou de "a agenda que vocês já usam" antes de saber que era de papel | **em aberto**: levar ao conhecimento dela, por PR, a resposta do item 4, que o Jean aprovou |
| 6 | O cadastro de dentro do painel fica quase vazio no primeiro uso (sem profissionais e sem a duração da consulta), e a assistente precisa disso para oferecer horário | **em aberto** |
| 7 | Os avisos do teste novo e do teste parado aparecem como não lidos | **não é problema (14/12)**: o Jean lê pelo aviso e não tira a notificação do painel; "não lido" não quer dizer que ninguém viu |
| 8 | A mesma clínica ficou com dois cadastros: um lead antigo, sem aceite, e o da conta de agora | **resolvido em 14/12**: o Jean encerrou o cadastro antigo pela Central; fica em aberto ver por que o cadastro novo não aproveitou o lead antigo |
| 9 | O Search Console mostra que quem chega são os guias, com buscas de quem toca a agenda ("lista de espera no consultório", "cfm whatsapp") e de quem procura sistema ("agenda para consultório médico", ainda na posição 67); não se sabe quantos testes começam a partir de um guia | **em aberto**: medir quantos testes vêm de cada guia (a origem já fica no cadastro). O guia "Lista de espera e encaixe" entrou no Google na semana de 07/12 e já está na posição 10 (115 aparições e 1 clique em 7 dias; buscas como "encaixe de consulta"). A fazer: o título e a descrição dele para essas buscas, a RXSync citada no começo do texto, links dos outros guias para ele e guias vizinhos (falta, remarcação, confirmação). **Decisão do Jean (14/12, 23h33): o site entra agora**, sem esperar 02/01 |

**Da assistente de uma clínica em produção que ficou sem responder (14/12):**

| # | O que se viu | O estado |
|---|---|---|
| 10 | O WhatsApp da clínica caiu numa sexta à noite e a assistente ficou 2 dias e meio sem responder; o painel dela mostrava "Conectado", e a clínica não recebeu o e-mail, porque a vigia contava junto a clínica interna, fora do ar desde outubro, e achou que era uma queda geral | **resolvido em 14/12** ([rxsync-sistema#497](https://github.com/BlushingMoonlight/rxsync-sistema/pull/497), DEC-385): a queda de uma clínica só deixa de contar como geral, e o painel mostra "Desconectado" com o "Reconectar" em Hoje |
| 11 | A clínica interna (sem WhatsApp de verdade) continua na vigia e na coleta da Central | **resolvido em 14/12** ([rxsync-sistema#498](https://github.com/BlushingMoonlight/rxsync-sistema/pull/498), DEC-386) |
| 12 | A queda sem código de desconexão (a da sexta) não volta sozinha; a vigia só tenta religar a conexão que fica "conectando" | **em aberto**: a Evolution v2.3.8 recusa o "Restart" com a conexão em "close", e o caminho com a chave geral segue proibido (o Jean, 14/12); testar o "conectar" com o token da própria instância (item 25) |
| 13 | O aviso de queda saiu uma vez, numa sexta à noite, e ninguém agiu até segunda | **resolvido em 14/12** ([rxsync-sistema#498](https://github.com/BlushingMoonlight/rxsync-sistema/pull/498)): um lembrete por dia nos Alertas, entre 9h e 18h |
| 14 | Sem a clínica interna, só 2 clínicas contam, e a "queda geral" (no mínimo 3) não acontece | **decidido pelo Jean (14/12)**: o mínimo continua 3 |
| 15 | A conexão cai de novo e de novo (10/12, 11/12); o mais provável é a Evolution não retomar a sessão guardada, e houve sinal de DNS instável no servidor | **em aberto**: o Jean olhou em 14/12: nenhum deploy desde 05/12, a Evolution de pé há 8 dias e o Redis há 9 (nada reiniciou perto da queda de 11/12); aponta para a Evolution não retomar a sessão depois de uma queda curta de rede (item 25) |
| 16 | A clínica perguntou se uma mensagem automática de Boas Festas no WhatsApp dela atrapalha a assistente: não atrapalha (a assistente ignora o que sai do próprio aparelho), mas o paciente recebe as duas | **em aberto**: virar pergunta frequente para as clínicas |

**Da Maria (14/12):**

| # | O que se viu | O estado |
|---|---|---|
| 17 | Com a missão pausada, a Maria avisou o Jean "sigo a conversa sem esperar você", mas não respondeu nada, e a clínica em teste ficou sem resposta | **em aberto**: o aviso dizer a verdade (que ela não vai responder, o porquê e o que o Jean manda para destravar) |
| 18 | Uma escalada de 07/12 deixou a missão pausada uma semana sem lembrar o Jean | **em aberto**: um lembrete da escalada esperando (o fluxo primeiro) |
| 19 | A clínica em teste perguntou se dá para separar a agenda dela da agenda da técnica (dias diferentes), e a Maria não tinha a resposta | **em aberto**: levar ao conhecimento dela que a agenda de cada profissional existe (Agenda › Ajustes da agenda › Médicos e tipos, no plano Gestão) |
| 20 | Uma escalada ficou aberta depois que a missão dela foi encerrada (resolvida à mão em 14/12) | **em aberto**: encerrar a missão fecha as escaladas dela |
| 21 | No recado do Jean, o sinal "›" dos caminhos chegou ao contato como aspas | **em aberto**: o texto sai com o "›" certo |
| 23 | **Defeito.** Na resposta do Jean a uma escalada, a Maria reescreve o texto e acrescenta fatos que tirou da conversa (uma data); a trava de datas barra a versão dela, e ela escala de novo, em volta; mandando de novo pela escalada, trava outra vez (o recado, que sai com as palavras do Jean, funcionou) | **em aberto**: a resposta do Jean sai com as palavras dele, sem fato acrescentado, e a trava não barra o que o Jean mandou |

**Da Central (14/12):**

| # | O que se viu | O estado |
|---|---|---|
| 22 | O Jean combinou com uma clínica em teste a agenda por médico também no Essencial, mas a Central só mostra "Liberar um recurso" quando a clínica já está no Essencial; no teste não dá para deixar marcado, e entre ela escolher o plano e o Jean liberar, a agenda da técnica para de funcionar | **em aberto, com prazo**: deixar a liberação marcada durante o teste, para valer quando ela escolher o plano; precisa sair antes do fim do teste dessa clínica (7 dias depois de ela ir ao ar) |
| 24 | Ao encerrar pela Central o cadastro duplicado de uma clínica em teste, ela recebeu a mensagem de encerramento e se assustou, achando que era a conta que usa | **em aberto**: encerrar um cadastro duplicado não manda mensagem, ou a mensagem diz que a outra conta continua |

**Da pesquisa e da empresa da Maria (14/12):**

| # | O que se viu | O estado |
|---|---|---|
| 25 | A Evolution deveria religar sozinha depois de uma queda curta, mas fica "zumbi"; a 2.3.7 corrigiu parte disso; a 2.4.0 é versão de teste e passa a exigir a ativação num servidor de licenças da fundação, sem preço publicado | **em aberto**: não atualizar para a 2.4 agora; testar se o "conectar" com o token da própria instância retoma a sessão sem o código QR; se retomar, a vigia tenta uma vez antes de avisar a clínica |
| 27 | No ensaio da empresa da Maria (marialuisa-sistema#248), o alarme por e-mail quando a verba do mês acaba não apareceu (o corte da IA funcionou), e não se sabe se já falhava antes | **em aberto** |
| 28 | A cota de 15 abordagens por dia não é repartida entre as frentes: uma frente pode gastar a cota do horário e a outra esperar o próximo | **em aberto** |
| 29 | O marialuisa-sistema#248 usou a DEC-418, o mesmo número do PR guardado para o dia do Asaas (marialuisa-sistema#225) | **em aberto**: renumerar o #225 no dia do Asaas |

**Da Central, da Maria e do Chatwoot, na limpeza da tarde (14/12):**

| # | O que se viu | O estado |
|---|---|---|
| 30 | Em Central › Clientes, o plano aparece como "Gestao", sem o acento | **em aberto** |
| 31 | A clínica em teste aparece com o plano "—"; o certo é "Teste (Gestão)" | **em aberto** |
| 32 | A clínica em teste aparece com a situação "Ativo", igual à que paga | **em aberto** |
| 33 | As clínicas internas e de teste entram nas contagens da Central | **em aberto** |
| 34 | Central › Avisos junta perto de 200 avisos sem ler, e o que importa se perde no meio | **em aberto**: agrupar ou limpar o que é só registro |
| 35 | Os Leads da Central nunca receberam o que a Maria fez com cada lead (a tabela do lead.atualizado, DEC-341, está vazia desde que nasceu); o lead não muda de aba sozinho e não se vê quem espera quem no atendimento | **em aberto**: descobrir por que os eventos não chegam; depois, a aba andar sozinha e a situação do atendimento |
| 36 | A clínica que terminou o cadastro e foi ao ar em teste não aparece em Leads: a Central não mostra o funil inteiro, do lead ao teste | **em aberto** |
| 37 | A caixa do widget de teste (Chatwoot) continua depois de a clínica ir ao ar, e as caixas do Chatwoot ficam quando a clínica é excluída ou encerrada | **em aberto**: apagar a caixa do teste sozinha (ao conectar o WhatsApp ou em 24 horas) e as caixas da clínica no encerramento; o workflow 23 recria a do teste se a clínica tocar em "Testar" de novo. As de teste das clínicas e a "Teste Jean" foram apagadas à mão em 14/12 |
| 38 | O Chatwoot tem a versão 4.17 | **em aberto**: avaliar a atualização |
| 39 | A Maria tratou como pessoa uma resposta automática (mensagem de ausência) de um contato e improvisou fora do roteiro; os avisos dela ao Jean têm erros de texto ("Dra" sem ponto, "ontem" no lugar da data) | **em aberto**: reconhecer a resposta automática e seguir o roteiro testado; corrigir os textos dos avisos |
| 40 | O painel de TV da Maria mostra R$ 0 de gasto da IA | **em aberto**: mostrar o gasto de verdade |
| 41 | Não existe uma clínica de teste oficial para o Jean conferir o produto | **em aberto**: o Jean cria (contratar com um e-mail "+teste", "É uma clínica de teste", depois Editar o cadastro › Modalidade "Contratada"); o orquestrador prepara os dados de exemplo e o documento |
| 42 | Instalados na Tela de Início, o painel e a Central ficam com o mesmo ícone e nomes que não seguem um padrão | **em aberto**: o painel como "Painel RXSync" (curto "RXSync") e a Central com um ícone diferente |
| 43 | O Google Ads foi encerrado (14/12), e o aviso de cookies e a Política de Privacidade da RXSync ainda o citam | **em aberto**: tirar a citação, com a versão nova da Política |
| 44 | O Search Console, o Bing e o Analytics estavam numa conta Google antiga | **resolvido em 14/12**: os três passaram para a conta nova; a RXSync e a AVX são propriedades de domínio verificadas pelo DNS, e os arquivos de verificação saíram do site ([rxsync#257](https://github.com/BlushingMoonlight/rxsync/pull/257)); o Google Ads foi encerrado e o Tag Manager estava vazio |
| 45 | A publicação (rxsync-sistema) passou a tentar de novo sozinha nas falhas de rede ([rxsync-sistema#499](https://github.com/BlushingMoonlight/rxsync-sistema/pull/499), DEC-387); sobra um caso raro: a conexão cai enquanto um SQL demorado ainda roda, e a nova tentativa corre junto. O banco recusa a segunda (o SQL roda uma vez só), mas a publicação fica vermelha. A mensagem desse caso diz "nada deste arquivo ficou no banco", o que pode não ser verdade, e o limite de tentativas vale por passo, não pela Action inteira | **em aberto**: fechar o caso raro pede uma trava nova no banco, que só entra por plano aprovado pelo Jean; corrigir a mensagem para "confira na próxima publicação" e deixar claro o limite por passo. O plano saiu e o Jean aprovou em 15/12 (`orquestrador/fila/publicacao-trava-plano.md`): as três partes ficam para um PR no rxsync-sistema |
| 46 | O Asaas da RXSync passou à produção em 14/12 e o sandbox foi zerado ([rxsync-sistema#323](https://github.com/BlushingMoonlight/rxsync-sistema/pull/323), [#500](https://github.com/BlushingMoonlight/rxsync-sistema/pull/500), [#501](https://github.com/BlushingMoonlight/rxsync-sistema/pull/501), [#502](https://github.com/BlushingMoonlight/rxsync-sistema/pull/502) e [#503](https://github.com/BlushingMoonlight/rxsync-sistema/pull/503); DEC-388, DEC-390 e DEC-391). Sobraram detalhes internos, só do caso raro de faltar o endereço do Asaas: um botão na Central para fechar à mão a falha da troca do e-mail; um aviso interno do workflow 25 que ainda cita o link; o limite do simulador com várias clínicas; e a falha do e-mail que pode voltar a zero antes de fechar se outra falha do 24 entrar no meio | **em aberto, sem pressa**: nada disso aparece para a clínica nem envolve cobrança; o teste de R$ 5 e a nota fiscal (depois do contador, 05/01) fecham o Asaas |

## 8. Princípios que valem para tudo

- Primeiro o fluxo, depois a pesquisa, depois o protótipo em HTML, só então o código.
- Pesquisa sempre antes, com fontes; nunca inventar do zero.
- Tudo padronizado e minucioso: como é muita coisa, nada pode sair do padrão nem ficar solto.
- O que muda o que já foi decidido entra aqui (ou no plano, ADR ou DEC certo) no mesmo dia.
