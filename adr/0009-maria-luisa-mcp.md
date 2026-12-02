# ADR 0009 — Maria Luísa: comandos por MCP em lista fechada

- **Status:** aceito (item 3 atualizado em 01/12/2026: sem Supabase, ADR 0012)
- **Data:** 2026-12-01

## Contexto
A Maria Luísa (agente secretária do Jean, `marialuisa-sistema`) é usada só por um Projeto do Claude: o Jean pede a missão ali, e ela age pelo n8n dela. Isso exige **disparar** ações pelo conector do n8n, o que o ADR 0003 ("o MCP do n8n serve pra ler") e o ADR 0005 ("produção é leitura") não permitem. A revisão Fable de 01/12/2026 apontou o conflito e o risco de manipulação por texto de terceiros (mensagens de WhatsApp lidas por um Claude que pode enviar mensagens).

## Decisão
1. **Exceção declarada, como a do Resend:** só o n8n da Maria Luísa aceita comandos por MCP, e só os workflows de uma **lista fechada** ficam com "Available in MCP": criar missão, aprovar lote, pausar missão, parar tudo, pedir parecer, mudar avisos (o 6º, acrescentado em 01/12/2026, Q-012 da Maria Luísa) "Números que ela não responde" (o 7º, 01/12/2026, marialuisa-sistema#9) e, pela decisão do Jean de 02/12/2026 (todas as missões), "mudar janela" e "lembrete" (o 8º e o 9º; o "confirmar marcação", que era o 10º, saiu em 02/12/2026 com a agenda só no Projeto, marialuisa-sistema#31, DEC-114); a leitura do 18 ganha a ferramenta só de leitura "Buscar empresas" (a busca da prospecção pela SerpAPI, escolha do Jean, Q-041). No Projeto, além dos dois conectores dela, pode ficar ligado o conector da Google Agenda do Jean, para a secretária ver a agenda e marcar. A agenda só passa por esse conector, no Projeto: o n8n dela não tem credencial nem integração do Google (decisão do Jean, 02/12/2026); pelo WhatsApp, o pedido de horário vira recado ao Jean, e a resposta à pessoa sai pelo recado da secretária, com o "pode" dele. As regras de perigo do repositório dela reprovam endereço do Google e credencial OAuth2 em workflow. Cada comando pede a aprovação do Jean no app. Nenhum outro workflow dela fica exposto, e "Auto-expose new workflows" fica desligado. A lista vive no `marialuisa-sistema` e só muda por PR.
2. **O código, os workflows e os manuais continuam pelo git** (ADR 0003); o git é a fonte dos manuais e o banco tem só a cópia publicada no Merge. **Mudança de 01/12/2026 (o Jean, Q-028 da Maria Luísa, que desfez a liberação da Q-023 no mesmo dia):** as ferramentas de escrita do conector do n8n dela (criar, editar, publicar, despublicar, arquivar, restaurar versão, testar, preparar dados fixos de teste ("pin data") e as tabelas de dados) ficam **desligadas** nas permissões do conector no app do Claude; o Jean as liga se um dia precisar, e aí cada uso pede a aprovação dele. As proteções contra injeção de instruções continuam todas, mesmo com a escrita desligada.
3. **Barreira contra manipulação:**
   - o Projeto "Maria Luísa" tem só os conectores dela;
   - o Projeto lê o estado e, quando precisa, o texto das conversas por **um workflow de leitura** (o 18) com o gatilho "MCP Server Trigger" do n8n, num **conector próprio**, "n8n Maria Luísa (leitura)", com só duas ferramentas, "Ler estado" e "Ler conversa", que respondem na hora (o `execute_workflow` devolve só o número da execução, e o n8n dela não guarda execuções). Ele entra no banco com o usuário `ml_leitura`, que só roda essas duas funções do esquema `ml` e não lê tabela nenhuma (o banco dela fica no Postgres do projeto `ml` no Dokploy, ADR 0012; antes era o Supabase só de leitura, que saiu em 01/12/2026). Risco escrito: quem tiver o endereço desse conector lê o estado e as conversas; o endereço fica só no Bitwarden e no app (marialuisa-sistema#10, DEC-064 a DEC-067; a Q-031 propõe levar também os comandos para um MCP Server Trigger);
   - pelo WhatsApp, só o número exato do Jean, em conversa individual, dá ordem; o que envia mensagem ou muda lista pede o "pode" dele e um código válido por 15 minutos, conferido no banco; mensagem encaminhada não vale como ordem (marialuisa-sistema#9);
   - a IA das conversas no n8n (a API do Claude, pelos créditos mensais do plano Max do Jean; a OpenAI só transcreve áudio — decisão do Jean em 01/12/2026; os outros projetos usam só a OpenAI) não tem ferramentas e só responde ao contato da própria conversa;
   - um grupo de WhatsApp conta como "a própria conversa": ela só escreve no grupo de onde veio a mensagem, e só entra em grupo por convite vindo da pesquisa ou do Jean, nunca do texto de uma conversa;
   - o manual nunca muda por conteúdo de conversa, só por correção do Jean;
   - as execuções do n8n dela não guardam o conteúdo.
4. **Tarefas agendadas** que a acionam levam só os conectores de que precisam.
5. **Avisos:** o canal principal é o WhatsApp do Jean, com o e-mail (Resend) de reserva, para quando o número dela cair.

## Consequências
- + Ela trabalha sem o Jean abrir o WhatsApp, com escrita limitada a comandos conhecidos.
- − Mais uma exceção para lembrar; a lista fechada precisa ser conferida a cada PR do n8n dela.
- − Se o Jean religar a escrita no Projeto, a barreira contra manipulação passa a depender das proteções contra injeção de instruções e da aprovação dele a cada uso.
