# Próximos prompts: o que entra na próxima mensagem a cada sessão

O orquestrador junta isto ao próximo prompt de cada sessão e tira daqui quando mandar.

## A ordem até 100% (decisão do Jean, 11/12/2026, 11h05)

A Maria e a RXSync vão a 100%, pelo ciclo do ADR 0019; o Toada fica pausado; depois das duas, a AVX.

- **Maria**, depois da limpeza em andamento: (1) o envio do que ela fez com cada lead à Central pelo contrato do
  rxsync-sistema#447 (`POST /webhook/maria/lead`, `lead.atualizado`), nascendo desligado, mais o lembrete de indicação no
  retorno do 30º dia e o bloco v15; (2) os ajustes do teste de aceite. (3) Tirar o valor `ok_do_jean` da lista de comandos de `ml.ordens_pendentes`,
  apagando as ordens velhas com esse comando: ok do Jean de 11/12/2026, 13h11; precisa do snapshot do dia do Merge. Ligar o painel, o chat do site, o acompanhamento
  das clínicas e a ficha da AVX é comando com o "pode" do Jean, não programador.
- **RXSync**, depois dos Termos v16, do #447 e do rxsync#226: (1) a Política nova (o andamento do contato com a
  assistente e os 90 dias), antes do SQL que liga a entrada; (2) o Chatwoot fora do site e o chat da Maria (#394 e
  rxsync#200); (3) apagar os dados de teste, com o ok do Jean e o snapshot do dia; (4) o Asaas (#323), quando o token
  existir; o #429 entra com o sim da Larissa. (5) O botão para tirar uma clínica do programa de indicação, na Central
  (ok do Jean, 11/12, 14h45): entra no #450, que segue em rascunho até o Asaas.

## A segunda etapa, decidida pelo Jean (11/12/2026, 15h47; o Toada fica fora de tudo, pausado)

- **Sem data, só no brainstorm:** o motor white label (seção 3) e a árvore global (5.2).
- **Agora, na fila da RXSync:** todo cadastro é um lead (5.1), só na RXSync (a AVX não tem cadastro).
- **Fila, só RXSync (e a Maria onde couber):** a entrada padrão, só a Central e o painel da RXSync (5); a API da
  RXSync para a Maria (6.1); a credencial com id e a lista (7.1); os conferidores que comparam conteúdo (7.2); os
  e-mails no mesmo molde (7.5); o aceite e a exclusão de conta no mesmo desenho (7.8); o painel de custo de IA na
  Central da RXSync (7.9); a conferência do n8n e a cópia diária iguais na Maria e na RXSync (7.10); os repositórios
  abertos (7.2: licença, SECURITY.md, README, proteção da main, Dependabot, varredura do histórico).
- **Upgrades da RXSync (7.3):** as imagens na página inicial e o painel como software, sem mudança drástica e sempre
  preservando o SEO e o GEO; o MCP do Dokploy só de leitura.
- **Saíram:** os Termos e a Política com envio automático (o Jean manda o aviso ele mesmo); o modelo de site (7.7: o
  site não muda); as telas comuns de várias Centrais (7.6: só existe a Central da RXSync).
- **Também entram (Jean, 11/12, 15h49):** a Maria só conversa, sem comando exato (6.2); a consulta livre só de
  leitura aos dados dela (6.2); a API da RXSync para a Maria (6.1, só a RXSync); os alarmes iguais na Maria e na
  RXSync (7.4); o painel da clínica mostra quando a assistente está pausada numa conversa (7.3; só no painel, nunca na
  conversa). Saiu: o pedido de código da Maria entrar sozinho na fila (já existe: ela comenta numa Issue).
- **Ordem:** começam já, um programador por repositório, na ordem da fila, conforme cada um fica livre; sem data.

## Todas as sessões

- O bloco do CLAUDE.md v15 (ADR 0019, 11/12): no próximo programador de cada repositório, trocar o bloco do topo do
  CLAUDE.md pelo de `templates/CLAUDE.md` (a variante pública no `rxsync` e no `avxautomacao`). O Toada só quando voltar.


- O ADR 0017 (tokens sem desperdício, 05/12): uma linha no próximo prompt de cada sessão.

- Desde 05/12/2026, 16h20, TODOS os repositórios estão públicos, e ficam assim para sempre (decisão do Jean de
  11/12/2026), como projetos abertos. Regra mais forte: nunca dado de cliente, telefone, e-mail, CPF,
  senha, token ou endereço que não seja público em commit, PR, Issue ou documento; exemplos sempre inventados. Os
  CLAUDE.md e os documentos que ainda dizem "privado" são corrigidos: o saas-standards neste PR; o toada-sistema
  e o toada quando o Toada voltar (o Jean não quer nada do Toada por enquanto, 11/12); o rxsync-sistema, o rxsync e o marialuisa-sistema numa linha do próximo
  prompt de cada sessão.

- A regra do ADR 0016, item 12 (conferir antes de empurrar), no fim de cada prompt.
- O item 14 do ADR 0016 (05/12, 16h34): enquanto públicos, uso normal das Actions; o rascunho na pilha e os testes só
  no topo ficam opcionais (os testes podem voltar a rodar em todo PR); o item 12 continua. Vai uma vez para cada sessão.

## Maria

- Enviado 06/12, 11h25: #159 entrou; o "só testar" no 79 e no 80 (PR travado), a abertura sem "Boa tarde" fixo, o passo a passo final curto. Segunda 07/12, 17h: a primeira vez da empresa, com o Jean (agenda e #2).

## RXSync

- Enviado 06/12, 12h50: #389, #390, #194 e #195 entraram; Q-CP3-10 = Termos v12 em cima do #196, entram juntos, aviso de 30 dias às clínicas com conta; depois as linhas do plano da Maria do lado do RXSync, a faxina do chat antigo do Chatwoot no site (o Chatwoot das clínicas fica) e o fechamento. O Jean lê os Termos v12.

- **Enviado 10/12, 09h35** (junto com a origem pelo domínio, sim do Jean): a assistente que ajuda (a de gestão, no painel, e a IA da Central) mais fácil de
  achar, e liberada em todos os planos, inclusive no teste de 7 dias. Texto do prompt:

  > Do orquestrador: decisão do Jean (10/12). (1) O ícone de conversa no alto do painel e da Central é discreto demais:
  > um botão flutuante (balão) no canto inferior, que abre a conversa, com uma apresentação curta na primeira vez
  > (o que ela faz, os exemplos, como desfazer), que a pessoa pode pular e rever depois. Os exemplos vão do simples ao
  > mais complexo e mostram a ideia central: o que a pessoa teria de achar nos Ajustes, ela só pede. Os exemplos do
  > Jean (todos na lista do scripts/ajustes_assistente.json; confira cada um e ajuste a frase ao dicionário):
  > simples: "Não responda mais o número que termina em 4455, é do meu marido." (Números que ela não responde);
  > "Sábado agora é das 8h às 12h." (Horário de funcionamento); "A consulta particular passou para R$ 280."
  > (Preços); "Liga a pesquisa de satisfação depois das consultas." médios: "Fecha a agenda no dia 24 e no 31 à
  > tarde." (Feriados); "Quero os lembretes 1 dia antes e 2 horas antes." (Lembretes de consulta); "Deixa 15 minutos
  > entre as consultas e só marca com 4 horas de antecedência." (Regras da agenda); "Coloca nas perguntas frequentes
  > que aceitamos Pix e cartão em até 3 vezes." complexos: "A Dra. Ana agora atende terça e quinta, das 14h às 18h,
  > só retorno de 30 minutos." (Médicos e tipos); "Antes de marcar a primeira consulta, pergunta se tem convênio e o
  > motivo da consulta." (Perguntas antes de agendar); "Se alguém falar em sangramento ou dor forte, chama a equipe na
  > hora." (Urgência e equipe); "Convida para voltar quem não aparece há 6 meses, no máximo 10 por dia." (Convidar
  > quem sumiu). Mostre só os exemplos do que o plano da clínica tem (rx_recursos: médicos, perguntas antes de
  > agendar e relacionamento dependem do plano), e diga em cada exemplo que ela mostra a mudança e só grava com o
  > "sim" da pessoa, com "Desfazer". O que não está na lista (o link de pagamento, o telefone de urgência, a equipe,
  > o plano) não entra nos exemplos. (2) A assistente de
  > gestão liberada em todos os planos, inclusive no teste de 7 dias: pela rx_recursos (nunca o nome do plano num
  > workflow, DEC-063/102), com SQL novo, DEC, Termos/Política se o texto citar o plano, o catálogo
  > (docs/mapa/funcionalidades.md) e os preços/página de planos do site se mencionarem o recurso. Siga o método
  > (docs/front/metodo.md): primeiro o fluxo (quem, o quê, em que ordem, quantos toques), depois o encaixe (árvore,
  > moldes, nomes do dicionário, caminhos válidos) e só então o visual Âncora; pesquisa dos padrões de mercado (botão
  > flutuante de chat, apresentação de primeira vez de 3 a 5 passos que se pode pular) e prancheta em HTML antes do
  > código (ADR 0004); 390, 820 e 1024 px; o balão não pode cobrir a ação principal da tela nem as ações rápidas; alvos
  > de 44 px; animação até 250 ms. Par de PRs (rxsync-sistema e rxsync), com a ordem do Merge. Abra e pare.

