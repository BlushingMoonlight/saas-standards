# Maria: o conserto da autonomia (10/12/2026)

O prompt para a sessão do Claude Code da Maria, montado com tudo o que deu errado em 10/12 (a lista item por item está
em `proximos-prompts.md`, "As falhas da Maria vistas em 10/12"). Decisão do Jean: a Maria é autônoma; o que ele manda,
ela faz, sem trava contra ele; com o cliente, segue o roteiro testado sozinha.

```
Do orquestrador (10/12). O conserto da autonomia da Maria, decisão do Jean: ela trabalha sozinha, pelo roteiro testado e pelo conhecimento; o que o Jean manda ela faz, sem trava contra ele e sem pedir aprovação a cada passo. Ficam só os limites que protegem o terceiro por lei: quem pediu para sair (bloqueio), a lista "não responder" e nunca negar ser IA quando perguntada a sério.

Em 10/12, com três clientes (uma lead do chat do site, uma do mini teste e uma cliente que voltava), quase nada saiu sozinho. Três PRs, nesta ordem, cada um com o fim escrito:

1. A conversa anda sozinha.
   - Lead novo dos sites (chat, formulário, criar conta, mini teste, todos os negócios) entra no CRM com o número e a conversa abre na hora, um aviso só ao Jean.
   - Resposta imediata; entre balões, só o tempo de digitar a linha (segundos), nunca um balão por minuto; a fila de balões é cancelada quando o contato responde, e a resposta seguinte lê o que ele disse.
   - Ela responde direto o que está no conhecimento (nada de "vou confirmar com a equipe"), responde a última pergunta do contato e diz com clareza o que o produto não faz.
   - A marca "precisa do Jean" sai sozinha quando o Jean responde (recado, ordem ou mensagem mandada do aparelho); uma pergunta ao Jean nunca trava a conversa quando há padrão (como o horário do lead).
   - Pronto quando: um lead do site chega ao link do teste grátis numa conversa boa, sem nenhuma mensagem do Jean (teste de ponta a ponta).

2. O Jean manda sem trava.
   - A conferência de saída e a revisão não seguram condição que o Jean autorizou (a oferta da missão, um recado dele) nem resposta que está no conhecimento; quando segurar, o motivo vai junto ao Jean, e um "pode" na própria mensagem solta (nunca "aprovo o lote N"); nada de resposta em dobro nem descartada sem aviso.
   - Os comandos: soltar a conversa e pausar a missão separados e claros; um comando para trocar o briefing e o roteiro de uma missão em andamento, sem encerrar e sem perder a conversa; um para soltar uma mensagem retida.
   - Revise todas as travas que barram uma ordem do Jean (a dos 6 meses já saiu, DEC-342): cada uma sai ou ganha saída quando ele manda, menos as do terceiro (acima).
   - Pronto quando: os testes provam cada ponto e o Projeto faz cada uma dessas coisas com um pedido só.

3. O aviso de IA sai inteiro.
   - Sai o `<marca>.aviso_ia` (DEC-306, DEC-314): o balão "assistente virtual" na primeira mensagem, a medição e o comando dele, e os textos dos manuais e do Projeto. DEC nova substituindo a DEC-306. Fica o limite fixo de nunca negar ser IA (DEC-033).
   - Pronto quando: a primeira mensagem de prospecção sai sem citar IA, e os testes passam.

Regras do trabalho (ADR 0018): bloco do CLAUDE.md na v12; abra cada PR e pare, sem esperar a CI longa (o orquestrador acompanha e dá o Merge); revisor Opus em cada um (mexe em trava e em dado de terceiro); achado novo vai para as Pendências do PR. No fim: os links em ordem de Merge e "O que o Jean faz à mão".
```
