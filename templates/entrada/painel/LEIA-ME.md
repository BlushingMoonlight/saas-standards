# O kit do painel (a entrada dos clientes e dos usuários)

A entrada do painel de qualquer empresa do ecossistema, pronta para copiar: o código no e-mail, a passkey (o Face ID
ou a digital) oferecida depois da primeira entrada ("Agora não" é permitido), o "lembrar este aparelho" (abre direto,
0 toques), o "Sair de todos os aparelhos" e o "Criar conta", que grava o lead já no primeiro passo. A decisão é o
[ADR 0022](../../../adr/0022-entrada-padrao.md); o fluxo, o [`fluxo.md`](../fluxo.md); as telas, os passos e os textos
são os do [protótipo](../prototipo/index.html) que o Jean aprovou em 15/12/2026 (a parte "Kit do painel"). O irmão é o
[kit da Central](../central/LEIA-ME.md): tudo o que é igual (o código no e-mail, o aparelho lembrado, a passkey, o
caminho do "Não consigo entrar", os limites por e-mail, por aparelho e por IP) veio de lá.

## O que muda em relação à Central

| | Central | Painel |
|---|---|---|
| Passkey | obrigatória | oferecida ("Agora não"; não pergunta de novo no aparelho por 30 dias) |
| Código no e-mail numa conta com passkey | não entra sozinho (pede um código de recuperação) | entra |
| Códigos de recuperação e emergência por SQL | sim | não (o código no e-mail sempre volta) |
| Aparelho lembrado | ainda pede o Face ID | abre direto (0 toques) |
| Sessão sem uso | 30 minutos | 2 horas (ADR 0022, Q2) |
| Quem entra | o dono (SQL num PR) e os administradores | o dono da conta (quem criou, ou quem a Central convidou) e a equipe (convite do dono) |
| Criar conta e lead | não | sim |
| Última chave | não sai | sai (o código continua entrando) |

## O que vem no kit

| Arquivo | O que é |
|---|---|
| `index.html`, `entrada.css`, `entrada.js` | As telas: Entrar, Criar conta, Não consigo entrar e as três saídas, Código, Ativar o Face ID, Tirar as chaves antigas, Antes de entrar (o aceite do convidado), e dentro: Segurança › Aparelhos, Chaves de acesso e Trocar o e-mail, e Pessoas (só o dono: "Convidar", "Trocar o e-mail" e "Remover"). A marca são as variáveis no topo do `entrada.css`. |
| `n8n/NN - Sistema - Entrada do painel.json` | O workflow: a lista fechada de ações, a assinatura da passkey com o `crypto`, uma função fixa do banco, os e-mails só para o endereço do banco, e o nó "Avisar a Maria (desligado)", sem endereço e sem chave. |
| `sql/NNN_painel_entrada.sql` | O esquema `painel_entrada`: as contas, as pessoas, os leads e toda a regra. Pode rodar de novo. |
| `teste/rodar.sh`, `teste/teste.sql`, `teste/workflow.mjs` | O teste do SQL num Postgres local (que some no fim) e o dos nós de código do workflow. |
| `capturas/` | As telas a 390 px e 820 px, com dados inventados. |

## Criar conta: todo cadastro é um lead (brainstorm, 5.1)

- **O mínimo, como o cadastro progressivo da RXSync** (DEC-263, DEC-265, DEC-270 e DEC-280 do `rxsync-sistema`): o
  nome, o e-mail, o WhatsApp e um aceite (os Termos e a Política, com as versões da config), e o código no e-mail. A
  conta nasce com isso; o resto a empresa pede depois, dentro do painel.
- **O lead fica no primeiro passo**, mesmo que a pessoa pare no código: o nome, o e-mail, o WhatsApp (só os dígitos), o
  aceite, a origem (sem o que vem depois do `?`), a campanha (`utm_campaign`), o IP e a base legal (procedimentos
  preliminares do contrato, LGPD, art. 7º, V). A conta criada muda o lead para `conta_criada`. O lead que parou sai
  depois de `lead_dias` sem novidade (30, como a RXSync).
- **Quem parou retoma de onde parou:** o e-mail do lead começado, digitado em Entrar, recebe o código que termina a
  conta, com a mesma resposta na página; nada do lead (o nome, o WhatsApp e o aceite, digitados antes de alguém provar
  o e-mail) passa à conta, e a pessoa aceita no primeiro acesso. A cadência de lembretes (a Maria, o e-mail) é de cada empresa.
- **A entrada de quem já tem conta não gera lead** (ADR 0022, Q5). O e-mail que já tem conta recebe, no "Criar conta",
  a mesma resposta na página e um e-mail que diz onde entrar, sem código.
- **A Maria (ADR 0014):** nasce desligada. Com a config `maria = ligada`, a resposta leva o lead ao nó "Avisar a
  Maria", que a empresa liga com o endereço e a chave dela nas credenciais do n8n (nunca no repositório).

