# ADR 0014 — A Maria Luísa trabalha para os negócios do Jean

> **Nota de 23/12/2026:** no item 4, os repositórios de negócio são **públicos** (decisão do Jean de 11/12/2026); o arquivo de conhecimento só leva o que pode ser dito ao cliente. Os textos aprovados e os contratos das APIs: ADR 0026.

> **Exceções (o site da AVX):** o formulário (09/12/2026) e o chat (17/12/2026) do site da AVX falam direto com a Maria, do navegador; as regras estão na seção "Exceções", no fim.

- **Status:** aceito (decisão do Jean, 04/12/2026; o plano é o `docs/planos/maria-funcionaria.md` do `marialuisa-sistema`, marialuisa-sistema#106, DEC-246 a DEC-249; exceções do site da AVX em 09/12/2026 e 17/12/2026)
- **Completado pelo:** ADR 0026 (23/12/2026): os contratos, o dono de cada fato e a API da AVX
- **Data:** 2026-12-04

## Contexto

A Maria Luísa nasceu só para uso do Jean (ADR 0009) e cada projeto é independente (ADR 0011). Em 04/12/2026 o Jean
decidiu que ela trabalha para todos os negócios dele, em quatro papéis: secretária dele, contratada pela RXSync,
contratada pela AVX e a empresa dela, de prospecção e venda. O Jean é o CEO: liga e desliga as funções e muda a
direção; ela executa ("human on the loop").

## Decisão

1. A Maria continua um projeto próprio (o `ml` no Dokploy), com o n8n, o banco e a Evolution dela. O código dela nunca
   vai para os repositórios dos negócios.
2. Os negócios falam com ela só por uma API HTTP dela, de servidor para servidor, com uma chave por negócio. A marca vem
   da chave. O navegador nunca chama a Maria, fora as duas exceções do site da AVX (seção "Exceções"). É a única ligação entre projetos que o ADR 0011 passa a aceitar.
3. Cada papel tem o seu manual, os seus dados, as suas permissões e as suas travas; nada vaza de um para outro.
4. Cada repositório privado de negócio tem um arquivo padrão (`maria/conhecimento.md`, no modelo `templates/maria-conhecimento.md` deste repositório),
   com só o que pode ser dito ao cliente e o jeito de vender da empresa, publicado na Maria no Merge. Preço nunca é
   escrito: vem da tabela oficial.
5. A resposta do Jean a uma pergunta que ela não sabia vira resposta oficial só por PR nesse arquivo. O n8n dela pode
   abrir esse PR com um token que só cria branch e PR nos repositórios de negócio. Texto de contato, preço, desconto e
   exceção nunca viram oficial.
6. Um número de WhatsApp para todos os negócios, com uma instância reserva já criada e um chip reserva. A troca é um
   comando do Jean, pelo Projeto.
7. Quem dá ordens continua só o Jean. Os controles dele são os touch points: uma lista só, com nomes fixos; cada função
   nova nasce como um touch point desligado. Os comandos novos (mudar um touch point, trocar o número, responder a uma
   pergunta, desfazer a última resposta oficial) entram na lista fechada do ADR 0009.
8. Aviso de negócio vai ao WhatsApp do Jean, com a frase da pessoa e o que decidir; problema técnico nunca: vai a um
   registro técnico (Issues), lido pela rodada diária do Claude Code.
9. Cada negócio diz na Política e nos Termos que o atendimento pode ser de uma assistente virtual, que diz que é IA
   quando perguntada, e cita os provedores de IA e o WhatsApp.

## Consequências

- O ADR 0009 deixa de dizer "só para uso do Jean"; a lista fechada ganha 4 comandos; a API não é MCP.
- O ADR 0011 ganha uma exceção: a API da Maria.
- Um bloqueio do número atinge todos os negócios ao mesmo tempo; a reserva reduz o tempo fora, não o risco.
- O mesmo telefone em duas marcas é a mesma conversa no WhatsApp, mas dois contatos no banco dela.
- Cada negócio ganha uma fila de saída e uma Action de publicar; nenhum ganha código da Maria.

## Exceções

As duas são do site da AVX, que não tem servidor próprio (DEC-221 da AVX): nos dois casos o navegador do visitante
fala direto com um webhook da Maria, na faixa 90 a 99 do n8n dela. Fora delas, vale o item 2.

1. **O formulário do site da AVX (09/12/2026, DEC-222 da AVX):** tudo o que chega pelo site (a ficha, o formulário, o
   contato) vai direto a um endereço próprio no n8n da Maria (o workflow 95), com a origem conferida, a armadilha
   contra robô e o limite por hora, e a Maria é a dona desses contatos.
2. **O chat do site da AVX (17/12/2026, DEC-456 do `marialuisa-sistema`, fluxo aprovado pelo Jean em 17/12/2026;
   DEC-239 do `avxautomacao`):** o visitante conversa com a Maria numa janela do site, e o navegador fala direto com o
   workflow 98 dela, no molde do formulário. É aceitável porque:
   - só a marca AVX: o webhook atende só ela, com o manual e o conhecimento da AVX, sem acesso aos outros papéis;
   - há limite de conversa por pessoa e por IP, como o limite do mini teste do site da RXSync;
   - nada nasce ligado: o chat entra desligado e só liga pelo touch point dele, na mão do Jean;
   - nenhum segredo no site: o site público não guarda chave, token nem senha;
   - o contato nunca vai à IA: os dados de contato do visitante ficam no banco da Maria e não entram no que a IA recebe;
   - toda fala dela passa pela conferência de saída antes de chegar ao visitante.

   Referências: DEC-456 do `marialuisa-sistema`, DEC-239 do `avxautomacao`, o workflow 95 (o molde) e o 98.