- **Na fila (10/12, 12h20), no próximo prompt da sessão da RXSync:** a importação da agenda aceita o `.ics` do Google
  Agenda (e do Outlook e do iPhone), padrão para todas as clínicas, no molde da DEC-093 (lido no aparelho, prévia, sem
  duplicar, desfazer em 7 dias; sem telefone entra sem lembrete e a prévia diz isso); nenhuma integração com o Google
  Agenda (decisão do Jean). Pelo método: fluxo, encaixe na tela de importação, código. No mesmo par, o
  `maria/conhecimento.md` ganha a novidade. É para hoje, antes da mensagem da Maria à Larissa.

- **Na fila (10/12, 13h40), no próximo prompt da sessão da RXSync:** a revisão independente do #429 (comentário
  7566952931): o bloqueio (o `docs/decisoes-indice.md` sem a DEC-323; e a descrição) e as sugestões 3 a 6 (o cenário do
  25 que não prova o aviso à clínica de depois, os dois casos que faltam no teste, a proteção contra rodar de novo e o
  texto da descrição). Decisão do Jean (10/12): durante o teste, a Larissa recebe o resumo do teste uma vez por semana,
  não todo dia; fazer do jeito padrão (um ajuste da clínica ou da Central, a frequência do resumo do teste, com o
  diário como padrão para as outras), nunca o código de uma clínica no workflow. O #429 entra até 24/12.

