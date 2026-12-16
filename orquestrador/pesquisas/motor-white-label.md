# O motor white label: viabilidade e tamanho (16/12/2026)

Para o Jean e para o orquestrador. É o "primeiro passo" do item 1 da "Segunda etapa" do [`BACKLOG.md`](../../BACKLOG.md)
e da seção 3 do [`brainstorm.md`](../brainstorm.md): a análise de viabilidade e tamanho do motor neutro de agenda e
atendimento por WhatsApp com IA, com marcas por área e a RXSync como mais uma marca. Virou o
[ADR 0023](../../adr/0023-motor-white-label.md), **aceito, sem data para começar**, com as respostas do Jean de
16/12/2026 (seção 3.3). Nada foi construído e nada de produção mudou: a análise leu o `rxsync-sistema` e o `rxsync` na
`main` de 16/12/2026.

## Em uma frase

**É viável, e o caminho mais barato é tirar o vocabulário de saúde do código e pôr numa configuração da marca, sem
mudar os nomes internos:** a RXSync já tem metade do desenho pronto (a tabela `nichos`, com o termo do serviço, do
profissional e o papel da IA, e o dicionário de nomes do painel), o grosso do trabalho é texto (os prompts das IAs, o
painel, os e-mails e os testes) e não estrutura. A análise recomendava duas instalações (saúde e geral); **o Jean
decidiu uma só** (seção 2.3): um código e um sistema para todas as marcas, num repositório e num projeto novos, a
RXSync plugada nele quando estiver pronto e o projeto antigo apagado no fim; um site por nicho; a separação dos dados,
inclusive os de saúde, pelo banco. Tamanho: **9 fases, cerca de 46 a 66 sessões de 1 hora**, das quais 40 a 57 até a
virada da RXSync.

## 1. O inventário: o que é de saúde na RXSync

Contagem feita com `grep` nas palavras de saúde (clínica, paciente, consulta, médico, convênio, saúde, especialidade,
procedimento, odonto, dentista, doutor, nicho). A contagem é por ocorrência e inclui falso positivo ("consulta" também
é consulta ao banco; "médic" pega "medicamento"), então serve para dar o tamanho, não a lista de trocas. As contagens
são da `main` de 16/12/2026 (os workflows e os SQL recontados no fim do dia; os números mudam a cada PR da RXSync).

### 1.1 Os números

| Onde | Arquivos | Arquivos com palavra de saúde | Ocorrências |
|---|---|---|---|
| `rxsync-sistema/n8n/` (workflows) | 36 (55.777 linhas) | 31 | 4.032 |
| `rxsync-sistema/sql/` (sem o `historico/`) | 220 | 214 | 6.443 |
| `rxsync-sistema/scripts/` (dos quais `cenarios/`: 1.373 arquivos, 1.021 com palavra de saúde) | ~1.450 | 1.084 | 7.654 |
| `rxsync-sistema/docs/` | — | 102 | 10.717 |
| `rxsync-sistema/maria/` (o conhecimento da Maria) | 2 | 2 | 243 |
| `rxsync/painel/fonte/` (o painel da clínica) | 16 | 16 | 1.176 |
| `rxsync/central/fonte/` (a Central) | 12 | 9 | 258 |
| `rxsync/guias/_fonte/` (os guias de SEO) | 18 | 18 | 1.287 |
| `rxsync/termos/` e `privacidade.html` | 19 | 19 | 2.890 |
| `rxsync/index.html` | 1 | 1 | 300 |

A marca, fora as palavras de saúde: "RXSync" aparece 1.134 vezes nos workflows (159 delas no domínio
`rxsync.com.br`, como o remetente dos e-mails) e 1.036 vezes nos SQL.

### 1.2 Os workflows (`n8n/`)

Quatro workflows concentram dois terços das ocorrências; dez não têm quase nada de saúde e passam como estão.

