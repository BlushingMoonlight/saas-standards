# Próximos prompts: o que entra na próxima mensagem a cada sessão

O orquestrador junta isto ao próximo prompt de cada sessão e tira daqui quando mandar.

## Todas as sessões

- O ADR 0017 (tokens sem desperdício, 05/12): uma linha no próximo prompt de cada sessão.

- Desde 05/12/2026, 16h20, TODOS os repositórios estão públicos, por decisão do Jean, temporariamente (até
  terminar as etapas), para as Actions não custarem. Regra mais forte: nunca dado de cliente, telefone, e-mail, CPF,
  senha, token ou endereço que não seja público em commit, PR, Issue ou documento; exemplos sempre inventados. Os
  CLAUDE.md que dizem "privado" ficam como estão (a volta é prevista).

- A regra do ADR 0016, item 12 (conferir antes de empurrar), no fim de cada prompt.
- O item 14 do ADR 0016 (05/12, 16h34): enquanto públicos, uso normal das Actions; o rascunho na pilha e os testes só
  no topo ficam opcionais (os testes podem voltar a rodar em todo PR); o item 12 continua. Vai uma vez para cada sessão.

## AVX (decisões do Jean, 05/12/2026)

1. O teste na casa do Jean não é etapa do projeto nem código: ele testa como testa a Maria. A sessão diz "pode
   testar X" quando uma parte estiver pronta, e o retorno dele vira PR. Sai de etapas, planos e Issues tudo o que trata
   a "casa de teste" como entrega (o contrato e o termo de entrega a si mesmo pelo gov.br, DEC-126; montar a Central e
   fazer a entrega a si mesmo; a lista de compras como etapa). DEC nova.
2. No teste dele não entra Raspberry Pi: o Home Assistant num container no projeto `avx` do Dokploy. O produto dos
   clientes não muda (a Central local, DEC-004). A sessão escreve como o HA no Dokploy fala com as peças da casa dele
   (os Shelly por MQTT ou websocket de saída, broker no projeto `avx`; o que só funciona na rede local precisa de quê;
   sem porta aberta no roteador), o passo a passo para o Jean montar pelo iPad e o que o código precisa para rodar
   igual nos dois.
3. Os nomes AVX são famílias de produto (já no prompt de 05/12, 12h22): se a sessão ainda não recebeu, vai junto.

## Maria

- Enviado 06/12, 10h40: o #156 entrou; a tarefa agendada "Maria: rodada diária" criada (trig_0186K8w1eiszyyRWAM8XtShL, 10h41, só com o texto novo do prompt.md); consertar o docs/rodada/prompt.md (a versão antiga repetida depois do "--- fim ---"); o aviso da ia_reserva sai do WhatsApp do Jean (só e-mail e registro técnico, decisão de 05/12); o fechamento do plano.

## RXSync

- Enviado 06/12, 9h45: o lastmod, o limite do painel, as Q-RN e Q-CP4 como DEC, o CP-3 e as Todas as sessões.

- Faxina final (pedido do Jean, 06/12): quando a Maria assumir o chat do site (o passo 16 do plano da Maria), o último PR tira tudo do chat antigo do Chatwoot no site, sem rastro: o código no assets/consentimento.js, no index.html e no teste.html, as entradas da CSP (csp.mjs, conectar_csp.mjs), o texto da Política (versão nova), os testes e o verificar_site.mjs; e o passo do Jean de apagar a caixa "site" no Chatwoot. O Chatwoot das clínicas (o atendimento da Rúbia) FICA. No fechamento: um pente fino de código morto, config e documento velho em todos os repositórios.

## AVX

- Enviado 06/12, 10h40: o GEO e o portão entraram (#84 a #86, site #39 a #52); o ADR 0013 item 4 mudou (saas-standards#42); as Todas as sessões; o próximo da ordem. O Headscale espera o Jean querer montar.

## Toada

- Enviado 06/12, 10h: o resumo do e-mail com chave secreta, a Política (pedido de acesso e tempo de uso), a Q-210 (sem domínio por enquanto), os PRs 15 e 16. Esperando o Jean: o protótipo do site e as Q-207 a Q-214 (exceto a 210).
