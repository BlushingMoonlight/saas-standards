# A entrada padrão: a pesquisa e o que existe hoje (15/12/2026)

O primeiro passo da entrada padrão (brainstorm, seção 5; decisão do Jean de 06/12/2026): a pesquisa (parte A), o que a
RXSync já tem (parte B) e o que dá para aproveitar (parte C). O fluxo está em
[`templates/entrada/fluxo.md`](../../templates/entrada/fluxo.md) e a recomendação, no
[ADR 0022](../../adr/0022-entrada-padrao.md) (aceito pelo Jean em 15/12/2026, com as sugestões). Os kits ainda não foram feitos:
entram depois do protótipo em HTML.

## Em uma frase

O mercado e as normas foram para a **passkey** (o Face ID do iPhone e a digital do Android, sem senha e sem código
que possa ser roubado); o **código no e-mail** continua sendo o jeito universal de começar e de recuperar o acesso,
mas não conta mais como segundo fator; e a senha fica como peça que dá trabalho e pouco protege. A passkey funciona num
site estático do GitHub Pages com o n8n atrás, no iPhone, no iPad e no Android, porque toda a conferência é feita no
servidor e o n8n já tem o `crypto` do Node ligado na RXSync (DEC-228 do rxsync-sistema).

## A. A pesquisa

### A.1 As normas

