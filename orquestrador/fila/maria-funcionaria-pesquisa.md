# Maria atende todos, cada marca separada

O projeto está certo na essência e segue o que o mercado faz: **uma Maria só, ligada aos negócios por API, com a marca de cada conversa definida na entrada e uma base de respostas oficiais versionada no git**. É o desenho da Intercom e do HubSpot, numa versão menor. O ponto fraco não é a ideia. São três coisas que o plano ainda não trata. A primeira é **um número só na Evolution**: se ele for banido, RXSync, AVX e os SaaS futuros caem juntos. A segunda é **"tudo de uma vez"**, que briga com "sem o sistema cair". A terceira é que **as regras escritas hoje proíbem o desenho**: a Maria é "só para uso do Jean", e o ADR 0011 diz que nada é dividido entre projetos. Também há um ponto em que eu discordo do plano: **o chat da Maria no site da AVX não vale a pena agora**. O cliente de alto padrão rejeita robô, e o formulário seguido de um contato de concierge pelo WhatsApp resolve melhor. O que segue explica isso, propõe uma ordem de PRs e lista o que só o Jean decide.

## O que está certo e já é o padrão do mercado

**Uma funcionária, várias marcas, com a marca carimbada na entrada.** Na Intercom, a IA de atendimento (o Fin) usa por padrão só o conteúdo da marca da conversa. O nome e o avatar mudam por marca. A marca vem do canal por onde o cliente chegou, e não de um palpite da IA ([Intercom](https://www.intercom.com/help/en/articles/9744851-manage-multiple-brands-in-intercom)). As falhas típicas desse modelo são a resposta na voz da outra marca, a regra de uma marca citada ao cliente da outra e a conversa que perde o carimbo ([eesel AI](https://www.eesel.ai/blog/multi-brand-customer-support)). No plano do Jean, isso se resolve assim: **a marca vem da chave da API de cada negócio** (a RXSync não consegue "falar" pela AVX), e a Maria recebe só o manual e os preços daquela marca.

**A base oficial por PR é o que os grandes fazem.** A Intercom, o HubSpot e a Zendesk seguem o mesmo ciclo: achar a pergunta sem resposta, montar um rascunho e **publicar só depois que um humano aprova**. Nada entra sozinho ([Intercom](https://www.intercom.com/help/en/articles/11394959-use-ai-powered-suggestions-to-improve-fin); [HubSpot](https://www.hubspot.com/products/service/ai-knowledge-base-agent)). O git faz o papel do botão "publicar".

**O arquivo inteiro cabe no prompt, sem busca complicada.** A Anthropic recomenda pôr a base inteira no prompt quando ela tem **menos de 200 mil tokens, cerca de 500 páginas**. Com o cache, o custo cai até 90% ([Anthropic](https://www.anthropic.com/news/contextual-retrieval)). Duzentas respostas dão uns 25 mil tokens (estimativa minha).

**Avisar na hora resolve o problema certo.** No Brasil, **43,8% dos leads chegam fora do horário comercial** ([Mundo do Marketing](https://mundodomarketing.com.br/conversao-de-leads-volta-a-crescer-no-brasil-apos-tres-anos-de-queda)). Num estudo com 114 empresas B2B, a resposta média levou cerca de 13 horas sem roteamento e 3h32 com ele ([Workato](https://workato.com/the-connector/lead-response-time-study)). O problema dele hoje é que ninguém fica sabendo do lead.

## Onde simplificar

O contrato entre os negócios e a Maria cabe em **duas portas**: uma recebe eventos (lead, ficha, mini teste, mensagem) e a outra publica o conhecimento de cada marca. Cada evento leva um número único, e a Maria ignora o repetido. Ela responde "recebi" em segundos e trabalha depois. É o padrão da Stripe ([Hookdeck](https://hookdeck.com/webhooks/stripe/guide-duplicates-ordering-retries-timeouts)). Para não cair, **o site grava primeiro no sistema dele e só depois avisa a Maria**. Se ela estiver fora do ar, o aviso espera numa tabela e o n8n tenta de novo. O visitante nunca vê erro. Uma tabela no Postgres e um agendamento no n8n bastam.

Na base oficial, **preço nunca vai escrito na resposta**. Vai uma marcação que puxa o valor da tabela oficial na hora de montar o prompt e o FAQ. Isso elimina a contradição mais comum. O FAQ do site e o prompt da Maria saem do mesmo arquivo, e ninguém edita nenhum dos dois à mão. E não vale gastar com marcação de FAQ para o Google: **o Google deixou de mostrar o FAQ nos resultados em 07/05/2026** ([Search Engine Journal](https://www.searchenginejournal.com/google-drops-faq-rich-results-from-search/574429/)).

## O óbvio que está faltando

**Um número por marca, com nome de marca de verdade.** Bibliotecas não oficiais como a que a Evolution usa costumam levar a **banimento permanente e sem recurso** ([SocialHub](https://www.socialhub.pro/blog/baileys-wwebjs-venom-bibliotecas-whatsapp-nao-oficial-risco/); a fonte vende a API oficial, então o dado é de fornecedor). Com um número só, um banimento derruba todos os negócios. A saída simples é **a mesma Maria com uma instância de saída por marca**, ou ao menos um número reserva pronto. Se um dia o Jean migrar para a API oficial, o nome de exibição tem de ser o de uma marca real, e não "Maria Luísa" ([360dialog](https://docs.360dialog.com/docs/waba-management/display-name-guidelines)).

**A LGPD muda de figura.** Pelo guia da ANPD, quem decide sobre o lead é a empresa ([ANPD](https://www.gov.br/anpd/pt-br/documentos-e-publicacoes/Segunda_Versao_do_Guia_de_Agentes_de_Tratamento_retificada.pdf/@@display-file/file)). A Maria passa a ser **operadora** da RXSync e da AVX. Por isso, cada Política precisa dizer que o atendimento é feito por uma assistente virtual e que os dados vão para a Anthropic, a OpenAI e o WhatsApp. O mesmo telefone que é lead das duas marcas vira **dois contatos separados**, e o histórico de uma marca nunca entra na conversa da outra.

**O aceite do WhatsApp.** A Meta exige o aceite antes da primeira mensagem, com o nome da empresa escrito, e um jeito de parar de receber ([Meta](https://developers.facebook.com/documentation/business-messaging/whatsapp/getting-opt-in)). As fichas e o mini teste precisam de uma **caixa desmarcada, com o nome da marca**.

**A pergunta do cliente nunca vira resposta oficial.** A OWASP põe o "envenenamento da memória" entre os principais riscos de agentes em 2026. As defesas são a origem registrada, a aprovação humana e a reversão ([OWASP](https://genai.owasp.org/agentic-applications-2026/asi06-memory-context-poisoning/)). Na prática: o texto oficial é sempre a resposta do Jean, e a pergunta do cliente entra só como um jeito de perguntar. O padrão de cada resposta é **"só para este cliente"**, o que cobre o desconto pontual. Para virar oficial, o Jean escolhe "para todos". Desconto, nome de pessoa e data ficam bloqueados por regra.

**Testes com isca por marca.** O que falta é um conjunto de perguntas reais, anonimizadas, que roda em todo PR. Ele inclui as iscas, como pedir o preço da AVX numa conversa da RXSync. Inclui também as palavras proibidas pelo CFM nas respostas da RXSync, porque a resolução do CFM vale também para o que a Maria fala ([CFM](https://portal.cfm.org.br/noticias/cfm-atualiza-resolucao-da-publicidade-medica)).

**O mini teste continua aberto.** As melhores demos são, na maioria, abertas. Pedir o contato no meio ou no fim engaja igual ou mais do que pedir no começo ([Navattic](https://navattic.com/report/state-of-the-interactive-product-demo-2026)). O celular deve vir depois da primeira resposta útil.

**Retomar com limite.** O retorno segue esta ordem: o aviso ao Jean na hora, a Maria em 1 a 4 horas, depois no dia seguinte e um último contato 3 a 5 dias depois. **Para na primeira recusa.** O padrão do carrinho abandonado é de 3 mensagens ([Klaviyo](https://www.klaviyo.com/marketing-resources/abandoned-cart-benchmarks)), e 59% dos brasileiros não gostam de resposta automática ([Agendor/Opinion Box](https://www.agendor.com.br/blog/whatsapp-brasil/)). Também faltam três coisas: **origem e UTM gravadas no lead**, **uma ficha só por pessoa** (sem duplicar quem preencheu duas vezes) e, na AVX, **marcar a reunião com o Jean ali mesmo**.

**As regras escritas.** O `CLAUDE.md` da Maria diz que ela é só para uso do Jean e não é produto. Ela já prospecta para a AVX e a RXSync, mas atender quem chega pelos sites dos negócios é outro papel. O ADR 0011 diz que nada é dividido entre projetos. E a AVX já tem n8n e Evolution próprios (DEC-053). Sem um ADR novo no `saas-standards`, cada sessão vai barrar o trabalho, e com razão.

## O que não vale a pena

**O chat da Maria no site da AVX, por enquanto.** Ele não fere a regra "WhatsApp nunca no site", porque é um chat e não um link para o WhatsApp. Mas o estudo "Human Is Gold", com mais de 4 mil pessoas, mostra que **o cliente de alto padrão fica menos satisfeito com o chatbot mesmo quando o problema é resolvido** ([NHH](https://nhh.no/en/nhh-bulletin/article-archive/2025/december/chatbots-make-even-vips-feel-like-just-another-customer/)). Para a AVX, o formulário seguido de um contato de concierge e de uma reunião com o Jean rende mais. Também não vale: **um agente por marca com código copiado**, **IA para adivinhar a marca**, busca por trechos (RAG), painéis, pontuação de lead complexa e **desligar o Chatwoot no mesmo dia em que a Maria entra**. No lugar dos painéis, basta **um resumo semanal no WhatsApp**: quantas vezes ela chamou o Jean, quantas viraram resposta oficial e quais respostas venceram a data de revisão.

## Ordem de PRs recomendada

Todos os PRs podem ser abertos juntos, mas entram nesta ordem. **Cada peça nova entra desligada** e só é ligada depois que a anterior funciona.

| # | Repositório | O que entra |
|---|---|---|
| 1 | `saas-standards` | ADR "Maria atende os negócios": marca pela chave, uma instância por marca, papel de operadora, contrato de 2 portas |
| 2 | `marialuisa-sistema` | Fluxograma (fichas, mini teste, chat, retomada, resposta oficial), travas novas e DECs |
| 3 | `marialuisa-sistema` | Porta de eventos, tabela de marcas, marca em todo registro, eventos repetidos ignorados (desligado) |
| 4 | `rxsync-sistema` + `rxsync` | Arquivo de respostas oficiais, FAQ gerado dele e conferências na CI |
| 5 | `avxautomacao-sistema` + `avxautomacao` | O mesmo para a AVX |
| 6 | `marialuisa-sistema` | Base por marca no prompt, conferência antes de enviar e testes com isca |
| 7 | `rxsync` + `avxautomacao` | Políticas novas (assistente virtual, aceite, retenção) e a caixa de aceite |
| 8 | `rxsync-sistema` + `rxsync` | Ficha e mini teste avisam a Maria, com a fila de reenvio |
| 9 | `avxautomacao-sistema` + `avxautomacao` | Formulário da AVX avisa a Maria |
| 10 | `marialuisa-sistema` | Aviso ao Jean, retomada com limite e "resposta oficial por PR" |
| 11 | `rxsync` | Chat da Maria no site, junto com o Chatwoot |
| 12 | `rxsync` + `rxsync-sistema` | Saída do Chatwoot do site, depois do período com os dois |

## Decisões que só o Jean toma

| Decisão | Minha sugestão |
|---|---|
| Um número por marca ou um só | Um por marca, com nome de marca real |
| Por qual n8n e Evolution sai a AVX (o da Maria ou o próprio da AVX) | O motor da Maria, com instância de saída da AVX |
| Quem é a operadora no papel (Jean pessoa física ou uma empresa) e o texto das Políticas | Operadora de cada empresa, com termo simples |
| Chat da Maria no site da AVX | Não agora; formulário e concierge |
| Quando o Chatwoot sai e se ele atende mais alguma coisa além do site | Depois de 2 a 4 semanas com os dois no ar |
| Limites da retomada (contatos, horário, fim de semana) | 4 contatos, para na recusa |
| Aprovar resposta oficial com um toque no WhatsApp ou só pelo PR | Um toque, mas só depois da CI aprovar |
| Retenção dos leads de cada marca | Uma por marca, escrita na Política |

## Conclusão

A mudança de verdade não é técnica. A Maria deixa de ser a secretária do Jean e passa a falar em nome de empresas. Por isso, a ordem certa começa pelo papel (o ADR e as Políticas) e só depois vai para o código. Dois pontos não têm resposta pronta. Não achei dado confiável sobre a taxa de banimento da Evolution, e ninguém no mercado documenta a aprovação da base pelo WhatsApp: a do Jean seria uma variação própria. Os dois são motivo para começar pela RXSync, medir por algumas semanas e só então ligar a AVX.
