# Backlog transversal da plataforma

Estado único das mudanças que cruzam SaaS. O de um SaaS só fica nas Issues daquele repo. (Ver ADR 0001/0007.)

## Roadmap
- **Fase 0 — Fundação:** `saas-standards` criado. ✅
- **Fase 0.5 — Reconciliar com a realidade + revisões Fable aplicadas.** ✅
- **Fase 1 — Limpeza.** ✅ (30/11/2026), revisão Fable feita e correções aplicadas; **fecha depois da conferência de 01/12.**
  - **Central apagada:** projeto removido no Dokploy, token "Central n8n" apagado, repos `central`, `central-sistema` e `central-backup` apagados; sem resíduos na Evolution, Chatwoot ou DNS.
  - **Projeto do Dr. André removido** (Issue #267 do RXSync, DEC-221), em 3 pares de PR: site e Política v25 (rxsync#140 + #286), workflow 42 (#287, e apagado no n8n), tabelas e funções `demo_*` (#288, `sql/107`, publicado verde). Repo `rxsync-enterprise-evoluir` apagado. O plano Enterprise e a API ficam.
  - **Conferido no banco `rxsync`:** 103 tabelas, nenhuma `demo_*`; nenhuma chave de API nem clínica do Dr. André.
  - **Docs do RXSync alinhados** (#289): `CLAUDE.md`, inventário, mapa e LGPD; Issues #89, #167 e #267 atualizadas. ✅
  - **Falta (01/12):** (a) o workflow 03 rodou às 3h13 sem aviso de falha na Central RXSync; (b) a "Cópia diária do n8n" **não** devolveu o arquivo `n8n/42 - Site - Datalog da demo.json`. (J-64 da #167.)
- **Fase 2 — Padronizar + conectar via MCP (leitura).** ✅ (30/11/2026), revisão Fable feita e correções aplicadas (saas-standards: ADR 0003 e 0007 alinhados ao ADR 0008, datas em horário de Brasília; rxsync-sistema#294 e Issues #89/#167; boora-sistema#89, #85 atualizada e #15 fechada).
  - **RXSync padronizado** ✅ (30/11/2026): bloco v6 no `CLAUDE.md` (variante pública no site), `.gitignore` do modelo, merge pelo orquestrador — rxsync-sistema#290 + rxsync#141, DEC-222.
  - **Boora padronizado** ✅ (30/11/2026): bloco v6 (variante pública no site), `.gitignore`, DEC-093 (Supabase; substitui só a parte do banco da DEC-003), DEC-094 (merge pelo orquestrador) e `docs/fase3/plano.md` com as Q-175 a Q-180 — boora-sistema#86 + boora#17. Índice #85 atualizado. Respostas do Jean ao Supabase registradas (boora-sistema#87 + boora#18, DEC-095 a DEC-100): São Paulo no plano grátis até o primeiro usuário; banco do n8n no Dokploy, sem Adminer; entrada própria; app só pelo n8n (API de dados desligada, pooler em modo sessão); sem cópia própria no grátis; Q-006 e Q-180 com advogado. Q-181: um usuário só, dono do esquema `boora` (boora-sistema#88, DEC-101) ✅. Nenhuma questão aberta do Boora além da Q-180 (advogado).
  - **AVX padronizada** ✅ (30/11/2026): bloco v6 variante pública, `.gitignore` do modelo, merge pelo orquestrador — avxautomacao#5 + rxsync-sistema#291 (inventário).
  - **Sobras do RXSync** ✅: "demonstração" fora do `robots.txt` e o `demo` morto dos scripts de tela (rxsync#142); cenários com data fixa trocados por datas relativas, testados com o relógio até +800 dias (rxsync-sistema#293).
  - **Conectar o MCP do n8n do RXSync:** MCP ligado no n8n em 30/11/2026, nenhum workflow exposto; leitura testada (32 workflows, sem o 42). Todo n8n entra como **conector personalizado** `n8n {SaaS}` (decisão do Jean). Personalizado `n8n RXSync` conectado e testado em 30/11/2026 ✅ (inventário: rxsync-sistema#292). O n8n do Boora conecta na Fase 3, quando existir.
  - **Dokploy sem MCP** (Jean, 30/11/2026; ADR 0005): sem login próprio, exporia a VPS. Infra pelo painel, com passo a passo do orquestrador. ✅
- **Fase 3 — Produtos.** Em andamento (desde 01/12/2026), **Boora e AVX em paralelo** (decisão do Jean), uma sessão do Claude Code em cada.
  - **Boora → Toada:** pesquisa do nome mergeada (boora-sistema#90; Q-061 respondida: VPS em São Paulo). O Jean escolheu **Toada** em 01/12/2026 (Q-182). **Sem domínio por enquanto** (Jean, 01/12/2026): o app fica meses em teste como PWA no endereço do GitHub Pages (`blushingmoonlight.github.io/toada`) e a API no endereço automático do Dokploy (sslip.io, como o n8n do RXSync). O INPI, o @ e o domínio ficam para antes do lançamento. Ordem: o Jean renomeia os repos (`boora` → `toada`, `boora-sistema` → `toada-sistema`); a sessão faz a DEC do nome e a troca de marca, textos e capturas num par de PRs; depois, o servidor.
  - **Boora:** (1) **rever o nome antes da infra** (decisão do Jean, 01/12/2026: `boora.com.br` registrado até 2028, `boora.app` registrado em set/2026 e já existe o app "Boora: amizades pra rolês"; o nome vai parar no domínio, no projeto do Supabase e no esquema do banco, então se decide antes); (2) depois, o servidor pelo `docs/fase3/plano.md` (piloto do Supabase). A Q-061 (país da VPS) já tem resposta: a VPS é a mesma do RXSync, Hostinger São Paulo (inventário do RXSync).
  - **AVX:** `avxautomacao-sistema` (privado) criado em 01/12/2026; etapa 0 da Fase 1 mergeada (avxautomacao-sistema#2: bloco v6, DEC-001 a DEC-004, 36 questões, índice #1). A linha "Banco" do bloco v6 não vale para a AVX (ADR 0002: Postgres local), explicado no conteúdo local do `CLAUDE.md` dela. O Jean respondeu às 36 questões em 01/12/2026 (a sessão da AVX registra como DECs, com os pontos de atenção: biometria é dado sensível por lei; o que sai da casa contra a promessa "100% local" e a Política; o acesso da AVX que o cliente não pode cortar; sem cópia fora). Acesso à frota: **Headscale no Dokploy** (ADR 0010; grátis, sem porta aberta no cliente, sem migração depois). Etapas 1 e 2 mergeadas (avxautomacao-sistema#3, DEC-005 a DEC-013); as Q-037 a Q-045 respondidas pelo Jean em 01/12/2026 (WhatsApp do mordomo pela Evolution; biometria fica na fechadura; acesso da AVX "do jeito que está", com risco jurídico anotado; voz vira texto na OpenAI; o "2.500+ dispositivos" sai do site; cadastro de clientes já na Fase 1). A Fase 1 dela começa pelo fluxograma (`standards/fluxograma.md`, `docs/fluxo/`), com o Postgres local no Raspberry (ADR 0002). ADR do acesso remoto à frota quando o fluxograma chegar lá.
- **Fase 4 — Migração do RXSync pro Supabase** (depois do piloto do Boora): plano de re-plumbing. **Zerar = banco novo nasce só com o necessário (Dra. Regina), sem arrastar lixo do antigo.** Decidir na hora se a Clínica Pediátrica Tudech (suspensa) vai junto.
- **Fase 5 — Agente WhatsApp: a Maria Luísa.** A parte do papel foi adiantada (decisão do Jean, 01/12/2026), em paralelo com a Fase 3; o servidor dela entra depois do piloto do Supabase no Boora.
  - **Fase 1 (papel) da Maria Luísa:** PR 1 mergeado em 01/12/2026 (marialuisa-sistema#2: DEC-001 a DEC-016, visão, fluxograma do orçamento, 21 travas, Q-001 a Q-014; índice #1). O Jean respondeu às Q-001 a Q-014 em 01/12/2026: **sem a fase "só o Projeto"** (esperar o servidor e fazer direito); IA das conversas: Claude Sonnet 5.5 pela API; Supabase grátis no começo; sem limites fixos de envio (o que o Jean mandar); avisos e padrões decididos por ela como uma pessoa; "Não me Ligue" ignorado (risco aceito); 6º comando "mudar avisos" (ADR 0009). Os fatos que ela precisa dos negócios (preços, produtos) entram no manual de cada papel, copiados dos repositórios no PR, em vez de dar a ela o conector do GitHub (barreira do ADR 0009). Ela espera o piloto do Supabase no Boora.
  - **Quem é:** a agente secretária do Jean, só para uso dele (não é produto). Mora num Projeto do Claude (as instruções dela) e age pelo WhatsApp. Nome composto brasileiro escolhido pelo Jean: **Maria Luísa**. Repo `marialuisa-sistema` (privado), criado em 01/12/2026.
  - **O que faz:** qualquer missão que o Jean pedir (pesquisa, orçamento, prospecção pelo Google Maps com SerpAPI, atendimento de quem procura o Jean).
  - **Como age (Jean):** trabalha sozinha na missão (manda as mensagens, conversa com todos) e no fim dá o parecer; o Jean decide com quem seguir e se ela volta a falar para fechar. Fechar negócio e pagamento são sempre do Jean.
  - **Canal:** WhatsApp pela Evolution (não oficial; risco de bloqueio aceito), com número e chip só dela, usando só o token da instância dela, nunca a chave geral (como a DEC-071 do RXSync). Atender terceiros sozinha exige servidor 24 h: n8n próprio no Dokploy (um por projeto) + IA; o n8n dela conecta ao Claude como conector personalizado `n8n Maria Luísa`, com login. Tarefas agendadas do Claude podem acioná-la.
  - **Reaproveitar:** o desenho da prospecção do RXSync (workflows 50 a 54: busca de leads, disparo com limites, respostas com IA, números `prospec-`), sem citar tabela de pacientes.
  - **Como ela fica boa (Jean, 01/12/2026):** banco próprio num projeto do Supabase (missões, contatos, conversas, pareceres, aprendizados); toda missão começa com um briefing (perguntas ao Jean) e uma pesquisa (a funda no Claude; as conversas 24 h no n8n); um manual por papel (prospectar para o RXSync, para a AVX, secretária...) que melhora a cada missão; as primeiras missões são acompanhadas e cada correção do Jean vira regra. Atenção: o plano grátis do Supabase aceita 2 projetos ativos (Boora + ela), o que pesa na migração do RXSync; decidir se ela usa a prospecção do RXSync (50 a 54) ou a substitui.
  - **Uso e avisos (Jean, 01/12/2026):** o Jean usa a Maria Luísa só por um Projeto "Maria Luísa" no Claude, sem abrir o WhatsApp dela; ela lê o estado pelos conectores. O jeito de avisar o Jean é escolhido por missão no briefing e muda quando ele pedir: aviso na hora, por evento (o n8n dela manda WhatsApp) ou resumo com horário (tarefa agendada). O padrão a confirmar: na hora quando alguém quiser fechar ou precisar dele, mais um resumo por dia.
  - **Depois da revisão Fable (01/12/2026), decisões do Jean:** a primeira missão é **orçamento**; a aprovação da lista e da primeira mensagem depende do que o Jean pedir na missão (se ele não disser, ela pergunta no briefing); tom humano e natural, pesquisado em como as pessoas escrevem no WhatsApp, **sem emojis**. Ela não se anuncia como IA a cada mensagem, mas **não nega ser IA se perguntarem a sério** (limite que o orquestrador não constrói ao contrário). Pode puxar conversa com pessoa física também (Jean), com opt-out na hora e horário comercial. A exceção de MCP dela está no ADR 0009.
  - **O sistema de prospecção do RXSync sai por inteiro, sem sobrar nada** (Jean, 01/12/2026): rxsync-sistema#295 (o módulo Marketing: workflows 50 a 54 e os trechos no 02, 04, 06 e 22, `prosp_*` e `rx_prosp_*`, Central › Marketing, `prospec-`, cenários, verificadores, mapa, LGPD, Política nova). Ficam o atendimento e as mensagens das clínicas aos pacientes (10, 11, 13, 14, 28). O PR do DROP espera o ok do Jean e o snapshot do dia. A Maria Luísa não copia nada dela.
  - **Limites desde o fluxograma:** limites de envio por dia e aquecimento do número; separar o número de prospecção do de atendimento; nunca negar que é IA se perguntarem a sério; opt-out ("não quero mais") respeitado na hora; LGPD dos contatos achados no Maps.
- **Fase 6 — Agentes autônomos** (precisa de proteção técnica da `main` + modos de MCP antes).

Toda fase fecha com revisão Fable (ADR 0008).

## Fatos de infra
- **Backup:** coberto pelo backup de VPS inteira da Hostinger, restauração testada — **enquanto o dado mora na VPS.** O que for pro Supabase sai da VPS; o plano de migração define o backup do Supabase (dump fora, com prazo).
- **Banco do RXSync no Adminer:** servidor `rxsync-postgres-uuzzsh`, banco **`rxsync`** (o `postgres` é o padrão vazio; o mesmo servidor tem `chatwoot`, `evolution` e `n8n`).

## Reconciliação pendente (marcar no repo do SaaS)
- **Boora:** DEC-003 (parte do banco) substituída pela DEC-093 ✅; `CLAUDE.md` e `docs/fase3/plano.md` atualizados ✅. A DEC-005 não muda. Tela do administrador e `administrador.md` acertados no #87/#18 ✅.
- **RXSync:** a linha "Banco (Postgres)" do `CLAUDE.md` é afetada pelo ADR 0002 (quando a migração tiver plano). DEC-153 substituída pela DEC-221 ✅; adoção do saas-standards na DEC-222 ✅.

## Versão do bloco `saas-standards` por repo (no `CLAUDE.md`)
| Repo | Versão do bloco |
|---|---|
| rxsync-sistema | v6 ✅ (#290) |
| rxsync | v6 variante pública ✅ (#141) |
| boora-sistema | v6 ✅ (#86) |
| boora | v6 variante pública ✅ (#17) |
| avxautomacao | v6 variante pública ✅ (#5) |
| avxautomacao-sistema | v6 ✅ (#2) |
| marialuisa-sistema | v6 ✅ (#2) |

## Ideias registradas (sem prazo)
- RXSync: os cenários `10_agenda_*` usam datas de 2030 de propósito (testam algo a mais de 3 anos); revisar antes de 2030.
- RXSync: apagar os branches já mergeados do `rxsync-sistema` (cerca de 100; o apagar foi barrado na sessão do orquestrador, fica para o Jean ou para uma sessão com permissão).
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
- Aprovar o plano de migração do RXSync (re-plumbing) na Fase 4.
- Boora, antes do primeiro usuário de verdade: passar o Supabase para o plano pago (traz a cópia diária) e levar a Q-006 e a Q-180 ao advogado.
- Proteção da `main`: nos repos públicos (`rxsync`, `boora`, `avxautomacao`) dá pra ligar já no plano grátis (merge só por PR, com a CI passando); nos privados, só com plano pago. Decidir antes da Fase 6.
