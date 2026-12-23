# Manual da operação

## O que é isto
A operação tem vários SaaS que compartilham stack e jeito de trabalhar. Este repositório guarda tudo que é comum. Cada SaaS fica no seu próprio repositório, independente e clonável.

## Repositórios (9 no GitHub)
- `saas-standards` (este): os padrões globais.
- `{saas}`: site e app. `{saas}-sistema`: banco, n8n, scripts.
- Os repositórios são públicos, sem dado de terceiro (decisão do Jean de 11/12/2026), menos o `dinamica-corrida`, que é privado.

| Produto | Repos | Situação |
|---|---|---|
| RXSync | `rxsync`, `rxsync-sistema` | ativo, o mais maduro |
| AVX | `avxautomacao` | só o site, com a Maria recebendo os contatos; o `avxautomacao-sistema` foi apagado em 09/12/2026, no fim do encerramento |
| Maria Luísa (a agente do Jean, ADR 0014) | `marialuisa-sistema`, `marialuisa-painel` | no ar, nos quatro papéis; o `marialuisa-painel` é o painel de TV, só com os totais, sem dado nenhum |
| Mopalu (jogo de bichinho virtual) | `mopalu` | em construção; o jogo, o servidor e o aplicativo de Android no mesmo repositório (DEC-001 de lá), com projeto próprio no Dokploy (a criação é o item 310 da #88), com o Postgres dele e sem n8n |

Os outros dois, `dinamica-corrida` (o app Android Passada, privado) e `passada-treinador` (a página do treinador, pública e no ar), são pessoais do Jean e não são produto da operação: saíram dos padrões em 18/12/2026, sem ligação com os outros projetos.

Apagados em 30/11/2026 (Fase 1): a Central (`central`, `central-sistema`, `central-backup`) e o `rxsync-enterprise-evoluir` (projeto de um ex-cliente, DEC-221 do RXSync). O Toada foi encerrado em 11/12/2026 (ADR 0020), e os repositórios `toada` e `toada-sistema` já não existem no GitHub (conferido em 23/12/2026).

## Como as peças se ligam

```mermaid
flowchart TB
  JEAN([Jean: decide, liga e aprova])
  ORQ[Orquestrador<br/>saas-standards: regras, ADRs e a lista única #88]
  AG[Agentes programadores e revisores]
  JEAN --> ORQ
  ORQ -->|abre tarefas| AG
  AG -->|PR| ORQ

  subgraph GH[GitHub]
    RXS[rxsync-sistema<br/>n8n, SQL, mapa]
    RX[rxsync<br/>site, painel e Central]
    MLS[marialuisa-sistema<br/>n8n, SQL, manuais]
    MLP[marialuisa-painel<br/>painel de TV]
    AVX[avxautomacao<br/>site e simulador]
    MO[mopalu<br/>jogo e servidor]
  end
  ORQ -->|Merge com a CI verde| GH

  subgraph VPS[VPS da Hostinger, Dokploy]
    subgraph PRX[Projeto da RXSync]
      N1{{n8n}} --- B1[(banco rxsync)]
      N1 --- W1[Chatwoot e Evolution]
    end
    subgraph PML[Projeto da Maria]
      N2{{n8n}} --- B2[(banco ml)]
      N2 --- W2[Evolution]
    end
    subgraph PMO[Projeto do Mopalu]
      J1[Servidor do jogo] --- B3[(banco mopalu)]
    end
  end

  RXS -->|publica| N1
  MLS -->|publica| N2
  MO -->|publica| J1
  RX -->|webhooks| N1
  MLP -->|só totais| N2
  AVX -->|formulário; chat ainda desligado| N2
  N1 <-->|API, por contrato| N2
  RXS -->|conhecimento| N2
  AVX -->|conhecimento| N2
  W1 --- PAC([Clínicas e pacientes])
  W2 --- CON([Contatos e leads])
  JEAN -->|Projeto do Claude e WhatsApp| N2
```

As ligações entre a Maria e os negócios são só por API, com o contrato no repositório do dono (ADR 0026).

## Quem decide o quê
- **Transversal** (vários SaaS/plataforma): vira ADR em `adr/`. ADR vence DEC (ADR 0001).
- **Local** (um SaaS): fica como `DEC-NNN` no `docs/decisoes.md` do repo.
- Revisor de cada SaaS subordinado a este repositório.

## Onde trabalhar (ADR 0008)
**Orquestrador** (este chat): decide, coordena, abre os programadores e dá o Merge. **Programadores:** agentes abertos por ele, um por tarefa, vários ao mesmo tempo quando não há conflito (ADR 0019 e 0027). **Revisor:** um agente separado. Transversal é serializado.

## Fluxo de desenvolvimento
**Fluxograma → pesquisa de design → protótipo em HTML → código** (`standards/fluxograma.md`). Tudo por PR; o Merge é do orquestrador, depois do revisor e com a CI verde (PR que apaga dado em produção espera o ok do Jean) (`standards/workflow.md`, ADR 0008). Integração por MCP, leitura em produção; o Dokploy fica sem MCP e a infra é feita pelo Jean no painel, com passo a passo do orquestrador (`standards/mcp-first.md`, ADR 0005 e 0021); o banco de cada projeto é lido pelo n8n dele, num conector de leitura no molde da Maria. Docs em markdown padronizado (`standards/markdown.md`).

## Produtos
- **RXSync** — SaaS **multi-clínica**. Cliente ativo real: **a CLI-904**. O projeto de um ex-cliente saiu por inteiro (DEC-221: site, workflow 42 e as `demo_*` no `sql/107`); o **plano Enterprise e a API ficam**.
- **AVX Automação** — automação residencial. A AVX ficou só com o site (DEC-221 da AVX): o painel técnico e a mensalidade saíram, e os contatos vão à Maria.

## "Central" (não confundir)
A Central pessoal/Pepper foi apagada. A **Central RXSync** é o painel admin **dentro** do RXSync e **fica**.

## Estado e roadmap
O estado transversal vive no **`BACKLOG.md`** deste repo — não na conversa.
