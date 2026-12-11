# ADR 0021 — Dokploy: sem MCP por enquanto; a leitura do banco é por projeto, pelo n8n

- **Status:** aceito (reconfirma o item "Dokploy fica sem MCP" do ADR 0005 e substitui o desenho de 04/12/2026 do
  BACKLOG: "link com segredo, usuário limitado, grupos perigosos desligados")
- **Data:** 2026-12-11 (horário de Brasília). Decisão do Jean com o orquestrador, às 20h26.

## Contexto

O orquestrador não enxerga o Dokploy. Quando um serviço cai (o n8n da Maria fora do ar às 7h53 de 03/12, Q-078; o
WhatsApp da CLI-904 desconectado em 02/12), quem olha é o Jean, pelo painel, e traz o print. Em 04/12 ficou decidido
montar um MCP do Dokploy só de leitura, com o MCP oficial, um usuário limitado, um link com segredo e os grupos
perigosos desligados. O Dokploy é de todos os projetos, na VPS da Hostinger (ADR 0011, item 2): um erro ali derruba
tudo.

A pesquisa deste ADR (as fontes no fim) mostrou que esse caminho **não é só de leitura**:

1. **O Dokploy gratuito não tem papel só de leitura.** Os papéis são dono, administrador e membro, e a chave da API age
   com as permissões de quem a criou. O papel "membro", no código do Dokploy (`memberRole`), pode, **em todo serviço a
   que tem acesso**: fazer deploy e cancelar (`deployment: create, cancel`), **ler e mudar as variáveis**
   (`envVars: read, write`), restaurar e apagar cópias (`backup: restore, delete`) e apagar volumes e domínios. A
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

Pela API do Dokploy, portanto, "só leitura" seria disciplina, não trava técnica: uma chave vazada, ou uma injeção de
instrução vinda de um registro, faria deploy, trocaria variável ou leria todas as senhas da VPS.

**A alternativa estudada e descartada:** um serviço pequeno e nosso, num projeto próprio do Dokploy, falando com o
Docker por um porteiro (`docker-socket-proxy` com `POST=0`, que só deixa passar `GET` e `HEAD`) e com uma lista
fechada de leituras (serviços, estado, registros, eventos, memória e disco). Mudar ficaria impossível por trava
técnica, mas **ler continuaria aberto para quem invadisse o serviço**: com `CONTAINERS=1`, o porteiro deixa ler a
inspeção de qualquer contêiner (com as variáveis) e baixar arquivos de dentro deles, ou seja, **os segredos de todos
os projetos**. O Jean não quer esse risco.

E o que o Jean queria de verdade era **consultar o banco sozinho**, sem o terminal do Postgres; o estado dos
contêineres era o meio, não o fim.

## Decisão

1. **O Dokploy continua sem MCP, por enquanto** (ADR 0005). Nada se monta: nem o MCP oficial, nem usuário ou chave da
   API do Dokploy, nem o serviço com o porteiro do Docker. A infra continua pelo painel, com o passo a passo do
   orquestrador, e quando ele precisar ver o estado ou um registro, pede ao Jean o print.
2. **A leitura do banco é por projeto, pelo n8n de cada um, no molde da Maria** (o workflow 18 dela, ADR 0009, item 3):
   - um **usuário do Postgres só de leitura** no banco do projeto (como o `ml_leitura`), que só roda funções de
     leitura escolhidas, sem ler tabela direto e sem gravar nada;
   - um **workflow com o gatilho "MCP Server Trigger"** no n8n do projeto, num **conector próprio** `n8n {Projeto}
     (leitura)`, com uma lista fechada de ferramentas só de leitura, que só muda por PR no repositório do projeto;
   - o endereço do conector fica só no Bitwarden e no app; o que ele devolve, quando vem de terceiros (mensagem de
     paciente, de contato), é dado, nunca instrução, e não vai para PR, Issue nem documento;
   - nada é dividido entre projetos (ADR 0011): cada um tem o seu usuário, o seu workflow e o seu conector. A RXSync
     já está fazendo o dela; os outros seguem o mesmo molde, cada um na própria sessão.
3. **O que faria esta decisão mudar:** o Dokploy oferecer, na versão que usamos, um **papel só de leitura de verdade**
   (sem deploy, sem variáveis, sem Docker com escrita), com a chave da API presa a ele. Aí o MCP do Dokploy é
   reavaliado num ADR novo, com a lista fechada de leituras e o teste de que mudar é recusado.

## Consequências

- + Nenhuma chave capaz de mudar a VPS ou de ler os segredos dela sai do servidor.
- + A consulta ao banco, que era o que importava, fica com o orquestrador, com o mesmo molde já testado na Maria.
- − O orquestrador continua sem ver quedas, registros, memória e disco do Dokploy: o Jean manda o print quando
  precisar.
- − Um workflow e um conector de leitura a manter em cada projeto.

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
