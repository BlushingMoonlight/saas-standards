# Proteção da `main` dos repositórios públicos

O passo a passo para o Jean ligar, sozinho e pelo iPad, a proteção da `main` dos 6 repositórios públicos (item 54 da
lista central, saas-standards#88). Escrito em 18/12/2026 (horário de Brasília). Quem liga é o Jean; o orquestrador só
confere depois (seção 3).

Repositórios: `saas-standards`, `rxsync`, `avxautomacao`, `marialuisa-painel`, `rxsync-sistema` e `marialuisa-sistema`.
O `dinamica-corrida` fica de fora por enquanto: é privado, está com o Actions parado pela cobrança e, no GitHub Free, a
regra (ruleset) só existe em repositório público.

## 1. O que a proteção faz e o que continua funcionando

A proteção é uma **regra do GitHub na `main`** (um "ruleset"). São dois desenhos:

- **Desenho A, completo** (`saas-standards`, `rxsync`, `avxautomacao`, `marialuisa-painel`): ninguém apaga a `main`,
  ninguém força a `main` para trás, tudo entra por PR, e o PR só entra com a conferência leve verde (no `rxsync` e no
  `avxautomacao`; os outros dois não têm CI). Não pede aprovação de revisor, porque o Jean é o único dono.
- **Desenho B, só o básico** (`rxsync-sistema` e `marialuisa-sistema`): ninguém apaga a `main` e ninguém força a
  `main` para trás. O "tudo por PR" ainda não entra nesses dois (o porquê está logo abaixo).

O que continua funcionando:

| O quê | Onde | Por quê |
|---|---|---|
| O Merge do orquestrador pela API (squash, pela API) | todos | O Merge de um PR é o caminho que a regra pede. Com a CI verde, ele entra como hoje; com a CI vermelha, o GitHub recusa (no desenho A) (menos no `rxsync` depois de uma edição só da descrição: pendência 3) |
| Os commits `[backup]` da Action "Cópia diária do n8n" | `rxsync-sistema`, `marialuisa-sistema` | O desenho B não proíbe o push normal na `main`, só o apagar e o forçar |
| O toque em `.github/backup-agora` que o orquestrador faz direto na `main` | `rxsync-sistema`, `marialuisa-sistema` | Idem |
| A publicação do site no Pages | `rxsync`, `avxautomacao` | Nenhuma Action escreve na `main`: o `rxsync` publica da própria `main`, e o "Material de vendas" do `avxautomacao` publica pelo artefato do Pages (`deploy-pages`) |
| "Publicar no banco e no n8n" e "Publicar na Maria" | `rxsync-sistema`, `marialuisa-sistema`, `avxautomacao` | Rodam depois do Merge e não escrevem na `main` |
| A pilha de PRs (o Merge no topo) | todos | A regra vale só para a `main`; o PR do topo, com a base trocada para a `main`, roda a conferência leve de novo e entra verde |

Quem escreve direto na `main` hoje (conferido nos workflows e no registro de pushes de 16 a 18/12/2026): só a "Cópia
diária do n8n" (pelo `github-actions[bot]`) e o orquestrador, no `.github/backup-agora` (pela conta do Jean). Os dois
estão nos repositórios do desenho B.

### Por que dois desenhos, e por que sem exceção para ninguém

- **A Action não entra na lista de exceção.** A ideia inicial era um "tudo por PR" em todos, com exceção (bypass) para
  o GitHub Actions. A documentação do GitHub lista como exceção os papéis (o admin do repositório, por exemplo), os
  usuários, as equipes, os GitHub Apps instalados e o Dependabot, e não fala do `GITHUB_TOKEN`. Os relatos de quem
  tentou dizem que ele não pode entrar: o `GITHUB_TOKEN` é a instalação de um app que o próprio GitHub instala, e não
  aparece na lista. Por isso, com o "tudo por PR" ligado, o commit `[backup]` seria recusado. O desenho B é o que dá
  para ligar hoje sem parar a cópia; o caminho para o desenho A nesses dois está nas pendências (seção 5).
- **Sem exceção para o admin.** Tudo o que escreve nos repositórios (o orquestrador, os programadores, as sessões do
  Claude Code) entra pela conta do Jean, que é o admin. Uma exceção "sempre" para o admin deixaria passar qualquer push
  direto e qualquer Merge com a CI vermelha, e a regra não travaria nada. Sem exceção, o "tudo por PR" e a "CI verde"
  valem de verdade. Se um dia algo travar, o Jean desliga a regra em 4 toques (seção 4).
- **O jeito do Merge fica livre.** O orquestrador junta pela API com squash (`merge_method=squash`): desde 11/12 os PRs
  entram com um commit só, com "(#NN)" no título. A regra deixa os três jeitos ligados, para nada do orquestrador mudar.
  Os scripts `merge.sh` e `merge_maria.sh` do `saas-standards` passaram de `merge` para `squash` neste mesmo PR, para
  dizerem o mesmo que o orquestrador faz.
- **Só a conferência leve é obrigatória** (ADR 0016, item 2): é a única que roda em todo PR. Um check obrigatório que
  um `paths` deixa de rodar fica "esperando" para sempre e trava o Merge. Job pulado por `if:` conta como verde para o
  GitHub. E o nome do check obrigatório tem que ser único entre os workflows: no `avxautomacao`, o job `conferir` do
  `material.yml` é renomeado antes (seção 2.3).

Onde li (dezembro de 2026):

- documentação do GitHub, ["About rulesets"](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets): regras disponíveis em repositório público no GitHub Free; várias regras na
  mesma branch se somam e vale a mais rígida;
- documentação do GitHub, ["Creating rulesets for a repository"](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository): quem pode ser exceção e o caminho dos toques;
- registro de mudanças do GitHub, 07/05/2026: usuário individual como exceção em regra de repositório;
- registro de mudanças do GitHub, 10/09/2025: a exceção do tipo "exempt";
- relatos da comunidade (a discussão 25305 do GitHub, a Issue 31 do `hossain-khan/social-sync` e o artigo "Let GitHub
  Actions Push to a Protected Branch", do pyor.review): o `GITHUB_TOKEN` não entra na lista de exceção. Isto não está
  escrito na documentação oficial; por isso o desenho não depende dele.

## 2. O passo a passo no iPad

Use o Safari (o app do GitHub não tem a tela das regras). Entre já com a conta do GitHub. Em cada repositório:
abra o endereço, siga a receita dele e passe para o próximo.

### Receita A (o desenho completo)

1. Abra o endereço do repositório (cada um tem o seu bloco, abaixo). A tela é a "Rulesets".
2. Toque em "New ruleset" e depois em "New branch ruleset".
3. Em "Ruleset Name", cole o nome:

   ```
   main: tudo por PR
   ```

4. Em "Enforcement status", troque "Disabled" por "Active".
5. Em "Bypass list", não adicione nada.
6. Em "Target branches", toque em "Add target" e escolha "Include default branch".
7. Em "Rules", deixe assim:
   - marcado: "Restrict deletions" (já vem marcado);
   - marcado: "Require a pull request before merging". Dentro dele: "Required approvals" em **0**; desmarcados:
     "Dismiss stale pull request approvals when new commits are pushed", "Require review from Code Owners",
     "Require approval of the most recent reviewable push" e "Require conversation resolution before merging"; em
     "Allowed merge methods", os três marcados (Merge, Squash e Rebase);
   - marcado: "Block force pushes" (já vem marcado);
   - **só no `rxsync` e no `avxautomacao`**: marcado "Require status checks to pass". Dentro dele: desmarcado
     "Require branches to be up to date before merging"; toque em "Add checks", cole o nome do check do repositório
     (o bloco dele, abaixo), toque no resultado e, se aparecer a escolha da origem, escolha "GitHub Actions";
   - todo o resto desmarcado (Restrict creations, Restrict updates, Require linear history, Require deployments to
     succeed, Require signed commits, Require code scanning results e os outros que aparecerem).
8. Toque em "Create" no fim da página.
9. Confira que a regra aparece na lista com "Active".

### Receita B (só o básico)

1. Abra o endereço do repositório (bloco abaixo).
2. Toque em "New ruleset" e depois em "New branch ruleset".
3. Em "Ruleset Name", cole o nome:

   ```
   main: sem apagar e sem forçar
   ```

4. Em "Enforcement status", troque "Disabled" por "Active".
5. Em "Bypass list", não adicione nada.
6. Em "Target branches", toque em "Add target" e escolha "Include default branch".
7. Em "Rules", deixe marcados só "Restrict deletions" e "Block force pushes" (os dois já vêm marcados). Tudo o resto
   desmarcado, principalmente "Require a pull request before merging" e "Require status checks to pass", que parariam a
   cópia diária.
8. Toque em "Create" no fim da página.
9. Confira que a regra aparece na lista com "Active".

### 2.1 `saas-standards` (receita A, sem check)

```
https://github.com/BlushingMoonlight/saas-standards/settings/rules
```

Sem "Require status checks to pass": este repositório não tem CI. Daqui em diante, o orquestrador muda o
`saas-standards` também por PR (o commit direto do ADR 0007 deixa de passar).

### 2.2 `rxsync` (receita A, com check)

```
https://github.com/BlushingMoonlight/rxsync/settings/rules
```

O check (a conferência leve, do workflow "Conferir pull request"):

```
conferir
```

### 2.3 `avxautomacao` (receita A, com check)

```
https://github.com/BlushingMoonlight/avxautomacao/settings/rules
```

O check (a conferência leve, do workflow "Conferir pull request"):

```
conferir
```

Ligue o "Require status checks to pass" no `avxautomacao` só depois do Merge do PR que renomeia o job `conferir` do
`material.yml` (BlushingMoonlight/avxautomacao#99): o nome do check obrigatório tem que ser único entre os workflows
(documentação do GitHub, "About protected branches"). Antes disso, os outros itens da receita A podem ser ligados.

### 2.4 `marialuisa-painel` (receita A, sem check)

```
https://github.com/BlushingMoonlight/marialuisa-painel/settings/rules
```

Sem "Require status checks to pass": este repositório não tem CI.

### 2.5 `rxsync-sistema` (receita B)

```
https://github.com/BlushingMoonlight/rxsync-sistema/settings/rules
```

### 2.6 `marialuisa-sistema` (receita B)

```
https://github.com/BlushingMoonlight/marialuisa-sistema/settings/rules
```

### 2.7 Último passo

Mande ao orquestrador, no app do Claude:

```
Liguei a proteção da main nos 6 repositórios. Confira pela seção 3 do docs/protecao-da-main.md.
```

Quando o `rxsync-sistema` e o `marialuisa-sistema` passarem para o desenho A (seção 5), os checks deles serão estes,
para quando chegar a hora: no `rxsync-sistema`, `conferir`; no `marialuisa-sistema`, `verificar`.

## 3. Como conferir depois que ligou

Quem confere é o orquestrador; o Jean não precisa fazer nada aqui.

1. **As regras estão no ar.** Para cada repositório, o orquestrador lê as regras ativas da `main` pela API:
   `gh api repos/BlushingMoonlight/<repositório>/rules/branches/main --jq '.[].type'`. Tem que aparecer `deletion` e
   `non_fast_forward` nos 6; `pull_request` nos 4 do desenho A; `required_status_checks` no `rxsync` e no
   `avxautomacao`.
2. **O push direto é recusado** (desenho A). O orquestrador tenta empurrar um commit de teste direto na `main` do
   `marialuisa-painel` (o menor dos quatro). Tem que voltar a recusa do GitHub ("GH013: Repository rule violations",
   com "Changes must be made through a pull request"). Nada entra; não há o que desfazer.
3. **O Merge continua.** O próximo PR do `rxsync` ou do `avxautomacao` com a CI verde entra pelo Merge do orquestrador como hoje.
   Se a CI estiver vermelha, a API responde que o check obrigatório não passou, e o Merge não acontece.
4. **O backup continua** (desenho B). No dia seguinte, a "Cópia diária do n8n" grava o commit `[backup]` na `main` do
   `rxsync-sistema` e do `marialuisa-sistema` como sempre. O toque em `.github/backup-agora` também passa.
5. **Apagar e forçar são recusados** (os 6). O orquestrador não testa isso de propósito: o item 1 já mostra as duas
   regras ativas, e um teste de verdade arriscaria a `main`.

## 4. Como desfazer se algo travar

Em qualquer repositório, em 4 toques:

1. Abra o endereço do repositório (o mesmo da seção 2).
2. Toque no nome da regra ("main: tudo por PR" ou "main: sem apagar e sem forçar").
3. Em "Enforcement status", troque "Active" por "Disabled".
4. Toque em "Save changes" no fim da página.

A regra fica guardada, só desligada: para religar, os mesmos toques com "Active". Para apagar de vez, abra a regra, toque no
botão de três pontos à direita do nome e em "Delete ruleset".

Sinais de que algo travou: o orquestrador avisa que um Merge com a CI verde foi recusado, ou a cópia diária não gravou
o `[backup]`. Antes de desligar, peça a ele para ler o motivo: a própria recusa do GitHub diz qual regra barrou.

## 5. Pendências (não fazem parte desta proteção)

1. **O desenho A no `rxsync-sistema` e no `marialuisa-sistema`.** Precisa de um PR em cada um: a "Cópia diária do n8n"
   passa a gravar com um GitHub App próprio (o `actions/create-github-app-token`, com o app na lista de exceção), ou a
   abrir um PR em vez de gravar direto; e o pedido de cópia nova vira o "Run workflow" da própria Action (o
   `backup.yml` já aceita), no lugar do toque em `.github/backup-agora`. Depois, a receita A com o check de cada um.
2. **Alinhar o resto depois que o Jean ligar:** o ADR 0007 (que diz que a `main` não é protegida e que o orquestrador
   commita direto no `saas-standards`), o `standards/workflow.md` e o `orquestrador/LEIA-ME.md`.
3. **O "conferir" pulado no `rxsync` e no `rxsync-sistema`.** Na troca só da descrição do PR, o job pula com o mesmo
   nome, `conferir`, e o GitHub conta o pulado como verde: um vermelho seguido de uma edição da descrição apareceria
   verde para a regra (o Merge do orquestrador exige a última rodada que de fato rodou verde e não cai nisso). O `marialuisa-sistema` já resolveu igual na
   DEC-431 (o job pulado ganha outro nome).
4. **O `dinamica-corrida`:** volta à conversa quando o Actions dele voltar. Sendo privado, a regra precisa de um plano
   pago do GitHub; no Free, só repositório público tem.