| Workflow | Ocorrências | O que é de saúde |
|---|---|---|
| 10 (IA de atendimento) | 787 | O prompt da assistente: "Você só atende quem fala com a clínica como paciente", a lista do que ela nunca faz ("diagnóstico, prognóstico, prescrição, nome ou dose de remédio", "você nunca interpreta conteúdo clínico de anexo"), a urgência (`gatilhos_urgencia`, `resposta_urgencia`), os convênios (`convenios_parcerias`). Exemplo: `n8n/10 - Atendimento - IA de atendimento.json`, linha 5121 (o prompt inteiro, que já começa com `papel_da_ia` e `tipo_negocio` da tabela `nichos`, linha 280). |
| 12 (Integração de agenda) | 735 | O Reservio, a pré-consulta do Reservio, "consulta" em todo o texto. É o mais genérico por dentro (agenda é agenda). |
| 13 (Assistente de gestão) | 629 | O prompt do dono: "Você é o assistente de gestão de … dentro da plataforma RXSync" (linha 3201), os resumos do dia com pacientes e médicos. |
| 24 (Painel da clínica) | 598 | As ações do painel: médicos, tipos de consulta, pacientes, pré-consulta, documentos. |
| 11, 31, 14, 23, 40, 26, 06, 25, 32 | 73 a 158 cada | Lembretes de consulta, e-mails de cobrança e de teste ("sua clínica"), o mini teste do site, a API, a Central. |
| 07, 47, 04, 03, 30, 22, 28, 21, 41, 02, 08, 27, 05, 29 | 6 a 56 cada | Textos de aviso e de e-mail. O remetente fixo `RXSync <contato@rxsync.com.br>` (exemplo: workflow 47, linha 295). |
| 00, 01, 09, 20, 44, 45, 46, 48, 49 | 0 a 3 cada | Nada a neutralizar (sistema, alerta, ligação com a Maria). |

### 1.3 As tabelas e as funções (`sql/`)

São 92 tabelas (o `docs/mapa/banco.md`, seção 8) e cerca de 700 funções `rx_*`. **Como os nomes internos podem ficar
(brainstorm, seção 3), nenhuma tabela precisa ser renomeada:** `medicos` passa a ser lida como "profissionais",
`pacientes` como "clientes finais" e `tipos_consulta` como "serviços", só no texto que a pessoa lê. O que é de saúde de
verdade (e vira recurso que a marca liga ou não):

- **Tabelas só de saúde (11):** `medicos`, `tipos_consulta`, `grade_medicos`, `funcoes_medico` (servem a qualquer área
  com profissional e serviço: no salão, o cabeleireiro e o corte), `perguntas_preconsulta`, `respostas_preconsulta`
  (`sql/017`), `pacientes`, `pacientes_juntados`, `pacientes_exclusoes`, `importacoes_pacientes` (`sql/007`, `sql/026`)
  e `documentos_recebidos` (fotos e PDFs lidos pela IA; em saúde, quase sempre dado sensível).
- **Colunas só de saúde no `cadastro`:** `convenios_parcerias`, `gatilhos_urgencia`, `resposta_urgencia`,
  `telefone_urgencia`, `resp_tecnico_nome`, `resp_tecnico_conselho` (o registro no conselho, `sql/029` linha 545 e
  `sql/051` linha 116), `func_preconsulta`, `func_preconsulta_reservio`, `func_retorno` e `retorno_prazo_dias`.
- **Funções com nome de saúde (11):** `rx_aviso_consulta`, `rx_medico_agenda`, `rx_modo_medicos`,
  `rx_novo_paciente_id`, `rx_paciente_achar_criar`, `rx_paciente_excluir`, `rx_paciente_importar`, `rx_paciente_juntar`,
  `rx_paciente_painel`, `rx_preconsulta_reservio_ligada` e `rx_preconsulta_reservio_perguntas`. O
  nome fica; o texto que elas devolvem (avisos, e-mails) é o que muda. 97 arquivos SQL citam as tabelas de saúde.
- **O que já é configuração:** a tabela `nichos` (`sql/historico/11_cadastro_faq_nichos.sql`, linha 277) tem
  `tipo_negocio`, `termo_acao_principal`, `termo_servico`, `termo_profissional`, `papel_da_ia`, `roteiro`,
  `dados_obrigatorios_padrao` e `restricoes_padrao`. É a semente da configuração da marca: hoje só o workflow 10 a lê.
- **Prazos de guarda** (`docs/mapa/banco.md`, seção 10): os 90 dias da pré-consulta e os 5 anos da prova de exclusão
  foram pensados para saúde; numa área sem dado sensível, os prazos podem ser outros (decisão jurídica por marca).

### 1.4 Os textos que a pessoa lê

