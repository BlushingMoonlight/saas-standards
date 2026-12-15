# A trava da publicação: o plano (15/12/2026)

O plano do item 45 do brainstorm (seção 7.8): o caso raro em que duas rodadas da Action
"Publicar no banco e no n8n" mandam o mesmo SQL ao banco. Lido, sem mudar nada, no `rxsync-sistema` (o
`.github/workflows/publicar.yml`, o `scripts/aplicar_sql.mjs`, o `scripts/publicacao.mjs`, o workflow 00 "Aplicar SQL"
e a `rx_aplicar_sql` do `instalacao/preparar_banco.sql`) e no `marialuisa-sistema` (o mesmo `publicar.yml`, o
`scripts/aplicar_sql.mjs` e a `ml.aplicar_sql` do `sql/001_sistema.sql`). Mexe no banco da RXSync: **o Jean aprovou o
plano em 15/12/2026** (o bloco do CLAUDE.md: "mudança de banco só por plano aprovado"), com as três partes como estão
abaixo.

## 1. O que aconteceu em 15/12 (pelo registro das Actions)

| Hora (UTC) | Rodada | O que houve |
|---|---|---|
| 14:17 a 14:24 | publicação do commit `4836e74` (o merge do `sql/213`) | o n8n não respondeu (ConnectTimeout) nem ao pedido do estado: sem o estado, a rodada mandaria todos os SQL desde o `001`; o primeiro envio caiu, as novas tentativas acabaram e a rodada ficou vermelha. **Nada entrou no banco.** |
| 14:26 | publicação do commit `4f9e69f` (o merge seguinte, com o `sql/214`) | leu o estado (202 SQL aplicados), comparou com o último commit publicado (`71c5fc7`) e aplicou o `213` e o `214`, uma vez cada. Verde. |

As duas não rodaram ao mesmo tempo: o grupo `publicar` do GitHub (`cancel-in-progress: false`) põe uma na fila da
outra. O estado no banco (DEC-141) fez a segunda pegar o que a primeira deixou para trás. **O desenho de hoje funcionou.**

## 2. Onde a trava ainda falta

- **O GitHub segura a fila, o banco não.** Na RXSync, a `rx_aplicar_sql` confere se o arquivo já está em `deploy_sql`
  e só depois roda o SQL e anota, sem trava entre os dois passos. Se dois pedidos do mesmo arquivo chegarem ao banco
  juntos, os dois passam pela conferência e os dois rodam o SQL; o segundo para na chave de `deploy_sql` quando o
  primeiro termina, e tudo o que ele fez volta atrás. O SQL fica aplicado uma vez só, mas:
  - o segundo pode falhar no meio do próprio SQL (dois `CREATE` iguais ao mesmo tempo) com um erro que não diz nada;
  - a rodada fica vermelha com a mensagem "Nada deste arquivo ficou no banco. Corrija e publique de novo", o que pode
    não ser verdade (o arquivo entrou pela outra rodada) e manda corrigir o que não está errado.
- **Quando isso acontece:** quando o banco ainda roda um SQL que a Action já deu por perdido. Por exemplo: a rede cai
  depois de o pedido entrar, a Action passa do tempo (`timeout-minutes: 20`) ou alguém cancela, e a rodada seguinte da
  fila manda o mesmo arquivo enquanto o primeiro ainda roda. O "Run workflow" à mão entra na mesma fila e não muda
  nada disso.
- **A Maria já tem a trava:** a `ml.aplicar_sql` segura um pedido de cada vez no banco
  (`pg_advisory_xact_lock(hashtext('ml.aplicar_sql'))`) antes de conferir e rodar. Duas publicações juntas esperam uma
  pela outra, e a segunda recebe "já aplicado". É o molde.
- **O limite de tentativas vale por passo, não pela Action** (está na DEC-387): cada passo (`estado`, SQL, workflows)
  tem as suas 6 novas tentativas. Com o n8n fora do ar, a rodada de 15/12 levou 7 minutos para desistir; a DEC não diz
  quanto isso pode durar.

