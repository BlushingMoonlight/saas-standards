# ADR 0010 — AVX: o acesso remoto da AVX às Centrais pelo Headscale

> **Sem uso desde 09/12/2026:** a AVX encerrou o produto e ficou só com o site (DEC-221 da AVX, avxautomacao-sistema#107); não há frota nem Headscale. Fica como registro.

- **Status:** aceito; os itens 3, 4 e 5 e as "atualizações em ondas" do Contexto foram trocados pelo ADR 0013 (03/12/2026)
- **Data:** 2026-12-01

## Contexto
Cada casa da AVX tem uma Central (Raspberry Pi 5 com Home Assistant e Postgres local). A AVX precisa chegar a cada uma para o suporte, as atualizações em ondas e o painel técnico (DEC-010 do `avxautomacao-sistema`). O Jean decidiu: sem Nabu Casa, sem abrir porta no roteador do cliente, **grátis, fácil e sem precisar mudar depois**. A proposta da sessão da AVX (`docs/propostas/adr-acesso-frota.md`) comparou Tailscale, Headscale, WireGuard próprio, Cloudflare Tunnel e SSH reverso.

O plano grátis do Tailscale é só para uso não comercial; o uso da AVX é comercial, e o plano pago mais barato cobra por usuário (conferido em 01/12/2026 em tailscale.com/pricing). Começar no Tailscale grátis e migrar depois quebra os critérios "grátis" e "não mudar depois".

## Decisão
1. **Headscale**, o servidor de coordenação aberto e grátis, compatível com os clientes do Tailscale, roda **no Dokploy da VPS**, como um projeto próprio da AVX. É recurso compartilhado: o Jean monta pelo painel, com passo a passo do orquestrador (ADR 0005: o Dokploy fica sem MCP).
2. **Cada Central roda o cliente do Tailscale** (aberto e grátis) apontado para o Headscale da AVX. A Central só disca para fora; nada entra pelo roteador do cliente.
3. **Uma chave por Central**, com a etiqueta `central`; as regras (ACL) deixam só os aparelhos da AVX falarem com as Centrais. Uma Central nunca alcança outra. Desfazer uma Central (entregar a casa, roubo) é remover o nó dela.
4. **A casa não depende do túnel:** sem ele, tudo funciona; param só o suporte, o painel técnico e as atualizações.
5. **O Jean opera pelo iPad** com o app do Tailscale apontado para o servidor da AVX.
6. **O painel técnico recebe só sinais técnicos.** Entrar numa Central para suporte **não deixa registro** (decisão do Jean, 01/12/2026, Q-067 da AVX; muda a versão anterior deste item e a parte do registro da DEC-029 dela). Risco aceito: o titular não fica sabendo quando a AVX entra, e a AVX não tem como provar o que fez numa disputa.
7. O acesso é tratamento de dados pela AVX: entra na Política de Privacidade e nos Termos antes do primeiro cliente.

## Consequências
- + Grátis, sem terceiro na coordenação, e o mesmo desenho do primeiro ao último cliente (sem migração).
- − Um serviço a mais na VPS compartilhada: se a VPS cair, o suporte remoto para (as casas, não). O Headscale entra no backup da VPS.
- − A decisão do Jean de que o cliente não corta esse acesso (Q-039, "do jeito que está") fica registrada com o risco: a cláusula pode ser vista como abusiva (CDC) e conflitar com a oposição ao tratamento (LGPD); é tarefa jurídica do Jean.
