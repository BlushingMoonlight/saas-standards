# ADR 0011 — Projetos independentes: nenhum serviço é dividido entre projetos

> **AVX (09/12/2026, DEC-221 da AVX):** a AVX sai do Dokploy por inteiro (o n8n, a Evolution e o Headscale); fica só o site no GitHub Pages, e quem chega por ele vai à Maria (ADR 0014).

- **Status:** aceito (exceção da API da Maria pelo ADR 0014, 04/12/2026; emenda do ADR 0023, 16/12/2026: as marcas do motor white label dividem um projeto, porque são fachadas da mesma empresa)
- **Data:** 2026-12-01

## Contexto
Até aqui, alguns serviços eram usados por mais de um projeto: o formulário do site da AVX passa pelo workflow 41 do
RXSync, o mordomo da AVX usaria a Evolution do RXSync (DEC-036 da AVX) e a Maria Luísa também usaria (DEC-011 dela).
Em 01/12/2026, a primeira clínica de verdade do RXSync ficou três dias com o WhatsApp fora do ar. O episódio mostrou o
risco de um projeto depender do serviço de outro: um problema num atinge o outro, e mexer em qualquer um vira "recurso
compartilhado".

## Decisão
1. **Nada de ligação entre projetos** (o Jean, 01/12/2026). Cada projeto (RXSync, AVX, Maria Luísa) (o Toada foi encerrado em 11/12/2026, ADR 0020) tem os
   **próprios** serviços, num projeto próprio do Dokploy: o n8n (com o Postgres dele), a Evolution, o banco e as
   credenciais. Nenhum projeto chama um workflow, uma instância, um banco ou uma credencial de outro.
   **Emenda (ADR 0023, 16/12/2026):** as marcas do motor white label (a RXSync e as áreas novas) são um projeto só, com
   um n8n, um banco e uma Evolution, porque são fachadas da mesma empresa; a AVX e a Maria continuam separadas.
2. **O que continua sendo um só** é a infraestrutura de baixo: a VPS da Hostinger e o Dokploy. Mexer nelas (fora do
   projeto do próprio SaaS) continua sendo recurso compartilhado: pare e pergunte.
3. **Contas de fora** (OpenAI, Asaas, domínio): cada projeto usa a sua quando ela existir. Onde ainda não existe,
   o projeto registra a dependência como pendência no `BACKLOG.md`, nunca como desenho definitivo. **Exceção, o Resend**
   (o Jean, 01/12/2026): uma conta só, com **uma chave da API por projeto, só de envio e restrita ao domínio dele**.
   Os domínios: o RXSync usa o `rxsync.com.br` e a AVX o `avxautomacao.com.br`; a **Maria Luísa usa o
   `duartecavalheiro.com`** (o domínio do Jean), com a sua chave (o Toada foi encerrado em 11/12/2026, ADR 0020). Nenhum projeto usa a chave de outro.
4. **O que sai do jeito antigo**, em ordem:
   - a Maria Luísa: Evolution própria no projeto `ml` (DEC-034 dela) ✅;
   - a AVX: n8n e Evolution próprios no projeto dela do Dokploy; o mordomo nasce neles;
   - o formulário do site da AVX sai do workflow 41 do RXSync e passa para o n8n da AVX (um par de PRs, `avxautomacao`
     e `avxautomacao-sistema`, e depois um PR no `rxsync-sistema` tirando a parte da AVX do 41);
   - o bloco dos `CLAUDE.md` passa a dizer que a VPS é única, sem citar o workflow 41, quando a mudança acima terminar
     (versão nova do bloco).

5. **Sem Telegram em nenhum lugar** (o Jean, 01/12/2026): nenhum projeto manda aviso, recebe comando nem guarda token do
   Telegram. Avisos internos vão para o painel de administração de cada projeto e, quando precisar sair dele, por e-mail.
   O RXSync já não chama o Telegram desde o `sql/083`; as sobras (nomes de nós, comentários e textos) saem num PR dele.

6. **Servidores sempre no endereço automático do Dokploy** (o Jean, 01/12/2026): o n8n, a Evolution e o que mais rodar
   no Dokploy ficam no endereço `sslip.io` que o Dokploy gera, com HTTPS, sem subdomínio próprio nem registro de DNS
   apontando para a VPS. O DNS dos domínios (na HostGator) só recebe o que não tem outro jeito: o site no GitHub Pages
   e os registros de e-mail do Resend. Menos ligação com terceiros, menos coisa para manter.

## Consequências
- + Um problema num projeto não derruba outro; cada sessão mexe no seu projeto sem pedir licença.
- + O mapa de cada projeto fica completo dentro do próprio repositório.
- − Mais serviços na mesma VPS (mais memória) e mais coisas para manter atualizadas.
- − A migração do formulário da AVX é trabalho a fazer, em dois repositórios.

**Exceção (01/12/2026, Q-F4-3 do RXSync):** o painel do Dokploy, que é de todos os projetos, fica em `dokploy.duartecavalheiro.com`; a regra dos endereços automáticos do item 6 vale para os servidores de cada projeto.
