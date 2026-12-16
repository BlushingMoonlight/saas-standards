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
| `index.html`, `entrada.css`, `entrada.js` | As telas: Entrar, Criar conta, Não consigo entrar e as três saídas, Código, Ativar o Face ID, Tirar as chaves antigas, e dentro: Segurança › Aparelhos, Chaves de acesso e Trocar o e-mail, e Pessoas (só o dono). A marca são as variáveis no topo do `entrada.css`. |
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
  lembrança errada conta erro no IP, e o desafio da passkey tem um teto de 60 por hora por IP.
- **Nada diz quem é cliente:** o "Criar conta", o "Convidar", o "Trocar o e-mail" e a troca pelo dono respondem igual
  quando o e-mail já tem conta (com um código que nunca vale, quando há código), e só o dono daquele e-mail recebe o
  aviso. O "Convidar" e a troca pelo dono passam pelos limites de envio e por um teto de 20 por dia por conta.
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
2. **Troque a marca:** "Clínica Exemplo" no `index.html`, os links dos Termos e da Política no "Criar conta" e as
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
10. **Prove no aparelho de verdade:** criar conta, entrar pelo código, ativar o Face ID, sair, entrar com o Face ID e
    abrir de novo (lembrado), num iPhone, num iPad e num Android.

## A conferir na instalação e o que ficou para decidir

- **Na instalação, confira que o Traefik sempre grava o `X-Real-Ip`** (e substitui o que vier do navegador): os limites
  por IP contam por ele (o workflow lê o `x-real-ip`, senão o primeiro `x-forwarded-for`). Se o proxy deixar passar o
  cabeçalho que o pedido trouxe, quem pede pode trocar de "IP" a cada pedido e contornar os limites por IP.
- **O e-mail removido fica travado:** o e-mail de entrada é único (um e-mail entra numa conta só), e quem sai fica
  gravado como "removida"; esse e-mail não entra em outra conta nem volta a ser convidado (a decidir).
- **Falta remover alguém da equipe:** o dono convida e troca o e-mail, mas o kit ainda não tem "Remover" em Pessoas
  (a decidir: o fluxo, o que acontece com as sessões, as chaves e o histórico da pessoa).
- **A lista de Pessoas ainda deixa perceber:** o "Convidar" e o "Trocar o e-mail" respondem igual quando o e-mail já
  tem conta e nada muda no banco, mas o convidado não aparece na lista do dono depois (a decidir: mostrar o convite
  pendente igual, ou aceitar o risco, que tem o limite de 20 por dia por conta).

## Como rodar os testes

```
su postgres -c "bash templates/entrada/painel/teste/rodar.sh"
node templates/entrada/painel/teste/workflow.mjs
```

Os casos: criar conta (o lead no primeiro passo, a conta com o mínimo, o e-mail que já tem conta, a Maria desligada e
ligada), entrar (o código, o Face ID oferecido, o lembrado em 0 toques, a cópia, a passkey, as 2 horas), os limites de
envio por quem pede, muitas tentativas, trocar o e-mail (o próprio, o da equipe e o do dono pela Central, com o aviso
ao antigo), perdi o aparelho (tirar as chaves antigas), sair de todos e a limpeza do lead.
