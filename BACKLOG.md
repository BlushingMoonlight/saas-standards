# Backlog transversal da plataforma

Estado único das mudanças que cruzam SaaS. O de um SaaS só fica nas Issues daquele repo. (Ver ADR 0001/0007.)

## Roadmap
- **Fase 0 — Fundação:** `saas-standards` criado. ✅
- **Fase 0.5 — Reconciliar com a realidade + revisões Fable aplicadas.** ✅
- **Fase 1 — Limpeza.** Trabalho feito (30/11/2026), revisão Fable feita e correções aplicadas; **só fecha (✅) depois da conferência de 01/12 (J-64).**
  - **Central apagada:** projeto removido no Dokploy, token "Central n8n" apagado, repos `central`, `central-sistema` e `central-backup` apagados; sem resíduos na Evolution, Chatwoot ou DNS.
  - **Projeto do Dr. André removido** (Issue #267 do RXSync, DEC-221), em 3 pares de PR: site e Política v25 (rxsync#140 + #286), workflow 42 (#287, e apagado no n8n), tabelas e funções `demo_*` (#288, `sql/107`, publicado verde). Repo `rxsync-enterprise-evoluir` apagado. O plano Enterprise e a API ficam.
  - **Conferido no banco `rxsync`:** 103 tabelas, nenhuma `demo_*`; nenhuma chave de API nem clínica do Dr. André.
  - **Docs do RXSync alinhados** (#289): `CLAUDE.md`, inventário, mapa e LGPD; Issues #89, #167 e #267 atualizadas. ✅
  - **Falta (01/12):** (a) o workflow 03 rodou às 3h13 sem aviso de falha na Central RXSync; (b) a "Cópia diária do n8n" **não** devolveu o arquivo `n8n/42 - Site - Datalog da demo.json`. (J-64 da #167.)
- **Fase 2 — Padronizar + conectar via MCP (leitura).** ✅ (30/11/2026), revisão Fable feita e correções aplicadas (saas-standards: ADR 0003 e 0007 alinhados ao ADR 0008, datas em horário de Brasília; rxsync-sistema#294 e Issues #89/#167; toada-sistema#89, #85 atualizada e #15 fechada).
  - **RXSync padronizado** ✅ (30/11/2026): bloco v6 no `CLAUDE.md` (variante pública no site), `.gitignore` do modelo, merge pelo orquestrador — rxsync-sistema#290 + rxsync#141, DEC-222.
  - **Toada padronizado** ✅ (30/11/2026): bloco v6 (variante pública no site), `.gitignore`, DEC-093 (Supabase; substitui só a parte do banco da DEC-003), DEC-094 (merge pelo orquestrador) e `docs/fase3/plano.md` com as Q-175 a Q-180 — toada-sistema#86 + toada#17. Índice #85 atualizado. Respostas do Jean ao Supabase registradas (toada-sistema#87 + toada#18, DEC-095 a DEC-100): São Paulo no plano grátis até o primeiro usuário; banco do n8n no Dokploy, sem Adminer; entrada própria; app só pelo n8n (API de dados desligada, pooler em modo sessão); sem cópia própria no grátis; Q-006 e Q-180 com advogado. Q-181: um usuário só, dono do esquema `toada` (toada-sistema#88, DEC-101) ✅. Em 30/11/2026, nenhuma questão aberta do Toada além da Q-180 (advogado).
  - **AVX padronizada** ✅ (30/11/2026): bloco v6 variante pública, `.gitignore` do modelo, merge pelo orquestrador — avxautomacao#5 + rxsync-sistema#291 (inventário).
  - **Sobras do RXSync** ✅: "demonstração" fora do `robots.txt` e o `demo` morto dos scripts de tela (rxsync#142); cenários com data fixa trocados por datas relativas, testados com o relógio até +800 dias (rxsync-sistema#293).
  - **Conectar o MCP do n8n do RXSync:** MCP ligado no n8n em 30/11/2026, nenhum workflow exposto; leitura testada (32 workflows, sem o 42). Todo n8n entra como **conector personalizado** `n8n {SaaS}` (decisão do Jean). Personalizado `n8n RXSync` conectado e testado em 30/11/2026 ✅ (inventário: rxsync-sistema#292). Os n8n do Toada e da Maria Luísa foram montados no Dokploy em 01/12/2026 (um projeto cada, `toada` e `ml`, template n8n with Postgres com o Compose fixado: versão 2.40.5, fuso de Brasília, sem guardar execuções que dão certo; na Maria Luísa, nem as com erro nem as manuais), endereço automático sslip com HTTPS, conta de dono com 2FA e chaves de criptografia guardadas fora da VPS; conectores `n8n Toada` e `n8n Maria Luísa` conectados e testados ✅.
  - **Dokploy sem MCP** (Jean, 30/11/2026; ADR 0005): sem login próprio, exporia a VPS. Infra pelo painel, com passo a passo do orquestrador. ✅
- **Fase 3 — Produtos.** Em andamento (desde 01/12/2026), **Toada e AVX em paralelo** (decisão do Jean), uma sessão do Claude Code em cada.
  - **Toada (o app de academia):** o nome foi escolhido pelo Jean em 01/12/2026 (Q-182), depois da pesquisa mergeada (toada-sistema#90; Q-061 respondida: VPS em São Paulo). **Sem domínio por enquanto** (Jean, 01/12/2026): o app fica meses em teste como PWA no endereço do GitHub Pages (`blushingmoonlight.github.io/toada`) e a API no endereço automático do Dokploy (sslip.io, como o n8n do RXSync). O INPI, o @ e o domínio ficam para antes do lançamento. Os repositórios são `toada` e `toada-sistema`. **A troca do nome está feita** (01/12/2026, toada-sistema#91 + toada#19: DEC-102 nome, DEC-103 sem domínio, DEC-104 esquema e projeto `toada`; marca nova; o nome antigo só na DEC-102 e no `nome-app.md`). Em aberto: Q-183 (INPI, @ e domínio, antes do lançamento), Q-184 (o e-mail dos códigos sem domínio; o Jean deixou para depois), Q-185 respondida pelo Jean em 01/12/2026: **"o Toada"** (registrar como DEC no próximo PR do Toada). **Projeto `toada` criado no Supabase em 01/12/2026** (São Paulo, grátis, ref `uswkzmlrlhialtynklfw`); Data API desligada e verificação em duas etapas na conta (o Jean, 01/12/2026); **n8n no Dokploy pronto em 01/12/2026** (passos 2.6 a 2.8 e 3.1). Usuário `toada_n8n`, dono do esquema `toada`, criado pelo orquestrador pelo MCP do Supabase em 01/12/2026 (2.3 ✅; a senha passou pelo chat com o ok do Jean: trocar antes do primeiro usuário de verdade). Falta ao Jean: a chave da API do n8n e a credencial do Postgres (3.2 e 3.3), os segredos `N8N_URL`, `N8N_API_KEY` e `DEPLOY_TOKEN` no `toada-sistema` (4.1) e o Pages do `toada` (4.3); depois, o primeiro PR da Fase 3 (`001_sistema.sql`, workflows 00 a 03, as duas Actions).
  - **AVX:** `avxautomacao-sistema` (privado) criado em 01/12/2026; etapa 0 da Fase 1 mergeada (avxautomacao-sistema#2: bloco v6, DEC-001 a DEC-004, 36 questões, índice #1). A linha "Banco" do bloco v6 não vale para a AVX (ADR 0002: Postgres local), explicado no conteúdo local do `CLAUDE.md` dela. O Jean respondeu às 36 questões em 01/12/2026 (a sessão da AVX registra como DECs, com os pontos de atenção: biometria é dado sensível por lei; o que sai da casa contra a promessa "100% local" e a Política; o acesso da AVX que o cliente não pode cortar; sem cópia fora). Acesso à frota: **Headscale no Dokploy** (ADR 0010; grátis, sem porta aberta no cliente, sem migração depois). Etapas 1 e 2 mergeadas (avxautomacao-sistema#3, DEC-005 a DEC-013); as Q-037 a Q-045 respondidas pelo Jean em 01/12/2026 (WhatsApp do mordomo pela Evolution; biometria fica na fechadura; acesso da AVX "do jeito que está", com risco jurídico anotado; voz vira texto na OpenAI; o "2.500+ dispositivos" sai do site; cadastro de clientes já na Fase 1). A Fase 1 dela começa pelo fluxograma (`standards/fluxograma.md`, `docs/fluxo/`), com o Postgres local no Raspberry (ADR 0002). **Depois:** avxautomacao-sistema#4 (Q-037 a Q-045, DEC-014 a DEC-023, aplica o ADR 0010) e avxautomacao#6 (o "2.500+" saiu do site), mergeados em 01/12/2026; a etapa 3 (o fluxograma) começou com o #5 (`pessoas.md`), e as Q-046 a Q-057 viraram as DEC-024 a DEC-032 (#6); o `dados.md` entrou (#7). As Q-058 a Q-069 foram respondidas pelo Jean em 01/12/2026 (registro no próximo PR da AVX), com riscos aceitos: contexto completo (nomes e histórico) vai à OpenAI; a Evolution guarda as conversas do mordomo; o histórico da Central fica para sempre; a câmera vira foto analisada pela OpenAI quando o morador pergunta; o "entregar a casa" é reset total; sem registro de quando a AVX entra numa Central (ADR 0010 atualizado). Registradas em avxautomacao-sistema#8 (DEC-033 a DEC-042, riscos escritos; "Boora" virou "Toada") e o `casa.md` em #9, mergeados em 01/12/2026. As Q-070 a Q-080 viraram as DEC-043 a DEC-052 e o ADR 0011 a DEC-053 (avxautomacao-sistema#10, plano em `docs/planos/projeto-proprio.md`, lista jurídica em `docs/juridico/politica-e-termos.md`). As Q-081 a Q-089 viraram as DEC-054 a DEC-062 (avxautomacao-sistema#11) e a Política do site foi corrigida (avxautomacao#7, versão 2026-12-v1: o formulário na Central RXSync por 90 dias, sem Telegram), mergeados em 01/12/2026. As Q-090 a Q-092 viraram as DEC-063 e DEC-064 (#12) e a árvore do App AVX entrou (#13, `arvore.md`), mergeados em 01/12/2026; as Q-093 a Q-102 foram respondidas pelo Jean no mesmo dia (registro no próximo PR da AVX; a Política corrige já a região do Resend).
- **Fase 4 — Migração do RXSync pro Supabase** (depois do piloto do Toada): plano de re-plumbing. **Zerar = banco novo nasce só com o necessário (Dra. Regina), sem arrastar lixo do antigo.** Decidir na hora se a Clínica Pediátrica Tudech (suspensa) vai junto.
- **Fase 5 — Agente WhatsApp: a Maria Luísa.** A Fase 1 dela (o papel) está **fechada** (01/12/2026): marialuisa-sistema #2 a #4 (DEC-001 a DEC-032, 15 questões respondidas, índice #1), mais o #5 (DEC-033, a resposta "é pessoa ou robô?" diz que é IA). O servidor dela (a Fase 2 dela) só entra depois do piloto do Supabase no Toada. **O projeto `marialuisa` já foi criado no Supabase em 01/12/2026** (São Paulo, grátis, ref `iznxsqoacyvxzygzyinj`), vazio, com a Data API desligada. **O n8n dela já está no Dokploy** (01/12/2026, projeto `ml`, conector `n8n Maria Luísa`), vazio até a Fase 2 dela. **A Evolution dela é própria, no projeto `ml`** (marialuisa-sistema#6, DEC-034: nada de ligação entre projetos, decisão do Jean); entra na Fase 2 dela, com o chip.
  - **Quem é:** a agente secretária do Jean, só para uso dele (não é produto). Mora num Projeto do Claude e age pelo WhatsApp dela. Repo `marialuisa-sistema` (privado).
  - **Missões:** qualquer uma que o Jean pedir; a primeira que ela aprende bem é o **orçamento**. Toda missão começa com briefing e pesquisa; um manual por papel, com o git como fonte.
  - **Autonomia:** trabalha sozinha e entrega um parecer; fechar, valor final e pagamento são do Jean. A aprovação antes depende do que ele pedir.
  - **Como fala:** humana e natural, sem emojis, sem se anunciar como IA a cada mensagem; **se perguntarem a sério, diz que é uma assistente virtual, uma IA** (DEC-007 e DEC-033; limite fixo). Ao "pra quem é?", diz o contexto verdadeiro da missão (DEC-032).
  - **Canal e servidor:** Evolution (não oficial), chip e instância só dela; n8n próprio no Dokploy com Claude Sonnet 5.5 pela API; Supabase próprio, grátis no começo; comandos por MCP numa lista fechada de 6 (ADR 0009).
  - **Riscos aceitos pelo Jean:** sem limite de envio nem aquecimento (DEC-020); "Não me Ligue" ignorado (DEC-024); Evolution não oficial (DEC-011); Supabase grátis sem cópia diária, com conversas de terceiros (DEC-022).
  - **Nada da prospecção do RXSync** é usado: ela sai do RXSync por inteiro (rxsync-sistema#295).
- **Fase 6 — Agentes autônomos** (precisa de proteção técnica da `main` + modos de MCP antes).

Toda fase fecha com revisão Fable (ADR 0008).

## Fatos de infra
- **Backup:** coberto pelo backup de VPS inteira da Hostinger, restauração testada — **enquanto o dado mora na VPS.** O que for pro Supabase sai da VPS; o plano de migração define o backup do Supabase (dump fora, com prazo).
- **Banco do RXSync no Adminer:** servidor `rxsync-postgres-uuzzsh`, banco **`rxsync`** (o `postgres` é o padrão vazio; o mesmo servidor tem `chatwoot`, `evolution` e `n8n`).

## Reconciliação pendente (marcar no repo do SaaS)
- **Toada:** DEC-003 (parte do banco) substituída pela DEC-093 ✅; `CLAUDE.md` e `docs/fase3/plano.md` atualizados ✅. A DEC-005 não muda. Tela do administrador e `administrador.md` acertados no #87/#18 ✅.
- **RXSync:** a linha "Banco (Postgres)" do `CLAUDE.md` é afetada pelo ADR 0002 (quando a migração tiver plano). DEC-153 substituída pela DEC-221 ✅; adoção do saas-standards na DEC-222 ✅.

## Versão do bloco `saas-standards` por repo (no `CLAUDE.md`)
| Repo | Versão do bloco |
|---|---|
| rxsync-sistema | v6 ✅ (#290) |
| rxsync | v6 variante pública ✅ (#141) |
| toada-sistema | v6 ✅ (#86) |
| toada | v6 variante pública ✅ (#17) |
| avxautomacao | v6 variante pública ✅ (#5) |
| avxautomacao-sistema | v6 ✅ (#2) |
| marialuisa-sistema | v6 ✅ (#2) |

## Ideias registradas (sem prazo)
- RXSync: os cenários `10_agenda_*` usam datas de 2030 de propósito (testam algo a mais de 3 anos); revisar antes de 2030.
- RXSync site (PR de limpeza): as constantes `SO` e `GRAVAR` sem uso no `painel_revisitar.mjs` e o estilo `.demo` sem uso no `index.html`.
- RXSync site: o teste de tela `contratar_termos.mjs` falha às vezes sob carga (passou sozinho 6 de 6) — observar se repetir.

## Decisões já tomadas (não reabrir)
- Idioma: legado em PT fica, inglês só pro novo.
- Supabase padrão; banco novo nasce limpo (zerar = só o necessário).
- Projeto do Dr. André (demo): removido. Plano Enterprise e API: ficam.
- Backup por VPS (ver Fatos de infra).
- **Alinhamento perfeito:** doc nasce no estado de depois do merge (ver `standards/workflow.md`).
- **Mínimo pro Jean; merge pelo orquestrador com CI verde; revisão Fable no fim de cada fase** (ADR 0008).

## Precisa do Jean na hora certa
- Hoje (01/12), 7h: a conferência J-64 da #167 do RXSync (fecha a Fase 1).
- **ADR 0011 (projetos independentes, 01/12/2026):** o n8n da AVX está no Dokploy (01/12/2026, projeto `avx`, versão 2.40.5, sem guardar execuções, endereço automático com HTTPS, 2FA, conector `n8n AVX` testado); a Evolution da AVX entra com o mordomo; o formulário do site da AVX sai do workflow 41 do RXSync (par de PRs da AVX e depois o PR do RXSync); quando terminar, bloco v7 sem o workflow 41.
- RXSync, ADR 0011 item 5: tirar as sobras do Telegram dos workflows (nenhuma chamada ao Telegram; só nomes de nós, comentários e textos em 19 workflows).
- AVX, ADR 0011: conta própria da OpenAI (não existe). E-mail: o `avxautomacao.com.br` está verificado no Resend (01/12/2026, na conta única, exceção do ADR 0011), com envio e recebimento de qualquer endereço `@avxautomacao.com.br`, igual ao RXSync; antes disso, o domínio não tinha MX e o `sac@` e o `privacidade@` não recebiam nada. A chave da API só de envio, restrita ao domínio, é criada quando o n8n da AVX existir.
- AVX, antes do primeiro cliente: a Política e os Termos (OpenAI e a transferência internacional, o contexto completo e as fotos da câmera, as conversas guardadas na Evolution, o histórico sem prazo, a falta de registro de acesso da AVX, o áudio, a lista do que sai da casa, o acesso da AVX, a garantia e o SSD) e a revisão jurídica do acesso que o cliente não corta (DEC-016 dela); montar o Headscale no Dokploy (ADR 0010).
- Toada, antes do lançamento: a marca no INPI (classes 9, 41, 42 e 44), o @ e o domínio.
- Toada, antes do servidor (passo 2 do plano): como os testadores entram sem domínio (o código por e-mail da DEC-097 precisa de remetente verificado). O Jean deixou para decidir depois, sem solução provisória (01/12/2026). Também: se testador com dado real conta como "usuário de verdade" (o gatilho do Supabase pago e do advogado); a origem do PWA muda quando vier o domínio (instalações e sessões se perdem).
- Supabase grátis aceita 2 projetos ativos (Toada e Maria Luísa): decidir quem passa ao pago primeiro, antes da migração do RXSync.
- Apagar os branches já mergeados do `rxsync-sistema` (124) e do `toada-sistema` (86): as configurações do repositório só o Jean muda; ou numa sessão com permissão.
- Maria Luísa, na fase do servidor: o chip pré-pago e a conta de cobrança da API do Claude.
- Aprovar o plano de migração do RXSync (re-plumbing) na Fase 4.
- Toada, antes do primeiro usuário de verdade: trocar a senha do usuário `toada_n8n` (passou pelo chat em 01/12/2026); passar o Supabase para o plano pago (traz a cópia diária) e levar a Q-006 e a Q-180 ao advogado.
- Proteção da `main`: nos repos públicos (`rxsync`, `toada`, `avxautomacao`) dá pra ligar já no plano grátis (merge só por PR, com a CI passando); nos privados, só com plano pago. Decidir antes da Fase 6.