## 3. O plano (três partes, cada uma um PR pequeno no `rxsync-sistema`)

| # | O quê | Onde | Mexe no banco? | Risco |
|---|---|---|---|---|
| 1 | **A trava no banco, no molde da Maria:** um SQL novo (o próximo número livre, hoje o `218`) troca a `rx_aplicar_sql` pela mesma função com `PERFORM pg_advisory_xact_lock(hashtext('rx_aplicar_sql'));` logo depois de conferir o token e o nome, antes de olhar o `deploy_sql`. O segundo pedido espera o primeiro terminar e recebe `ja_aplicado`. A espera pela trava não tem limite próprio (o `lock_timeout` do arquivo só vale depois dela): a função põe um limite de espera antes da trava, a conferir no ensaio. Não apaga nada, não muda tabela, roda de novo sem efeito (`CREATE OR REPLACE`). DEC nova, mapa `docs/mapa/sistema.md` e a trava conferida pelo `verificar.mjs` (a função sem a trava acusa). | `sql/218_…sql`, `docs/decisoes.md` | **sim** (troca uma função; nenhum dado) | baixo: a espera é curta (um SQL leva segundos; o mais longo pode levar até 5 minutos, DEC-122, e a Action espera até 20) |
| 2 | **A mensagem certa, no caso que sobra:** a releitura depois da queda e do 5xx já existe (DEC-387), com a mensagem "rode a publicação outra vez". O "Nada deste arquivo ficou no banco. Corrija" aparece em todo erro que volta do SQL, inclusive a chave repetida do `deploy_sql` (o outro pedido gravou antes) e a espera estourada. Nesses dois, o `aplicar_sql.mjs` relê o estado: se o arquivo está lá, conta como aplicado; se não, diz "não deu para confirmar; a próxima publicação confere". Com a parte 1 no ar, a chave repetida some e sobra pouco aqui. | `scripts/aplicar_sql.mjs`, teste em `scripts/testar_retentativa.mjs` | não | baixo |
| 3 | **A duração escrita:** a DEC-387 ganha a linha "com o n8n fora do ar, a rodada leva até uns 8 minutos para desistir" e o mapa repete. Sem mudança de código: um limite único pela Action pediria guardar a conta entre os passos e não traz ganho (a fila espera de todo jeito). | `docs/decisoes.md`, `docs/mapa/sistema.md` | não | nenhum |

- **Ordem do Merge:** 1, depois 2 e 3 (podem ir juntos num PR só, porque nenhum dos dois mexe no banco). Depois do
  Merge do 1, a publicação aplica o `218` (é a própria trava entrando pela publicação, sem passo à mão).
- **Na Maria:** nada a mudar no banco (a trava já existe desde o `001`). Só a parte 2, se o Jean quiser a mesma
  mensagem lá; a Maria hoje repete o envio só quando a conexão nem abriu (DEC-380, DEC-383), então o caso da resposta
  perdida quase não existe nela. Sugestão: não mexer agora.
- **No orquestrador:** o `orquestrador/scripts/esperar_publicar.sh` já para antes do próximo Merge quando a publicação
  fica vermelha. Fica escrito no `orquestrador/LEIA-ME.md`, no PR do item 1: depois de uma publicação vermelha por rede,
  rodar a publicação de novo ("Run workflow") e esperar ficar verde antes do próximo Merge, em vez de deixar o Merge
  seguinte carregar o que ficou para trás.

## 4. Pronto quando

- o `218` aplicado no banco da RXSync, pela publicação, verde;
- o teste do `aplicar_sql.mjs` prova as três mensagens (aplicado, confirmado depois da queda, "não deu para confirmar");
- a DEC nova e a DEC-387 dizem o que vale, e o item 45 do brainstorm sai da lista de "em aberto".

## 5. Para depois (não entra agora)

- O kit da publicação para as empresas novas (o motor white label, a segunda etapa) já nasce com a trava no banco, o
  estado da publicação e a mensagem certa: vira um padrão em `standards/` quando o primeiro kit for escrito.
