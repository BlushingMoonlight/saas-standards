# ADR 0022 — A entrada padrão: passkey, código no e-mail e os dois kits

- **Status:** aceito (o Jean aceitou as sugestões das questões Q1 a Q6 em 15/12/2026)
- **Data:** 2026-12-15 (horário de Brasília)

## Contexto

O Jean decidiu em 06/12/2026 (brainstorm, seção 5) que as telas e o método de entrar são iguais em todas as Centrais
(o dono e os administradores) e em todos os painéis (os clientes e os usuários), com dois kits prontos para copiar em
`templates/`: o da Central e o do painel, cada um com as telas em HTML, o workflow do n8n e o SQL. Mesmo método, mesma
recuperação, mesmo "lembrar este aparelho", mesmo jeito de definir o dono.

Hoje só a RXSync tem entrada pronta: senha + código no e-mail + "lembrar este aparelho", na Central (workflow 04) e no
painel (workflow 29), com diferenças sem motivo entre as duas. A pesquisa
([`orquestrador/pesquisas/entrada-padrao.md`](../orquestrador/pesquisas/entrada-padrao.md)) mostrou três fatos que
mudam o desenho:

1. a NIST SP 800-63B-4 (final, 2025) **tirou o e-mail dos canais aceitos como segundo fator**: "senha + código no
   e-mail" não é dois fatores; quem tem a caixa de e-mail entra (a RXSync já anotou isso como risco aceito, DEC-186);
2. a **passkey sincronizada** (iCloud e Google) entrou na norma, resiste a phishing e virou o padrão da Microsoft (contas
   novas sem senha desde 05/2025) e do Google;
3. a passkey funciona no GitHub Pages com o n8n atrás: a página só chama o navegador, e o n8n confere a assinatura com o
   `crypto` do Node, que a RXSync já ligou (DEC-228). Os dois motivos que tiraram a passkey da Central da RXSync em
   outubro (DEC-109: o n8n sem `crypto` e a ativação em cada aparelho) já não existem.

## Decisão

1. **A entrada do dia a dia é a passkey** ("Entrar com Face ID"; no Android, a digital), nas Centrais e nos painéis.
2. **O código no e-mail** (6 dígitos, 10 minutos, uso único, 5 erros) é a entrada de quem ainda não tem passkey e o
   caminho de recuperação. **A senha sai dos kits** (questão Q1).
3. **Central:** a passkey é obrigatória para o dono e os administradores; o código no e-mail sozinho não entra numa conta
   que já tem passkey: a recuperação pede também um dos 10 códigos de recuperação. **Painel:** a passkey é oferecida
   depois da primeira entrada ("Agora não" é permitido).
4. **Lembrar este aparelho:** sempre, depois de uma entrada completa (na Central, o aparelho lembrado ainda pede o Face ID: a lembrança no `localStorage` sozinha furaria a passkey obrigatória), com o esquema de hoje da RXSync (a lembrança muda a
   cada uso, o banco guarda só o resumo, folga de rede, cópia esquece e avisa); o mesmo prazo na Central e no painel. A
   ação perigosa pede o Face ID de novo.
5. **O dono é definido no banco, por um SQL num PR do `-sistema`** da empresa (como o `central_acesso.usuario` da
   RXSync), nunca por um segredo do GitHub nem por uma variável do n8n; a emergência é outro SQL por PR, com a função de
   reinício do kit. Os administradores e a equipe entram por convite.
6. **Sair de todos os aparelhos** e "Esquecer" um, em Segurança › Aparelhos, iguais em todo lugar; as passkeys ficam
   (são da pessoa) e saem uma a uma, em Segurança › Chaves de acesso.
7. **A conta começada no painel é um lead** (brainstorm, 5.1), contado à Maria pela API dela (ADR 0014).
8. **Os kits:** `templates/entrada/central/` e `templates/entrada/painel/`, cada um com as telas em HTML (só tokens),
   o workflow do n8n (uma função fixa no banco por ação, o e-mail só para o endereço do banco) e o SQL no modelo do
   `sql/` de cada empresa. O fluxo está em [`templates/entrada/fluxo.md`](../templates/entrada/fluxo.md).
9. **A ordem:** o Jean aprova o fluxo e este ADR → protótipo em HTML testado no iPad, no iPhone e num Android → os kits
   → cada empresa adota na segunda etapa, por plano próprio e por PR no repositório dela (a RXSync primeiro, porque já
   tem o miolo; a AVX troca a entrada dela pelos kits).

