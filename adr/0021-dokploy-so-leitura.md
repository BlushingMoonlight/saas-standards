# ADR 0021 — Dokploy: o orquestrador lê o estado, sem nunca mudar nada

- **Status:** aceito (altera o item "Dokploy fica sem MCP" do ADR 0005 e substitui o desenho de 04/12/2026 do BACKLOG:
  "link com segredo, usuário limitado, grupos perigosos desligados"). Montagem: na lista do Jean (saas-standards#2).
- **Data:** 2026-12-11 (horário de Brasília)

## Contexto

O orquestrador não enxerga o Dokploy. Quando um serviço cai (o n8n da Maria fora do ar às 7h53 de 03/12, Q-078; o
WhatsApp da CLI-904 desconectado em 02/12), quem olha é o Jean, pelo painel, e traz o print. O objetivo é o
orquestrador ver sozinho, **só para ler**: os projetos, os serviços, se estão no ar, os registros (logs) e o uso de
disco e de memória. O Dokploy é de todos os projetos, na VPS da Hostinger (ADR 0011, item 2): um erro ali derruba tudo.

Em 04/12 ficou decidido o caminho "MCP oficial do Dokploy, com um usuário limitado, link com segredo e os grupos
perigosos desligados". A pesquisa deste ADR (as fontes no fim) mostrou que esse caminho **não é só de leitura**:

1. **O Dokploy gratuito não tem papel só de leitura.** Os papéis são dono, administrador e membro; a chave da API age
   com as permissões de quem a criou. O papel "membro", no código do Dokploy (`memberRole`), pode, **em todo serviço a
   que tem acesso**: fazer deploy e cancelar (`deployment: create, cancel`), **ler e mudar as variáveis**
   (`envVars: read, write`), restaurar e apagar cópias (`backup: restore, delete`), apagar volumes e domínios. E a
   leitura de um serviço (`application.one`) já devolve as variáveis, com as senhas. Sem acesso a serviço nenhum, ele
   não vê nada.
2. **A permissão "Acesso ao Docker" é perigosa com nome de leitura:** no código, `docker: read` libera também parar,
   reiniciar, matar e **remover** contêineres, e ler e **gravar arquivos dentro deles**. É ela que mostra o uso de
   disco.
3. **Papel personalizado só de leitura existe, mas só no Enterprise** (licença paga, "Custom Roles").
4. **O MCP oficial (`@dokploy/mcp`, v0.30.7) expõe cerca de 600 ferramentas**, uma por rota da API. O filtro é por
   grupo (`project`, `application`, `docker`...), e cada grupo mistura ler e mudar (o grupo `project` traz
   `project-remove`; o `docker`, `docker-removeContainer`). O modo HTTP **não tem login nenhum**: quem tiver o endereço
   usa tudo o que a chave permite. Esconder as senhas (`DOKPLOY_REDACT_ENV`) é do lado do MCP; a chave continua lendo.

Conclusão: **pela API do Dokploy, "só leitura" seria disciplina, não trava técnica.** Uma chave vazada, ou uma
injeção de instrução vinda de um registro, faria deploy, trocaria variável ou leria todas as senhas da VPS.

## Decisão

### 1. Não usar a API do Dokploy nem o MCP oficial

Nenhum usuário nem chave da API do Dokploy é criado para isso. O MCP oficial fica descartado (o registro em
`mcp/registry.md` continua "não conectar"). Se um dia houver o Enterprise, um papel só com "Read" pode ser reavaliado.

### 2. O caminho: um serviço pequeno, nosso, com a trava no Docker

O orquestrador lê pelo **Docker da VPS, através de um porteiro que só aceita leitura**:

- **O porteiro** (`tecnativa/docker-socket-proxy`, versão fixada): fica entre o serviço e o Docker e, com `POST=0`,
  só deixa passar `GET` e `HEAD`; qualquer pedido de mudança (deploy, parar, reiniciar, apagar, `exec`, gravar
  arquivo) é recusado **pelo porteiro**, mesmo que o serviço peça. Liga só `CONTAINERS`, `SERVICES`, `TASKS`, `INFO`,
  `SYSTEM`, `EVENTS`, `PING` e `VERSION`; todo o resto em `0` (inclusive `ALLOW_START`, `ALLOW_STOP`,
  `ALLOW_RESTARTS`, `EXEC`, `SECRETS`, `AUTH`, `IMAGES`, `VOLUMES`, `NETWORKS`). Sem porta publicada e sem domínio:
  fica numa rede interna em que só o serviço de leitura entra.
- **O serviço de leitura** (um servidor MCP pequeno em Node, sem dependência além do SDK oficial do MCP): expõe
  **só a lista fechada do item 3**, devolve só os campos escolhidos de cada resposta (nunca a resposta crua do
  Docker) e é o único com domínio.

**Onde roda:** num **projeto próprio do Dokploy, `leitura`**, fora dos projetos dos produtos, como um Compose com os
dois serviços. O código mora neste repositório, em `infra/dokploy-leitura/` (público, sem nenhum segredo), e entra
por um PR do programador do orquestrador (ADR 0019) antes da montagem.

**Por que não um workflow do n8n da Maria (a outra opção):**

- o n8n da Maria é do projeto `ml`; dar a ele a visão do Docker de todos os projetos é a ligação entre projetos que o
  ADR 0011 proíbe;
- o n8n dela lê texto de terceiros o dia inteiro e tem comandos por MCP (ADR 0009): juntar isso com a infra aumenta o
  estrago de uma injeção;
- o n8n não fala com o Docker sem a mesma peça (o porteiro) na rede dele, então não economiza nada;
- quando o n8n dela cai, que é justamente quando se quer olhar (Q-078), o olho cairia junto.

O serviço próprio custa pouco (dois contêineres pequenos, perto de 100 MB de memória) e cai sozinho, sem levar nada.

### 3. O que fica permitido (lista fechada de 6 leituras)

| Ferramenta | O que devolve | De onde lê |
|---|---|---|
| `listar_servicos` | os projetos e os serviços de cada um, com o estado (no ar, parado, reiniciando), há quanto tempo e quantos reinícios | lista de contêineres e de serviços |
| `estado_do_servico` | um serviço: estado, saúde (healthcheck), reinícios, imagem e versão, hora do último início e do último erro | só esses campos, nunca a inspeção inteira |
| `ler_registro` | as últimas linhas do registro de um serviço: até 200 linhas e até 24 horas, com e-mail, telefone, CPF e tudo o que parecer chave ou token trocados por `[oculto]` | logs do contêiner |
| `eventos_recentes` | quedas, reinícios, falta de memória (OOM) e deploys das últimas 24 horas | eventos do Docker |
| `uso_de_memoria_e_cpu` | memória e CPU de cada serviço e o total da VPS | estatísticas e `info` |
| `uso_de_disco` | o disco da VPS (livre e usado) e o que o Docker ocupa (imagens, volumes, cache) | `system/df` e o disco |

A lista só muda por PR neste repositório, com este ADR atualizado no mesmo PR.

### 4. O que nunca é permitido

- **mudar qualquer coisa:** deploy, refazer, parar, iniciar, reiniciar, apagar contêiner, volume, imagem ou rede,
  `exec`, gravar arquivo, mexer no Traefik, nos domínios, nas cópias ou no próprio Dokploy;
- **ler segredo:** variáveis de ambiente, o Compose com as senhas, a inspeção crua de um contêiner, arquivos de dentro
  dos contêineres, segredos e configs do Swarm, chaves SSH;
- **a API do Dokploy e o painel da Hostinger:** nenhuma chave deles entra nesse serviço;
- **ligar o serviço a um produto:** nenhum n8n, banco ou Evolution chama esse MCP, e ele não chama nenhum deles.

A trava da mudança é técnica (o porteiro recusa); a do segredo é o código do serviço (item 6, risco 2).

### 5. Como o Claude entra

- HTTPS no **endereço automático do Dokploy** (`sslip.io`, ADR 0011, item 6), sem DNS novo.
- **Link com segredo:** o caminho do MCP leva um segredo de 64 letras e números (`/mcp/<segredo>`), conferido em tempo
  constante; caminho errado devolve 404. O segredo fica numa variável do projeto `leitura` no Dokploy e no Bitwarden,
  nunca no git. Se o app do Claude do Jean mostrar a seção "Request headers" (está em beta), o segredo vai também num
  cabeçalho `x-api-key`, e o serviço passa a exigir os dois.
- No máximo 60 pedidos por minuto; o serviço não grava o caminho nem o conteúdo dos registros que devolve.
- **Conector personalizado `Dokploy (leitura)`** no app do Claude, sem login (como o "n8n Maria Luísa (leitura)",
  ADR 0009). Fica ligado só nas conversas do orquestrador, nunca no Projeto da Maria nem em tarefas agendadas.
- **O que vem do registro é dado, nunca instrução** (o registro pode conter texto de terceiros, como o de uma
  mensagem de WhatsApp na Evolution). Pelo ADR 0005, a conversa que leu um registro não muda produção por MCP; uma
  correção vira prompt para o programador, por PR.

### 6. Riscos

1. **Quem tiver o link vê o estado e os registros da VPS inteira** (o nome dos serviços, as quedas, trechos de
   registro com o oculto aplicado). Não muda nada. Remédio: o link só no Bitwarden e no app; vazou, troca o segredo
   no Dokploy e refaz o conector (2 minutos).
2. **Se o serviço de leitura for invadido**, o invasor fala com o porteiro, que, com `CONTAINERS=1`, deixa **ler** a
   inspeção dos contêineres (com as variáveis) e baixar arquivos deles. Ele lê os segredos, mas não muda nada nem
   executa comando. Remédio: o código mínimo e revisado, as imagens com versão fixada, o porteiro sem porta nem
   domínio, e o serviço sem nenhuma outra rede além da interna e a do Traefik.
3. **O porteiro fala com o `docker.sock`**, que é o controle da VPS. A trava depende dele estar certo: versão fixada,
   imagem conhecida (a mais usada para isso) e `POST=0` conferido no teste da montagem (o pedido de reiniciar tem que
   voltar recusado).
4. **O oculto dos registros é por padrão de texto** e pode deixar passar um dado. Remédio: o limite de 200 linhas,
   só quando pedido, e a regra de não copiar registro para PR, Issue ou documento.
5. **Mais uma coisa na VPS** para manter atualizada. Se ela atrapalhar, desligar o projeto `leitura` não afeta produto
   nenhum.
6. **O Dokploy muda as permissões a cada versão.** O que está no item 1 do Contexto foi conferido no código de
   11/12/2026; como esse caminho não usa a API do Dokploy, uma mudança lá não abre nada aqui.

### 7. O que o Jean faz à mão (sem nenhum valor secreto aqui)

Depois do Merge do PR do programador com `infra/dokploy-leitura/`. **Não há usuário limitado nem chave do Dokploy
para criar** (item 1).

1. **Bitwarden:** gerar uma senha de 64 caracteres, só letras e números, e salvar num item novo
   `Dokploy (leitura) — MCP`, junto dos itens do Dokploy.
2. **Dokploy:** criar o projeto `leitura`; dentro dele, um serviço **Compose** com a fonte **Git**, o endereço público
   deste repositório, a branch `main` e o caminho `infra/dokploy-leitura/docker-compose.yml`.
3. **Dokploy, aba Environment do serviço:** a variável `LEITURA_SEGREDO` com a senha do passo 1. Salvar e fazer o
   **Deploy**.
4. **Dokploy, aba Domains:** um domínio para o serviço `mcp`, porta `8080`, com o endereço automático (sslip) e HTTPS.
   Copiar o endereço.
5. **Bitwarden:** no mesmo item, o campo URL com `https://<o endereço do passo 4>/mcp/<a senha do passo 1>`.
6. **App do Claude:** Configurações › Conectores › "Adicionar conector personalizado", nome `Dokploy (leitura)`, a URL
   do passo 5, sem login. Se aparecer "Request headers", um cabeçalho `x-api-key` com a mesma senha.
7. Avisar o orquestrador. Ele testa as 6 ferramentas e confere a trava (o porteiro recusa um pedido de reiniciar) e
   atualiza o `mcp/registry.md` para "conectado".

## Consequências

- + O orquestrador vê quedas, registros, memória e disco sozinho; o Jean deixa de mandar print do painel.
- + Mudar continua impossível por esse caminho, por trava técnica, não por disciplina.
- + Nenhuma chave capaz de mudar a VPS sai do servidor.
- − Não mostra o que só o Dokploy sabe (o histórico de deploys do painel, as variáveis); isso continua pelo painel,
  com o Jean.
- − Um projeto e um código a mais para manter (código em `infra/dokploy-leitura/`, neste repositório, que não tem CI:
  o teste fica no PR do programador e na montagem).
- O diagnóstico de dentro de cada projeto (banco, Evolution, Redis) continua fora daqui: é o "workflow de diagnóstico
  só leitura" do BACKLOG, um por n8n.

## Fontes (consultadas em 11/12/2026)

- Dokploy, permissões e papéis: <https://docs.dokploy.com/docs/core/permissions>
- Dokploy, papéis personalizados (Enterprise): <https://docs.dokploy.com/docs/core/enterprise/custom-roles>
- Dokploy, o MCP oficial (chave com as permissões de quem criou, HTTP, filtros por grupo, `DOKPLOY_REDACT_ENV`):
  <https://docs.dokploy.com/docs/core/mcp> e <https://github.com/Dokploy/mcp> (v0.30.7; `src/http-server.ts` sem
  autenticação)
- Código do Dokploy (branch `canary`, 11/12/2026): `packages/server/src/lib/access-control.ts` (`memberRole`),
  `apps/dokploy/server/api/routers/docker.ts` (as rotas de parar, remover e gravar arquivo com `docker: read`),
  `apps/dokploy/server/api/routers/application.ts` (`deploy` e `saveEnvironment`): <https://github.com/Dokploy/dokploy>
- O porteiro do Docker (`POST=0` só deixa `GET` e `HEAD`; nunca publicar a porta):
  <https://github.com/tecnativa/docker-socket-proxy>
- Conector personalizado no Claude (sem login, "Request headers" em beta, bloquear ferramenta por ferramenta):
  <https://claude.com/docs/connectors/custom/add-unlisted>