## AVX

- Só o site (DEC-221; o `avxautomacao-sistema` já foi apagado). O produto, o projeto `avx` do Dokploy, a Evolution, o
  Headscale e o broker saíram: nada disso volta à fila.
- **14/12 (DEC-231 a 233):** o site novo vira código, já com `/instaladores/` e `/instaladores/camera-retratil/`
  (o AVX-CamLift), pela prancheta aprovada; nada de código antes.
- No mesmo prompt de 14/12: o `CLAUDE.md` com o bloco v14 (sem "repositório privado do sistema": ele não existe mais,
  DEC-229) e o "nome de repositório privado" da regra da `maria/` trocado por "nome de repositório de sistema".

## Toada

- Enviado 06/12, 10h: o resumo do e-mail com chave secreta, a Política (pedido de acesso e tempo de uso), a Q-210 (sem domínio por enquanto), os PRs 15 e 16. Esperando o Jean: o protótipo do site e as Q-207 a Q-214 (exceto a 210).

## Segunda etapa (não é prompt agora)

- O motor white label: ver a seção "Segunda etapa" do BACKLOG.md. Começa só depois de fechar as quatro; revisão em 14/12/2026.

## RXSync, para o próximo prompt (anotado em 10/12, 15h46)
- **Todas as clínicas no Claude agora (decisão do Jean, 15h45, ciente do risco):** tirar a `rx_ia_claude_termos_ok` do caminho da `rx_ia_escolher` (SQL novo); a `ia_claude_todas` ligada (o Jean ligou às 15h44) basta; a OpenAI só de reserva; DEC nova com a decisão e o risco; a Política em vigor cita a Anthropic (ajustar se não citar, sem aviso extra); testes; revisor Opus.
- **A Regina (CLI-904):** o WhatsApp desconectou às 14h20 ("desconectado pelo WhatsApp"); conferir se as mensagens do intervalo foram respondidas depois da reconexão.
- **A clínica de teste do zero (decisão do Jean, 10/12, 15h55):** a RX-TESTE-INTERNA tem no cadastro um Gmail desconhecido, vindo do `sql/005` (16/10, cópia antiga do n8n), e nenhum dono no painel (0 usuários, 0 entradas). Fazer: (1) o inventário de tudo o que é de teste no banco de produção (clínica interna, contas de teste, leads de teste, conversas, consultas, uso), só a lista, antes de apagar; (2) um PR que apaga tudo isso (apaga dado em produção: precisa do ok do Jean e do snapshot da Hostinger do dia antes do Merge); (3) a clínica de teste nova, zerada, com o e-mail e o dono `jean@rxsync.com.br`; (4) a varredura do repositório atrás de lixo igual (e-mails, nomes e dados de exemplo que não são de ninguém conhecido, sobras do começo), com a lista no PR e a limpeza.