## Consequências

- **Melhora:** a entrada do dia a dia vira 2 toques (a sugestão + o Face ID), resistente a phishing, sem senha para
  esquecer; o Jean entra igual em todas as Centrais; uma empresa nova copia o kit em vez de escrever do zero; a régua
  segue a norma atual em vez de um risco aceito.
- **Piora ou custa:** a passkey depende da conta Apple ou Google da pessoa (quem perde tudo volta pelo e-mail, e na
  Central também pelos códigos de recuperação); cada n8n que adotar o kit precisa do `crypto` ligado
  (`NODE_FUNCTION_ALLOW_BUILTIN=crypto`), o que é mudança no serviço do n8n de cada projeto, pelo Jean; a migração da
  RXSync mexe em contas de clínicas em uso e precisa de plano próprio (as senhas de hoje continuam até a troca).
- **Fica para depois:** a mesma passkey em vários domínios de uma empresa (o "Related Origin Requests", ainda sem o
  Firefox); o risco já anotado da Central e do painel no mesmo domínio do site com o Google Analytics (a passkey reduz,
  porque pede o Face ID, mas não some).

## As questões que o Jean respondeu (15/12/2026)

Cada uma tinha uma sugestão do orquestrador; o Jean aceitou todas ("pode as sugestões"). Valem como estão abaixo.

- **Q1. A senha sai?** Sugestão: **sim** nos kits (entrada pela passkey ou pelo código). Na RXSync, a senha das clínicas
  de hoje continua até a migração, que avisa cada uma.
- **Q2. Os prazos iguais:** sessão de 8 horas no máximo; sem uso, **30 minutos na Central e 2 horas no painel** (hoje já
  é assim; a Central guarda mais coisa sensível); a lembrança, 30 dias sem uso e 90 no máximo nas duas. Sugestão: assim.
- **Q3. A passkey obrigatória na Central?** Sugestão: **sim**, com os 10 códigos de recuperação guardados fora do iPad
  (impressos ou no app de senhas), e o aparelho lembrado da Central pedindo o Face ID ao abrir. A alternativa é aceitar o código no e-mail sozinho e a lembrança sozinha, como hoje.
- **Q4. O código de recuperação esquecido:** sugestão: a emergência é só o SQL por PR (o GitHub do Jean vira o último
  fator), sem caminho pelo e-mail.
- **Q5. O lead de toda conta começada:** sugestão: só no painel e só no "Criar conta"; a entrada de quem já tem conta não
  gera lead.
- **Q6. O protótipo:** sugestão: um protótipo só, com as duas variantes (Central e painel), testado pelo Jean no iPad e
  no iPhone antes dos kits.

## Fontes

