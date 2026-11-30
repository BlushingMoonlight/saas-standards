# Figma-first (regra inquebrável)

Nenhuma linha de código de interface antes do layout ser aprovado no Figma.

## Fluxo
1. A IA define os componentes-base seguindo um design system consistente.
2. Gera direções visuais distintas (ex: clássico, imersivo, catálogo), em light e dark mode, usando termos técnicos de UI (bottom sheet, modal...).
3. Você escolhe a direção.
4. Para cada nova tela ou mudança, a IA mostra um comparativo **antes/depois** no próprio arquivo do Figma.
5. Só depois da sua aprovação a IA traduz o layout aprovado em código.

Por quê: economiza token, evita build inútil e não polui a janela de contexto.
