# ADR 0018 — A IA dos produtos é o Claude

Data: 09/12/2026. Decisão do Jean: todos os projetos usam a API do Claude (Anthropic) como a IA principal.

## Decisão

1. **O Claude é a IA principal de todo projeto que tem IA**, pela API da Anthropic, com uma chave por projeto (cada
   uma com o nome do projeto no Console, colada direto na credencial do n8n dele; nunca na conversa nem no git).
2. **Como fica cada projeto:**
   - **Maria Luísa:** o Claude em tudo; a OpenAI só transcreve o áudio e é a reserva automática quando o crédito do
     mês acaba ou a API falha (já era assim).
   - **RXSync:** a IA das clínicas passa ao Claude, com a OpenAI de reserva automática, no padrão da Maria; entra
     primeiro na clínica interna e a Política muda junto (o trabalho está na fila da RXSync).
   - **Toada:** só o Claude, sem a OpenAI nem de reserva (a Dani e a foto da refeição); na falha, o app segue sem IA
     e avisa a pessoa (DEC-186 e DEC-187 do Toada).
   - **AVX:** sem IA própria; ficou só o site, e quem atende é a Maria (DEC-221 da AVX).
3. **O modelo pelo risco e pelo custo:** o Sonnet na conversa, o Haiku no que é simples (classificar, resumir), o Opus
   só onde o ensaio mostrar que vale; a troca de modelo passa por um ensaio antes.
4. **O cache de verdade** (ADR 0017, item 10): o pedido vai por HTTP com `cache_control` no texto fixo.
5. **Nunca calada:** a falha da IA vira aviso (ao Jean ou ao administrador) e, para quem usa, uma mensagem clara; a
   reserva, onde existe, entra sozinha e avisa.
6. **A Política de cada projeto** diz que a IA é da Anthropic, no mesmo PR que liga.

## Por quê

Os créditos mensais da API do plano do Jean pagam o Claude; um fornecedor só simplifica as Políticas, o cache e o
ensaio; a qualidade do Claude nas conversas é a que o Jean quer.
