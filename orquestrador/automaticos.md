# O que roda sozinho

Para o Jean e para o orquestrador. A lista única de tudo o que roda sem ninguém pedir, em todos os projetos, e onde
cada coisa está decidida. Conferida em 23/12/2026 (as tarefas agendadas da conta, os `.github/workflows/` e os
`n8n/` de cada repositório). Mudou um horário, entrou ou saiu uma rotina: atualizar aqui no mesmo dia. Horários em
Brasília.

## 1. Tarefas agendadas do Claude (na conta do Jean)

Nenhuma tarefa que se repete está ligada. Os lembretes e as rondas de uma vez só, criados pelo orquestrador ou pelo
Projeto, somem depois de disparar; alguns mandam mensagem pela Maria, sempre com o texto que o Jean aprovou.

## 2. O revisor de cada PR (não é agendado)

Quando um PR fica pronto, um revisor independente (outro Claude, só leitura) lê, testa num banco
de mentira e escreve o que achou; quem o abre é o orquestrador (ADR 0019) ou a sessão que o Jean abriu. Não muda nada nem dá Merge. Aparece na lista de conversas do app como uma sessão
própria. Sonnet no PR simples, Opus no arriscado, nunca o Fable. Decidido no bloco do `saas-standards` (ADR 0008) e
no ADR 0017, item 11.

## 3. GitHub Actions com horário

O horário é o **pedido** ao GitHub, não o que acontece: ele atrasa e pula agendamentos. De 17 a 22/12, a cópia das 6h
rodou entre 11h49 e 15h44, o aviso dos testes entre 14h08 e 18h05, o "no ar" de 2 a 4 vezes por dia (pedidas 28) e o
"vigiar" de 3 a 5 (pedidas 24). Por isso, na primeira ronda do dia, o orquestrador dispara pelo "Run workflow", nesta
ordem: a cópia (`backup.yml`), os testes do dia (`conferir.yml` do `rxsync` e do `rxsync-sistema`, `testes-do-dia.yml`
da Maria) e, depois deles, o aviso (`aviso-testes.yml`). O agendamento fica como segunda camada.

| Repositório | Action | Horário pedido | O que faz |
| --- | --- | --- | --- |
| rxsync-sistema | Cópia diária do n8n | 6h00 | Grava os workflows do n8n no repositório (`[backup]`) |
| rxsync-sistema | Conferir pull request (rodada do dia) | 6h27 | Os testes completos na `main` |
| rxsync-sistema | Aviso dos testes do dia | 9h17 | Avisa se os testes do dia falharam |
| rxsync-sistema | Central: dados do GitHub | de 3 em 3 horas, aos 23 min | Leva à Central da RXSync os números do GitHub |
| rxsync | Conferir pull request (rodada do dia) | 6h17 | Os testes completos do site na `main` |
| marialuisa-sistema | Cópia diária do n8n | 6h00 | Grava os workflows do n8n no repositório |
| marialuisa-sistema | Testes completos do dia | 6h20 | Os testes na `main`; falhou, abre Issue (ou comenta na aberta) |
| marialuisa-sistema | Conferir se o n8n está no ar | 7h10 a 20h40, de meia em meia hora | Confere que o n8n da Maria responde |
| marialuisa-sistema | Vigiar o n8n | de hora em hora, aos 17 min | Vigia o n8n da Maria (a trava 26) |

Fora do horário, em todo repositório: a CI de cada PR e a publicação no Merge (os workflows e os SQL vão ao n8n e ao
banco; o site vai ao Pages). As regras: ADR 0016.

Um aviso de queda que não dependa do GitHub nem da VPS é um serviço de fora, que o Jean cria na conta dele; enquanto ele
não existir, a RXSync não tem conferência de fora e a da Maria é a do "no ar", com os atrasos acima.

## 4. As rotinas dentro do n8n (os workflows com relógio)

**RXSync:** 01 Alerta de erro e 02 Avisos (de hora em hora); 03 Limpeza de dados (3h13); 05 Coleta da Central (a cada
10 min e 23h50); 09 Voltar à IA (de hora em hora); 11 Lembretes e fila de espera (10 min); 12 Integração de agenda, o
Reservio (2 min); 13 Assistente do dono, o resumo do dia (15 min); 14 Relacionamento (10 min); 21 Liberar onboarding
(10 min); 23 Conexão e go-live, a vigia do WhatsApp (5 min e uma vez por dia); 25 Controle do teste grátis e o aviso dos
Termos (de hora em hora); 27 Avisos de eventos (1 min); 28 Envio de mensagens (1 min); 30 Cobrança Asaas (15 min); 31
Gestão de assinantes (8h10 e 15 min); 32 Pagamento das consultas (15 min); 41 E-mail e formulário (10 min); 44 Avisar a
Maria (1 min); 47 Retomada do cadastro (15 min).

**Maria:** 01 Falhas (de hora em hora e 20 s); 02 Limpeza (3h30); 04 Vigiar o número (5 min); 05 Voltar à IA (de hora em
hora); 09 Ler a agenda (15 min); 22 Enviar as conversas (20 s); 23 Lembrar (10h07); 31 Resumo (10 min e de hora em
hora); 32 Avisar a proteção e 33 E-mail da AVX (1 min); 34 Vigiar as rotinas do GitHub (30 min: avisa quando a cópia, a
publicação, o vigiar ou o "no ar" falham; não vê rodada pulada); 41 Vigiar prazos (de hora em hora); 52 Lembrar o Jean
(1 min); 61 Retornos do CRM (30 min); 62 Olhar o CRM (dias úteis, 9h40); 71, 75, 76, 78, 83, 85 e 86, a empresa de
agentes (de 1 min a 1 hora; o 85, as melhorias, às 7h); 80 Testar o modelo (5 min); 93, 94, 96 e 97, a API (1 min); 99,
o PR das respostas oficiais (30 min, desligado).

