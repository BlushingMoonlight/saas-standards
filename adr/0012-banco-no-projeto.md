# ADR 0012 — Banco: dentro do projeto de cada um, no Dokploy

> **AVX (09/12/2026, DEC-221 da AVX):** a AVX não tem mais banco; o banco `avx` sai depois de os contatos passarem à Maria. O item 6 (o Postgres local de cada casa) fica sem uso.

- **Status:** aceito
- **Data:** 2026-12-01
- **Substitui:** o ADR 0002 (Supabase como padrão)

## Contexto
O ADR 0002 fez do Supabase o banco dos SaaS na nuvem, com o Toada como piloto. Em 01/12/2026 o Jean desistiu do Supabase: o plano grátis aceita só 2 projetos ativos (o RXSync seria o terceiro), pausa o projeto depois de uma semana com pouco uso e não tem cópia diária. O plano pago custa por organização e por projeto. Cada projeto já tem um projeto próprio no Dokploy (ADR 0011), com o n8n no modelo "n8n with Postgres", que já traz um Postgres.

## Decisão (do Jean, 01/12/2026)
1. **O banco de cada projeto mora no projeto dele no Dokploy**, na VPS da Hostinger. Prioridade: o **Postgres que vem com o modelo "n8n with Postgres"**. Os dados do produto ficam num **banco separado do banco interno do n8n**, dentro do mesmo Postgres, com um **usuário próprio** dono dele (por exemplo `toada`, com o usuário `toada_n8n`). O n8n atualiza o banco dele sem tocar nos dados do produto, e cada banco tem a sua cópia e a sua restauração.
2. **Postgres separado só quando precisar**: se aparecer algo que não cabe no do modelo, cria-se um Postgres à parte, **dentro do mesmo projeto** do Dokploy. Nunca um banco dividido entre projetos (ADR 0011).
3. **Sem porta pública** e **sem Adminer**. O app chega ao banco só pelo n8n (ADR 0003). As migrações seguem pelo workflow 00 e pelos `sql/` numerados.
4. **Cópia:** o backup da VPS inteira da Hostinger, com a restauração testada (o mesmo de hoje no RXSync). Antes de mudança grande, o snapshot do dia.
5. **O Supabase sai.** Os projetos `toada` e `marialuisa` só têm tabelas de sistema, sem dado de pessoa. Eles são apagados **depois** que o Toada estiver rodando no banco novo (o n8n dele usa o Supabase hoje). O conector do Supabase sai em seguida.
6. **AVX:** nada muda. A casa usa o Postgres local no Raspberry (DEC-004 da AVX); o servidor da AVX segue esta regra.

## O RXSync (Fase 4)
Não há mais migração para o Supabase. A Fase 4 passa a ser: o n8n do RXSync no modelo "n8n with Postgres", e os dados de produção vão do Postgres dedicado para o banco `rxsync` desse Postgres, **com a limpeza** (só o necessário, a começar pela CLI-904). O Postgres dedicado e o Adminer saem só depois, com o ok do Jean e o snapshot da Hostinger do dia. A hospedagem continua a mesma (a VPS em São Paulo), então a Política de Privacidade não muda de lugar de hospedagem.

## Consequências
- + Nenhum limite de plano nem pausa; nenhum custo novo; tudo no mesmo servidor de cada projeto.
- + Um modelo só nos quatro projetos; o RXSync não precisa reescrever a conexão para outro serviço.
- − A cópia depende da Hostinger; se a VPS cai, caem o n8n e o banco juntos.
- − O Postgres do modelo é compartilhado pelo n8n e pelo produto no mesmo contêiner: carga alta num afeta o outro. Se acontecer, entra o Postgres separado (item 2).
