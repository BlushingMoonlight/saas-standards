# ADR 0023 — O motor white label: um código e uma instalação para todas as marcas

- **Status:** aceito, sem data para começar (o Jean respondeu as questões Q1 a Q8 da análise e as duas que sobraram em
  16/12/2026, das 18h29 às 18h31; a Q7 é "sem data")
- **Data:** 2026-12-16 (horário de Brasília)

## Contexto

O Jean decidiu em 06/12/2026 (brainstorm, seção 3; `BACKLOG.md`, "Segunda etapa", item 1) que a RXSync vira um motor
neutro de agenda e atendimento por WhatsApp com IA, com uma marca por área, uma Central única e a RXSync como mais uma
marca. O site da RXSync fica intocado; cada área tem o seu site, Termos e Política; a meta é uma área nova em um dia.
Isso mexe no ADR 0011 (nenhum serviço dividido entre projetos).

A análise de viabilidade e tamanho
([`orquestrador/pesquisas/motor-white-label.md`](../orquestrador/pesquisas/motor-white-label.md)) mostrou que o que é
de saúde na RXSync é quase todo **texto** (os prompts das IAs, o painel, os e-mails, a lista do CFM e os testes), não
estrutura; que a tabela `nichos` e o dicionário do painel já são a semente da configuração da marca; e que, com saúde e
as outras áreas no mesmo banco, a separação depende do banco (o RLS do Postgres) e dos testes. A análise recomendava
duas instalações (saúde e geral); o Jean escolheu **uma só**, com o critério de saúde decidindo as regras de cada
marca, não a instalação.

## Decisão

1. **Um código e uma instalação para todas as marcas.** O motor nasce de uma cópia da RXSync num **repositório novo e
   num projeto novo do Dokploy**, com o seu n8n, banco e Evolution (ADR 0012). Quando o motor estiver pronto, a RXSync
   é **plugada** nele (o dado das clínicas passa para o banco do motor, com a marca RXSync), e o projeto antigo da
   RXSync e o `rxsync-sistema` são **apagados por último**. Até lá, a RXSync segue funcionando em paralelo, como hoje.
2. **Nenhum texto de área no código.** O vocabulário, os prompts, as palavras proibidas, os preços, os planos e os
   recursos que a área liga vêm da configuração da marca (a tabela `marcas`, que nasce da `nichos`). A IA de cada marca
   recebe as regras da sua área. Os nomes internos (`rxsync`, `rx_*`, `medicos`, `pacientes`) podem ficar.
3. **Um site por nicho, como especialista.** Cada marca tem o seu site, domínio, Termos e Política; ninguém de fora
   sabe que o motor é o mesmo (o painel, os e-mails, o WhatsApp e os textos da IA levam só a marca). A RXSync é só
   saúde. Áreas previstas: salão de beleza, cabeleireiro, estética automotiva e outras; a ordem se decide quando a
   construção começar.
4. **A mesma empresa, outra fachada.** Todas as marcas ficam na mesma empresa, com o mesmo CNPJ; muda só a fachada
   (nome, site, marca). A fachada vale para o marketing: os Termos e a Política de cada site identificam a empresa,
   como a lei exige, e a nomeiam como controladora. A cobrança é uma conta só do Asaas (ADR 0011, item 3: uma conta por empresa), com a marca na descrição da cobrança; o jeito exato se
   confirma na construção.
5. **A separação dos dados é condição obrigatória**, porque saúde e as outras áreas dividem o banco. Nada do motor vai
   para produção sem as quatro:
   1. o **RLS do Postgres** em toda tabela com dado de cliente (da clínica ou do salão e do cliente final deles), com
      `FORCE ROW LEVEL SECURITY`, porque o usuário do n8n é o dono das tabelas (ADR 0012), ou com um usuário do n8n que
      não seja o dono. O papel do n8n **nunca é superusuário nem tem `BYPASSRLS`** (para eles o RLS não vale, nem com
      o `FORCE`; o usuário padrão do Postgres do modelo costuma ser superusuário, então o n8n entra por um papel
      próprio). As visões levam `security_invoker`; as funções `SECURITY DEFINER` só com o `search_path` fixo e a
      conferência da marca dentro delas;
   2. a **marca em cada consulta** (`SET LOCAL` de uma variável da marca, dentro da mesma transação, pelas funções
      `rx_*`), porque o n8n reaproveita as conexões; consulta sem marca não devolve nada. A Central lê por funções
      próprias, que dizem a marca;
   3. um **teste na CI que prova** que, rodando as consultas de uma marca com o mesmo papel do n8n, nada de outra
      marca aparece (tabela por tabela, inclusive os documentos e as fotos), e que acusa tabela nova com dado de cliente
      sem RLS;
   4. as **regras mais rígidas para as marcas de saúde**, ligadas pela configuração (abaixo).
