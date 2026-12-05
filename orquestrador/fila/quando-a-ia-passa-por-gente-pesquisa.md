# Ninguém pergunta, e a IA passa

Numa conversa curta por texto, uma IA atual já passa por gente com folga: no teste de Turing mais rigoroso feito até agora (UC San Diego, 2025), o GPT-4.5 foi escolhido como "o humano" em **73%** dos jogos, mais vezes do que a pessoa de verdade que estava na outra conversa. O que decide não é a inteligência do modelo, é o **jeito instruído**: sem a persona, o mesmo modelo caiu para 36%. As pistas em que as pessoas confiam (erro de digitação, informalidade, falar de família, tom caloroso) não separam gente de máquina, e os detectores automáticos também falham. Em campo, sem aviso, quase ninguém desconfia, porque a pergunta "é IA?" raramente aparece. Por isso todas as regras olhadas aqui (Anthropic, União Europeia, Califórnia e, por outro caminho, o CDC brasileiro) põem o dever em quem opera o bot: **declarar**, e nunca dizer que é humano. Para a Maria Luísa, isso pesa direto: a Política de Uso da Anthropic, que vale desde 12/11/2026, pede o aviso de IA no começo de cada conversa (ou na interface), e a decisão atual do Jean, de ela só dizer que é IA quando perguntam, fica fora dessa regra. Como quase ninguém pergunta, na prática a maior parte dos contatos não fica sabendo.

## O GPT-4.5 com persona venceu o humano em 73% dos jogos

