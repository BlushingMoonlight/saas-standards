# ADR 0013 — AVX: o servidor no túnel, o portão do App AVX e o painel com HTTPS

> **Sem uso desde 09/12/2026:** a AVX encerrou o produto e ficou só com o site (DEC-221 da AVX, avxautomacao-sistema#107); não há servidor nem túnel. Fica como registro.

- **Status:** aceito
- **Data:** 2026-12-03

## Contexto
O ADR 0010 deixa só os aparelhos da AVX falarem com as Centrais, e o Jean operando pelo iPad com o app do Tailscale. Depois, o fluxograma da AVX (`docs/fluxo/arquitetura.md` do `avxautomacao-sistema`) desenhou o que vai e volta entre o servidor da AVX (o n8n do projeto `avx` no Dokploy) e cada Central: o mordomo pelo WhatsApp, os avisos, o projeto da casa, o resumo dos números, os sinais técnicos, as atualizações, o suporte e o App AVX fora de casa. Em 03/12/2026 o Jean decidiu (DEC-130, DEC-133, DEC-136, DEC-137, DEC-139 e DEC-141 da AVX): o painel com endereço normal e HTTPS; o App AVX num endereço só; o mordomo da Central direto à OpenAI; a atualização para todas as Centrais de uma vez; a queda da casa vista pelo Headscale; o servidor no túnel. A proposta da sessão está em `docs/propostas/adr-servidor-no-tunel.md` do `avxautomacao-sistema`.

## Decisão
1. **O servidor da AVX entra no túnel** como mais um nó, com a etiqueta `servidor` e chave própria.
2. **As regras (ACL):** `servidor` → `central` só na porta da integração da AVX na Central; `central` → `servidor` só na porta de entrada do n8n; `central` → `central` nunca; nenhum outro nó além das Centrais e do servidor; só o administrador do Headscale põe as etiquetas `central` e `servidor` (`tagOwners`). Tudo o que o servidor faz numa Central (o App AVX fora de casa, os avisos, o WhatsApp, as atualizações e o suporte) passa pela porta da integração. Outra porta só entra por mudança deste ADR, com o nome e o motivo. **Troca o item 3 do ADR 0010.**
3. **O painel da AVX** fica em `painel.avxautomacao.com.br`, com HTTPS, fora do túnel, com o e-mail da AVX e a verificação em duas etapas. Os papéis (venda, suporte, administrador) ficam no painel: a venda não chega às casas; o suporte e o administrador chegam às Centrais pelo servidor. **Troca o item 5 do ADR 0010** (o Jean não precisa do app do Tailscale). O item 6 continua: entrar numa Central não deixa registro.
4. **O portão do App AVX** (`app.avxautomacao.com.br`) fica no servidor: o login diz qual é a casa; fora de casa, o portão repassa pelo túnel à Central daquela casa só os caminhos do App AVX, sem guardar nada, e **a Central confere** a mensalidade e o papel daquela chave e recusa com o porquê; todo pedido que chega pelo túnel é tratado como de fora. O celular não entra no túnel. (Mudado em 06/12/2026, pela proposta `docs/propostas/adr-0013-portao.md` do `avxautomacao-sistema`: a regra fica num lugar só, a Central, e o portão não guarda dado nenhum; o resultado para a casa é o mesmo das DEC-032, DEC-137 e DEC-201 da AVX.)
5. **Os nomes das Centrais** ficam debaixo de `casa.avxautomacao.com.br`, feitos do código de cada uma, **nunca do nome do cliente** (os certificados ficam num registro público), numa zona de DNS separada, com um certificado só para todas, renovado pelo servidor. Nenhuma porta aberta em roteador.
6. **O que para sem o túnel** (o novo **item 4 do ADR 0010**): o suporte, os sinais técnicos no painel, as atualizações, o acesso de fora, os avisos no celular e pelo WhatsApp e o mordomo pelo WhatsApp. A casa continua funcionando, e o mordomo pelo App AVX também, porque vai direto à OpenAI.
7. **A casa caiu:** o servidor pergunta ao Headscale se o nó da Central está ligado e quando foi visto, com a chave da API do Headscale só como credencial do n8n; sem sinal novo das Centrais.
8. No Contexto do ADR 0010, "as atualizações em ondas" passa a "as atualizações": vão para todas as Centrais de uma vez, depois dos 7 dias na casa de teste.
9. Até o Jean montar o DNS, o Headscale e o servidor no túnel (pelo passo a passo do orquestrador), nada disto está no ar.

## Consequências
- + Um caminho só entre a casa e o servidor, com regras mais fechadas que as do ADR 0010.
- + A equipe não instala nada; tirar alguém é tirar o papel no painel.
- − Se a VPS ou o Headscale caírem, o acesso de fora, os avisos e o WhatsApp param em todas as casas (a casa e o mordomo pelo App AVX, não).
- − O painel público fica exposto: a verificação em duas etapas e os papéis passam a ser a defesa principal; a chave da API do Headscale e a do DNS ficam só no servidor.
- − Cada Central guarda chaves que quem a tem na mão consegue ler (a do mordomo, só daquela casa, Q-169; a do resumo dos números, Q-170; o certificado): cada uma é revogável pelo servidor. O certificado comum só vale debaixo de `casa.`, é renovado com frequência e, se uma Central for aberta, é revogado e trocado em todas; a outra saída é um certificado por Central.
- O portão, o push repassado e o projeto da casa no banco `avx` entram na Política antes do primeiro cliente (o item 7 do ADR 0010 continua).