6. **O critério de saúde decide as regras da marca, não a instalação.** É de saúde a marca em que o cliente final pode
   contar ou mandar algo sobre a própria saúde ou o corpo (queixa, restrição, lesão, medida, foto, exame) ou que tem
   conselho profissional de saúde; na dúvida, saúde. Marca de saúde tem a linguagem do conselho (a do CFM na RXSync),
   os documentos de LGPD do art. 11, os prazos de guarda de saúde e os recursos de saúde (urgência, convênios,
   responsável técnico, pré-consulta, leitura de documentos), que nunca ligam numa marca comum. A lista das marcas, com
   o motivo (**classificação inicial, revista quando a área for construída**):

   | Marca ou área | Regras | Motivo |
   |---|---|---|
   | RXSync (clínicas) | saúde | Conselho profissional de saúde; o paciente conta queixas e manda exames |
   | Salão de beleza, cabeleireiro, barbearia | comum | No uso normal, o cliente não conta nada de saúde; a IA não pede (uma alergia citada não é guardada além do atendimento) |
   | Estética automotiva | comum | Nenhum dado do corpo |
   | Estética facial e corporal, nutrição, academia e personal, podologia, terapias | saúde | O cliente conta ou mostra o corpo (medida, foto, restrição, lesão) |

7. **O site da RXSync fica intocado.** Na virada, nenhuma página pública, endereço, conteúdo ou guia muda; só mudam,
   por trás, os endereços do servidor que ele chama (o formulário, o contratar, o painel). O painel é remontado no mesmo
   endereço. Endereço público que precisar mudar, só com 301 e o ok do Jean.
8. **A Central única** fica num subdomínio do `duartecavalheiro.com` (o nome exato se define na construção), fora de
   qualquer site de marca, com o kit da Central (ADR 0022). A Central RXSync de hoje fica até a virada.
9. **Emenda ao ADR 0011:** todas as marcas do motor dividem um projeto do Dokploy, porque são fachadas da mesma
   empresa e do mesmo motor, não negócios independentes. A AVX e a Maria ficam fora do motor; fora isso, o 0011 vale
   como está.

## Consequências

- + Área nova em um dia: uma linha de configuração, o site do modelo e a instância da Evolution, sem projeto novo.
- + Uma correção vale para todas as marcas; uma instalação para publicar, copiar e conferir.
- − A separação entre as marcas, inclusive a do dado de saúde, depende do RLS, da marca em cada consulta e do teste
  (item 5). Um erro ali mistura dados: é o ponto que o revisor Opus confere em todo PR de banco do motor.
- − Uma falha da instalação alcança todas as marcas (o risco que o 0011 evitava).
- − A virada move o dado das clínicas para o banco do motor (o maior risco): pede o snapshot do dia, a RXSync antiga
  de pé para voltar e a conferência com as clínicas. Se a sessão do WhatsApp das clínicas não passar de uma Evolution
  para a outra, cada clínica lê o QR de novo, com aviso antes.
- − Na VPS, um n8n, um Postgres e uma Evolution a mais enquanto as duas rodam em paralelo; medir antes (recurso
  compartilhado: pare e pergunte).
- − O tamanho: cerca de **46 a 66 sessões de 1 hora em 9 fases** (40 a 57 até a virada da RXSync), contra 38 a 54 das
  duas instalações: o RLS em todas as tabelas, o teste da separação e a migração do dado pesam mais.
- Sem data para começar (Q7): a segunda etapa continua esperando a primeira fechar (BACKLOG).
