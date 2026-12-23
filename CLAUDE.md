# Instruções para o Claude neste repositório

O `saas-standards` é a fonte única dos padrões: só documentos, os kits de `templates/` e os scripts do orquestrador.
Quem trabalha aqui lê o [`orquestrador/LEIA-ME.md`](orquestrador/LEIA-ME.md).

- **Tudo por PR em português, com revisor independente; nunca push na `main`.** O Merge é do orquestrador.
- **Público:** nada de nome, telefone, e-mail ou conversa de cliente, token, senha, chave nem endereço de servidor.
  Exemplos são inventados.
- **O que falta mora só na saas-standards#88** (ADR 0024 e 0025): nenhum arquivo daqui guarda pendência.
- **Transversal é ADR**, em `adr/`, com a linha no `adr/README.md`; ADR vence DEC. Decisão que muda outra ganha uma nota
  no topo da antiga.
- **Alinhamento perfeito:** o documento nasce no estado de depois do Merge. Datas no horário de Brasília.
- Mudou o bloco de `templates/CLAUDE.md`: suba a versão dele.
