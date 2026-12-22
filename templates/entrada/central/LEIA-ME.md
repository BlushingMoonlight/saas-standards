# O kit da Central (a entrada do dono e dos administradores)

A entrada da Central de qualquer empresa do ecossistema, pronta para copiar: a passkey (o Face ID ou a digital) como
jeito normal de entrar, o código no e-mail para o primeiro acesso, os 10 códigos de recuperação, o "lembrar este
aparelho" e o "Sair de todos os aparelhos". A decisão é o [ADR 0022](../../../adr/0022-entrada-padrao.md); o fluxo, o
[`fluxo.md`](../fluxo.md); as telas, os passos, os textos e os estados são os do
[protótipo](../prototipo/index.html) que o Jean aprovou em 15/12/2026. O kit do painel (os clientes e os usuários)
está em [`templates/entrada/painel/`](../painel/LEIA-ME.md).

## O que vem no kit

| Arquivo | O que é |
|---|---|
| `index.html`, `entrada.css`, `entrada.js` | As telas (Entrar, Não consigo entrar e as três saídas dela, Código, Recuperar, Ativar o Face ID, Códigos de recuperação, Segurança e Pessoas, com "Trocar o e-mail" e "Remover" de um administrador). A marca são as variáveis no topo do `entrada.css`; nada de fonte nem script de fora. |
| `n8n/NN - Sistema - Entrada da Central.json` | O workflow: recebe o pedido da página, confere a assinatura da passkey e, na passkey nova, que a chave da página é a do `authenticatorData`, com o `crypto` do Node; chama as funções do banco e manda o e-mail que o banco devolver. Nenhuma regra mora nele. |
| `n8n/NN - Sistema - Limpeza da Central.json` | A rotina diária: todo dia às 3h17 chama `central_entrada.limpar()`, uma função fixa, sem nada de fora. A falha vai ao workflow de erro da empresa. |
| `sql/NNN_central_entrada.sql` | O esquema `central_entrada`: as tabelas e as funções com toda a regra (validades, limites, bloqueios, a conferência da passkey, as sessões). Pode rodar de novo. |
| `sql/NNN_central_dono.sql` | Define o dono (o e-mail e o primeiro nome), por PR no `-sistema` da empresa. |
| `sql/NNN_central_reiniciar.sql` | A emergência: o dono perdeu o aparelho e os 10 códigos. Apaga as chaves, as sessões, os aparelhos e os códigos dele; ele entra de novo pelo código no e-mail. |
| `teste/rodar.sh`, `teste/teste.sql` | O teste do SQL num Postgres local, que some no fim. |
| `teste/workflow.mjs` | O teste dos nós de código do workflow (a conferência do pedido, a da chave da passkey nova, a da assinatura e a separação dos e-mails) e da forma da limpeza, sem o n8n. |
| `capturas/` | As telas novas "Tirar as chaves antigas" e Pessoas › "Remover" (a lista e a espera), a 390 px e 820 px. |

## A segurança, em uma linha cada (o ADR 0022 e a pesquisa, NIST SP 800-63B e OWASP)