## Maria, para 14/12 (decisão do Jean, 10/12, 17h07)
- **Lead novo contatado na hora, sozinho:** o lead do chat do site de 10/12 às 16h38 (final 0392) gerou três avisos "lead_novo" e nenhuma conversa; a Larissa e a Nayana ficaram paradas esperando a pergunta "horario_do_lead". Itens: (1) lead novo de todos os negócios abre a conversa na hora, um aviso só; (2) nenhuma pergunta ao Jean trava o contato quando há padrão; (3) todo lead que chega dos sites (chat, formulário, criar conta, mini teste) entra no CRM da Maria na hora, como lead quente, com o número guardado no banco dela, para ela poder chamar sem o Jean digitar o número (hoje a Lívia e a Thaísa não estavam no CRM); (4) a lista dos outros lugares em que a Maria espera o Jean sem precisar. Testes, revisor Opus, bloco v12. O texto do prompt está na conversa do orquestrador de 10/12, 17h07.
- **As falhas da Maria vistas em 10/12 (juntar no prompt de 14/12):** (a) o lead do site gera aviso, mas não abre conversa nem entra no CRM; (b) o aviso "lead_novo" se repete a cada 10 minutos; (c) a pergunta "horario_do_lead" travou a Larissa e a Nayana; (d) a Maria não vê o número de quem chega pelo site e pede ao Jean para digitar; (e) uma missão pausada (a retomada da Larissa) não aceita regras novas e precisa ser encerrada e aberta de novo; (f) a Maria pede aprovação de cada primeira mensagem numa ordem direta do Jean; (g) "o aviso de resposta não sai sozinho, então eu vou olhando as conversas daqui" (o aviso de resposta do contato ao Jean deveria sair sozinho).
  (h) o aviso de IA da RXSync (`rxsync.aviso_ia`, DEC-306) colocou "assistente virtual" na primeira mensagem sem o orquestrador lembrar o Jean; decidir com o Jean se fica ligado; (i) a Maria disse "vou confirmar com a equipe" sobre lembretes e confirmação, que estão no conhecimento dela (sql/conhecimento: marca, remarca, lembrete com confirmação); (j) ignorou a pergunta direta da lead ("consegue mandar lembretes, confirmar, desmarcar?") e fez outra pergunta no lugar; (k) não disse com clareza o que a RXSync não faz (estoque de medicação); (l) a trava no_crm_recente (DEC-181) barrou a volta da Larissa: falta o caminho "retomar cliente" pedido pelo Jean. **Teste de aceite do conserto:** um lead chega pelo site e sai com o link do teste grátis, numa conversa boa, sem nenhuma mensagem do Jean no meio; só está pronto quando isso passar de ponta a ponta. Revisar as conversas de 10/12 (Lívia, Thaísa, Larissa, madeireiras) com os prints do Jean antes do prompt.
  (m) **Decisão do Jean (10/12, 17h26): o aviso de IA sai inteiro.** Arrancar o `<marca>.aviso_ia` (DEC-306 e DEC-314: o balão "assistente virtual" na primeira mensagem, a medição `ml.medir_aviso_ia`/`ml.comparar_aviso_ia`, o comando 81 para ele, os textos dos manuais e do Projeto), com DEC nova que substitui a DEC-306. Fica o limite fixo: perguntada a sério, ela nunca nega ser IA (DEC-033).
  (n) os balões saem com 1 a 2 minutos entre eles, e o contato fica esperando. **Regra do Jean (10/12, 17h47):** resposta imediata; entre um balão e outro, só o tempo proporcional de digitar aquela linha (uma linha curta, poucos segundos), nunca minutos; (o) a fila de balões de um recado continua saindo depois que o contato responde, sem ler a resposta (a Lívia respondeu "Consultorio.me" e a fila seguiu); (p) a Maria não respondeu sozinha a resposta da lead, esperou ordem.
  (q) **As travas sem saída para o Jean:** a no_crm_recente barrou a volta da Larissa por 24 horas, sem caminho pelo Projeto. Revisar todas as travas que impedem a Maria de falar com alguém: cada uma precisa de uma saída quando o Jean pede (registrada, com o motivo), menos as que protegem o terceiro de verdade (opt-out, bloqueado, nao_responder). Também: não existe comando para trocar o briefing de uma missão em andamento.
  (r) a marca "precisa do Jean" não sai quando o Jean já respondeu pela Maria (recado ou ordem): a conversa fica presa e a Maria do WhatsApp não responde mais; tem de sair sozinha; (s2) não existe comando para tirar a marca "precisa do Jean" do estado da conversa (o liberar exige uma escalada aberta, e a da Lívia não tinha); (s3) a primeira resposta depois de um recado do Jean fica retida para ele aprovar, mesmo quando a resposta está no conhecimento da Maria; e a aprovação pede "aprovo o lote N", número que o Jean não conhece: tem de bastar um "pode" na própria mensagem; (s4) "soltar a conversa" pelo comando de pausa pausou a missão inteira da Lívia (17h33), e o lote aprovado ficou parado sem aviso; soltar e pausar precisam ser comandos diferentes e claros; (s5) uma segunda resposta (lote 45) foi gerada para a mesma pergunta enquanto a primeira esperava aprovação; (s) a Maria do Projeto não sabe quando o contato responde e cria conferências agendadas como remendo; o aviso de resposta ao Jean tem de vir do servidor.

