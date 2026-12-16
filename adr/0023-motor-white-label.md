# ADR 0023 — O motor white label: um código, duas instalações (saúde e geral)

- **Status:** proposto (rascunho; espera o Jean responder as questões Q1 a Q8 da análise)
- **Data:** 2026-12-16 (horário de Brasília)

## Contexto

O Jean decidiu em 06/12/2026 (brainstorm, seção 3; `BACKLOG.md`, "Segunda etapa", item 1) que a RXSync vira um motor
neutro de agenda e atendimento por WhatsApp com IA, com uma marca por área (salão, estética automotiva e as que vierem),
uma Central única e a RXSync como mais uma marca. O caminho é copiar a RXSync, neutralizar a cópia, virar a RXSync para
ela e apagar a antiga, sem código velho; o site da RXSync fica intocado; cada área tem o seu site, Termos e Política; a
meta é uma área nova em um dia. Isso mexe no ADR 0011 (nenhum serviço dividido entre projetos).

A análise de viabilidade e tamanho
([`orquestrador/pesquisas/motor-white-label.md`](../orquestrador/pesquisas/motor-white-label.md)) mostrou:

1. o que é de saúde é quase todo **texto**, não estrutura: os prompts das IAs (workflows 10, 13 e 06), o painel, os
   e-mails, a lista de palavras do CFM e os testes; as tabelas servem a qualquer área com profissional e serviço;
2. a RXSync **já tem a semente** da configuração: a tabela `nichos` (o termo do serviço, do profissional, o papel da
   IA) e o dicionário de nomes do painel;
3. dado de saúde é dado sensível (LGPD, art. 11) e não deve dividir banco nem n8n com uma área comum;
4. um n8n por área (silo total) não cabe numa VPS compartilhada a partir de umas três áreas, e multiplica a
   manutenção; tudo junto (pool) põe saúde ao lado do salão e obriga a mover o dado das clínicas na virada.

## Decisão (proposta)

1. **Um código só, o motor**, num repositório próprio, cópia neutralizada do `rxsync-sistema`. Nenhum texto de área no
   código: o vocabulário, os prompts, as palavras proibidas, os preços e os planos e os recursos que a área liga vêm da
   configuração da marca (a tabela `marcas`, que nasce da `nichos`). Os nomes internos (`rxsync`, `rx_*`, `medicos`,
   `pacientes`) podem ficar.
2. **Duas instalações do mesmo código** (o modelo "bridge"), cada uma no seu projeto do Dokploy, com o seu n8n, banco e
   Evolution (ADR 0012 como está):
   - **saúde:** o projeto e o banco `rxsync` de hoje; a RXSync e, se vierem, outras áreas de saúde;
   - **geral:** um projeto novo; as outras áreas juntas, com a marca em cada linha e o RLS do Postgres nas tabelas de
     cliente final, com `FORCE ROW LEVEL SECURITY` (o usuário do n8n é o dono das tabelas) e a marca posta em cada
     consulta (`SET LOCAL`), porque o n8n reaproveita as conexões.
3. **Saúde nunca divide instalação com o que não é saúde.** Vai para a de saúde toda área em que o cliente final pode
   contar ou mandar algo sobre a própria saúde ou o corpo (inclusive documentos e fotos) ou que tem conselho
   profissional de saúde; na dúvida, saúde (questão Q8). A lista das áreas, com o motivo, fica neste ADR.
4. **A virada da RXSync não move dado nem muda o site:** o banco `rxsync` recebe os SQL do motor, o n8n dela recebe os
   workflows do motor com os mesmos endereços de webhook, e nenhuma página pública, endereço, conteúdo ou guia muda. O
   painel é remontado no mesmo endereço (mudam no `rxsync` os scripts que o montam e conferem). Onde fica a Central é a
   questão Q5. Endereço público que precisar mudar, só com 301 e o ok do Jean.
5. **A Central única** é uma página que fala com cada instalação separadamente, com a entrada de cada uma (ADR 0022);
   nenhuma instalação chama a outra.
6. **Emenda ao ADR 0011:** as áreas da instalação geral dividem um projeto do Dokploy, porque são marcas do mesmo
   motor, não negócios independentes. Fora isso, o 0011 vale como está.

## Consequências

- + Área nova em um dia na instalação geral: uma linha de configuração, o site do modelo e a instância da Evolution.
- + Uma correção vale para todas as marcas; o dado de saúde fica onde está, separado.
- + A virada da RXSync é reversível: voltar é republicar os workflows antigos.
- − Duas instalações para manter: a publicação e a cópia diária passam a cobrir as duas.
- − Na geral, uma falha alcança todas as áreas dela (o risco que o 0011 evitava), e a separação por linha depende do
  RLS e dos testes.
- − O tamanho: cerca de 38 a 54 sessões de 1 hora em 10 fases (32 a 45 até a virada da RXSync), com a RXSync sem
  mudança grande durante as fases 4 a 7 (questão Q4).
- Pendente: as questões Q1 a Q8 da análise (o modelo, a primeira área, a empresa de cada área, o congelamento, onde
  mora a Central única, o destino do `rxsync-sistema`, quando começa e o critério de qual instalação recebe cada área). O ADR só passa a "aceito" com as respostas.