- **NIST SP 800-63B-4 (final, publicada em agosto de 2025; substitui a revisão 3 de 2020).** É a referência do governo americano e a
  que o mercado segue. O que muda para nós:
  - **o e-mail saiu da lista de canais aceitos como segundo fator** ("out-of-band"): o registro de mudanças diz que a
    revisão "removeu o e-mail como canal válido para autenticadores fora de banda" (seção 3.1.3). Na prática, "senha +
    código no e-mail" (o que a RXSync faz hoje) não é dois fatores pela régua nova: quem tem a caixa de e-mail troca a
    senha e entra (a RXSync já anotou isso como risco aceito, DEC-186, ponto 8 do mapa da Central);
  - **a passkey sincronizada entrou na norma**: o suplemento provisório que tratava dos "syncable authenticators" (as
    passkeys do iCloud e do Google) foi incorporado à 63B-4 em 01/08/2025; a passkey vale como autenticador forte e é
    resistente a phishing (o navegador só entrega a passkey ao domínio certo);
  - **senha:** no mínimo 15 caracteres quando a senha é o único fator (antes, 8), sem regra de "um número e um símbolo",
    sem troca periódica, conferida contra uma lista de senhas vazadas;
  - os prazos de sessão e de nova autenticação de cada nível ficam na seção 5.2 do texto final (a conferir na
    construção do kit; a pesquisa não trouxe os números com segurança).
  - Fontes: [SP 800-63B-4](https://csrc.nist.gov/pubs/sp/800/63/B/4/final),
    [registro de mudanças](https://pages.nist.gov/800-63-4/sp800-63b/changelog),
    [suplemento das passkeys, incorporado](https://csrc.nist.gov/pubs/sp/800/63/b/sup/final),
    [perguntas frequentes (15 caracteres)](https://pages.nist.gov/800-63-4-Implementation-Resources/faqs/).
- **OWASP.** Tem uma folha própria para quem constrói o lado do servidor da passkey (o "relying party"): o domínio da
  passkey (`rpId`) decide onde ela vale, o desafio é sorteado no servidor, de uso único e com prazo, e o contador e a
  origem são conferidos; e manda aplicar junto as folhas de autenticação, de sessão e de autorização de transações.
  Fontes: [Passkey Security Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Passkey_Security_Cheat_Sheet.html),
  [Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html),
  [Multifactor Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Multifactor_Authentication_Cheat_Sheet.html).

### A.2 Os quatro métodos lado a lado

| Método | Protege contra phishing | Toques no iPhone (entrar de novo) | Depende de | Serve para |
|---|---|---|---|---|
| **E-mail com código** (6 dígitos, 10 minutos) | não: o código pode ser repassado a um site falso | abrir o e-mail, copiar, colar (o iOS sugere o código do Mail no teclado) | a caixa de e-mail | começar a conta, recuperar o acesso, quem não tem passkey |
| **Senha + segundo fator** | não (o código do e-mail nem conta como fator na 63B-4); com app autenticador, só em parte | digitar a senha + o código | memória da pessoa, app autenticador | legado; o app autenticador já foi tirado da Central da RXSync (DEC-186) por dar trabalho |
| **Passkey (WebAuthn)** | **sim**: o navegador só usa no domínio certo | **1 toque + Face ID** | iCloud (Apple) ou Gerenciador de Senhas do Google; iOS 16+, Android 9+ | a entrada do dia a dia |
| **Link mágico** (link no e-mail) | não | abrir o e-mail e tocar no link | a caixa de e-mail | pouco: no iPhone, o link abre no Safari e não no app da Tela de Início, e a sessão nasce no lugar errado |

- O link mágico perde do código por causa do iPhone: o site da Tela de Início (o "app" do Jean e das clínicas) não
  recebe o link, que abre no Safari; o código digitado funciona em qualquer lugar e não depende de que aba abriu o
  e-mail. Os guias de mercado concordam que código e link têm a mesma fraqueza (podem ser repassados) e recomendam a
  passkey como principal, com código ou link de reserva
  ([SuperTokens](https://supertokens.com/blog/passkeys-vs-passwords-vs-magic-links),
  [MojoAuth, 2026](https://mojoauth.com/blog/the-developers-practical-guide-to-passwordless-authentication-in-2026)).
  São opiniões de fornecedor; a base normativa é a 63B-4 e a OWASP acima.

### A.3 O que os grandes fazem hoje

- **Microsoft:** desde 01/05/2025, toda conta nova nasce **sem senha** (passkey como padrão), e a tela de entrada
  oferece primeiro o método mais forte que a conta tem
  ([Microsoft Security Blog](https://www.microsoft.com/en-us/security/blog/2025/05/01/pushing-passkeys-forward-microsofts-latest-updates-for-simpler-safer-sign-ins/)).
- **Google:** a passkey é a opção padrão das contas pessoais desde 2023
  ([The Hacker News](https://thehackernews.com/2025/05/microsoft-sets-passkeys-default-for-new.html), citando o anúncio).
- **O padrão de mercado que se repete:** criar a conta com o e-mail e um código; logo depois, oferecer "entrar com Face
  ID" (criar a passkey) uma vez; nas próximas, a passkey; o código no e-mail fica de reserva e para recuperar.

### A.4 O que funciona no GitHub Pages com o n8n atrás

- **A passkey não precisa de servidor de página:** a página estática chama `navigator.credentials.create()` e `.get()`;
  só precisa de HTTPS (o Pages já tem) e de o domínio da passkey (`rpId`) ser o domínio do site (por exemplo,
  `rxsync.com.br`). O desafio é sorteado no banco, a página o recebe do n8n, e a resposta assinada volta ao n8n.
- **A conferência fica no n8n:** um nó Code com o `crypto` do Node confere a assinatura (ES256, que é o que o iPhone e
  o Android usam; RS256 para o Windows Hello) com a chave pública guardada no banco. A RXSync já tem o `crypto` ligado no
  n8n (`NODE_FUNCTION_ALLOW_BUILTIN=crypto`, DEC-228), e o workflow 00 já confere assinatura RS256 assim. Para não
  precisar ler o formato CBOR, o cadastro usa `attestation: "none"` e a página manda a chave pública já pronta
  (`response.getPublicKey()`, nos navegadores atuais); a conferir no protótipo no iPhone e no Android.
- **Uma passkey para vários domínios da mesma empresa:** o "Related Origin Requests" (o arquivo `/.well-known/webauthn`
  no domínio da passkey) já funciona no Chrome e no Safari; o Firefox ainda não
  ([web.dev](https://web.dev/articles/webauthn-related-origin-requests),
  [passkeys.dev](https://passkeys.dev/docs/advanced/related-origins/)). Não é preciso no começo: a Central e o painel de
  cada empresa ficam no domínio dela.
- **O que pesa contra:** a passkey fica na conta Apple ou Google da pessoa. Quem troca de iPhone mantém (o iCloud
  sincroniza); quem perde tudo usa o código no e-mail para entrar e cria outra. E a Central e o painel no mesmo domínio
  do site com o Google Analytics continuam com o risco já anotado na RXSync (DEC-109): o que roda na página consegue
  pedir a passkey; ela continua exigindo o Face ID da pessoa, o que é melhor do que a lembrança no `localStorage`.
- **A RXSync já tentou a passkey na Central** (DEC-095, outubro de 2026) e tirou (DEC-109), porque o n8n ainda não tinha
  o `crypto` (a publicação parou) e porque pedia ativação em cada aparelho. O primeiro motivo já não existe (DEC-228); o
  segundo some com a passkey sincronizada (criada no iPad, aparece no iPhone da mesma conta Apple).

## B. O que existe hoje na RXSync (lido no rxsync e no rxsync-sistema)

| | Central RXSync (workflow 04) | Painel da clínica (workflow 29) |
|---|---|---|
| Quem entra | só o dono; o e-mail fica em `central_acesso.usuario`, muda só por SQL num PR | o dono da clínica e até 3 pessoas da equipe (convite de 7 dias) |
| Como entra | e-mail + senha (12+) → código de 6 dígitos no e-mail → sessão | e-mail + senha (10+) → código no e-mail → sessão |
| Criar senha e "Esqueci a senha" | o mesmo caminho: código no e-mail + senha nova; encerra todas as sessões; limites de 1 por minuto, 3 por hora, 10 por dia | o mesmo caminho; pede o aceite dos Termos antes de gastar o código |
| Lembrar o aparelho | sempre, sem perguntar (DEC-109) | só com a caixa "Lembrar este aparelho" |
| A lembrança | 64 letras no `localStorage`; o banco guarda só o SHA-256; muda a cada uso; folga de 24 horas para a rede; cópia esquece e avisa; 30 dias sem uso, 90 no máximo | o mesmo esquema (`sql/042`, de onde a Central copiou) |
| Sessão | 8 horas, 30 minutos sem uso; só na aba | 8 horas, 2 horas sem uso; só na aba (`sessionStorage`) |
| Sair de todos | "Sair de todos os aparelhos" em Segurança; lista de aparelhos | "Encerrar todos os acessos" pela Central; remover alguém da equipe encerra o dela |
| Bloqueio | 5 erros do mesmo IP em 15 minutos; 20 no total em 1 hora | 5 erros do mesmo IP em 15 minutos; no aparelho lembrado, 10 senhas erradas na última hora pedem o código de novo |
| Ação perigosa | o nível 3 pede a senha de novo depois de 12 horas | o banco recusa o que não é do papel (`rx_painel_acao_nivel`) |
| Emergência | `SELECT rx_central_reiniciar();` num SQL por PR | pela Central |
| Aparência | a mesma (`assets/ancora/entrada.css`, DEC-203) | a mesma |

Fontes: `docs/mapa/central.md` (seção "Entrada") e `docs/mapa/painel.md` (seção "Entrada"), DEC-058, DEC-095, DEC-097,
DEC-109, DEC-186, DEC-203 e DEC-228 do rxsync-sistema.

## C. O que dá para aproveitar

- **Quase tudo o que está por baixo:** o segredo sorteado no banco e guardado só como resumo; o desafio preso à aba que
  pediu; o código de 10 minutos, uso único e 5 erros; o envio do e-mail só para o endereço do banco, nunca para o da
  página; a lembrança que muda a cada uso, com a folga de rede e a detecção de cópia; os limites e o bloqueio; o
  registro de 12 meses sem senha nem código; o aviso de entrada nova; a aparência única da entrada. Isso já é o padrão
  de mercado e vira o miolo dos dois kits.
- **O que diverge sem motivo entre a Central e o painel, e o kit iguala:** o tamanho da senha (12 e 10), o tempo sem uso
  (30 minutos e 2 horas), lembrar com ou sem perguntar.
- **O que o kit acrescenta:** a passkey (de volta, agora sem os dois motivos que a tiraram), os códigos de recuperação
  para o dono, o "definir o dono" escrito igual em todas as empresas (o SQL do primeiro acesso num PR, como a RXSync já
  faz com o `central_acesso.usuario`; nunca um segredo do GitHub) e a captura do lead em toda conta começada
  (brainstorm, 5.1).
- **O que o kit tira:** o código no e-mail como "segundo fator" depois da senha (pela 63B-4, não é); fica como entrada
  sem senha e como recuperação, com os limites de hoje.