## RXSync, PRIMEIRO no próximo prompt (decisão do Jean, 10/12, 18h35; cliente perdido por isso)
- **O WhatsApp conectado é a assistente funcionando.** Conectou: a assistente responde, sem outro botão (go-live, "Retomar a assistente", ativar em configuração). Desconectou: para. Conectou de novo: volta sozinha. Tirar todo passo extra entre conectar e funcionar, para todas as clínicas; o painel só diz "Conectado, a assistente está respondendo" ou "Desconectado, a assistente parou". Provável causa de a Dermatovet (CLI-914) não ter respondido pacientes na terça (08/12): conferir no banco e no registro. Este item passa à frente da varredura de sobras.

### Maria: do revisor do #200 (10/12, sem bloqueio, para a fila)
- Intervalo 0 na prospecção: com o 22 de 20 em 20 s, sai até 3 a frio por minuto. O Projeto não aceita 0, ou a `ml.validar_ritmo` exige no mínimo 1 minuto.
- A janela de quem está saindo na `ml.ritmo_segura`: de 2 para 5 minutos.
- Áudio longo seguido de texto: a resposta ao texto pode sair antes de o áudio transcrito entrar no banco.

### Maria: do revisor do #201 (10/12, sem bloqueio, para o PR 2 do conserto)
- O escopo do desconto: "50% off no setup" do Jean autoriza "desconto de 50%" em qualquer coisa.
- A negação no preço: um valor no objetivo ou no "pode dizer" vale como preço mesmo numa frase com negação ("nunca por R$ 199").
- O texto do "roteiro testado das retomadas" só existe no banco: comparar com o da missão de retomada (missões 22 e 23 já sem "confirmar com a equipe", conferido após o Merge).

### Decisões do Jean (10/12, 19h34)
- Sai da lista do dia 14 a revisão "Maria autônoma" (o conserto em curso já cobre).
- A conversa da Maria fica só no Opus por enquanto (verba de US$ 200; o gasto de 10/12 ficou abaixo de US$ 5). Sai a comparação Opus x Sonnet.
- Cadastro do site que parou: a Maria chama poucas horas depois (não 24 h), porque no dia seguinte a pessoa já pode ter fechado com outro.
- RXSync: a agenda de papel pela foto vira recurso dentro do painel da clínica (tirar a foto e converter na importação). Fila da RXSync.
- Maria em sessões paralelas (10/12): sessão 1 = conserto (PRs 2 e 3), sql 134–139 e DEC 346–349; sessão 2 = a entrada dos leads, sql 140–144 e DEC 350–354; sessão 3 = mesma pessoa com outro número, os pontos do #200, o Opus, sql 145–149 e DEC 355–359.
- #207 (revisor): falta no testes/banco/150 o caso da pergunta repetida com resposta; da relação que sai se perdem campos próprios (contato da conversa, retornos, próximo passo).
- #204 (revisor): o soltar responde ok para quem já saiu; o cabeçalho do 'Montar o aviso' do 30 ainda diz que nunca leva texto de conversa.

