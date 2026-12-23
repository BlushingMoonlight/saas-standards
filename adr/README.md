# ADRs — Architecture Decision Records

Toda decisão transversal importante vira um ADR curto: contexto, decisão, consequências. Use o `template.md`.

Status possíveis: **proposto** · **aceito** · **substituído**.

## Índice
- 0001 — Fonte única da verdade
- 0002 — Banco: Supabase padrão, Postgres local no AVX (substituído pelo 0012)
- 0003 — n8n e o pipeline de produção
- 0004 — Design: fluxo → pesquisa → HTML → código
- 0005 — MCP-first (com modos de acesso)
- 0006 — Agentes autônomos, incrementais
- 0007 — Modelo de operação (Claude Code por SaaS)
- 0008 — Onde trabalhar: orquestrador, Claude Code, subagentes (a rodada diária e o Merge por risco valem a partir do PR 19 do plano da Maria)
- 0009 — Maria Luísa: comandos por MCP em lista fechada (alterado pelo 0014; o grupo direto das ordens e a consulta livre em 12/12/2026; o Resend no Projeto em 22/12/2026)
- 0010 — AVX: o acesso remoto às Centrais pelo Headscale (itens 3, 4 e 5 trocados pelo 0013)
- 0011 — Projetos independentes: nenhum serviço é dividido entre projetos (exceções: a API da Maria, 0014)
- 0012 — Banco: dentro do projeto de cada um, no Dokploy
- 0013 — AVX: o servidor no túnel, o portão do App AVX e o painel com HTTPS
- 0014 — A Maria Luísa trabalha para os negócios do Jean (API dela, quatro papéis, touch points; exceções: o formulário e o chat do site da AVX)
- 0015 — Tarefas do Jean: uma lista só (a Issue saas-standards#2) — substituído pelo ADR 0024
- 0016 — GitHub Actions econômico (as regras de todo workflow)
- 0017 — Tokens de IA sem desperdício
- 0018 — A IA dos produtos é o Claude (Maria e RXSync com a OpenAI de reserva; o Toada foi encerrado em 11/12/2026, ADR 0020)
- 0018 — Começo, meio e fim: o teto de 1 hora e no máximo 3 itens por prompt (`0018-comeco-meio-e-fim.md`; o número repetido fica, porque os CLAUDE.md citam "ADR 0018" por este)
- 0019 — O programador aberto pelo orquestrador: um agente por tarefa, o orquestrador revisa, mergeia e notifica
- 0020 — O Toada foi encerrado (11/12/2026): o que saiu dos repositórios e o que o Jean apaga
- 0021 — Dokploy: sem MCP por enquanto (o gratuito não tem papel só de leitura); a leitura do banco é por projeto, pelo n8n, no molde da Maria
- 0022 — A entrada padrão: passkey, código no e-mail e os dois kits (aceito em 15/12/2026; o protótipo e os kits da Central e do painel saíram)
- 0023 — (sem uso: o número ficou vago em 18/12/2026)
- 0024 — Uma lista só para tudo o que falta: a saas-standards#88 (aceito em 18/12/2026; substitui o 0015)
- 0025 — Zerar a fila: o achado miúdo se corrige no PR ou morre; só o que importa entra na #88 (aceito em 19/12/2026)
- 0026 — Três APIs: a Maria, a RXSync e a AVX só se falam por contrato (aceito em 23/12/2026; completa o 0011 e o 0014)
- 0027 — Vários programadores ao mesmo tempo, com os números reservados no prompt (muda o 0019, itens 3 e 8)
