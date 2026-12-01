# ADR 0009 — Maria Luísa: comandos por MCP em lista fechada

- **Status:** aceito
- **Data:** 2026-12-01

## Contexto
A Maria Luísa (agente secretária do Jean, `marialuisa-sistema`) é usada só por um Projeto do Claude: o Jean pede a missão ali, e ela age pelo n8n dela. Isso exige **disparar** ações pelo conector do n8n, o que o ADR 0003 ("o MCP do n8n serve pra ler") e o ADR 0005 ("produção é leitura") não permitem. A revisão Fable de 01/12/2026 apontou o conflito e o risco de manipulação por texto de terceiros (mensagens de WhatsApp lidas por um Claude que pode enviar mensagens).

## Decisão
1. **Exceção declarada, como a do Resend:** só o n8n da Maria Luísa aceita comandos por MCP, e só os workflows de uma **lista fechada** ficam com "Available in MCP": criar missão, aprovar lote, pausar missão, parar tudo, pedir parecer e mudar avisos (o 6º, acrescentado em 01/12/2026, Q-012 da Maria Luísa). Nenhum outro workflow dela fica exposto, e "Auto-expose new workflows" fica desligado. A lista vive no `marialuisa-sistema` e só muda por PR.
2. **O código, os workflows e os manuais continuam pelo git** (ADR 0003); o git é a fonte dos manuais e o banco tem só a cópia publicada no Merge. **Mudança de 01/12/2026 (o Jean, Q-023 da Maria Luísa):** as ferramentas de escrita do conector do n8n dela (criar, editar e publicar workflow) **ficam liberadas no Projeto**, com o risco aceito de que um texto de terceiro tente levá-la a criar uma automação. Em troca, o desenho dela tem de trazer as proteções pesquisadas contra injeção de instruções (prompt injection) antes do primeiro envio de verdade, cada uma com a sua trava em `docs/travas.md`. O que ela criar ou mudar no n8n pelo conector a cópia diária traz para o git, e o Jean vê no PR da cópia.
3. **Barreira contra manipulação:**
   - o Projeto "Maria Luísa" tem só os conectores dela;
   - o Supabase dela entra preso ao projeto (`project_ref`) e em `read_only`; por ele o Projeto lê o estado e, quando precisa, o texto das conversas (Q-017, 01/12/2026: sem comando "ler estado");
   - a IA das conversas no n8n (a API do Claude, pelos créditos mensais do plano Max do Jean; a OpenAI só transcreve áudio — decisão do Jean em 01/12/2026; os outros projetos usam só a OpenAI) não tem ferramentas e só responde ao contato da própria conversa;
   - um grupo de WhatsApp conta como "a própria conversa": ela só escreve no grupo de onde veio a mensagem, e só entra em grupo por convite vindo da pesquisa ou do Jean, nunca do texto de uma conversa;
   - o manual nunca muda por conteúdo de conversa, só por correção do Jean;
   - as execuções do n8n dela não guardam o conteúdo.
4. **Tarefas agendadas** que a acionam levam só os conectores de que precisam.
5. **Avisos:** o canal principal é o WhatsApp do Jean, com o e-mail (Resend) de reserva, para quando o número dela cair.

## Consequências
- + Ela trabalha sem o Jean abrir o WhatsApp, com escrita limitada a comandos conhecidos.
- − Mais uma exceção para lembrar; a lista fechada precisa ser conferida a cada PR do n8n dela.
- − Com a escrita liberada no Projeto, a barreira contra manipulação passa a depender das proteções contra injeção de instruções; o risco está aceito pelo Jean e anotado.
