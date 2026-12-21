# A entrada padrão: o fluxo (o passo 1 dos dois kits)

O fluxo da entrada que vale igual em todas as Centrais (o dono e os administradores) e em todos os painéis (os clientes
e os usuários), na regra do [`standards/fluxograma.md`](../../standards/fluxograma.md): telas, passos, dados e toques,
sem visual. A pesquisa está em [`orquestrador/pesquisas/entrada-padrao.md`](../../orquestrador/pesquisas/entrada-padrao.md)
e a decisão no [ADR 0022](../../adr/0022-entrada-padrao.md), aceito pelo Jean em 15/12/2026 com as sugestões das
questões Q1 a Q6; este fluxo foi aprovado junto. O protótipo em HTML saiu em [`prototipo/`](prototipo/index.html) e o Jean o aprovou em 15/12/2026; o kit da Central
saiu em [`central/`](central/LEIA-ME.md), e o kit do painel, em [`painel/`](painel/LEIA-ME.md).

Contagem de toques: no iPhone e no iPad, a partir da página aberta. "Digitar" conta como um toque no campo; o código
de 6 dígitos que o iOS e o Android sugerem no teclado conta como um toque.

## 1. O mapa

```mermaid
flowchart TD
  A([Abrir a Central ou o painel]) --> L{Aparelho lembrado?}
  L -->|sim, no painel| S([Dentro])
  L -->|sim, na Central| F
  L -->|não| E[Tela Entrar: e-mail]
  E -->|passkey sugerida no teclado| F[Face ID / digital]
  F --> S
  E -->|Continuar| C[Tela Código: 6 dígitos no e-mail]
  E -->|Não consigo entrar| N[Tela Não consigo entrar]
  N -->|Não recebi o código| NR[Spam, e-mail certo, reenviar com espera] --> C
  N -->|Perdi o aparelho ou o Face ID| E
  N -->|Perdi o acesso ao e-mail| NE[Administrador: o dono troca o e-mail; dono: Face ID ou a emergência]
  C -->|conta com passkey, na Central| CR[Recuperar: código de recuperação]
  C -->|certo| O{Já tem passkey neste aparelho?}
  CR --> O
  O -->|não| P[Tela Ativar o Face ID]
  O -->|sim| S
  P -->|Ativar| S
  P -->|Agora não, só no painel| S
  S --> SG[Segurança: aparelhos e chaves]
  SG -->|Esquecer um / Sair de todos| E
```

## 2. As telas

Uma tela por passo, uma ação principal em cada uma (o resto é ligação discreta). Os nomes abaixo são o texto que a
pessoa lê; o kit usa os mesmos em todas as empresas.

| Tela | O que mostra | Ação principal | Outras ações |
|---|---|---|---|
| **Entrar** | o campo "E-mail" (com o preenchimento automático de passkey ligado) | "Continuar" | "Não consigo entrar"; no painel, "Criar conta" |
| **Não consigo entrar** | "O que aconteceu?" e as três saídas: "Não recebi o código", "Perdi o aparelho ou o Face ID", "Perdi o acesso ao e-mail" (seção 5) | — (a escolha é a ação) | "Voltar para Entrar" |
| **Código** | "Se este e-mail tiver acesso à Central, mandamos um código de 6 dígitos para j•••@exemplo.com.br" e o campo do código | "Entrar" | "Mandar outro código" (depois de 60 s); "Usar outro e-mail"; "Não recebi o código" |
| **Ativar o Face ID** | "Da próxima vez, entre só com o Face ID" (no Android, "com a digital") | "Ativar o Face ID" | no painel, "Agora não"; na Central, não tem: é obrigatório |
| **Códigos de recuperação** (só a Central, uma vez) | os 10 códigos, para guardar fora do aparelho | "Já guardei" | "Copiar" |
| **Recuperar** (só a Central) | o campo "Código de recuperação" | "Entrar" | "Não tenho nenhum código" (explica a emergência, seção 6) |
| **Segurança › Aparelhos** | a lista: aparelho, como entrou (Face ID, código, lembrado), último uso, cidade aproximada | "Sair de todos os aparelhos" | "Esquecer" em cada um; "Chaves de acesso": a lista das passkeys, com "Remover" |
| **Pessoas** (só o dono) | a lista: e-mail, papel, convite e até quando vale; o campo "E-mail de quem convidar" | "Convidar" | "Trocar o e-mail" e "Remover" em quem já entra; "Remover" no convite (seção 6.1) |