- **O painel** (`rxsync/painel/fonte/`, 16 arquivos, 1.176 ocorrências): a aba Pacientes (`09_pacientes.js`, linha 4:
  "O paciente pediu para voltar a receber os avisos"), os médicos e os horários (`08_horarios.js`, linha 20: "Cada
  médico tem os próprios horários"). **O dicionário de nomes já existe** (`rxsync-sistema/docs/mapa/painel-novo.md`,
  seção 2, "A IA que atende os pacientes = Assistente"): ele vira o dicionário da marca, com uma coluna por área.
- **A Central** (`rxsync/central/fonte/`, 258 ocorrências): menos texto de saúde; o nome "Central RXSync" (workflow 04).
- **Os e-mails e avisos:** saem dos workflows (25, 30, 31, 41, 47) e de funções SQL; todos com o remetente e o rodapé
  da RXSync.
- **As assistentes:** o prompt do 10 (atendimento), do 13 (gestão) e do 06 (Central). As listas de lugares que elas
  citam são geradas (`scripts/ia_listas.mjs`, `scripts/caminhos_validos.json`, 3.529 linhas, 404 com palavra de
  saúde): passam a ser geradas por marca.
- **A linguagem do CFM:** a lista de palavras proibidas mora no `rxsync/scripts/verificar_site.mjs` (linhas 691 a 714:
  "melhor", "garante", "100%", "nunca erra", "substitui a secretária", "sem risco de bloqueio", "aprovado pelo CFM"). No
  motor, vira a lista de palavras proibidas da marca (a RXSync com a do CFM; um salão com a do Código de Defesa do
  Consumidor e do CONAR, a pesquisar quando a área for escolhida).
- **Os Termos e a Política** (`rxsync/termos/`, 18 versões, e `privacidade.html`): a razão social de saúde, "Plataforma
  RXSync de Atendimento Automatizado para Serviços de Saúde" (`termos/index.html`, linha 66), o responsável técnico, os
  dados sensíveis de saúde (`privacidade.html`, linha 219). **Não se neutralizam:** cada área tem os seus (brainstorm,
  seção 3), escritos pelo Jean (DEC-036 do Toada: o jurídico é tarefa do Jean).
- **A LGPD de saúde** (`rxsync-sistema/docs/lgpd/`, 8 documentos): a base legal do art. 11 para dado de saúde
  (`operadora.md`, linha 9), o "dado de saúde nunca vai ao Reservio" (linha 110). Fica com a marca RXSync; o motor
  ganha um modelo de documento de LGPD por marca.

### 1.5 Preços, planos e a Maria

- **Preços:** a tabela `precos` (`sql/046`, linha 95: `plano`, `forma`, `valor`) e a cópia do site
  (`rxsync/precos/precos_oficiais.json`). Ganha a coluna da marca (cada área com o seu preço).
- **Planos:** Essencial, Gestão e Enterprise, com uma regra só (`rx_plano`, `rx_recursos`, DEC-063 e DEC-102,
  `docs/mapa/planos.md`). O desenho por recurso é bom para o motor: os planos viram "nomes e preços da marca", e os
  recursos continuam os mesmos.
- **A cobrança:** o Asaas da RXSync (workflows 30 e 31) e o Asaas da clínica (32, o pagamento das consultas). Uma conta
  do Asaas por empresa (ADR 0011, item 3): todas as marcas são da mesma empresa (Q3), então é uma conta só, com a marca
  na descrição da cobrança (a confirmar na construção).
