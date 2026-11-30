# Restaurar padrão de fábrica (revert de gambiarra)

Ao trocar uma integração de gambiarra (ex: GitHub Actions de cola) por MCP, as fontes (n8n, GitHub, VPS) ficam com resíduo. "Restaurar padrão de fábrica" = tirar esse resíduo e voltar a um baseline limpo, pra reconstruir certo.

## O que É revertido
- Actions/workflows do GitHub que serviam de cola (sync, publish, backup via API).
- Workflows experimentais ou mortos na instância do n8n.
- Secrets, hooks e configs que só existiam por causa da gambiarra.

## O que NÃO é tocado
- Workflow de n8n que faz lógica de negócio real (assíncrono legítimo — ver ADR 0003). Esse continua, só passa a ser operado por MCP.
- Dados, bancos, histórico.
- Código de produto.

## Como (sempre)
1. Mapear (só leitura) o que é gambiarra vs. real na fonte.
2. Apresentar a lista pro Jean confirmar.
3. Só então reverter. Nada destrutivo sem confirmação.
