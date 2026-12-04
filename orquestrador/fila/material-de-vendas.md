# Plano: o material de vendas da AVX e da RXSync (HTML → PDF)

Decidido pelo Jean em 03/12/2026, 20h40 (horário de Brasília). Base: as notas em
`research_notes/Material de vendas AVX e RXSync/` (conteúdo e técnica). Este plano entra no prompt de cada sessão (AVX:
o code pro; RXSync: depois do fim da Fase 4, em 05/12) e, depois de pronto, o material vai para a biblioteca da Maria
(DEC do #89) pelo WhatsApp do Jean.

## O que é

| Material | Para quem | Chamada única |
| --- | --- | --- |
| AVX — arquiteto | Arquitetos e designers de interiores | Uma reunião com o Jean |
| AVX — cliente final | Quem vai morar na casa | Uma reunião com o Jean |
| RXSync — clínica | Donos e gestores de clínicas | O link de cadastro do site, ou uma reunião |

## Formato (os três)

- **Celular em pé (9:16, 1080 × 1920 px por página)**, de 6 a 10 páginas, com o corpo de 16 a 24 pt.
- **Cada página se entende sozinha**, porque o PDF vai ser repassado (do arquiteto ao cliente, do dono da clínica ao
  sócio).
- **A capa é a prévia na conversa do WhatsApp**, então a promessa tem de estar nela.
- **Estrutura:**
  1. a capa, com a promessa;
  2. a situação de quem lê;
  3. como funciona, em 3 passos;
  4. a prova, só verificável, sem nenhum número, cliente ou projeto inventado;
  5. uma chamada só.
- **Uma página HTML por material**, no site público de cada um, com `noindex` e fora do sitemap, mostrando as páginas
  em pilha. O PDF é gerado dela.
- **PDF:** Playwright com Chromium (`page.pdf` com `preferCSSPageSize`, `printBackground`, `tagged` e `outline`).
  - Uma Action gera o PDF no Merge e publica num endereço fixo do Pages; o PR só recebe o arquivo para conferir.
  - Fotos comprimidas, logo em SVG e imagem de fundo do `@page` em base64.
  - Título, autor e `lang="pt-BR"` no PDF.
  - Alvo de 2 a 5 MB, nunca acima de 10 MB.
- **Junto com o PDF vai o link da página**: no celular, PDF obriga a dar zoom, e a página não.

## AVX (no `avxautomacao`, pelo método da AVX: fluxo, pesquisa, protótipo em HTML, código)

- **O padrão de marca do `CLAUDE.md` do site vale inteiro:**
  - os claims com a redação fechada, copiados literalmente;
  - a valorização só com o asterisco e a fonte;
  - só ISO 9001 e ISO 27001 como certificação;
  - as marcas citadas com a linha de compatibilidade;
  - foto de banco de imagens com "Imagem ilustrativa";
  - nenhum projeto, cliente ou número inventado.
- **Luxo:** decidir o que não mostrar. Foto grande, pouco texto por página e o claim fechado como frase de destaque.
- **Arquiteto:**
  - o que fica visível na parede e o que exige infraestrutura;
  - a ficha técnica para o projeto e a garantia;
  - o apoio ao escritório (visita, suporte técnico).
  - **Nunca comissão nem "reserva técnica"**, que o Código de Ética do CAU proíbe (Resolução 52/2013). Esse ponto
    passa pela revisão jurídica do Jean.
- **Cliente final:** a casa e a experiência, as categorias, o "funciona com ou sem internet" e a garantia.

## RXSync (no `rxsync`, pelo método do RXSync, depois do fim da Fase 4)

- **A linguagem do CFM vale inteira:** nada de "melhor", "garante", "100%", "substitui a secretária", "sem risco de
  bloqueio" nem promessa de resultado. O material diz o que a clínica pode fazer.
- **Organizado pela jornada do paciente:** marcar, lembrar, atender, voltar. Com telas reais do painel (as capturas do
  Âncora) no lugar de números.
- **Sem preço no PDF:** só o link do site, onde o preço oficial fica num lugar só.
- O visual é o do Âncora, com os tokens.

## Depois de pronto

O Jean manda cada PDF ao número da Maria, com a legenda do #89 ("material da AVX, para arquitetos", "material da AVX,
para clientes", "material do RXSync, a apresentação"). Ela manda quando o manual do negócio diz que cabe.

## Riscos

- Não há dado brasileiro sobre o que o arquiteto espera de um fornecedor de automação. A estrutura é inferência e se
  ajusta com o que a Maria ouvir nas conversas.
- O número de páginas (6 a 10) e o alvo de tamanho do arquivo também são inferência: medir o arquivo real.
