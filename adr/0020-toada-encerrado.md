# ADR 0020 — O Toada foi encerrado

> **Nota de 23/12/2026:** os repositórios `toada` e `toada-sistema` já não existem no GitHub (a API responde "não encontrado"), então o item 3.5 está feito. Os outros passos do item 3 não foram conferidos por aqui; a lista deles é a saas-standards#88 (ADR 0024), e não a #2.

- **Status:** aceito
- **Data:** 2026-12-11 (18h12, horário de Brasília)

## Contexto
O Toada era o app de academia com a IA personal trainer, nos repositórios `toada` (o site e o app no GitHub Pages) e
`toada-sistema` (os documentos, o n8n, o SQL e os scripts), com o projeto `toada` no Dokploy (o n8n, o Postgres com o
banco `toada` e o Traefik). Em 11/12/2026, às 18h12, o Jean decidiu encerrar o Toada de vez: não fica nada dele no
sistema, nem código, nem configuração, nem documento que o trate como vivo.

## Decisão
1. **O Toada acabou.** Nenhum trabalho novo, nenhuma fila, nenhuma tarefa agendada e nenhuma regra que exista por causa
   dele. Os 17 PRs abertos nos dois repositórios foram fechados sem Merge.
2. **O que saiu dos outros repositórios** (um PR em cada, no mesmo dia):
   - `saas-standards`: o Toada saiu do `BACKLOG.md`, do `MANUAL.md`, do `orquestrador/` (o panorama, a fila, a pasta
     da pesquisa de triatlo, o brainstorm, as rotinas automáticas, o `LEIA-ME.md` e o `scripts/minutos.sh`), do
     registro dos MCPs e dos padrões; os ADRs antigos guardam o histórico, e onde davam uma regra que ainda valeria,
     dizem "(o Toada foi encerrado em 11/12/2026, ADR 0020)";
   - `marialuisa-sistema` (#233, DEC-403, `sql/184`): o Toada saiu da lista fechada de nomes e da conferência de
     saída, dos negócios conhecidos do workflow 17, da trava 4, dos documentos vivos e dos comentários que apontavam
     para o `toada-sistema`; as DECs antigas ficam como histórico;
   - `rxsync-sistema` (#458): o comentário do workflow 00 não cita mais o `toada-sistema`; a DEC-228 e o plano da
     Fase 4 ganharam a nota do encerramento.
3. **O que só o Jean apaga** (o orquestrador não tem acesso), nesta ordem:
   1. o snapshot do dia da VPS na Hostinger e, depois dele, o projeto `toada` inteiro no Dokploy (o n8n, o Postgres
      com os bancos `toada` e do n8n, e os volumes), sem mexer em nenhum outro projeto;
   2. o conector "n8n Toada" no Claude;
   3. as chaves de serviços de fora que só o Toada usava: a da Anthropic da credencial "Anthropic (Toada)" (no Console
      da Anthropic), a da OpenAI do Toada (no console da OpenAI), a do Resend "Toada n8n (envio)" (com o endereço de
      privacidade do Toada, se ele não servir a mais nada) e o cliente "Toada" da Polar AccessLink
      (`admin.polaraccesslink.com`), se chegou a ser criado, com a conta do Polar Flow feita só para ele, se houver;
   4. a propriedade `https://blushingmoonlight.github.io/toada/` no Google Search Console;
   5. os repositórios `toada` e `toada-sistema` no GitHub (com eles saem o Pages do Toada e os segredos `N8N_URL`,
      `N8N_API_KEY`, `DEPLOY_TOKEN`, `ADMIN_EMAIL` e `POLAR_CLIENT_ID`);
   6. por último, as entradas do Toada no Bitwarden (a senha do `toada_n8n`, a cópia do `DEPLOY_TOKEN`, a conta de
      dono e a chave de criptografia do n8n dele, e as da Polar e do Resend do Toada, se estiverem lá).
   A lista do que falta é a saas-standards#88 (ADR 0024).
4. **O que fica:** o domínio `duartecavalheiro.com` e a conta do Resend, que a Maria Luísa usa (ADR 0011, item 3). O
   Toada não tinha domínio próprio nem Analytics.

## Consequências
- Ficam três projetos vivos: a RXSync, a Maria Luísa e o site da AVX.
- As citações históricas ao Toada (nos ADRs 0001, 0002, 0012 e 0016, nas DECs antigas dos outros repositórios e no
  histórico do Git) ficam como estão: contam o que aconteceu, não dão regra.
- Um link antigo para `toada` ou `toada-sistema` deixa de abrir depois que o Jean apagar os repositórios; o que importava
  dele está resumido onde é citado.
