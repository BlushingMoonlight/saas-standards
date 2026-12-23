# ADR 0027: Vários programadores ao mesmo tempo, com números reservados

- **Status:** aceito
- **Data:** 2026-12-23
- **Muda:** o ADR 0019, itens 3 e 8.

## Contexto

O ADR 0019 punha um programador por vez em cada repositório e no máximo 6 por repositório por dia. Em 21 e 22/12/2026,
o Jean pediu tantos agentes quantos forem precisos, e o orquestrador passou a rodar vários ao mesmo tempo, também no
mesmo repositório.

## Decisão

1. **Vários programadores ao mesmo tempo**, também no mesmo repositório, quando as tarefas não mexem no mesmo trecho.
   Não há teto por dia. O transversal continua serializado (ADR 0007).
2. **Os números são reservados no prompt.** O orquestrador dá a cada programador os seus números de `sql/`, `DEC-NNN` e
   trava (e o que mais for numerado), acima dos que já estão na `main` e nos PRs abertos. O programador usa só os seus.
   Número que sobra fica vago; onde o conferidor reclama do salto, entra na lista de reservados que ele já tem.
3. **Menos conflito por construção:** cada um em clone próprio, mexendo o mínimo nos arquivos que todos tocam (o índice
   das decisões, o conferidor). Função SQL recriada parte sempre da última versão da `main`.
4. **A ordem do Merge é escrita** pelo orquestrador. PR que ficou em conflito é atualizado sobre a `main`, sem forçar o
   histórico, e a CI roda de novo.
5. O resto do ADR 0019 vale: o programador não abre subagentes, a revisão é de um agente separado e o Merge é do
   orquestrador.

## Consequências

- O trabalho termina antes.
- Gasta mais da cota e pede mais atenção na ordem dos Merges e nos conflitos.