## 3. Entrar

| Passo | Quem | O que acontece | Dado lido | Dado gravado |
|---|---|---|---|---|
| 1 | página | abre e, se tem lembrança no aparelho, manda `retomar` | `localStorage`: a lembrança | — |
| 2 | n8n + banco | lembrança certa e no prazo: sessão nova e lembrança nova (muda a cada uso, folga de 24 h para a rede, cópia esquece e avisa: o esquema da RXSync) | resumo da lembrança | sessão, lembrança nova, registro |
| 3 | página | sem lembrança: tela **Entrar**; o teclado oferece a passkey do domínio, se houver | — | — |
| 4a | pessoa | toca na passkey sugerida + Face ID → `passkey_entrar` | — | — |
| 4b | n8n + banco | confere, na ordem da OWASP: o desafio (sorteado no banco, preso à aba, uso único, 5 minutos, apagado ao usar); o `type` (`webauthn.get`) e a origem do `clientDataJSON`; o `rpIdHash` igual ao SHA-256 do domínio; as marcas UP e UV ligadas (UV é o Face ID); que a credencial é da pessoa (`userHandle`); a assinatura sobre `authenticatorData` + SHA-256 do `clientDataJSON`; e o contador, aceitando 0 e 0 (a passkey sincronizada manda sempre 0) | chave pública, contador | sessão, lembrança, contador, registro |
| 5a | pessoa | sem passkey: digita o e-mail e toca "Continuar" → `entrar_email` | — | — |
| 5b | n8n + banco | e-mail conhecido: sorteia o código (10 minutos, uso único, 5 erros), manda só para o e-mail do banco e devolve um desafio preso à aba. E-mail desconhecido: responde igual, com um desafio que não vale (não diz se a conta existe). No painel, o e-mail desconhecido em "Criar conta" vira lead (seção 7) | pessoa pelo e-mail | código (resumo), desafio (resumo), registro |
| 6 | pessoa | digita ou toca no código sugerido → `entrar_codigo` | — | — |
| 7 | n8n + banco | código certo: sessão + lembrança; na Central, se a conta já tem passkey, o código sozinho não basta: vai para **Recuperar** (seção 5) | código, desafio | sessão, lembrança, registro, aviso de entrada nova |
| 8 | página + n8n | sem passkey neste aparelho: tela **Ativar o Face ID** → `passkey_criar` (desafio + `navigator.credentials.create`, `attestation: "none"`). Com `attestation: "none"`, o servidor confia na chave que a página manda; por isso o cadastro só vale logo depois de uma entrada completa (até 5 minutos), com desafio de uso único, `type` `webauthn.create`, a origem e o `rpIdHash` conferidos, e o e-mail "Chave de acesso nova" sai sempre. No primeiro acesso do dono, o código no e-mail sozinho cadastra a primeira passkey (é o ponto mais fraco; segura o aviso por e-mail) | sessão recente | passkey (id, chave pública, aparelho), registro, aviso |

**Toques:**

| Caso | Toques |
|---|---|
| Aparelho lembrado, painel | 0 (abre direto) |
| Aparelho lembrado, Central | 1 (Face ID: a lembrança só dispensa o e-mail e o código) |
| Com passkey | 2 (a sugestão + Face ID) |
| Primeira vez, painel (e-mail + código + ativar) | 5 (campo, "Continuar", código sugerido, "Entrar", "Ativar o Face ID" + Face ID) |
| Sem passkey e sem ativar, painel | 4 |

## 4. Lembrar este aparelho

- **Na Central, a lembrança não basta sozinha:** ela fica no `localStorage`, que qualquer script da página lê, e furaria a passkey obrigatória; o aparelho lembrado só pula o e-mail e o código e pede o Face ID (questão aberta Q3 do ADR).
- O aparelho fica lembrado **sempre que a entrada foi completa** (passkey ou código), sem perguntar, como a Central da
  RXSync faz hoje: a pergunta a cada entrada foi descartada pela RXSync (DEC-109) e o mercado também não pergunta mais.