## A segurança, em uma linha cada

- O código no e-mail: 6 dígitos, 10 minutos, uso único, 5 erros. **Os limites de envio contam por e-mail e por quem
  pede** (o aparelho lembrado, senão o IP): 1 por minuto, 3 por hora e 10 por dia; mais um teto de 30 por dia por
  e-mail (para a caixa não ser inundada; o aparelho lembrado não conta) e de 20 por hora por IP, somando os e-mails.
  Quem gasta os envios de um e-mail de fora não trava o código da pessoa num aparelho novo (saas-standards#112).
- O limite de erros vale por aparelho lembrado, por e-mail e por IP, nunca para todos (o mesmo da Central). A
  lembrança errada conta erro no IP, e o desafio da passkey tem um teto de 60 por hora por IP. A passkey certa nunca
  para pelo bloqueio, e só o desafio gasto com a resposta errada conta erro (saas-standards#111).
- **O convidado aceita os Termos no primeiro acesso** (a equipe e o titular convidado pela Central): a tela "Antes de
  entrar" vem antes de tudo, e o banco recusa as outras ações até o aceite, que grava quando e as versões. O evento
  `painel-entrou` da página só sai depois do aceite.
- **Nada diz quem é cliente:** o "Criar conta", o "Convidar", o "Trocar o e-mail" e a troca pelo dono respondem igual
  quando o e-mail já tem conta (com um código que nunca vale, quando há código), e só o dono daquele e-mail recebe o
  aviso. O "Convidar" e a troca pelo dono passam pelos limites de envio e por um teto de 20 por dia por conta. **A lista
  de Pessoas também não diz:** o convidado que já entra noutra conta fica numa tabela própria (`convites`) e aparece
  como "Convidado", igual a quem não tem conta, com um id sorteado do mesmo formato (o `ref`, nas duas tabelas), os
  mesmos campos e a ordem pelo e-mail (nunca pela data); a troca do e-mail de alguém da equipe para um e-mail que já tem conta
  tira o antigo e mostra o novo como convidado, igual a uma troca comum. Se o e-mail ficar livre no prazo do convite (a
  pessoa saiu da outra conta), a primeira entrada pelo código vira o convite de verdade.
- **Remover alguém da equipe** (Pessoas › "Remover", só o dono, com a confirmação recente do Face ID, ou a entrada
  pelo código há pouco em quem não tem chave): a pessoa perde a entrada na hora (as sessões, os aparelhos lembrados, os
  códigos em aberto e as chaves dela saem) e recebe um aviso; o convite ainda não usado só deixa de valer. **O e-mail de
  quem saiu fica livre** para criar conta ou ser convidado de novo (o e-mail é único só entre quem não saiu), e o
  convite que venceu sem uso também não trava o e-mail. A pessoa removida fica no banco só para o histórico e sai na
  limpeza 12 meses depois (NIST SP 800-63B-4, a invalidação dos autenticadores; OWASP, Session Management).
- No "Criar conta", o nome e o WhatsApp de um pedido só chegam ao lead com o código certo (antes, ninguém provou que é
  dono do e-mail); o lead novo fica gravado já no primeiro passo.
- E-mail que não existe recebe a mesma resposta, no mesmo tempo, e nenhum e-mail.
- **Trocar o e-mail:** a própria pessoa, em Segurança › "Trocar o e-mail" (pede o Face ID de agora, ou a entrada pelo
  código há menos de 10 minutos; o código vai ao e-mail novo); o dono, para alguém da equipe, em Pessoas; a Central da
  empresa, para o dono que perdeu o e-mail (`painel_entrada.dono_trocar_email`). **O e-mail antigo sempre recebe o
  aviso** (saas-standards#112).
- **Perdi o aparelho:** entra pelo código, ativa o Face ID e a tela oferece na hora "Tirar as chaves antigas" (a do
  aparelho perdido), em vez de deixar para Segurança (saas-standards#112).
- O banco guarda só os resumos dos códigos, das sessões e das lembranças; a lembrança muda a cada uso, e a cópia de uma
  antiga esquece o aparelho e avisa. A sessão dura 8 horas no máximo e cai com 2 horas sem uso. O registro, 12 meses.

## Como uma empresa copia e liga

1. **Copie a pasta** para o site da empresa (as telas, na pasta do painel) e para o `-sistema` dela (o `n8n/` e o `sql/`).
2. **Troque a marca:** "Clínica Exemplo" no `index.html`, os links dos Termos e da Política no "Criar conta" e no "Antes de entrar" e as
   variáveis do topo do `entrada.css`.
3. **Troque o endereço do n8n** em três lugares: o `ENDERECO` do `entrada.js`, o `connect-src` da CSP no `index.html`
   e o `allowedOrigins` do nó "Webhook (entrada)" (este com o endereço do painel).
4. **Troque o banco:** os valores da `config` marcados com `TROQUE` (o domínio, o endereço, a marca e as versões do
   aceite) e a credencial "Postgres (TROQUE)" (o banco do projeto dela no Dokploy, ADR 0012).
5. **Troque o e-mail:** a credencial "Resend (TROQUE)" e o remetente do nó "Mandar o e-mail".
6. **Dê os números:** o `NN` na faixa 00–09 do n8n da empresa e o `NNN` no próximo número livre do `sql/` dela.
7. **Libere o `crypto` no n8n:** `NODE_FUNCTION_ALLOW_BUILTIN=crypto`.
8. **Ligue a limpeza:** `SELECT painel_entrada.limpar();` uma vez por dia.
9. **A Política da empresa** diz o lead, a base legal e o prazo, no mesmo PR que liga o kit.
10. **Confira que o Traefik grava o `X-Real-Ip`.** Os limites por IP contam **só** pelo `x-real-ip`, o cabeçalho que o
   proxy de confiança (o Traefik do Dokploy) grava com o IP da conexão; o `x-forwarded-for` nunca conta, porque quem
   pede escreve o que quiser nele. Sem o `x-real-ip` (ou fora do formato de um IP), o IP fica vazio e todos esses
   pedidos contam juntos no mesmo limite: ninguém fura o limite, mas as pessoas se bloqueiam umas às outras. O Traefik
   do Dokploy apaga os `X-Forwarded-*` e o `X-Real-Ip` que chegam de fora e grava o IP da conexão, **desde que o ponto
   de entrada não confie no pedido**
   ([Traefik, Forwarded Headers](https://doc.traefik.io/traefik/routing/entrypoints/#forwarded-headers)). Como conferir,
   antes de ligar a entrada:
   - no Dokploy, em Traefik › `traefik.yml`, os `entryPoints` `web` e `websecure` **não** têm
     `forwardedHeaders.insecure: true`, e o `forwardedHeaders.trustedIPs`, se existir, tem só os IPs de um proxy ou CDN
     que fica na frente (nunca uma faixa larga como `0.0.0.0/0`);
   - a prova, uma vez: no n8n, abra o workflow `NN - Sistema - Entrada do painel`, toque no nó "Webhook (entrada)" e em "Listen for
     test event"; mande um POST ao endereço de teste com o cabeçalho falso
     `curl -X POST -H 'x-real-ip: 203.0.113.9' -H 'x-forwarded-for: 203.0.113.9' https://<n8n da empresa>/webhook-test/<caminho>`
     (do computador ou de um atalho do app Atalhos). No nó, em Headers, tem de aparecer o `x-real-ip`, e com o IP de
     verdade de quem mandou (o mesmo que um site de "qual é o meu IP" mostra naquele aparelho), nunca o `203.0.113.9`.
     Se ele não aparecer, o Traefik não está gravando o cabeçalho (o n8n não passa por ele, ou há outro proxy na
     frente que não o repassa): corrija antes de ligar. Se vier o falso, corrija o `traefik.yml` antes de ligar.
   Refaça a prova depois de mexer no Traefik, no domínio ou num proxy/CDN na frente.
11. **Prove no aparelho de verdade:** criar conta, entrar pelo código, ativar o Face ID, sair, entrar com o Face ID e
    abrir de novo (lembrado), num iPhone, num iPad e num Android.

## Como rodar os testes

```
su postgres -c "bash templates/entrada/painel/teste/rodar.sh"
node templates/entrada/painel/teste/workflow.mjs
```

O `rodar.sh` também prova a atualização: num banco novo, roda o SQL da `main` (o que uma empresa já rodou) e depois o
novo, duas vezes, e o mesmo teste. Ele pega o SQL da `main` pelo git (`origin/main`); fora do repositório, passe o
arquivo antigo em `SQL_ANTERIOR=/caminho/do/NNN_painel_entrada.sql`.

Os casos: criar conta (o lead no primeiro passo, a conta com o mínimo, o e-mail que já tem conta, a Maria desligada e
ligada), entrar (o código, o Face ID oferecido, o lembrado em 0 toques, a cópia, a passkey, as 2 horas), os limites de
envio por quem pede, muitas tentativas, trocar o e-mail (o próprio, o da equipe e o do dono pela Central, com o aviso
ao antigo), perdi o aparelho (tirar as chaves antigas), sair de todos, a limpeza do lead, a lista de Pessoas que não diz
quem é cliente, os Termos do convidado no primeiro acesso, a retomada do "Criar conta" pelo Entrar, a passkey que o
bloqueio não para (só o desafio gasto conta erro) e remover alguém da equipe (o normal, o pedido do Face ID e os erros; a entrada que cai na hora; o e-mail
livre para criar conta e para um convite novo; o convite pendente que vira de verdade; o convite vencido; a limpeza).
