# ADR 0014 — A Maria Luísa trabalha para os negócios do Jean

> **Exceção da AVX (09/12/2026, DEC-222 da AVX):** a AVX não tem mais servidor; tudo o que chega pelo site dela (a ficha, o formulário, o contato) vai direto a um endereço próprio no n8n da Maria, com a origem conferida, a armadilha contra robô e o limite por hora, e a Maria é a dona desses contatos. É a única ligação de um site direto com a Maria.

- **Status:** aceito (decisão do Jean, 04/12/2026; o plano é o `docs/planos/maria-funcionaria.md` do `marialuisa-sistema`, marialuisa-sistema#106, DEC-246 a DEC-249)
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
   da chave. O navegador nunca chama a Maria. É a única ligação entre projetos que o ADR 0011 passa a aceitar.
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