- O código no e-mail tem 6 dígitos, vale 10 minutos e uma vez, e aceita 5 erros. Os envios contam por e-mail e por quem
  pede (o aparelho lembrado, senão o IP): 1 por minuto, 3 por hora e 10 por dia; mais um teto de 30 por dia por e-mail
  (o aparelho lembrado não conta) e de 20 por hora por IP. Quem gasta os envios de fora não trava o código num aparelho
  novo (saas-standards#112). Na conta que já tem passkey, o código sozinho não entra: pede também um dos 10 códigos de recuperação.
- O limite de erros nunca vale para todos: 5 erros num aparelho lembrado param só ele; 10 erros num e-mail param esse
  e-mail só para os aparelhos desconhecidos; 50 erros num IP param esse IP só para os aparelhos desconhecidos; tudo por
  15 minutos. A passkey certa nunca para pelo bloqueio, e só o desafio gasto com a resposta errada conta erro (o pedido
  sem desafio é recusado sem contar; saas-standards#111). E-mail que não existe recebe a mesma resposta, no mesmo tempo (a página
  não diz se a conta existe) e nenhum e-mail.
- "Não consigo entrar" leva a três saídas: não recebi o código (o spam, o e-mail certo, reenviar com espera), perdi o
  aparelho ou o Face ID (o código no e-mail mais um código de recuperação; depois, 10 códigos novos) e perdi o acesso ao
  e-mail (o dono troca o e-mail do administrador, e o e-mail antigo recebe o aviso; o dono entra pelo Face ID ou pela
  emergência). Depois da recuperação, a tela oferece na hora "Tirar as chaves antigas" (a do aparelho perdido).
- Os códigos de recuperação têm 16 letras (80 bits, NIST SP 800-63B-4, 4.2.1.1). O banco guarda só o resumo dos
  códigos, das sessões e das lembranças (SHA-256; bcrypt com sal nos códigos de recuperação), nunca o valor; a lembrança nova fica em claro só até a página confirmar que a guardou. Ela muda a cada
  uso; a cópia de uma lembrança antiga esquece o aparelho e avisa por e-mail. Na Central, o aparelho lembrado ainda
  pede o Face ID.
- A passkey é obrigatória na Central e só é criada até 5 minutos depois de uma entrada completa, com o e-mail "Chave de
  acesso nova" sempre. Remover uma chave e gerar códigos novos pedem o Face ID de novo.
- A passkey nova só é gravada se a chave pública que a página mandou (`getPublicKey()`) for a mesma do
  `authenticatorData` (a chave COSE, com o mesmo algoritmo): o workflow confere e só ele manda o `chave_ok`, que o banco
  exige. Dois "Remover" ao mesmo tempo (de dois aparelhos) esperam um pelo outro: a trava da pessoa impede que a conta
  fique sem nenhuma chave.
- Sem o `rp_id` e a `origem` certos na `config` (o domínio e o https dele ou de um subdomínio dele), o SQL não instala e
  a entrada recusa todo pedido ("Tente de novo"): nada de comparação calada com um valor vazio.
- O usuário do banco do n8n só executa as quatro funções da porta (`pedido`, `passkey_chave`, `passkey_entrar` e
  `limpar`), que rodam com os direitos do dono do esquema e o `search_path` fixo; ele não lê nem grava nenhuma tabela.
- A página não abre dentro de um frame (contra o clique escondido): o `entrada.js` a deixa vazia. Onde o servidor do
  site puder mandar cabeçalhos, mande também o `frame-ancestors 'none'` (passo 3).
- A sessão dura 8 horas no máximo e cai com 30 minutos sem uso. O registro guarda 12 meses, sem nenhum segredo.
- O dono só muda por SQL num PR (nunca por um segredo do GitHub nem por uma variável do n8n); os administradores
  entram por convite do dono, que vale 7 dias.
- **Remover um administrador** (Pessoas › "Remover", só o dono, com o Face ID dele): a pessoa perde a entrada na hora
  (as sessões, os aparelhos lembrados, os códigos em aberto, as chaves e os códigos de recuperação dela saem) e recebe
  um aviso; o convite ainda não usado só deixa de valer. **O e-mail de quem saiu fica livre** para um convite novo (o
  e-mail é único só entre quem não saiu). A pessoa removida fica no banco só para o histórico e sai na limpeza 12 meses
  depois (NIST SP 800-63B-4, a invalidação dos autenticadores; OWASP, Session Management).

## Como uma empresa copia e liga

1. **Copie a pasta** para o repositório do site da empresa (as telas) e para o `-sistema` dela (o `n8n/` e o `sql/`).
   As telas podem ficar na pasta da Central do site, no endereço que a empresa escolher.
2. **Troque a marca:** o nome "Central Exemplo" no `index.html` (o título e as marcas das telas) e as cores, a fonte e
   os cantos nas variáveis do topo do `entrada.css`, pelos tokens da empresa.
3. **Troque o endereço do n8n** em três lugares, sempre o mesmo domínio: o `ENDERECO` no topo do `entrada.js`, o
   `connect-src` da CSP no `index.html` e, no workflow, o `allowedOrigins` do nó "Webhook (entrada)" (este último com o
   endereço da Central, não o do n8n). Se o servidor do site da empresa manda cabeçalhos (o GitHub Pages não manda),
   ponha nas telas da Central `Content-Security-Policy: frame-ancestors 'none'`; sem ele, o `entrada.js` já deixa a
   página vazia dentro de um frame.
4. **Troque o banco:** no `sql/NNN_central_entrada.sql`, os três valores da tabela `config` (o domínio da Central, o
   endereço dela e o nome que vai no assunto dos e-mails), marcados com `TROQUE`. No workflow, a credencial
   "Postgres (TROQUE)" pela do banco da empresa (o banco do projeto dela no Dokploy, separado do banco do n8n, ADR 0012).
   Sem o `rp_id` ou a `origem`, ou com a origem fora do domínio do `rp_id`, o SQL para com o erro "A config da Central
   está incompleta".
   **O usuário do n8n só executa as funções:** o SQL cria o grupo `central_entrada_executar` (sem login). Depois de
   rodar o SQL, no terminal do Postgres do projeto, crie o usuário com senha e ponha os dados dele na credencial
   "Postgres (TROQUE)" dos dois workflows (a senha fica só na credencial do n8n, nunca no repositório):
   `CREATE ROLE central_n8n LOGIN PASSWORD '<uma senha longa sorteada>' IN ROLE central_entrada_executar;`
   Por padrão, o Postgres deixa qualquer usuário conectar em qualquer banco, inclusive no banco do próprio n8n (ali o
   usuário novo não tem direito em tabela nenhuma, mas consegue entrar). Para fechar essa porta, no mesmo terminal:
   `REVOKE CONNECT ON DATABASE <o banco do n8n> FROM PUBLIC;` O dono do banco do n8n continua entrando. O Postgres é
   recurso compartilhado: combine com o Jean antes de rodar (ADR 0011).
5. **Troque o e-mail:** a credencial "Resend (TROQUE)" e o remetente do nó "Mandar o e-mail" pelos da empresa. Os textos
   dos e-mails são curtos de propósito: a empresa os põe na moldura dela (na RXSync, a da P12).
6. **Dê os números:** o `NN` de cada workflow na faixa 00–09 (Sistema) do n8n da empresa, e o `NNN` de cada SQL no próximo
   número livre da pasta `sql/` dela. Rode o `central_entrada` antes do dono.
7. **Libere o `crypto` no n8n:** a variável `NODE_FUNCTION_ALLOW_BUILTIN=crypto` no serviço do n8n (sem ela, o nó
   "Conferir a assinatura" falha e ninguém entra pela passkey, e o "Conferir o pedido" não confere a chave nova, e
   nenhuma passkey é criada).
8. **Defina o dono** com o `sql/NNN_central_dono.sql`, num PR no `-sistema` da empresa. Repositório público: combine
   com o Jean antes de escrever o e-mail real.
9. **Ligue a limpeza:** importe o `n8n/NN - Sistema - Limpeza da Central.json` no n8n da empresa (o mesmo do
   workflow da entrada; é lá que o banco é alcançado, sem porta pública, por isso não é uma Action do GitHub), dê o
   número `NN`, troque a credencial "Postgres (TROQUE)" pela do usuário do passo 4, escolha o workflow de erro da
   empresa em Settings › Error Workflow e ligue (Active). Todo dia às 3h17 ele chama `central_entrada.limpar()`
   (apaga os desafios vencidos, as sessões e as lembranças velhas, o registro com mais de 12 meses e a pessoa removida
   há 12 meses). Para conferir: no dia seguinte, em Executions, nenhuma execução com erro.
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
   - a prova, uma vez: no n8n, abra o workflow `NN - Sistema - Entrada da Central`, toque no nó "Webhook (entrada)" e em "Listen for
     test event"; mande um POST ao endereço de teste com o cabeçalho falso
     `curl -X POST -H 'x-real-ip: 203.0.113.9' -H 'x-forwarded-for: 203.0.113.9' https://<n8n da empresa>/webhook-test/<caminho>`
     (do computador ou de um atalho do app Atalhos). No nó, em Headers, tem de aparecer o `x-real-ip`, e com o IP de
     verdade de quem mandou (o mesmo que um site de "qual é o meu IP" mostra naquele aparelho), nunca o `203.0.113.9`.
     Se ele não aparecer, o Traefik não está gravando o cabeçalho (o n8n não passa por ele, ou há outro proxy na
     frente que não o repassa): corrija antes de ligar. Se vier o falso, corrija o `traefik.yml` antes de ligar.
   Refaça a prova depois de mexer no Traefik, no domínio ou num proxy/CDN na frente.
11. **Prove no aparelho de verdade:** entre pelo código, ative o Face ID, saia, entre de novo só com o Face ID, num
    iPhone, num iPad e num Android. Esta é a prova real da passkey que o kit ainda não teve.

12. **A cidade aproximada em Aparelhos (desligada):** a lista mostra "Itajaí (aprox.)" só quando a tabela
    `central_entrada.ip_cidades` tem faixas de IP (início, fim e cidade). A cidade sai do banco, pelo IP que ele já
    guarda; o IP nunca vai a um serviço de fora. O kit chega com a tabela vazia, e a lista fica sem a cidade. Como
    carregar a base (de onde ela vem, o crédito que ela pede e quem atualiza) ainda não está decidido: até lá, não
    carregue.

## Como rodar os testes

```
bash templates/entrada/central/teste/rodar.sh
node templates/entrada/central/teste/workflow.mjs
```

O `rodar.sh` também prova a atualização: num banco novo, roda o SQL da `main` (o que uma empresa já rodou) e depois o
novo, duas vezes, e o mesmo teste. Ele pega o SQL da `main` pelo git (`origin/main`); fora do repositório, passe o
arquivo antigo em `SQL_ANTERIOR=/caminho/do/NNN_central_entrada.sql`.

O primeiro precisa do Postgres 14 ou mais novo instalado (`initdb`, `pg_ctl`, `psql`) e roda o SQL duas vezes, para
conferir que ele pode rodar de novo. Os casos: o normal, o código errado, o código vencido, muitas tentativas, a conta
com passkey e a recuperação (com os 10 códigos novos depois dela), o erro de um que não trava o outro (o e-mail, o
aparelho lembrado e o IP), o aparelho lembrado, sair de todos, a troca do e-mail do administrador pelo dono, o dono e as
três pendências da saas-standards#112 (os limites de envio por quem pede, o aviso ao e-mail antigo e as chaves antigas)
e remover um administrador (o normal, o pedido do Face ID e os erros; a entrada que cai na hora; o e-mail livre para um
convite novo; a limpeza), a config incompleta que recusa tudo, a cidade aproximada pela base local, o usuário do n8n que
só executa as quatro funções da porta e, fora do `teste.sql`, a corrida de dois "Remover" ao mesmo tempo (dois
pedidos de verdade, em duas conexões). O `workflow.mjs` confere também a chave da passkey nova (a da página igual à do
`authenticatorData`, em ES256, RS256 e Ed25519, e as recusas) e a forma do workflow da limpeza.