- A lembrança é a de hoje: 64 letras no `localStorage`, o banco guarda só o resumo, muda a cada uso, 30 dias sem uso e
  90 no máximo; o mesmo prazo na Central e no painel (questão aberta Q2 do ADR).
- **A ação perigosa pede o Face ID de novo** (no lugar da "senha de novo" da Central da RXSync): na Central, o nível 3
  depois de 12 horas da última passkey; no painel, o que só o dono faz com dinheiro ou dados (cancelar, excluir a conta,
  trocar o e-mail de entrada). Sem passkey no aparelho, vale o código no e-mail.
- **A sessão** fica só na aba (`sessionStorage`): 8 horas no máximo, e o tempo sem uso igual nas duas (questão aberta
  Q2).

## 5. Recuperar o acesso ("Não consigo entrar")

Decisão do Jean de 15/12/2026: o "Não consigo entrar" tem o caminho de recuperação completo, no padrão do NIST SP
800-63B-4 (4.2, a recuperação de conta), da OWASP (Forgot Password e Authentication Cheat Sheets) e dos grandes produtos
(Google, Apple, Microsoft e GitHub). A pesquisa, com as fontes, está no
[ADR 0022](../../adr/0022-entrada-padrao.md), seção "Andamento". **A resposta nunca diz se o e-mail tem conta.**

"Não consigo entrar" (na tela Entrar) abre uma tela com as três saídas; cada uma explica e leva ao caminho certo:

| Saída | Painel | Central | Toques até o caminho |
|---|---|---|---|
| **Não recebi o código** | conferir o spam, o lixo eletrônico e a aba Promoções; conferir o e-mail digitado ("o código só vai para um e-mail que tem acesso"); "Mandar outro código" (1 por minuto, 3 por hora: o último é o que vale) | igual | 2 ("Não consigo entrar", "Não recebi o código"); também direto da tela Código (1) |
| **Perdi o aparelho ou o Face ID** | trocou de iPhone com a mesma conta Apple: a passkey vem pelo iCloud; senão, e-mail + código → entra → **Ativar o Face ID** de novo | e-mail + código **e** um código de recuperação → entra → ativa o Face ID → **10 códigos novos** (os antigos deixam de valer); os outros aparelhos saem; a chave do aparelho perdido sai em Segurança › Chaves de acesso | 3 + o caminho do código |
| **Perdi o acesso ao e-mail** | o dono da conta (ou a Central) troca o e-mail de entrada | **administrador:** o dono troca o e-mail de entrada dele em Pessoas › "Trocar o e-mail" (o dono é o contato de recuperação; pede o Face ID do dono; as chaves, os aparelhos e os códigos do e-mail antigo saem; o convite vai para o novo e vale 7 dias). **Dono com o Face ID:** entra normalmente (a passkey não pede o e-mail) e troca o e-mail por SQL num PR (seção 6). **Dono sem o Face ID e sem o e-mail:** a emergência da seção 6 | 2 |

- Os 10 **códigos de recuperação** são só da Central (o dono e os administradores): 16 letras cada (80 bits; o NIST pede
  64 ou mais), mostrados uma vez, guardados no banco só como resumo lento com sal (bcrypt), cada um de uso único;
  "Gerar códigos novos" em Segurança pede o Face ID e cancela os antigos. **Depois de entrar por um código de
  recuperação, a lista inteira é trocada** por 10 novos ao ativar o Face ID (o NIST, 4.2.1.1: o código usado sai e outro
  é dado no lugar).
- Na Central, a recuperação é sempre de **dois fatores de recuperação diferentes** (o código no e-mail, que o NIST chama
  de "issued recovery code", e um código de recuperação guardado, o "saved recovery code"): o NIST, 4.2, aceita isso
  para o nível AAL2. O e-mail sozinho nunca abre uma conta que tem passkey.
- Toda recuperação avisa (o aviso de entrada nova, no canal de avisos de cada empresa), encerra as outras sessões e
  esquece os outros aparelhos lembrados.
- **A resposta nunca diz se o e-mail tem conta** (OWASP): o e-mail desconhecido recebe a mesma resposta, o mesmo
  desafio (que não vale), os mesmos limites e o mesmo tempo (o workflow responde a página antes de mandar o e-mail); a
  tela Código diz "Se este e-mail tiver acesso à Central, mandamos um código…".
