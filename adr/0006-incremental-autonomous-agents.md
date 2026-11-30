# ADR 0006 — Agentes autônomos, incrementais

- **Status:** aceito
- **Data:** 2026-11-30

## Contexto
Visão de uma central de desenvolvimento autônoma (estilo Boris Cherny): agentes que executam, revisam e dão merge sozinhos. Mas auto-merge autônomo é a peça de maior risco, e o maior risco da operação é complexidade desnecessária.

## Decisão
Construir autonomia em etapas, cada uma conquistando a próxima:
1. Fundação e padrões (agora).
2. Auditoria diária que só reporta (não altera).
3. Agente que abre PR pra revisão humana.
4. Auto-merge supervisionado, dentro de permissões definidas.

Nenhum agente inventa trabalho quando não há tarefa real.

## Consequências
- + Autonomia ganha confiança aos poucos, sem risco grande de cara.
- − Mais lento que montar tudo de uma vez — de propósito.
