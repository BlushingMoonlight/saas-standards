# ADR 0004 — Design: fluxo → pesquisa → HTML → código

> **AVX (09/12/2026, DEC-221 da AVX):** a AVX tem uma superfície só, o site; o App AVX e o painel técnico saíram.

- **Status:** aceito
- **Data:** 2026-11-30, reescrito em 2026-12-01 com o Jean

## Contexto
Os SaaS seguem "primeiro o fluxo, depois o design" (RXSync DEC-192; o Toada também seguia, até ser encerrado em 11/12/2026, ADR 0020). O design mora em código: o `tokens.css` é a fonte única dos valores e os protótipos em HTML, com capturas do Playwright, mostram as telas no iPad. O que o Jean quer evitar é gastar muitos tokens a cada ajuste de visual.

## Decisão — o caminho de toda tela ou mudança visual
1. **Fluxograma** das telas, ações e toques (sem visual), como já é.
2. **Pesquisa de design profunda** (referências, concorrentes, acessibilidade, o que serve para aquele SaaS), escrita no repositório com as fontes e a data de cada uma.
3. **Protótipo em HTML**, onde acontecem as idas e vindas até ficar redondo, com capturas para o Jean aprovar no iPad.
4. **Só então o código de verdade.**

Escopo: tudo passa pelo padrão, inclusive o que já existe (o Toada foi encerrado em 11/12/2026, ADR 0020). **RXSync:** o site e o painel são redesenhados por inteiro. **AVX:** o site novo, o App AVX e o painel técnico nascem no padrão, depois do fluxograma da Fase 1. **Maria Luísa:** a única tela é o painel de TV, só de leitura (`marialuisa-painel`, 03/12/2026, ADR 0009 item 6), que passa pela pesquisa, pelo protótipo e pelo código como qualquer outra.

## A pesquisa vem sempre antes (05/12/2026, pedido do Jean)

- Nada se inventa do zero: toda tela, função ou regra nova parte do que já existe e já foi estudado (produtos que
  resolvem o mesmo problema, padrões do mercado, ciência e normas), com as fontes e as datas no PR.
- Vale para tudo, não só para o visual: um fluxo, um texto que a pessoa lê, uma regra de negócio, uma escolha técnica.
- O orquestrador não pergunta se pode pesquisar: põe a pesquisa como primeiro passo no prompt da sessão e, quando
  ajuda, já adianta o começo dela.

## Como gastar pouco a cada ajuste
- **Sistema antes das telas:** primeiro os tokens (`tokens.css`) e os componentes (um arquivo de componentes por SaaS); as telas só montam componentes. Mudar uma cor, um espaço ou um botão é mudar o token ou o componente, uma vez, e não tela por tela.
- **Uma prancheta por seção:** uma página HTML com todas as telas e estados da seção lado a lado. O Jean aprova a seção inteira de uma vez.
- **Ajustes em lote:** o Jean manda a lista numerada do que mudar ("1. o título menor; 2. o botão embaixo"), e a sessão faz todos numa rodada só, em vez de uma rodada por detalhe.
- **Editar só o trecho:** a sessão muda as linhas certas (nunca reescreve a página inteira) e não relê o arquivo todo a cada rodada.
- **Capturas na medida:** durante as rodadas, só as telas que mudaram, em 390 px e claro; o jogo completo (390 e 820 px, claro e escuro, todos os estados) só na rodada final, antes do PR.
- **Conserto pequeno sem mudança de layout** vai direto ao código, sem prancheta.

## Consequências
- + Uma fonte só (o código), sem ferramenta paga nem limite de terceiros.
- + O ajuste custa pouco porque mexe em token ou componente, não em tela.
- − O Jean aprova por capturas no iPad, sem mexer no desenho com a mão.
