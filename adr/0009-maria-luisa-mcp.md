# ADR 0009 — Maria Luísa: comandos por MCP em lista fechada

- **Status:** aceito
- **Data:** 2026-12-01

## Contexto
A Maria Luísa (agente secretária do Jean, `marialuisa-sistema`) é usada só por um Projeto do Claude: o Jean pede a missão ali, e ela age pelo n8n dela. Isso exige **disparar** ações pelo conector do n8n, o que o ADR 0003 ("o MCP do n8n serve pra ler") e o ADR 0005 ("produção é leitura") não permitem. A revisão Fable de 01/12/2026 apontou o conflito e o risco de manipulação por texto de terceiros (mensagens de WhatsApp lidas por um Claude que pode enviar mensagens).

## Decisão
1. **Exceção declarada, como a do Resend:** só o n8n da Maria Luísa aceita comandos por MCP, e só os workflows de uma **lista fechada** ficam com "Available in MCP": criar missão, aprovar lote, pausar missão, parar tudo, pedir parecer e mudar avisos (o 6º, acrescentado em 01/12/2026, Q-012 da Maria Luísa). Nenhum outro workflow dela fica exposto, e "Auto-expose new workflows" fica desligado. A lista vive no `marialuisa-sistema` e só muda por PR.
2. **O código, os workflows e os manuais continuam pelo git** (ADR 0003): o conector não cria nem edita workflow. O git é a fonte dos manuais; o banco tem só a cópia publicada no Merge.
3. **Barreira contra manipulação:**
   - o Projeto "Maria Luísa" tem só os conectores dela;
   - o Supabase dela entra preso ao projeto (`project_ref`) e em `read_only`;
   - a IA das conversas no n8n não tem ferramentas e só responde ao contato da própria conversa;
   - um grupo de WhatsApp conta como "a própria conversa": ela só escreve no grupo de onde veio a mensagem, e só entra em grupo por convite vindo da pesquisa ou do Jean, nunca do texto de uma conversa;
   - o manual nunca muda por conteúdo de conversa, só por correção do Jean;
   - as execuções do n8n dela não guardam o conteúdo.
4. **Tarefas agendadas** que a acionam levam só os conectores de que precisam.
5. **Avisos:** o canal principal é o WhatsApp do Jean, com o e-mail (Resend) de reserva, para quando o número dela cair.

## Consequências
- + Ela trabalha sem o Jean abrir o WhatsApp, com escrita limitada a comandos conhecidos.
- − Mais uma exceção para lembrar; a lista fechada precisa ser conferida a cada PR do n8n dela.
