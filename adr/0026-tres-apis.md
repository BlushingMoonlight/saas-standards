# ADR 0026: Três APIs (a Maria, a RXSync e a AVX só se falam por contrato)

- **Status:** aceito pelo Jean, que autorizou seguir as recomendações da auditoria (22/12/2026, 19h08, e 23/12/2026, 00h10).
- **Data:** 2026-12-23
- **Completa:** o ADR 0011 e o ADR 0014. O item 4 do ADR 0014 (o arquivo de conhecimento) passa a levar também os textos aprovados.

## Contexto

O Jean pediu, em 23/12/2026, que tudo entre a Maria e a RXSync, e entre a Maria e a AVX, seja sempre por API, sem o código de uma dentro da outra. A auditoria daquela noite mostrou que as ligações já eram por API e que nenhum projeto lê o banco do outro. O que estava errado era conteúdo copiado: preço, texto aprovado, fato do produto e nome de etapa da RXSync e da AVX escritos dentro da Maria, e uma regra dela dentro da RXSync. Cópia envelhece sem avisar.

## Decisão

1. **Cada fato tem um dono, e o outro o recebe pela API.** Nada de código, preço, texto, regra, etapa ou tabela de um dentro do outro.

   | Do negócio | Da Maria |
   |---|---|
   | preço, oferta, fato do produto, texto aprovado que sai pela marca, etapa, quem é cliente | o jeito de conversar, as travas, a fila, o ritmo e a etapa interna dela |

2. **Os textos aprovados da RXSync moram e são aprovados no repositório dela**, no `maria/conhecimento.md`, por PR com "travado" no título. A Maria recebe a versão publicada e manda palavra por palavra; sem o texto, nada sai.
3. **Um contrato por API, no repositório do dono**, em OpenAPI 3.0 (JSON), dizendo o que o código faz:

   | API | Contrato |
   |---|---|
   | da Maria | `marialuisa-sistema/docs/api/maria.v1.json` |
   | da RXSync para a Maria | `rxsync-sistema/docs/api/rxsync-maria.v1.json` |
   | da AVX | `avxautomacao/docs/api/avx.v1.json` |

4. **Versão:** dentro da v1 só se acrescenta. Tirar, renomear, exigir campo novo ou apertar um limite é a v2, com as duas no ar até ninguém usar a antiga.
5. **Ordem do Merge:** quem recebe aceita o campo novo primeiro; só depois quem envia manda.
6. **O que cruza a API é código fixo** (`em_teste`), nunca o rótulo da tela. Evento tem `evento_id`, igual em todo reenvio. Uma chave por par, direção e uso (os eventos e a consulta podem dividir a mesma); quem recebe guarda só o SHA-256.
7. **A API da AVX não tem servidor.** Ela é o contrato e um arquivo público, só de leitura, no próprio site (`/api/v1/avx.json`), gerado do `maria/conhecimento.md`, mais a publicação que já vai à Maria no Merge. A AVX não recebe nada. O formulário e o chat do site são portas da API da Maria (as exceções do ADR 0014).
8. **O conferidor na CI** (`scripts/fronteira.mjs`, o mesmo nos três): o contrato bate com o código e não quebra o anterior, e o que é do outro não entra. O que já existia fica numa lista que só diminui.
9. **Exceção com data: o e-mail da AVX no workflow 41 da RXSync.** O plano do Resend tem um webhook só. A RXSync avisa que chegou e-mail, sem o conteúdo. Sai quando houver o segundo webhook (o workflow 33 da Maria está pronto) e é revista até 30/06/2027 (data do orquestrador).

```mermaid
flowchart LR
  subgraph RX[RXSync]
    R1[eventos e consulta]
    R2[conhecimento, textos e preços]
    R3[API da RXSync: saída, lead e estado]
  end
  subgraph AV[AVX, só o site]
    A1[formulário e chat]
    A2[conhecimento]
    A3[API da AVX: avx.json]
  end
  subgraph ML[Maria]
    M1[API da Maria]
    M2[(a versão publicada de cada marca)]
    M3[a conversa e as travas]
  end
  R1 --> M1
  R2 --> M1
  A1 --> M1
  A2 --> M1
  M1 --> M2 --> M3
  M3 --> R3
  M3 -.->|confere a versão| A3
```

## Consequências

- + Mudou o preço ou o texto no negócio, a Maria muda no Merge, sem caçar cópia.
- + Uma mudança que quebraria o outro lado para na CI, antes do ar.
- − Mudança dos dois lados vira dois PRs, em ordem.
- − O conferidor só acha o que as regras descrevem; o revisor continua olhando a fronteira.
