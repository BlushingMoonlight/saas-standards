# Próximos prompts: o que entra na próxima mensagem a cada sessão

O orquestrador junta isto ao próximo prompt de cada sessão e tira daqui quando mandar.

## Todas as sessões

- A entrada padrão (Jean, 06/12): no próximo prompt de cada sessão (RXSync, Toada, AVX, Maria), pedir o inventário curto do login de hoje: como se entra na Central (ou administrador) e no painel, as telas, o método, a recuperação, o "lembrar aparelho", como o sistema sabe quem é o dono e os arquivos (SQL, workflows, páginas). Só a lista, sem mudar nada. Com os quatro, o orquestrador escreve o ADR e os dois kits (Central e painel) no saas-standards; depois cada sessão adota no fechamento.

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

- Enviado 06/12, 11h25: #159 entrou; o "só testar" no 79 e no 80 (PR travado), a abertura sem "Boa tarde" fixo, o passo a passo final curto. Segunda 07/12, 17h: a primeira vez da empresa, com o Jean (agenda e #2).

## RXSync

- Enviado 06/12, 12h50: #389, #390, #194 e #195 entraram; Q-CP3-10 = Termos v12 em cima do #196, entram juntos, aviso de 30 dias às clínicas com conta; depois as linhas do plano da Maria do lado do RXSync, a faxina do chat antigo do Chatwoot no site (o Chatwoot das clínicas fica) e o fechamento. O Jean lê os Termos v12.

## AVX

- Enviado 06/12, 12h05: #97 a #102 entraram; Q-213 = a Evolution da AVX não grava mensagens (DATABASE_SAVE_DATA_NEW_MESSAGE, _CHATS, _MESSAGE_UPDATE = false) e a limpeza fica só como rede; as linhas do plano da Maria que são da AVX; o fechamento. O Headscale e o broker esperam o Jean.

## Toada

- Enviado 06/12, 10h: o resumo do e-mail com chave secreta, a Política (pedido de acesso e tempo de uso), a Q-210 (sem domínio por enquanto), os PRs 15 e 16. Esperando o Jean: o protótipo do site e as Q-207 a Q-214 (exceto a 210).

## Segunda etapa (não é prompt agora)

- O motor white label e o Ofício: ver a seção "Segunda etapa" do BACKLOG.md. Começa só depois de fechar as quatro; revisão em 14/12/2026.