As da pesquisa: [NIST SP 800-63B-4](https://csrc.nist.gov/pubs/sp/800/63/B/4/final),
[o registro de mudanças](https://pages.nist.gov/800-63-4/sp800-63b/changelog),
[OWASP Passkey Security Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Passkey_Security_Cheat_Sheet.html),
[OWASP Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html),
[Microsoft, 01/05/2025](https://www.microsoft.com/en-us/security/blog/2025/05/01/pushing-passkeys-forward-microsofts-latest-updates-for-simpler-safer-sign-ins/),
[web.dev: Related Origin Requests](https://web.dev/articles/webauthn-related-origin-requests). Na RXSync: DEC-058, DEC-095,
DEC-097, DEC-109, DEC-186, DEC-203 e DEC-228 do rxsync-sistema.

## Andamento

- **15/12/2026:** o Jean aceitou o fluxo e este ADR.
- **15/12/2026:** o protótipo em HTML saiu, em [`templates/entrada/prototipo/`](../templates/entrada/prototipo/index.html):
  as telas do fluxo nos dois kits (Central e painel), cada uma com o caso normal, o de erro e o de espera, num visual
  neutro (a cor, a fonte e os cantos são variáveis no topo do arquivo, para cada empresa pôr a sua marca), com as
  capturas a 390 px e 820 px em `templates/entrada/prototipo/capturas/`. É só tela: nada chama o navegador nem o n8n.
- **15/12/2026, 21h52:** o Jean aprovou o protótipo; as telas, os passos, os textos e os estados dele valem para os kits.
- **16/12/2026:** o kit da Central (o dono e os administradores) saiu, em
  [`templates/entrada/central/`](../templates/entrada/central/LEIA-ME.md): as telas a partir do protótipo (com as
  variáveis da marca no topo do `entrada.css`), o workflow `NN - Sistema - Entrada da Central` (ele só chama as
  funções do banco e confere a assinatura da passkey com o `crypto` do Node), o SQL (o esquema `central_entrada`, com a
  regra toda no banco), o SQL do dono e o do reinício (sempre num PR do `-sistema`, nunca num segredo do GitHub), o
  teste do SQL num Postgres local (o caso normal, o código errado, o vencido, muitas tentativas, o aparelho lembrado e
  sair de todos, e também a recuperação e o dono), o teste do workflow e o LEIA-ME de como uma empresa copia e liga. A prova real da passkey (o
  `getPublicKey()` e o contador 0 no iPhone, no iPad e no Android) fica para a primeira empresa que ligar o kit, com o
  n8n de verdade.
- **15/12/2026, 22h25, duas decisões do Jean sobre o kit da Central** (saíram no kit, no fluxo e no protótipo em
  16/12/2026):
  1. **O "Não consigo entrar" ganhou o caminho de recuperação completo**, com a pesquisa primeiro. As fontes e o que cada
     uma pede: o [NIST SP 800-63B-4](https://pages.nist.gov/800-63-4/sp800-63b/events/) (4.2, a recuperação: os códigos
     guardados com 64 bits ou mais, resumo de mão única, limite de tentativas e um código novo no lugar do usado; o
     código mandado por e-mail; os contatos de recuperação; no AAL2, dois códigos de métodos diferentes; aviso a cada
     recuperação); a [OWASP Forgot Password](https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html)
     (a mesma resposta e o mesmo tempo para a conta que existe e a que não existe; limite por conta; nunca travar a conta
     por pedidos de recuperação); a [OWASP Authentication](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html)
     (o limite conta pela conta, sem virar negação de serviço); e o
     [GitHub](https://docs.github.com/en/authentication/securing-your-account-with-two-factor-authentication-2fa/recovering-your-account-if-you-lose-your-2fa-credentials)
     (os códigos de recuperação primeiro; a passkey dispensa a senha; sem nenhum fator, o suporte não devolve a conta),
     como o Google, a Apple e a Microsoft (conferir o spam e reenviar com espera; a passkey sincronizada volta no aparelho
     novo da mesma conta). O que saiu: a tela "Não consigo entrar" com as três saídas (não recebi o código; perdi o
     aparelho ou o Face ID; perdi o acesso ao e-mail), os códigos de recuperação com 16 letras (80 bits; antes eram 40),
     a lista trocada inteira depois de uma recuperação, a troca do e-mail do administrador pelo dono (o contato de
     recuperação dele, com o Face ID do dono) e a tela Código que não afirma ter mandado ("Se este e-mail tiver acesso…").
     O dono continua sem e-mail escondido num segredo do GitHub: com o Face ID, ele entra sem o e-mail; sem nada, é a
     emergência por SQL num PR (Q4).
  2. **O limite de erros deixou de valer para todos:** antes, 20 erros em 1 hora paravam a entrada de todos por 15
     minutos, e alguém de fora podia travar a entrada do dono de propósito. Agora conta por aparelho lembrado (5 erros em
     15 minutos param só ele), por e-mail para os aparelhos desconhecidos (10 em 15 minutos) e por IP com folga larga
     (50 em 15 minutos), como a OWASP (o "device cookie") e o NIST (3.2.2) pedem; a passkey nunca para pelo e-mail. O
     teste do SQL prova que o erro de um não trava o outro. O detalhe está na seção 5 do
     [`fluxo.md`](../templates/entrada/fluxo.md).
- **16/12/2026:** o kit do painel (os clientes e os usuários) saiu, em
  [`templates/entrada/painel/`](../templates/entrada/painel/LEIA-ME.md), no mesmo jeito do da Central e com tudo o que é
  igual vindo de lá: as telas do protótipo (com as capturas a 390 px e 820 px), o workflow
  `NN - Sistema - Entrada do painel`, o SQL (o esquema `painel_entrada`: as contas, as pessoas, os leads e a regra
  toda), o teste do SQL num Postgres local, o do workflow e o LEIA-ME. O que é só do painel: a passkey oferecida
  ("Agora não"), o código que entra mesmo com passkey, o aparelho lembrado que abre direto, 2 horas sem uso, a equipe
  por convite do dono, e o **"Criar conta" que captura o lead** (brainstorm, seção 5.1): o mínimo do cadastro
  progressivo da RXSync (o nome, o e-mail, o WhatsApp, um aceite e o código), o lead gravado no primeiro passo mesmo que
  a pessoa pare, com a origem e a base legal, e o aviso à Maria por um ponto de ligação desligado, sem chave e sem
  endereço. Saíram junto, nos dois kits, as três pendências da saas-standards#112: os limites de envio do código também
  por quem pede (o aparelho lembrado ou o IP); o aviso também ao e-mail antigo em toda troca de e-mail; e a tela "Tirar
  as chaves antigas?" logo depois da recuperação. **Ficou de fora:** a prova real no iPhone, no iPad e no Android (com
  a primeira empresa que ligar); a regra da RXSync de um teste por WhatsApp (é do negócio dela, não da entrada); a
  cadência da Maria e do e-mail para quem parou (de cada empresa); e a adoção por cada empresa, na segunda etapa (decisão 9).
- **16/12/2026, as pendências dos kits que ficaram da saas-standards#113** (o Jean pediu em 15/12/2026 tudo no padrão,
  certo e sem atalho), primeiro no fluxo ([`fluxo.md`](../templates/entrada/fluxo.md), seção 6.1), depois no protótipo
  (os casos novos de Pessoas › "Remover" nos dois kits: o normal, a confirmação, a espera, o erro e o pronto), nos kits
  e nos testes:
  1. **Remover alguém de Pessoas**, nos dois kits (a equipe no painel; os administradores na Central): só o dono, com a
     confirmação do Face ID; a pessoa perde a entrada na hora (as sessões, os aparelhos lembrados, os códigos em aberto
     e as chaves; na Central, também os códigos de recuperação) e recebe um aviso; o convite não usado só deixa de
     valer. **O e-mail de quem saiu fica livre** (o e-mail é único só entre quem não saiu): ele cria conta nova (painel)
     ou é convidado de novo (os dois), e o convite da equipe que venceu sem uso também não trava o e-mail. A pessoa
     removida fica só para o histórico e sai na limpeza 12 meses depois. As fontes: a
     [OWASP Session Management](https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html) (a
     sessão termina no servidor), a [NIST SP 800-63B-4](https://csrc.nist.gov/pubs/sp/800/63/B/4/final) (os
     autenticadores de quem sai deixam de valer) e o
     [GitHub](https://docs.github.com/en/organizations/managing-membership-in-your-organization/removing-a-member-from-your-organization)
     (o acesso cai na hora e o ex-membro pode ser convidado de novo,
     [reinstating a former member](https://docs.github.com/en/organizations/managing-membership-in-your-organization/reinstating-a-former-member-of-your-organization)).
  2. **A lista de Pessoas do painel não diz quem é cliente:** o convidado que já tem conta noutra fica numa tabela
     própria (`painel_entrada.convites`, como o revisor da #113 sugeriu) e aparece como "Convidado", igual a quem não
     tem, com a resposta igual nos dois casos (o id é um `ref` sorteado nas duas tabelas e de novo a cada troca de
     e-mail; o nome só de quem já entra; a ordem pelo e-mail); a troca do e-mail de alguém da equipe para um e-mail que
     já tem conta faz o mesmo. O `ja_entra` continua na Central, que só a empresa usa. Se o e-mail ficar livre no
     prazo, a primeira entrada pelo código vira o convite de verdade
     ([OWASP Authentication](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html), as
     respostas que não revelam a conta).
  3. O código morto do `r.ja_entra` saiu do `entrada.js` do painel (o banco não devolve mais isso ali); o "Convidar"
     ganhou as mensagens de pronto, de espera (o limite) e de erro.
  4. **O passo do Traefik** entrou na lista de instalação dos dois LEIA-ME (o passo 10), com o como conferir: o
     `traefik.yml` sem `forwardedHeaders.insecure` nem uma faixa larga em `trustedIPs`, e a prova com um `X-Real-Ip`
     falso no endereço de teste do webhook
     ([Traefik, Forwarded Headers](https://doc.traefik.io/traefik/routing/entrypoints/#forwarded-headers)).
  5. O `rodar.sh` dos dois kits passou a provar também a atualização: o SQL da `main` (o que uma empresa já rodou) e
     depois o novo, com o mesmo teste.
- **19/12/2026, o kit da Central endurecido** (saas-standards#111, as sugestões do revisor):
  1. **A config incompleta recusa:** sem o `rp_id` e a `origem` certos (o domínio e o https dele ou de um subdomínio
     dele), o SQL não instala e a entrada recusa todo pedido; a comparação do `rpIdHash` não passa mais calada com um
     valor vazio.
  2. **O "Remover" de uma chave trava a pessoa:** dois pedidos ao mesmo tempo, de dois aparelhos, esperam um pelo outro,
     e a conta nunca fica sem nenhuma chave (o `rodar.sh` prova com duas conexões de verdade).
  3. **A chave da passkey nova é a do `authenticatorData`:** o workflow lê a chave COSE de lá (ES256, RS256 e Ed25519),
     compara com a que a página mandou e o algoritmo, e só ele manda o `chave_ok`, que o banco exige
     ([WebAuthn, o registro de uma credencial](https://www.w3.org/TR/webauthn-3/#sctn-registering-a-new-credential)).
  4. **O usuário do banco do n8n só executa** as quatro funções da porta (`pedido`, `passkey_chave`, `passkey_entrar` e
     `limpar`), que rodam com os direitos do dono do esquema e o `search_path` fixo
     ([Postgres, SECURITY DEFINER](https://www.postgresql.org/docs/current/sql-createfunction.html#SQL-CREATEFUNCTION-SECURITY)).
  5. **A página não abre dentro de um frame:** o `entrada.js` a deixa vazia; o cabeçalho `frame-ancestors 'none'` fica
     para o servidor que puder mandá-lo
     ([OWASP Clickjacking](https://cheatsheetseries.owasp.org/cheatsheets/Clickjacking_Defense_Cheat_Sheet.html)).
  6. **A limpeza diária** é o workflow `NN - Sistema - Limpeza da Central` do kit (no n8n da empresa, que alcança o
     banco sem porta pública), todo dia às 3h17.
  7. **A cidade aproximada em Aparelhos** sai do banco, pela tabela `central_entrada.ip_cidades` (faixas de IP), sem
     mandar o IP a nenhum serviço; o kit chega com ela vazia, e a lista fica sem a cidade até a base ser decidida.
- **19/12/2026, o IP só do `X-Real-Ip`** (os dois kits): o "Conferir o pedido" usa só o `x-real-ip`, que o Traefik do
  Dokploy grava com o IP da conexão, e não cai mais no `x-forwarded-for`, que quem pede escreve; sem ele (ou fora do
  formato de um IP), o IP fica vazio e os pedidos contam juntos no limite, que fica mais rígido, nunca mais frouxo. O
  passo 10 dos dois LEIA-ME diz como provar na instalação que o `x-real-ip` chega e é o de verdade; o `workflow.mjs`
  dos dois kits prova que o `x-forwarded-for` sozinho não vira IP
  ([Traefik, Forwarded Headers](https://doc.traefik.io/traefik/routing/entrypoints/#forwarded-headers)).
- **21/12/2026, as três decisões do Jean** (os pontos em aberto da saas-standards#111 e da #113), no fluxo
  ([`fluxo.md`](../templates/entrada/fluxo.md), seções 5, 6 e 7), nos kits e nos testes:
  1. **A passkey e o bloqueio** (os dois kits): só conta erro o pedido que gastou um desafio válido (de uso único, 5
     minutos, com o teto de 60 por hora por IP); o POST com uma credencial qualquer, sem desafio, é recusado sem contar,
     e ninguém enche os contadores de graça. E o bloqueio (do aparelho lembrado ou do IP) nunca para a passkey certa,
     que resiste a phishing e não se adivinha; ele para só o código no e-mail.
  2. **O limite de envios com título:** no de 1 por minuto, no de 10 por dia e nos tetos por e-mail e por IP, a tela
     Código diz "Muitas tentativas." e "Espere um pouco e tente de novo." (o de 3 por hora continua o do protótipo).
  3. **No painel, o convidado aceita os Termos no primeiro acesso** (a equipe convidada pelo dono e o titular convidado
     pela Central): a tela "Antes de entrar" vem antes de tudo, até do Face ID, e o banco recusa as outras ações até o
     aceite, que grava quando e as versões. **E quem parou no "Criar conta" retoma de onde parou:** o e-mail digitado
     em Entrar recebe o código que termina a conta, com a mesma resposta de sempre na página; nada do lead (o nome, o
     WhatsApp e o aceite, digitados antes de alguém provar o e-mail) passa à conta, e a pessoa aceita no primeiro acesso.
