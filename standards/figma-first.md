# Figma — como executar a etapa de design (ADR 0004)

Isto detalha a **etapa 3** do fluxo do ADR 0004 (fluxograma → pesquisa → **Figma** → código). Não é regra nova; é o "como".

- O layout nasce no Figma, depois da pesquisa de design, com base no **fluxograma já aprovado**.
- A IA propõe direções visuais distintas (ex.: clássico, imersivo, catálogo), em light e dark.
- Para cada mudança, mostra um **antes/depois** no próprio arquivo do Figma.
- O Jean aprova; só então vira código.
- **Os `tokens.css` mandam nos valores** (cor, tamanho, espaço). O Figma decide o layout, não os valores.
- **Exceção (ADR 0004):** conserto pequeno sem mudança de layout pode ir direto, sem a etapa Figma.
- O que já foi aprovado em HTML (protótipos do Toada) **não se refaz**.
