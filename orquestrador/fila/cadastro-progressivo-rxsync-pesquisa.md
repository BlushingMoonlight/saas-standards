# Peça pouco, conecte o WhatsApp primeiro

A RXSync deve abrir a conta com só **quatro coisas**: nome, e-mail (ou "Continuar com Google"), o WhatsApp que a assistente vai atender e o aceite dos Termos e da Política. O plano, o CPF ou CNPJ e o endereço vão para a hora de pagar, porque o Asaas só exige `name` e `cpfCnpj` quando a cobrança é criada ([Asaas](https://docs.asaas.com/reference/criar-novo-cliente)). O onboarding longo vira duas partes: um mínimo de três perguntas antes de conectar o WhatsApp e o resto pedido no contexto, depois da primeira resposta real. A razão é simples: listas longas de "complete seu perfil" quase ninguém termina (mediana de **10,1%** de conclusão, [Userpilot](https://userpilot.com/blog/?p=197841)), e a lei pede o mínimo necessário em cada momento ([LGPD, art. 6, III](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm)). Nenhum concorrente conferido pede CNPJ no primeiro passo. A Maria Luísa recupera quem parou, mas só manda WhatsApp para quem marcou a caixa de opt-in no formulário. Para os outros, o lembrete vai por e-mail. A meta central é medir quantas clínicas têm **a primeira mensagem real respondida pela assistente** nos 7 dias.

## Hoje a página pede 15 campos antes de a clínica ver qualquer valor

O formulário de "contratar" junta três coisas que têm momentos diferentes: criar a conta, cobrar e configurar. Os dados de campo mostram que o custo depende de **qual** campo, não só de quantos. Num estudo com 1.362 formulários, a senha teve a maior taxa de abandono (10,5% em média), seguida de e-mail (6,4%) e telefone (6,3%). Endereço e CEP custaram menos, cerca de 4 a 5% ([Zuko](https://www.zuko.io/blog/which-form-fields-cause-the-biggest-ux-problems)). Cortar campo às cegas também não basta: num teste, reduzir de 9 para 6 campos **baixou** a conversão em 14%, e só reescrever os rótulos subiu 19,2% ([CXL](https://cxl.com/blog/reduce-form-fields/)). A lição é tirar o que não serve agora e explicar para que serve cada campo que fica.

O mercado brasileiro confirma o desenho. iClinic e Simples Dental oferecem teste sem cartão (5 e 7 dias) e, ao lado, um botão para falar com um especialista. Nenhum deles mostra CPF ou CNPJ no primeiro passo ([iClinic](https://iclinic.com.br/), [Simples Dental](https://www.simplesdental.com/)). A Kommo cria a conta em dois passos: e-mail, nome e senha (ou Google), e depois o nome da conta ([Kommo](https://www.kommo.com/br/)).

Sobre o cartão: exigir cartão no teste corta os cadastros, mas rende cerca de 3 vezes mais clientes pagantes por mil visitantes nos dados globais (10,5 contra 3,6) ([ChartMogul](https://chartmogul.com/reports/saas-conversion-report/)). Mesmo assim, o padrão de clínica no Brasil é teste sem cartão. Mudar isso é decisão de produto à parte e não precisa entrar agora.

## A lei e o Asaas empurram cobrança e CRM para depois

Criar a conta e começar o teste se apoia na execução de contrato, ou em procedimentos preliminares a ele (art. 7, V), sem precisar de consentimento ([LGPD](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm)). O aceite dos Termos deve acontecer no clique de criar a conta, com uma caixa que começa desmarcada. A prova é de quem coleta (art. 8, §2). Por isso a RXSync guarda a versão do documento, a data e hora, o IP, o navegador e a conta, o que as tabelas `aceites_documentos` e `aceites_registro` já permitem. Os registros de acesso ficam guardados por **6 meses** ([Marco Civil, art. 15](https://www.planalto.gov.br/ccivil_03/_ato2011-2014/2014/lei/l12965.htm)).

Na cobrança, a nota fiscal no padrão nacional exige o **endereço com CEP** quando o tomador é identificado ([FAQ NFS-e v1.5](https://www.gov.br/nfse/pt-br/perguntas-frequentes/perguntas-frequentes-nfs-e-v1-5-20261123.pdf)). As ME e EPP do Simples emitem pelo Emissor Nacional desde 01/11/2026 ([Asaas](https://blog.asaas.com/release/mudancas-na-nfs-e-no-asaas/)). Então CPF ou CNPJ, nome ou razão social e endereço vêm juntos, numa tela só, na hora de pagar. O Asaas completa o endereço pelo CEP ([Asaas](https://docs.asaas.com/reference/criar-novo-cliente)).

O CRM e o responsável técnico não são exigência para o fornecedor do software. Eles importam porque a assistente fala em nome da clínica no WhatsApp, que o CFM trata como rede social própria, e porque o material da clínica traz o diretor técnico com o CRM ([Res. CFM 2.336/2023](https://sistemas.cfm.org.br/normas/arquivos/resolucoes/BR/2023/2336_2023.pdf)). Pela Res. CFM 2.454/2026, o paciente deve saber que fala com uma IA, e as ferramentas administrativas são de baixo risco ([Migalhas](https://www.migalhas.com.br/depeso/450948/cfm-regulamenta-ia-na-medicina-resolucao-2-454-26)). Isso combina com a assistente que não nega ser IA. Esses dados entram na configuração, não no cadastro.

## A recomendação, passo a passo

| Momento | O que pedir | Por quê |
|---|---|---|
| **1. Criar a conta** (1 tela) | Nome; e-mail ou "Continuar com Google"; WhatsApp que a assistente vai atender (máscara, +55 já preenchido); caixa "Li e aceito os Termos e a Política"; caixa **opcional** e desmarcada "Quero avisos da RXSync por WhatsApp sobre meu cadastro e minha conta" | Sem senha: entrada por Google ou por código no e-mail. A senha é o campo mais abandonado ([Zuko](https://www.zuko.io/blog/which-form-fields-cause-the-biggest-ux-problems)). O teste começa com todos os recursos liberados. |
| **2. O mínimo para responder** (3 perguntas) | Nome da clínica; o que atende (especialidades ou serviços); endereço e horários | É o que a assistente precisa para a primeira resposta útil. Limites e urgência já vêm com padrões seguros (sem orientação clínica; em urgência, indica o atendimento de emergência), e a clínica ajusta depois. |
| **3. Conectar o WhatsApp** | QR code, com ajuda humana à mão | É a porta do valor. Medir cada etapa: QR mostrado, lido, conectado. |
| **4. Primeira resposta real** | Nada | É o "aha": a assistente respondeu um paciente de verdade. |
| **5. Completar em contexto** (dias 1 a 5, um assunto por vez) | Atendimentos e valores → convênios → quem atende → regras de agendamento → perguntas frequentes → jeito de falar → contatos e responsável técnico com CRM → sistema usado | Cada item aparece quando a assistente precisa dele, por exemplo "um paciente perguntou de convênio; quais vocês aceitam?". O responsável técnico com CRM fica pronto antes do fim do teste. |
| **6. Pagar** (dia 5 a 7, ou quando quiser) | Plano; CPF ou CNPJ (com o CNPJ, razão social e endereço preenchidos por consulta pública); CEP, número e complemento; titular | É a exigência do Asaas e da nota. A consulta ao CNPJ é um serviço de terceiro e entra na Política. |

A ordem do passo 5 é proposta minha, sem dado que a valide. Ela segue as perguntas que um paciente faz com mais frequência e deve ser corrigida pelos dados de quais lacunas a assistente mais encontra.

## Recuperar quem parou: e-mail para todos, WhatsApp só com opt-in

O e-mail e o WhatsApp são gravados assim que digitados, com um aviso curto ao lado: "Se você não terminar, podemos te lembrar; você pode parar quando quiser". Lembrar por e-mail quem deixou o e-mail tende a caber no legítimo interesse, porque há relação recente, a pessoa deu o dado e o contexto é o mesmo ([Guia ANPD](https://tce.pb.gov.br/wp-content/uploads/2025/03/guia_legitimo_interesse.pdf)). O teste de balanceamento fica registrado em `docs/lgpd/`. O WhatsApp é mais restrito: a política da Meta exige que a pessoa tenha dado o número **e** confirmado que quer receber mensagens ([WhatsApp Business Policy](https://business.whatsapp.com/policy)). Por isso a Maria Luísa só escreve a quem marcou a caixa.

A cadência tem três mensagens no máximo, no padrão de mercado ([Klaviyo](https://www.klaviyo.com/blog/abandoned-cart-benchmarks?ssrid=ssr)). A primeira é um e-mail em cerca de 1 hora, com o link que volta ao ponto onde a pessoa parou. A segunda sai em 24 horas: WhatsApp da Maria Luísa para quem deu opt-in, ou um segundo e-mail para os outros. A última sai em 72 horas. Depois disso, ela para, e o parcial é apagado em 30 dias. O "PARAR" vale na hora e para sempre, e o número entra em "Números que ela não responde".

O mesmo vale para quem criou a conta e não conectou o WhatsApp: é o abandono mais caro. Aqui a Maria Luísa oferece ajuda para conectar, e não um lembrete genérico. Um contato humano no teste é prática comum e cabe num preço de R$ 299 ou mais por mês ([ChartMogul](https://chartmogul.com/reports/saas-conversion-report/)).

## Como medir, com metas

| Indicador | Meta inicial | Referência |
|---|---|---|
| Começou o cadastro → conta criada | **≥ 60%** | Formulários de cadastro: 60,7% ([Zuko](https://zuko.io/blog/25-conversion-rate-statistics-you-need)) |
| Conta criada → WhatsApp conectado em 24 h | **≥ 50%** | Sem referência pública; a meta é minha e a 1ª coorte calibra |
| Primeira resposta real em até 7 dias (ativação) | **≥ 35%** | Média B2B 37,5%; saúde 23,8% ([Userpilot](https://userpilot.com/blog/?p=196703)) |
| Tempo do cadastro à 1ª resposta real | **mediana < 24 h** | Teste de 7 dias; sem referência pública |
| Teste → pago (em 6 meses) | **≥ 6%; ótimo 10–15%** | Teste sem cartão ([ChartMogul](https://chartmogul.com/reports/saas-conversion-report/)) |
| Parados que voltam e criam a conta | **≥ 10%** | Sem referência de SaaS; a meta é minha |

Também vale medir o abandono por campo e o tempo por campo no formulário, a queda em cada etapa do QR e se o pagamento sai mais no dia 5, no dia 7 ou depois. A ativação "de verdade" deve ser revista com os dados: qual comportamento dos primeiros dias separa as clínicas que pagam das que não pagam. Os números citados de 18 a 24% de conversão em outros estudos usam definições diferentes e não servem de meta ([Flint](https://www.flint.com/blog/b2b-saas-free-trial-conversion-rate-statistics)).

## Conclusão

A mudança não é só encurtar um formulário. É trocar a pergunta que guia o cadastro: de "o que precisamos saber da clínica?" para "o que falta para a assistente responder o primeiro paciente?". Tudo o que não responde a essa pergunta vai para o momento em que tem função, seja a nota fiscal, o CRM ou o convênio. Isso reduz o atrito e, ao mesmo tempo, atende melhor a LGPD do que o formulário atual.

Ficam três pontos para o Jean conferir como jurista. O primeiro é o texto oficial da Res. CFM 2.454/2026, que pode trazer deveres para quem desenvolve a ferramenta. O segundo é se o CDC se aplica ao médico pessoa física. O terceiro é em que categoria a Meta classifica o lembrete de cadastro: utilidade ou marketing. Nenhum benchmark público cobre a conexão de WhatsApp em teste de clínica, então as primeiras coortes da própria RXSync são a referência que falta.
