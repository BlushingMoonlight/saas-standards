# O que roda sozinho

Para o Jean e para o orquestrador. A lista única de tudo o que roda sem ninguém pedir, em todos os projetos, e onde
cada coisa está decidida. Conferida em 10/12/2026 (as tarefas agendadas da conta, os `.github/workflows/` e os
`n8n/` de cada repositório). Mudou um horário, entrou ou saiu uma rotina: atualizar aqui no mesmo dia. Horários em
Brasília.

## 1. Tarefas agendadas do Claude (na conta do Jean)

| Nome | Quando | O que faz | Pode mudar algo? | Onde está decidido |
| --- | --- | --- | --- | --- |
| Maria: rodada diária (apagada em 10/12; nunca rodou, por causa do repositório `avxautomacao-sistema` apagado; o Jean recria pela tela "Scheduled") | todo dia, 10h41 | No `marialuisa-sistema`: confere a saúde, fecha os PRs que o Jean recusou, dá o Merge dos PRs dela prontos (risco baixo sozinho, alto só com o "pode" do Jean no WhatsApp, no máximo 3 por dia) e transforma os pedidos da Maria em PRs com revisor | Sim, só no `marialuisa-sistema`, só nos caminhos permitidos, nunca testes, travas, banco ou regras | marialuisa-sistema DEC-299 e trava 88; ADR 0008 ("A rodada diária e o Merge por risco") |

Nenhuma outra tarefa agendada existe. Os lembretes de uma vez só (o "me avise às 9h25") somem depois de disparar.

## 2. O revisor de cada PR (não é agendado)

Quando uma sessão termina um PR, ela abre um revisor independente (outro Claude, só leitura), que lê, testa num banco
de mentira e escreve o que achou. Não muda nada nem dá Merge. Aparece na lista de conversas do app como uma sessão
própria. Sonnet no PR simples, Opus no arriscado, nunca o Fable. Decidido no bloco do `saas-standards` (ADR 0008) e
no ADR 0017, item 11.

## 3. GitHub Actions com horário

| Repositório | Action | Quando | O que faz |
| --- | --- | --- | --- |
| rxsync-sistema | Cópia diária do n8n | 6h00 | Grava os workflows do n8n no repositório (`[backup]`) |
| rxsync-sistema | Conferir pull request (rodada do dia) | 6h27 | Os testes completos na `main` |
| rxsync-sistema | Aviso dos testes do dia | 9h17 | Avisa se os testes do dia falharam |
| rxsync-sistema | Central: dados do GitHub | de 3 em 3 horas, aos 23 min | Leva à Central da RXSync os números do GitHub |
| rxsync | Conferir pull request (rodada do dia) | 6h17 | Os testes completos do site na `main` |
| marialuisa-sistema | Cópia diária do n8n | 6h00 | Grava os workflows do n8n no repositório |
| marialuisa-sistema | Testes completos do dia | 6h20 | Os testes na `main`; falhou, abre Issue (a #164) |
| marialuisa-sistema | Conferir se o n8n está no ar | 7h10 a 20h40, de meia em meia hora | Confere que o n8n da Maria responde |
| marialuisa-sistema | Vigiar o n8n | de hora em hora, aos 17 min | Vigia o n8n da Maria |
| toada-sistema | Cópia diária do n8n | 6h00 | Grava os workflows do n8n no repositório |
| toada-sistema | Conferir a Fase 2 | 6h30 | A conferência da Fase 2 na `main` |

Fora do horário, em todo repositório: a CI de cada PR e a publicação no Merge (os workflows e os SQL vão ao n8n e ao
banco; o site vai ao Pages). As regras: ADR 0016.

## 4. As rotinas dentro do n8n (os workflows com relógio)

**RXSync:** 02 Avisos (de hora em hora); 03 Limpeza de dados (3h13); 05 Coleta da Central (a cada 10 min e 23h50);
09 Voltar à IA (de hora em hora); 11 Lembretes e fila de espera (10 min); 12 Integração de agenda, o Reservio (2 min);
13 Assistente do dono, o resumo do dia (15 min); 14 Relacionamento (10 min); 21 Liberar onboarding (10 min); 23
Conexão e go-live, a vigia do WhatsApp (5 min e uma vez por dia); 25 Controle do teste grátis e o aviso dos Termos (de
hora em hora); 27 Avisos de eventos (1 min); 28 Envio de mensagens (1 min); 30 Cobrança Asaas (15 min); 31 Gestão de
assinantes (8h10 e 15 min); 32 Pagamento das consultas (15 min); 44 Avisar a Maria (1 min); 47 Retomada do cadastro
(15 min).

**Maria:** 01 Falhas (de hora em hora); 02 Limpeza (3h30); 04 Vigiar o número (5 min); 05 Voltar à IA (de hora em
hora); 09 Ler a agenda (15 min); 22 Enviar as conversas (1 min); 23 Lembrar (10h07); 31 Resumo (10 min e de hora em
hora); 41 Vigiar prazos (de hora em hora); 52 Lembrar o Jean (1 min); 61 Retornos do CRM (30 min); 62 Olhar o CRM
(dias úteis, 9h40); 71, 75, 76, 78, 83, 85 e 86, a empresa de agentes (de 1 min a 1 hora; o 85, as melhorias, também
às 7h); 80 Testar o modelo (5 min); 93 e 94, a API (1 min).

**Toada:** 02 Limpeza (3h30); 77 Custo de IA (4h10).

**AVX:** nada roda (só o site).

O detalhe de cada workflow está no mapa de cada projeto (`docs/mapa/` na RXSync, `docs/fluxo/` na Maria e no Toada).