- **A Maria:** `maria/conhecimento.md` (243 ocorrências; exemplo, linha 68: "atende os pacientes da clínica pelo
  WhatsApp") e `maria/perguntas.json`. Fala com a Maria só pela API dela, uma chave por negócio (ADR 0014): cada área
  nova é um negócio novo na Maria, com o seu conhecimento, como a AVX.

### 1.6 Os testes

Os cenários (`scripts/cenarios/`, 1.373 arquivos, 1.021 com palavra de saúde) são o maior volume e o maior valor: **eles
são a prova de que o motor com a marca RXSync faz o mesmo que a RXSync de hoje.** A neutralização não reescreve os
cenários: roda os mesmos com a configuração da RXSync (têm de passar iguais) e ganha um conjunto menor com uma marca
inventada de outra área.

## 2. As opções de arquitetura

As seções 2.1 e 2.2 são o estudo das opções, como foi feito; a decisão do Jean está na 2.3.

Três modelos conhecidos (AWS, SaaS Tenant Isolation Strategies): o **silo** (cada cliente com a sua pilha inteira), o
**pool** (tudo dividido, com a separação feita por linha) e o **bridge** (silo em algumas camadas, pool nas outras). Aqui
o "cliente" do modelo é a **marca** (a área), não a clínica: as clínicas de uma marca já dividem o banco hoje.

### 2.1 O banco

| | A. Um banco por marca, no mesmo Postgres | B. Um banco só, com a marca em cada linha | C. Um banco por "família de risco" (saúde à parte, as outras juntas) |
|---|---|---|---|
| Segurança (saúde separada do salão) | Forte: um banco, um usuário, uma cópia por marca | Fraca: o dado de saúde ao lado do de salão; um `WHERE` esquecido mistura; precisaria de RLS do Postgres em ~90 tabelas | Forte onde importa: o dado de saúde fica no banco `rxsync` de hoje |
| Custo na VPS | Médio (um banco a mais é barato; o caro é o n8n, abaixo) | O menor | Baixo |
| Manutenção | Cada `sql/` aplicado em N bancos; uma área nova = um banco novo e o SQL inteiro | Um SQL, uma vez | Cada `sql/` aplicado em 2 bancos |
| Virada da RXSync | Sem mover dado | Mover o dado das clínicas para o banco novo (o pior risco) | Sem mover dado |
| ADR 0011 e 0012 | Cabe no 0012 (banco separado, usuário próprio) | Cabe no 0012; fere o espírito do 0011 se a RXSync entrar | Cabe no 0012; o 0011 precisa de emenda só para as áreas não reguladas |

### 2.2 O n8n

| | 1. Um n8n por marca (silo total, cada área num projeto do Dokploy) | 2. Um n8n só para todas | 3. Dois n8n: o de saúde e o geral |
|---|---|---|---|
| Segurança | Forte | Uma credencial lê tudo; uma falha de prompt ou de workflow alcança todas as marcas | Forte para saúde; as áreas comuns dividem |
| Custo na VPS | Alto: cada n8n com Postgres e Evolution pede, em produção, 8 GB de RAM no mínimo e 16 GB com muitos fluxos ao mesmo tempo, pela referência do mercado (Cherry Servers, seção 4); dez áreas não cabem numa VPS | O menor | Um n8n a mais do que hoje |
| Manutenção | Cada mudança publicada em N n8n; uma correção esquecida numa marca | Uma vez | Publicada em 2, pela mesma Action |
| "Área nova em um dia" | Só com o projeto do Dokploy inteiro automatizado | Sim: uma linha de configuração | Sim, na geral |
| ADR 0011 | Cabe | Precisa de emenda | Precisa de emenda só para a geral |
| Falha de um derruba outro (o motivo do 0011) | Não | Sim, todas | Saúde nunca cai pela geral |

O n8n não troca de banco por expressão (a credencial é fixa em cada nó do Postgres), então "um n8n só com um banco por
marca" (1 com A) obrigaria a duplicar os nós de banco por marca: fica de fora.

### 2.3 A decisão do Jean: uma instalação só

A recomendação desta análise era o bridge "saúde e geral" (duas instalações do mesmo código). Em 16/12/2026 o Jean
escolheu **uma instalação só** (o pool da tabela 2.1, coluna B, com o n8n da tabela 2.2, coluna 2), aceitando o custo
da separação pelo banco. O que ficou (o texto que vale é o do ADR 0023):

1. **Um código e um sistema para todas as marcas:** a RXSync é clonada para um repositório novo (por exemplo
   `motor-sistema`, privado) e um projeto novo do Dokploy, com o seu n8n, banco e Evolution. O motor é construído lá;
   quando estiver pronto, a RXSync é plugada nele (o dado das clínicas passa para o banco do motor, com a marca RXSync)
   e o projeto antigo e o `rxsync-sistema` são apagados por último. Até lá, a RXSync segue funcionando em paralelo.
2. **Um site por nicho:** cada marca tem o seu site, como especialista, e ninguém de fora sabe que o motor é o mesmo.
   A IA de cada marca recebe as regras da sua área pela configuração da marca (a `marcas`, que nasce da `nichos`).
3. **A separação dos dados, condição obrigatória:** o que esta análise pedia só para a instalação geral vale agora para
   tudo, inclusive a RXSync:
   1. o RLS do Postgres em toda tabela com dado de cliente, com `FORCE ROW LEVEL SECURITY` (o usuário do n8n é o dono
      das tabelas, ADR 0012) ou com um usuário do n8n que não seja o dono;
   2. a marca em cada consulta (`SET LOCAL`, dentro da mesma transação, pelas funções `rx_*`), porque o n8n reaproveita
      as conexões; consulta sem marca não devolve nada;
   3. um teste na CI que prova que nada de uma marca aparece em outra (tabela por tabela, documentos e fotos
      inclusive) e acusa tabela nova com dado de cliente sem RLS;
   4. as regras mais rígidas para as marcas de saúde (item 4).
4. **O critério de saúde (a antiga Q8) decide as regras da marca, não a instalação:** marca de saúde tem a linguagem
   do conselho, os documentos de LGPD do art. 11, os prazos de guarda de saúde e os recursos de saúde (urgência,
   convênios, responsável técnico, pré-consulta, leitura de documentos), que nunca ligam numa marca comum. A lista das
   marcas, com o motivo, fica no ADR 0023.
5. **A mesma empresa, outra fachada:** todas as marcas no mesmo CNPJ; cada site com os seus Termos e a sua Política,
   nomeando a mesma empresa como controladora; um Asaas só, com a marca na descrição da cobrança (a confirmar na
   construção).
6. **A Central única** num subdomínio do `duartecavalheiro.com` (o nome se define na construção), fora dos sites das
   marcas. A Central RXSync de hoje fica até a virada.
7. **O que muda no ADR 0011:** todas as marcas do motor dividem um projeto do Dokploy (são fachadas da mesma empresa).
   O 0012 fica como está.

## 3. O tamanho, os riscos e as respostas do Jean

### 3.1 As fases para uma instalação (sessões de ~1 hora, ADR 0018: no máximo 3 itens por prompt)

| Fase | O que sai | Sessões |
|---|---|---|
| 0. Decisão | O ADR 0023 aceito, com as respostas do Jean (16/12/2026) | 0 (feita) |
| 1. O fluxo e o dicionário | O fluxograma do motor (o que é configuração e o que é código), o dicionário da marca (de `painel-novo.md`, seção 2), a lista dos recursos e das regras só de saúde | 2 a 3 |
| 2. O repositório e o projeto do motor | A cópia do `rxsync-sistema` sem o histórico de documentos, a CI (ADR 0016), o `verificar.mjs` que acusa palavra de área no código; o projeto novo no Dokploy, com n8n, banco e Evolution (recurso compartilhado: pare e pergunte, com a memória da VPS medida antes) | 3 a 4 |
| 3. O banco neutro e separado | A `marcas` (nasce da `nichos`), os preços e os planos por marca, os textos das funções vindos da marca, e a separação: o RLS com `FORCE` em todas as tabelas com dado de cliente, a marca em cada consulta e o teste da separação na CI | 9 a 13 |
| 4. Os workflows neutros | Os prompts do 10, 13 e 06 em modelo com as variáveis da marca; o remetente e o rodapé dos e-mails da marca; os outros 30 workflows passando a marca em cada consulta | 11 a 16 |
| 5. O painel e a Central neutros | O painel montado com o dicionário da marca; as listas de caminhos por marca; a Central única no subdomínio novo | 6 a 8 |
| 6. A prova | Os cenários com a marca RXSync passando iguais aos de hoje; um conjunto com uma marca inventada de outra área; o teste da separação com as duas marcas cheias | 5 a 7 |
| 7. A virada da RXSync | O plano, o snapshot da Hostinger do dia, a cópia do dado do banco `rxsync` para o do motor com a marca RXSync, o WhatsApp das clínicas na Evolution do motor, os endereços do servidor trocados por trás do site, a conferência com as clínicas no ar e a volta pronta (a RXSync antiga de pé) | 4 a 6 |
| 8. Apagar a antiga | Os documentos que ficam (as decisões, a LGPD de saúde, o conhecimento da Maria) passam para o motor; o projeto antigo da RXSync no Dokploy e o `rxsync-sistema` são apagados (como no encerramento da AVX, com o ok do Jean) | 2 a 3 |
| 9. A primeira área nova | O site do modelo (SEO e GEO da RXSync), a configuração da marca, a instância da Evolution, a Maria, e a medição do "área nova em um dia" | 4 a 6 (mais os Termos e a Política, do Jean) |
| **Total** | | **~46 a 66** |

Até a virada da RXSync (fases 1 a 7): ~40 a 57 sessões. Contra as duas instalações (38 a 54), sobe por três motivos: o
RLS e o teste em todas as tabelas, não só nas da geral (fase 3); a marca em cada consulta de todos os workflows (fase
4); e a migração do dado das clínicas, que antes não existia (fase 7). A fase 9 fica menor, porque não há projeto novo
para a área. Com 2 ou 3 programadores em paralelo, sem conflito (o motor e a RXSync são repositórios diferentes até a
fase 7), dá umas 3 a 5 semanas de calendário; a fase 7 é uma janela só, de madrugada. As fases 3, 4 e 5 são as menos
certas.

### 3.2 Os riscos

- **A separação dos dados:** com saúde e as outras áreas no mesmo banco, um erro de RLS ou uma consulta sem marca
  mistura dados, e o dado de saúde é sensível (LGPD, art. 11). O RLS do Postgres não vale para o dono da tabela sem
  `FORCE ROW LEVEL SECURITY`, e o n8n reaproveita as conexões (uma marca deixada na conexão vale para a próxima
  consulta). Mitigação: as quatro condições da seção 2.3, item 3, sem as quais nada vai para produção, e o revisor Opus
  em todo PR de banco do motor.
- **A virada da RXSync:** agora move o dado das clínicas para outro banco (o maior risco). Mitigação: a fase 6 prova a
  igualdade antes; a virada é de madrugada, com o snapshot do dia, a contagem das linhas antes e depois, a RXSync antiga
  de pé (voltar é reapontar os endereços do servidor) e a conferência das conversas do dia seguinte.
- **O WhatsApp das clínicas:** a sessão de cada número mora na Evolution da RXSync. Se ela não passar para a Evolution
  do motor, cada clínica lê o QR de novo, com aviso antes. A conferir na fase 7.
- **O site da RXSync e o Google:** o maior ativo. Mitigação: nenhuma página pública, endereço, conteúdo ou guia muda;
  só os endereços do servidor que o site chama, por trás; o painel (`/painel/`) e a Central (`/central/`, até a Central
  única) são remontados nos mesmos endereços. Endereço público que precisar mudar, só com 301 e o ok do Jean.
- **A fachada:** "ninguém sabe que o motor é o mesmo" depende de nenhum texto, e-mail, endereço visível ou mensagem
  citar outra marca ou o motor. Mitigação: o `verificar.mjs` do motor acusa nome de marca no código, e os testes de
  cada marca conferem o remetente e o rodapé. Os Termos e a Política nomeiam a mesma empresa (decisão do Jean).
- **Uma falha alcança todas as marcas:** o risco que o ADR 0011 evitava. Mitigação: a prova (fase 6) e a publicação
  pela Action, como hoje.
- **A memória da VPS:** um n8n, um Postgres e uma Evolution a mais enquanto o motor e a RXSync antiga rodam em
  paralelo. Medir antes da fase 2 (recurso compartilhado: pare e pergunte).
- **O motor andar atrás da RXSync:** a RXSync continua mudando enquanto o motor é construído (o cliente esperando vem
  antes, ADR 0018). Mitigação: nas fases 4 a 7, só correção e o que um cliente esperar na RXSync, e cada PR dela
  repassado ao motor.

### 3.3 As respostas do Jean (16/12/2026, 18h29 a 18h31)

- **Q1. O modelo:** uma instalação só, um sistema para todas as marcas (não duas). O caminho: clonar a RXSync para um
  repositório e um projeto novos, construir o motor, plugar a RXSync quando estiver pronto e apagar o projeto antigo.
- **Q2. As áreas:** várias áreas novas: salão de beleza, cabeleireiro, estética automotiva e outras. A ordem se decide
  quando a construção começar.
- **Q3. A marca e a empresa:** uma marca e um site por nicho, como especialista; ninguém de fora sabe que o motor é o
  mesmo; a RXSync é só saúde. Todas as marcas ficam na mesma empresa, com o mesmo CNPJ: muda só a fachada (nome, site,
  marca). Cada site tem os seus Termos e a sua Política, nomeando a mesma empresa como controladora; o Asaas é uma conta
  só, com a marca na descrição da cobrança (a confirmar na construção).
- **Q4. A migração:** em algum momento tudo migra para o motor; até lá, a RXSync segue em paralelo.
- **Q5. A Central única:** num subdomínio do `duartecavalheiro.com` (só .com), o nome exato definido na construção.
- **Q6. O `rxsync-sistema`:** apagado no fim, depois de migrar tudo; é a última coisa.
- **Q7. Quando começa:** sem data.
- **Q8. O critério de saúde:** como a sugestão, mas reinterpretado para uma instalação: decide as regras de cada marca
  (linguagem do conselho, LGPD do art. 11, documentos), não uma instalação separada.

### 3.4 Questões abertas para o Jean

Nenhuma: as oito e as duas que sobraram foram respondidas em 16/12/2026. O que fica para a construção (o nome do
subdomínio da Central, o jeito da marca na cobrança do Asaas, a ordem das áreas) se decide na fase em que aparece.

## 4. A pesquisa: como o mercado organiza

- **AWS (isolamento de clientes em SaaS):** os três modelos, silo, pool e bridge. O silo dá o isolamento mais forte e
  atende "modelos de conformidade exigentes", mas "mina as economias de escala" e pesa na operação; o pool é o mais
  eficiente, mas o isolamento é o mais difícil (só por política em tempo de execução, como o RLS do Postgres), "uma
  queda afeta todos" e espera-se resistência de conformidade; o bridge mistura os dois por camada, e "silo não é uma
  decisão de tudo ou nada". É a base da seção 2.
- **SimplyBook.me:** uma plataforma de agendamento para qualquer serviço (salão, saúde, consultoria), com programa
  white label: o parceiro põe domínio, logotipo e cores, e "do site de agendamento ao painel e aos e-mails, tudo leva o
  seu logotipo"; a plataforma cuida da hospedagem e das atualizações. **A área é configuração, não código:** a mesma
  plataforma se adapta pelos serviços, pelos profissionais e por "recursos opcionais" que se ligam (locais, limite por
  sala, formulários antes do agendamento) e pela troca das palavras ("renomeie a palavra Funcionário para Sala"). É o
  mesmo desenho deste estudo: o dicionário da marca e os recursos que a marca liga.
- **Cal.com (agendamento white label):** separa o white label de verdade (o logotipo, as cores e o domínio próprio, sem
  marca do fornecedor) da simples troca de cor, e descreve dois jeitos de entregar: a página de agendamento hospedada e
  a agenda embutida por API. Lista produtos que se especializam por área (SimplyBook.me para salões e estúdios, OnceHub
  para vendas, SuperSaaS para aulas e aluguel).
- **Mindbody e Booker:** a Mindbody (estúdios de fitness) comprou a Booker (salões e spas) em 2018 e somou cerca de 10
  mil salões e spas ao marketplace: duas marcas por área na mesma empresa, com a integração das tecnologias como risco
  declarado. Mostra que a marca por área existe no mercado, mesmo com um motor por trás.
- **O n8n por instalação:** a referência de mercado para produção é de 4 núcleos e 8 GB de RAM no mínimo (16 GB com
  muitos fluxos ao mesmo tempo), com o Postgres em disco NVMe. É o que torna o silo total caro numa VPS compartilhada,
  e o que pesa enquanto o motor e a RXSync antiga rodam em paralelo.
- **LGPD, art. 11:** dado de saúde é dado pessoal sensível, com regras próprias de tratamento. Com uma instalação só,
  é o motivo das quatro condições da separação (seção 2.3, item 3) e das regras mais rígidas das marcas de saúde.

### Fontes

- AWS, [SaaS Tenant Isolation Strategies](https://docs.aws.amazon.com/pdfs/whitepapers/latest/saas-tenant-isolation-strategies/saas-tenant-isolation-strategies.pdf)
  (whitepaper, agosto de 2020, marcado como referência histórica) e
  [Guidance for Multi-Tenant Architectures on AWS](https://docs.aws.amazon.com/solutions/multi-tenant-architectures-on-aws/).
- SimplyBook.me, [White Label Partner Program](https://simplybook.me/sv/white-label-partner-program) e
  [Tips for specific businesses](https://help.simplybook.me/wiki/Tips_for_specific_businesses).
- Cal.com, [White label scheduling software](https://cal.com/blog/white-label-scheduling-software) (artigo de
  fornecedor, que se põe em primeiro lugar).
- Mindbody, [Mindbody completes acquisition of Booker Software](https://www.mindbodyonline.com/company/press/mindbody-completes-acquisition-of-booker-software)
  (02/04/2018).
- Cherry Servers, [n8n Self-Hosting Requirements Guide (2026)](https://www.cherryservers.com/blog/n8n-self-hosting-requirements).
- [Lei 13.709/2018 (LGPD)](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm), art. 5º, II, e
  art. 11.