- **Os limites de envio contam por e-mail e por quem pede** (saas-standards#112): por e-mail e pelo aparelho lembrado
  (senão, pelo IP), 1 código por minuto, 3 por hora e 10 por dia; por e-mail, de todos os aparelhos desconhecidos
  juntos, 30 por dia (para a caixa não ser inundada); por IP, somando os e-mails, 20 por hora. Assim, quem gasta os
  envios de um e-mail de fora não trava o código da pessoa num aparelho novo nem no aparelho lembrado dela. Na tela
  Código, o de 3 por hora diz "Já mandamos 3 códigos nesta hora."; os outros dizem "Muitas tentativas." e "Espere um
  pouco e tente de novo." (decisão do Jean de 21/12/2026), e o "Mandar outro código às …" mostra a hora.
- **Toda troca de e-mail avisa também o e-mail antigo** (saas-standards#112): o dono que troca o e-mail de um
  administrador (Central) ou de alguém da equipe (painel), a própria pessoa que troca o dela (painel, em Segurança ›
  "Trocar o e-mail", com o código no e-mail novo) e a Central da empresa que troca o do dono do painel.
- **A chave do aparelho perdido sai na hora** (saas-standards#112): depois de uma recuperação (Central) ou de entrar
  pelo código em "Perdi o aparelho ou o Face ID" (painel), logo depois de ativar o Face ID, a tela "Tirar as chaves
  antigas?" lista as chaves de antes e tira todas com um toque; a nova fica ("Agora não" deixa para Segurança).
- **O limite de erros vale por e-mail, por aparelho e por IP, nunca para todos** (decisão do Jean de 15/12/2026; a OWASP
  conta pela conta e separa o aparelho conhecido, o "device cookie"; o NIST, 3.2.2, aceita o IP como sinal de risco):

  | Contador | Quem conta | Limite | O que para |
  |---|---|---|---|
  | **Aparelho lembrado** (a lembrança válida da pessoa) | os erros daquele aparelho | 5 em 15 minutos | só aquele aparelho, 15 minutos |
  | **E-mail**, de aparelhos desconhecidos | os erros naquele e-mail (com conta ou não) | 10 em 15 minutos | aquele e-mail, só para os aparelhos desconhecidos, 15 minutos |
  | **IP**, de aparelhos desconhecidos, com folga larga | os erros daquele IP | 50 em 15 minutos | aquele IP, só para os aparelhos desconhecidos, 15 minutos (a rede do celular põe muita gente atrás do mesmo IP) |

  Cada desafio de código ainda morre com 5 erros. **A passkey nunca para pelo bloqueio** (decisão do Jean de 21/12/2026,
  saas-standards#111): ela resiste a phishing e não se adivinha, então nenhum contador recusa a passkey certa, e só
  conta erro o pedido que gastou um desafio válido (o POST com uma credencial qualquer, sem desafio, é recusado sem
  contar; o desafio tem o teto de 60 por hora por IP). Assim, quem erra de propósito no e-mail do dono não trava o iPad lembrado dele nem o Face ID dele, e o erro
  de um e-mail não trava o de outro.

## 6. Definir o dono (a Central)

O dono não fica escondido num segredo do GitHub nem numa variável do n8n: fica no banco da empresa, gravado por um SQL
num PR do repositório `-sistema` dela, como a RXSync já faz com o `central_acesso.usuario`.

| Passo | Quem | O que acontece |
|---|---|---|
| 1 | PR | o SQL `NNN_dono.sql` do kit grava o e-mail do dono (o arquivo diz "dono" e o PR diz isso no título) |
| 2 | dono | abre a Central: **Entrar** → e-mail → **Código** → **Ativar o Face ID** (obrigatório) → **Códigos de recuperação** → dentro |
| 3 | dono | convida administradores em Pessoas › "Convidar" (e-mail; o convite vale 7 dias); o administrador entra pelo mesmo caminho do passo 2 |
| Trocar o dono | PR | outro SQL troca o e-mail: as sessões, as lembranças, as passkeys e os códigos do dono antigo saem; aviso aos dois e-mails |
| Emergência | PR | um SQL com a função de reinício do kit (como o `rx_central_reiniciar` da RXSync): apaga as passkeys, os códigos e as sessões do dono; depois, o passo 2 de novo |

No painel, o dono é quem criou a conta (o cadastro progressivo) ou quem a Central convidou (na AVX, o titular da casa).
Ele convida a equipe ou os moradores pelo mesmo "Convidar".

**O convidado aceita os Termos no primeiro acesso** (só o painel; decisão do Jean de 21/12/2026): quem entra sem ter
aceitado (a equipe convidada pelo dono e o titular convidado pela Central) vê a tela **Antes de entrar** antes de tudo,
até do Face ID: a marca "Li e aceito os Termos e a Política de Privacidade" (começa desmarcada) e "Aceitar e entrar"
(2 toques), ou "Sair". O banco recusa as outras ações até o aceite (`aceitar_termos`) e grava quando e as versões
(a config `aceite`), como no "Criar conta"; o registro guarda o evento `aceite`.

### 6.1 Pessoas: convidar, trocar o e-mail e remover (o dono)

O dono cuida de quem entra, em Pessoas (na Central, os administradores; no painel, a equipe). O desenho segue o que os
grandes produtos fazem ao tirar alguém de uma organização (o [GitHub](https://docs.github.com/en/organizations/managing-membership-in-your-organization/removing-a-member-from-your-organization)
corta o acesso na hora e o e-mail pode ser convidado de novo), a [OWASP Session Management](https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html)
(a sessão é encerrada no servidor, não só na página) e a [NIST SP 800-63B-4](https://csrc.nist.gov/pubs/sp/800/63/B/4/final)
(os autenticadores de quem sai deixam de valer). Pedido em 15/12/2026 pelo Jean (as pendências da saas-standards#113).

| Ação | Quem | O que acontece | Toques |
|---|---|---|---|
| "Convidar" | dono | o convite vai ao e-mail e vale 7 dias; a pessoa aparece na lista como convidada | 4 (menu, Pessoas, e-mail, "Convidar") |
| "Trocar o e-mail" (só quem já entra) | dono | seção 5 ("Perdi o acesso ao e-mail"); o e-mail antigo recebe o aviso | 5 + Face ID |
| "Remover" | dono | janela própria de confirmação (nunca o `confirm()` do navegador) → pede o Face ID (no painel, a confirmação recente: o Face ID, ou a entrada pelo código há pouco em quem não tem chave) → **a pessoa perde a entrada na hora:** as sessões abertas, os aparelhos lembrados, os códigos em aberto e as chaves dela saem (na Central, também os códigos de recuperação); ela recebe um aviso no e-mail. O convite ainda não usado só deixa de valer, sem aviso. | 4 + Face ID |

- **O e-mail de quem saiu fica livre:** um e-mail entra numa conta só, mas a regra vale só entre quem não saiu. Depois de
  removido, o e-mail pode criar conta nova (painel) ou ser convidado de novo (os dois kits). O convite da equipe que
  venceu sem uso também não trava o e-mail.
- **O histórico fica:** a pessoa removida continua no banco, com quando e quem removeu, e o registro guarda o evento; ela
  sai na limpeza 12 meses depois (o mesmo prazo do registro). O dono não sai por aqui (na Central, só por SQL num PR; no
  painel, a Central da empresa troca o e-mail dele).
- **A lista não diz quem é cliente (painel):** convidar um e-mail que já entra noutra conta responde igual e grava um
  convite pendente numa tabela própria, que aparece na lista como "Convidado", igual a quem não tem conta; só o dono
  daquele e-mail recebe o aviso de que já entra noutra conta. Nada na resposta diz de qual tabela veio: o id é sorteado
  nas duas (e de novo a cada troca de e-mail), o nome só vai de quem já entra e a ordem é pelo e-mail. A troca do e-mail de alguém da equipe para um e-mail que
  já tem conta faz o mesmo: o e-mail antigo sai, com tudo dele, e o novo aparece como convidado. Se o e-mail ficar
  livre no prazo, a primeira entrada pelo código vira o convite de verdade. Na Central (só do dono), o "Convidar" diz
  que o e-mail já está na lista.
- **Na lista:** quem já entra tem "Trocar o e-mail" e "Remover"; o convite tem só "Remover" (o convite errado sai e
  outro é feito).
- **Os estados da janela "Remover":** confirmando (o que sai e que o e-mail fica livre), a espera ("Removendo.", com a
  ação travada até o banco responder), o erro (o Face ID não confirmou; não deu certo agora) e o pronto (a lista sem a
  pessoa, com "saiu").

## 7. A conta começada é um lead (só o painel)

"Criar conta" pede o mínimo do cadastro progressivo da RXSync (o nome, o e-mail, o WhatsApp e um aceite; DEC-280 do
`rxsync-sistema`) e grava o lead no primeiro passo (com a origem, a campanha e a base legal), mesmo que a pessoa pare
no código; o código certo cria a conta e o dono, e o resto a empresa pede depois, dentro do painel. A Maria fica sabendo
pela API dela (brainstorm, 5.1; ADR 0014), por um ponto de ligação que nasce desligado. A entrada de quem já tem conta
não gera lead (Q5); o e-mail que já tem conta recebe a mesma resposta na página e um e-mail que diz onde entrar.

| Passo | Quem | O que acontece | Toques |
|---|---|---|---|
| 1 | pessoa | Entrar › "Criar conta" | 1 |
| 2 | pessoa | o nome, o e-mail, o WhatsApp, o aceite e "Continuar" → `conta_pedir` (o lead fica gravado) | 5 |
| 3 | pessoa | o código sugerido e "Entrar" → `conta_confirmar` (a conta nasce, o aparelho fica lembrado) | 2 |
| 4 | pessoa | "Ativar o Face ID" ou "Agora não" | 1 |

**Quem parou no código retoma de onde parou** (decisão do Jean de 21/12/2026): o e-mail digitado em **Entrar** de quem
tem o lead começado (e ainda nenhuma conta) recebe o código que termina a conta ("Para terminar, o código é …"); o
"Entrar" da tela Código cria a conta. A página recebe a mesma resposta de um e-mail sem conta (nada diz quem é lead).
Nada do lead passa à conta: o nome, o WhatsApp e o aceite foram digitados antes de alguém provar o e-mail, talvez por
outra pessoa. A conta nasce sem eles, a pessoa vê **Antes de entrar** (seção 6), e o resto o painel pede depois. Toques: o e-mail e "Continuar" (2), o código e
"Entrar" (2). A cadência de lembretes para quem parou (a Maria, o e-mail) continua de cada empresa.

## 8. Sair

| Ação | Onde | O que acontece | Toques |
|---|---|---|---|
| "Sair" | menu da conta | encerra a sessão e esquece este aparelho | 2 |
| "Esquecer" um aparelho | Segurança › Aparelhos | encerra as sessões e a lembrança daquele aparelho | 3 |
| "Sair de todos os aparelhos" | Segurança › Aparelhos | janela própria de confirmação (nunca o `confirm()` do navegador): encerra todas as sessões, inclusive esta, e esquece todos os aparelhos; as passkeys ficam (são da pessoa); aviso de segurança | 3 |
| "Remover" uma passkey | Segurança › Chaves de acesso | pede o Face ID; a última passkey da Central não sai sem outra no lugar | 3 + Face ID |

## 9. O que o kit grava (os dados, sem SQL ainda)

- **pessoas:** e-mail (único só entre quem não saiu), papel (dono, administrador, equipe, morador), situação, convite,
  quando e quem removeu;
- **convites pendentes** (painel): a conta, o e-mail que já entra noutra conta, quem convidou e o prazo;
- **passkeys:** o id da credencial, a chave pública, o contador, o aparelho, criada e último uso;
- **códigos:** o resumo do código, o resumo do desafio, o prazo, os erros, para quê (entrar, recuperar, convite);
- **lembranças e sessões:** só os resumos, os prazos, o aparelho e o IP;
- **códigos de recuperação** (Central): só os resumos e quando cada um foi usado;
- **registro** (12 meses): entrada, entrada errada e o motivo, bloqueio, recuperação, passkey criada ou removida,
  sair de todos, pessoa removida. Nunca o código, a lembrança, a sessão nem a chave.

Uma função fixa no banco por ação, chamada por um workflow do n8n (a faixa de cada empresa), nunca SQL montado com o
pedido; o e-mail sai direto do workflow, só para o endereço do banco.