### Maria, decisões do Jean (11/12, 00h54), para o próximo prompt da sessão principal
- Robô seguido: fica como está, para na segunda mensagem automática seguida (DEC-373 confirmada).
- Gênero nos avisos: usar o artigo pelo nome ("aquela da semana passada"), substituindo em parte a DEC-316 nos avisos ao Jean; nome ambíguo continua neutro.
- As colunas mensagens.aviso_ia e aviso_ia_antigo: apagar (ok do Jean dado; PR que apaga dado, com o snapshot do dia antes do Merge).

### Maria, para 14/12 (o que sobrou de 10/12)
- Teste de aceite com lead real do site até o link do teste grátis, sem o Jean.
- A publicação no n8n da Maria esgota o tempo na primeira tentativa (ConnectTimeout no publicar_n8n.mjs); achar a causa.
- O gasto do Opus na conversa contra o teto (DEC-358).
- Pendências dos revisores: a empresa no aviso se a relação da AVX sumir (precisa de plano de banco); o retorno que não volta no número sem ficha; a ficha juntada sem a data do robô; o "parar retornos" reconhecido pelo texto exato; o "não é comigo" sem o número de quem decide; o "esquecer" ainda encerra a permanente vazia (reabre sozinha).

### Maria, as decisões do Jean sobre o futuro (11/12, 08h42)
- Ficam: 1 teste de aceite; 2 a 8 ajustes dos revisores; 13 a Central sabe o que a Maria fez com cada lead; 9 o manual de operar a empresa de agentes (o orquestrador escreve); 26 novo: o cliente da AVX ou da RXSync marca reunião vendo os horários livres do Jean.
- Saem: 15 e 16 os resumos do dia e da semana (nada de mensagem automática; os números ficam no painel); 19 a troca do número (o Jean avisa se bloquear); 23 orçamento a fornecedores da AVX; 25 contas e compras; 29 vender agentes; 30 touch points como ecossistema; 31 estudo do agente da Meta; 11 e 12 já feitos.
- 10: a missão 6 foi teste: encerrar. Na prospecção nova, quem já recebeu mensagem a frio não recebe de novo (controle no CRM dela).
- 17 e 24 juntos: a Maria só comenta (Issue com o que ela notou); nada entra sozinho no código; o orquestrador lê e põe no próximo prompt do Claude Code. Sai a rodada diária automática de PR.
- 18: ligar o painel de TV.
- 20: ligar o chat do site da RXSync (rxsync.chat); quem responder segue pelo roteiro, levando em conta tudo o que já foi conversado.
- 21: ligar todo o acompanhamento das clínicas (onboarding, teste acabando, WhatsApp caiu, check-in, retenção, cobrança).
- 22: ligar a ficha da AVX, mas sem reunião logo de cara: primeiro escutar, conversar, mostrar conhecimento; a reunião vem quando fizer sentido.
- 27: a Maria escolhe o nicho e a cidade na empresa de agentes: fica.
- 14: dúvida do Jean sobre o papel da Maria na indicação (em aberto).
- 14 (resposta do Jean, 11/12, 08h52): a Maria só lembra a clínica cliente, na conversa do 30º dia, que ela tem o link de indicação e o ganho (1 mês grátis para quem indica, 15% para a indicada). Nada para a indicada; o resto é do painel da RXSync. Liga junto com a indicação (14/12).
- Plano do #218 aprovado pelo Jean (11/12, 09h30): guardar o negócio que ligou a empresa à pessoa (a coluna, com o antigo vazio; quem veio dos dois negócios vê em cada aviso só a empresa daquele negócio). Vai para a sessão principal da Maria depois que o PR da sessão nova 2 (prospecção e ficha da AVX) entrar; a nova 2 é encerrada.