O estudo de referência é o de Jones e Bergen, de 2025. Cada interrogador conversava ao mesmo tempo, por até 5 minutos, com uma pessoa e com uma IA, e depois dizia qual era a pessoa. Foram **1.023 jogos**, com estudantes da UCSD e voluntários do Prolific. Com a instrução de persona (uma pessoa jovem, introvertida, que conhece a cultura da internet), o **GPT-4.5 foi escolhido como humano em 73%** e o LLaMa-3.1 em 56%. Sem a persona, os números caíram para **36% e 38%**, e o GPT-4o ficou em 21%, abaixo até do ELIZA, um programa dos anos 1960 (23%) ([arXiv 2503.23674](https://arxiv.org/html/2503.23674)). A UCSD apresentou o resultado como o primeiro teste "autêntico", de três partes, em que uma IA passou ([UC San Diego](https://today.ucsd.edu/story/ai-can-seem-more-human-than-real-humans-in-a-classic-turing-test-study-finds)). O artigo ainda é preprint.

Os outros estudos apontam para o mesmo lado. No formato mais simples, com uma testemunha só, o GPT-4 foi julgado humano em **54%** das conversas, contra 67% dos humanos reais ([arXiv 2405.08007](https://arxiv.org/html/2405.08007v1)). No jogo "Human or Not?", com mais de 1,5 milhão de usuários e conversas de 2 minutos, as pessoas acertaram só **60%** quando o parceiro era bot ([arXiv 2305.20010](https://ar5iv.labs.arxiv.org/html/2305.20010)). Ler a conversa depois é ainda pior do que conversar: quem só leu as transcrições acertou **48,6%**, menos que o acaso, e o próprio GPT-4, usado como juiz, também errou ([arXiv 2407.08853](https://arxiv.org/html/2407.08853v1)). Na PNAS, com 4.600 pessoas e textos de apresentação profissional e de namoro, a detecção ficou em **50 a 52%**, e incentivo e feedback não ajudaram ([PNAS](https://pmc.ncbi.nlm.nih.gov/articles/PMC10089155)).

Há três limites. Todos os testes usam conversas de 2 a 5 minutos, quase tudo em inglês, e nenhum foi feito dentro do WhatsApp. Não há estudo controlado de conversas longas, de dias, que meça o engano. E um teste de Turing põe a pergunta "é IA?" na frente da pessoa, o que a vida real não faz.

## As pistas que as pessoas usam são as que a persona imita

As pessoas julgam sobretudo pelo estilo. Na PNAS, os sinais tomados como "humano" foram falar de família e de experiências (40% das justificativas), a primeira pessoa e a gramática (28%) e o tom caloroso (24%). Nos dados, **nenhum desses sinais previa a origem real**, e erros de gramática eram até um pouco menos comuns no texto de IA. A pista que funcionava era repetição e incoerência ([PNAS](https://pmc.ncbi.nlm.nih.gov/articles/PMC10089155)). No "Human or Not?", quem prestou atenção à ortografia acertou só **54,7%** ([arXiv 2305.20010](https://ar5iv.labs.arxiv.org/html/2305.20010)).

O que funcionou melhor não foi o "jeito humano", e sim o que mostra como o modelo funciona por dentro: a forma de lidar com as perguntas, um conhecimento que não bate com quem a testemunha diz ser e a reação a algo estranho. Essas estratégias foram as mais certeiras e as menos usadas: **só 19%** dos interrogadores perguntaram direto se o outro era humano, e a maioria foi de conversa fiada (61%) e "feeling" ([arXiv 2503.23674](https://arxiv.org/html/2503.23674)). Experiência com IA não protege. Conhecer LLMs ou usar chatbots com frequência não melhorou o acerto, e quem achava a IA mais inteligente errou mais ([arXiv 2503.23674](https://arxiv.org/html/2503.23674)). O acerto só subiu com a prática repetida no próprio jogo.

A conclusão é desconfortável: as pistas que as pessoas procuram são exatamente as que uma persona bem escrita reproduz. Por isso a persona sozinha explica a maior parte da diferença entre 36% e 73%.

## Em campo, sem aviso, quase ninguém desconfia

A evidência de campo é pouca e fraca, mas toda aponta para o mesmo lado. No Reddit, pesquisadores da Universidade de Zurique postaram mais de **1.700 comentários** com contas de IA não identificadas, e escreveram que os usuários nunca levantaram suspeita. O estudo foi feito sem consentimento, não foi publicado e o Reddit anunciou ação judicial ([Live Science](https://www.livescience.com/technology/artificial-intelligence/ai-researchers-ran-a-secret-experiment-on-reddit-users-to-see-if-they-could-change-their-minds-and-the-results-are-creepy)). Na Notre Dame, os participantes **sabiam** que havia bots numa rede social de teste e ainda assim erraram **58%** das identificações ([Notre Dame](https://think.nd.edu/ai-among-us-social-media-users-struggle-to-identify-ai-bots-during-political-discourse/)).

O aviso também se perde. Num experimento com um chatbot de atendimento, **só 24%** dos que receberam o aviso de IA lembravam corretamente o que ele dizia ([AI & Society](https://link.springer.com/article/10.1007/s00146-023-01818-7)). É um estudo pequeno e simulado, mas sugere que um aviso escondido (num perfil, num rodapé) protege pouco.

Não foi encontrado estudo revisado por pares que meça quantas pessoas não percebem a IA em atendimento real, em app de namoro ou no WhatsApp. Os números de "golpe com IA" que circulam vêm de empresas de segurança, sem método verificável.

## O risco mais concreto é o print viral, e o custo do aviso é real

Os casos públicos são sobretudo de reputação, não de multa. Em agosto de 2026, um cliente da American Express achou que falava com um atendente chamado "David", e um pedido de haiku revelou que era IA; os prints viralizaram. A fonte é um agregador, sem confirmação da empresa ([NewsBytes](https://www.newsbytesapp.com/news/science/customers-haiku-reveals-american-express-support-david-was-ai/tldr)). A OCDE registra como incidente bots que se passam por atendentes e impedem o acesso a uma pessoa, e trata isso como violação de direito do consumidor ([OECD.AI](https://oecd.ai/en/incidents/2024-11-09-d386)). Não se achou processo nem multa aplicada só por bot não declarado, nem na Califórnia nem no Brasil.

A detecção automática não resolve. A OpenAI tirou do ar o próprio detector de texto de IA em 2023 por baixa precisão ([TechCrunch](https://techcrunch.com/2023/07/25/openai-scuttles-ai-written-text-detector-over-low-rate-of-accuracy)). Quem desmascara costuma usar um truque improvisado, como o haiku.

Do outro lado, o aviso custa venda. No único experimento de campo forte, com mais de **6.200 clientes**, o robô não declarado vendeu tanto quanto vendedores experientes; **revelar que era robô antes da conversa derrubou a compra em mais de 79,7%** ([Luo et al., Marketing Science](https://ideas.repec.org/a/inm/ormksc/v38y2019i6p937-947.html)). O mecanismo é a percepção: o cliente acha o bot menos competente e menos empático, mesmo com o mesmo desempenho ([EurekAlert](https://www.eurekalert.org/news-releases/692627)). O estudo é de 2019, por telefone, na China, antes dos LLMs. Ele não mede o caso de texto no WhatsApp em 2026, nem o dano de a pessoa **descobrir depois**, que ninguém mediu.

## As regras convergem: declarar e nunca dizer que é gente

| Regra | O que exige | Desde | Sanção |
|---|---|---|---|
| Anthropic (Política de Uso) | Aviso de IA no mínimo no começo de cada conversa ou na interface do produto; proibido levar a crer que é humano | 12/11/2026 | Perda do acesso à API |
| UE, AI Act art. 50 | Informar que é IA no ponto da interação; aviso genérico não basta; responder com verdade quando perguntam | 02/08/2026 | Até € 15 mi ou 3% do faturamento |
| Califórnia, SB 1001 | Ilegal esconder o bot para induzir venda ou voto; declaração clara e visível | 01/07/2019 | Pelas leis gerais de concorrência |
| WhatsApp Business | Proíbe IA de uso geral como produto principal; atendimento com IA da própria empresa continua permitido | 15/01/2026 | Remoção da plataforma |
| Brasil | Sem lei de IA em vigor; valem o CDC (informação clara, proibição de omissão enganosa) | — | Multa do Procon |

A **Anthropic** exige que "all consumer-facing chatbots or AI agents" informem que a pessoa fala com uma IA, "at a minimum at the beginning of each chat session or in the product interface". O aviso não precisa citar a Anthropic nem o Claude. A política proíbe personas para enganar sobre "whether they are interacting with a human" e lista "bots that claim to be human"; persona **declarada** continua permitida ([Anthropic AUP](https://www.anthropic.com/aup)).

No **AI Act**, as diretrizes de 2026 interpretam de forma estreita a exceção do "óbvio": um chatbot de atendimento não se enquadra. O aviso tem de ser específico, no momento da conversa e fora dos termos de uso, e um agente declara que é IA e em nome de quem age ([DLA Piper](https://www.dlapiper.com/en/insights/publications/2026/08/the-eus-new-guidelines-on-ai-transparency)). Na **Califórnia**, a SB 1001 isenta quem declara o bot de forma "clear, conspicuous" ([California Public Law](https://california.public.law/codes/business_and_professions_code_section_17941)).

No **WhatsApp**, a regra de 2026 tirou da plataforma o ChatGPT, o Perplexity e o Luzia, mas manteve o uso de IA para a empresa atender os próprios clientes ([TechCrunch](https://techcrunch.com/2025/10/18/whatssapp-changes-its-terms-to-bar-general-purpose-chatbots-from-its-platform)). Não se confirmou se a política do WhatsApp Business exige declarar o bot em cada conversa.

No **Brasil**, o PL 2338/2023 passou no Senado em dezembro de 2024 e seguia na comissão especial da Câmara em maio de 2026 ([Teletime](https://teletime.com.br/28/05/2026/motta-votacao-pl-da-ia-junho/)); um substitutivo com aviso "claro e destacado" passou só numa comissão em junho ([Agência Câmara](https://www.camara.leg.br/noticias/1284533-noticia)). O resultado depois disso não foi encontrado. Hoje vale o CDC: informação clara e proibição de informação enganosa, inclusive por omissão ([CDC, Planalto](https://www.planalto.gov.br/ccivil_03/leis/l8078compilado.htm)); esse enquadramento para bots é leitura, sem decisão do Procon ou da Senacon encontrada. O CONAR trata conteúdo com IA pelas mesmas regras da publicidade comum, sem rótulo próprio ([Propmark](https://propmark.com.br/?p=112)).

A **OpenAI**, reserva da Maria, não pôde ser verificada nesta pesquisa. Pelas versões anteriores das políticas, ela também proíbe enganar sobre estar falando com uma IA; isso precisa ser conferido na fonte.

## O que isso significa para a Maria Luísa

**A regra.** A Maria usa a API do Claude como IA principal, com a OpenAI só de reserva (DEC-055 e DEC-056). Desde 12/11/2026, a Política da Anthropic pede o aviso de IA no começo de cada conversa ou na interface do produto.

**A decisão atual do Jean.** A Maria não se anuncia como IA e a primeira mensagem não cita a IA (DEC-018 e DEC-214). Quando alguém pergunta a sério, ela diz com clareza que é uma assistente virtual, uma IA (DEC-033). Essa parte cumpre a proibição de dizer que é humana. **Não cumpre** a exigência de avisar no começo.

**O risco, à luz da ciência.** Os estudos mostram que só cerca de 1 em cada 5 interrogadores pergunta direto, e isso num jogo em que a pergunta é o objetivo. Numa conversa de venda, quase ninguém vai perguntar. E a Maria escreve justamente no registro que mais passa por gente: curto, informal, sem marcas de IA. Na prática, então, "dizer quando perguntam" significa que **a maior parte dos contatos não fica sabendo**, que é o efeito que a regra quer evitar. Os riscos são três: a conta na Anthropic (o cérebro principal da Maria), o print viral do "atendente" desmascarado e, no Brasil, uma leitura possível pelo CDC de omissão enganosa numa venda.

**Os caminhos.** Este estudo não recomenda esconder.

| Caminho | Política da Anthropic | Custo de conversão |
|---|---|---|
| Manter como está | Fora da regra, risco aberto | Nenhum |
| Aviso só no perfil do WhatsApp | Pode contar como "interface"; leitura não confirmada, e o aviso tende a passar despercebido | Pequeno, não medido |
| Aviso curto na primeira mensagem | Dentro da regra | Real, tamanho desconhecido no WhatsApp |

O custo do aviso só se conhece medindo nas conversas dela: a taxa de resposta das primeiras mensagens com e sem aviso, por nicho. O estudo de 2019, por telefone, é o único número disponível, e não é o caso dela.

## Conclusão

A ciência trocou de pergunta. Até 2023 se perguntava se uma IA conseguiria passar por gente; em 2025 a resposta foi sim, e quem decide se ela passa é quem escreve a persona, não o modelo. Como nem as pessoas nem as ferramentas detectam com segurança, a única proteção que funciona é a declaração de quem opera o bot. É por isso que as regras de 2026 se parecem tanto entre si.

Para a Maria, isso muda o peso da decisão. "Dizer quando perguntam" parecia um meio-termo honesto, mas os dados mostram que a pergunta quase não acontece, então o meio-termo funciona, na prática, como não avisar. A escolha real do Jean é entre o risco contratual com a Anthropic e um custo de conversão que ainda ninguém mediu no WhatsApp. Medir esse custo é barato e é o que falta para decidir com número.
