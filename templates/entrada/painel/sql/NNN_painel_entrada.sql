-- Kit do painel (ADR 0022): a entrada dos clientes e dos usuários, com passkey oferecida, código no e-mail, "lembrar
--   este aparelho" e a criação de conta que captura o lead (brainstorm, seção 5.1).
-- O que é: o esquema painel_entrada inteiro (as tabelas, as regras e uma função fixa por ação). A regra mora aqui; o
--   workflow "NN - Sistema - Entrada do painel" só chama estas funções com parâmetros ($1, $2…), nunca SQL montado com o
--   pedido, e manda o e-mail só para o endereço que o banco devolve.
-- O fluxo: templates/entrada/fluxo.md do saas-standards (seções 3 a 9). As telas: templates/entrada/painel/index.html.
--   O irmão: templates/entrada/central/ (o dono e os administradores); o que é igual veio de lá.
-- Quem usa: o workflow da entrada do painel (painel_entrada.pedido, painel_entrada.passkey_chave e
--   painel_entrada.passkey_entrar), a Central da empresa (painel_entrada.conta_convidar e
--   painel_entrada.dono_trocar_email, só por ela, nunca pela página) e a limpeza da empresa (painel_entrada.limpar, uma
--   vez por dia).
-- Pode rodar de novo sem problema: CREATE SCHEMA/TABLE/INDEX IF NOT EXISTS, CREATE OR REPLACE FUNCTION e a config com
--   ON CONFLICT DO NOTHING (o valor que a empresa já gravou fica).
-- Na empresa: copie para o sql/ do repositório -sistema com o próximo número livre e troque os valores da config
--   (seção 1). Sem BEGIN/COMMIT: o arquivo inteiro roda numa transação.
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';
SET LOCAL client_min_messages = warning;

CREATE EXTENSION IF NOT EXISTS pgcrypto;   -- digest (SHA-256) e gen_random_bytes (sorteio)
CREATE SCHEMA IF NOT EXISTS painel_entrada;
COMMENT ON SCHEMA painel_entrada IS 'Entrada do painel (kit do saas-standards, ADR 0022): os clientes e os usuários.';

-- ============================================================ 1) a configuração (troque na empresa)

CREATE TABLE IF NOT EXISTS painel_entrada.config (
  chave  text PRIMARY KEY,   -- nome do ajuste
  valor  text NOT NULL       -- valor do ajuste
);
COMMENT ON TABLE painel_entrada.config IS 'Ajustes da entrada do painel: o domínio da passkey, o endereço, a marca, o aceite, o lead e a Maria.';
COMMENT ON COLUMN painel_entrada.config.chave IS 'rp_id, origem, marca, aceite, lead_base_legal, lead_dias ou maria.';
COMMENT ON COLUMN painel_entrada.config.valor IS 'O valor do ajuste; a empresa troca no seu SQL (o kit traz só exemplos inventados).';
INSERT INTO painel_entrada.config (chave, valor) VALUES
  ('rp_id',  'exemplo.com.br'),            -- TROQUE: o domínio do site onde o painel abre (sem https e sem caminho)
  ('origem', 'https://exemplo.com.br'),    -- TROQUE: o endereço do painel, só o https e o domínio (sem barra no fim)
  ('marca',  'Clínica Exemplo'),           -- TROQUE: o nome que aparece no assunto dos e-mails
  ('aceite', 'Termos v1 · Política de Privacidade v1'),   -- TROQUE: as versões que o aceite da criação de conta prova
  ('lead_base_legal', 'procedimentos preliminares do contrato, a pedido da pessoa (LGPD, art. 7º, V)'),
  ('lead_dias', '30'),                     -- quem parou antes de criar a conta sai depois de tantos dias sem novidade
  ('maria', 'desligada')                   -- ligada: a resposta leva o lead para o nó "Avisar a Maria" (desligado no kit)
ON CONFLICT (chave) DO NOTHING;

-- ============================================================ 2) as tabelas

CREATE TABLE IF NOT EXISTS painel_entrada.contas (
  id         bigserial   PRIMARY KEY,
  nome       text        NOT NULL DEFAULT '',
  situacao   text        NOT NULL DEFAULT 'ativa' CHECK (situacao IN ('ativa', 'encerrada')),
  origem     text        NOT NULL DEFAULT 'criar_conta' CHECK (origem IN ('criar_conta', 'convite_central')),
  criada_em  timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE painel_entrada.contas IS 'As contas do painel (a clínica, a casa…): nasce com o mínimo; o resto a empresa pede depois, dentro do painel.';
COMMENT ON COLUMN painel_entrada.contas.id IS 'Número da conta (a empresa liga as tabelas dela a este número).';
COMMENT ON COLUMN painel_entrada.contas.nome IS 'Nome da conta; vazio até a empresa pedir, dentro do painel (o cadastro progressivo).';
COMMENT ON COLUMN painel_entrada.contas.situacao IS 'ativa ou encerrada (encerrada: ninguém dela entra).';
COMMENT ON COLUMN painel_entrada.contas.origem IS 'criar_conta (a pessoa criou, com o aceite) ou convite_central (a Central da empresa convidou o titular).';
COMMENT ON COLUMN painel_entrada.contas.criada_em IS 'Quando a conta nasceu.';

CREATE TABLE IF NOT EXISTS painel_entrada.pessoas (
  id            bigserial   PRIMARY KEY,
  conta_id      bigint      NOT NULL REFERENCES painel_entrada.contas (id),
  email         text        NOT NULL,
  nome          text        NOT NULL DEFAULT '',
  whatsapp      text        NOT NULL DEFAULT '',
  papel         text        NOT NULL CHECK (papel IN ('dono', 'equipe')),
  situacao      text        NOT NULL DEFAULT 'ativa' CHECK (situacao IN ('ativa', 'convidada', 'removida')),
  convite_ate   timestamptz,
  convidado_por bigint,
  aceite_em     timestamptz,
  aceite_versao text        NOT NULL DEFAULT '',
  removida_em   timestamptz,
  removida_por  bigint,
  ref           text        NOT NULL DEFAULT translate(rtrim(encode(gen_random_bytes(12), 'base64'), '='), '+/', '-_'),
  user_handle   text        NOT NULL UNIQUE DEFAULT translate(rtrim(encode(gen_random_bytes(16), 'base64'), '='), '+/', '-_'),
  criada_em     timestamptz NOT NULL DEFAULT now()
);
-- Quem instalou o kit antes destas colunas: o ADD COLUMN vem antes dos COMMENT (que exigem a coluna). O e-mail único na
-- tabela inteira sai: o e-mail é único só entre quem não saiu (o índice pessoas_email, abaixo), e o de quem saiu fica livre.
ALTER TABLE painel_entrada.pessoas DROP CONSTRAINT IF EXISTS pessoas_email_key;
ALTER TABLE painel_entrada.pessoas ADD COLUMN IF NOT EXISTS removida_em timestamptz;
ALTER TABLE painel_entrada.pessoas ADD COLUMN IF NOT EXISTS removida_por bigint;
ALTER TABLE painel_entrada.pessoas ADD COLUMN IF NOT EXISTS ref text NOT NULL DEFAULT translate(rtrim(encode(gen_random_bytes(12), 'base64'), '='), '+/', '-_');
COMMENT ON TABLE painel_entrada.pessoas IS 'Quem entra no painel: o dono da conta (quem criou ou quem a Central convidou) e a equipe (por convite do dono).';
COMMENT ON COLUMN painel_entrada.pessoas.id IS 'Número da pessoa.';
COMMENT ON COLUMN painel_entrada.pessoas.conta_id IS 'A conta da pessoa (um e-mail entra numa conta só).';
COMMENT ON COLUMN painel_entrada.pessoas.email IS 'E-mail de entrada, em minúsculas; o código só vai para este endereço. Único entre quem não foi removido (pessoas_email): o e-mail de quem saiu fica livre para criar conta ou ser convidado de novo.';
COMMENT ON COLUMN painel_entrada.pessoas.nome IS 'Nome que a pessoa deu (o "Olá" e o menu da conta); vazio para o convidado até ele dizer.';
COMMENT ON COLUMN painel_entrada.pessoas.whatsapp IS 'WhatsApp da criação de conta, só os dígitos (com o DDD); vazio para o convidado.';
COMMENT ON COLUMN painel_entrada.pessoas.papel IS 'dono (um por conta) ou equipe (por convite do dono).';
COMMENT ON COLUMN painel_entrada.pessoas.situacao IS 'ativa, convidada (até entrar pela primeira vez) ou removida.';
COMMENT ON COLUMN painel_entrada.pessoas.convite_ate IS 'Até quando o convite vale (7 dias); vazio para quem já entrou.';
COMMENT ON COLUMN painel_entrada.pessoas.convidado_por IS 'Quem convidou (pessoas.id); vazio para quem criou a conta ou foi convidado pela Central.';
COMMENT ON COLUMN painel_entrada.pessoas.aceite_em IS 'Quando aceitou os Termos e a Política (na criação de conta ou na primeira entrada do convite).';
COMMENT ON COLUMN painel_entrada.pessoas.aceite_versao IS 'As versões aceitas (config aceite), a prova do aceite.';
COMMENT ON COLUMN painel_entrada.pessoas.removida_em IS 'Quando o dono removeu a pessoa da equipe (Pessoas › "Remover"); vazio = não foi removida.';
COMMENT ON COLUMN painel_entrada.pessoas.removida_por IS 'Quem removeu (pessoas.id do dono).';
COMMENT ON COLUMN painel_entrada.pessoas.ref IS 'Identificador sorteado que a lista de Pessoas mostra (o "Remover" usa): o mesmo formato do convite pendente, para a lista não dizer quem é cliente; sorteado de novo a cada troca de e-mail.';
COMMENT ON COLUMN painel_entrada.pessoas.user_handle IS 'Identificador aleatório da pessoa na passkey (user.id do WebAuthn); nunca o e-mail.';
COMMENT ON COLUMN painel_entrada.pessoas.criada_em IS 'Quando a pessoa foi gravada.';
CREATE UNIQUE INDEX IF NOT EXISTS pessoas_um_dono ON painel_entrada.pessoas (conta_id) WHERE papel = 'dono' AND situacao <> 'removida';
CREATE UNIQUE INDEX IF NOT EXISTS pessoas_email ON painel_entrada.pessoas (email) WHERE situacao <> 'removida';
CREATE UNIQUE INDEX IF NOT EXISTS pessoas_ref ON painel_entrada.pessoas (ref);

-- O convite pendente para um e-mail que já entra noutra conta (ou já tem convite noutra): o dono vê "Convidado" na
-- lista, igual a quem não tem conta, e a lista não diz quem é cliente (OWASP, mensagens que não revelam a conta).
-- Ele não dá entrada: se o e-mail ficar livre dentro do prazo (a pessoa saiu da outra conta), a primeira entrada pelo
-- código vira o convite de verdade (painel_entrada.entrar_email).
CREATE TABLE IF NOT EXISTS painel_entrada.convites (
  id            bigserial   PRIMARY KEY,
  conta_id      bigint      NOT NULL REFERENCES painel_entrada.contas (id),
  email         text        NOT NULL,
  convidado_por bigint      NOT NULL,
  convite_ate   timestamptz NOT NULL,
  ref           text        NOT NULL UNIQUE DEFAULT translate(rtrim(encode(gen_random_bytes(12), 'base64'), '='), '+/', '-_'),
  criado_em     timestamptz NOT NULL DEFAULT now(),
  fim_em        timestamptz,
  motivo_fim    text
);
COMMENT ON TABLE painel_entrada.convites IS 'Convites pendentes para e-mails que já entram noutra conta: aparecem como "Convidado" na lista do dono, sem revelar que o e-mail é cliente.';
COMMENT ON COLUMN painel_entrada.convites.id IS 'Número do convite.';
COMMENT ON COLUMN painel_entrada.convites.conta_id IS 'A conta que convidou.';
COMMENT ON COLUMN painel_entrada.convites.email IS 'O e-mail convidado, em minúsculas.';
COMMENT ON COLUMN painel_entrada.convites.convidado_por IS 'Quem convidou (pessoas.id do dono).';
COMMENT ON COLUMN painel_entrada.convites.ref IS 'Identificador sorteado que a lista mostra, no mesmo formato do de pessoas.ref (nada na lista diz de qual tabela veio); vira o ref da pessoa quando o convite é usado.';
COMMENT ON COLUMN painel_entrada.convites.convite_ate IS 'Até quando aparece como convidado (7 dias, como o convite comum).';
COMMENT ON COLUMN painel_entrada.convites.criado_em IS 'Quando o dono convidou.';
COMMENT ON COLUMN painel_entrada.convites.fim_em IS 'Quando saiu da lista (removido pelo dono, virou convite de verdade ou foi substituído); vazio = pendente.';
COMMENT ON COLUMN painel_entrada.convites.motivo_fim IS 'removido, usado ou substituido.';
CREATE UNIQUE INDEX IF NOT EXISTS convites_pendente ON painel_entrada.convites (conta_id, email) WHERE fim_em IS NULL;

CREATE TABLE IF NOT EXISTS painel_entrada.leads (
  id             bigserial   PRIMARY KEY,
  email          text        NOT NULL UNIQUE,
  nome           text        NOT NULL DEFAULT '',
  whatsapp       text        NOT NULL DEFAULT '',
  etapa          text        NOT NULL DEFAULT 'comecou' CHECK (etapa IN ('comecou', 'conta_criada')),
  aceite_em      timestamptz,
  aceite_versao  text        NOT NULL DEFAULT '',
  origem         text        NOT NULL DEFAULT '',
  campanha       text        NOT NULL DEFAULT '',
  base_legal     text        NOT NULL,
  ip             text        NOT NULL DEFAULT '',
  conta_id       bigint,
  criado_em      timestamptz NOT NULL DEFAULT now(),
  atualizado_em  timestamptz NOT NULL DEFAULT now(),
  maria_em       timestamptz
);
COMMENT ON TABLE painel_entrada.leads IS 'A conta começada é um lead (brainstorm 5.1; ADR 0022, Q5): gravado no primeiro passo do "Criar conta", mesmo que a pessoa pare no código.';
COMMENT ON COLUMN painel_entrada.leads.id IS 'Número do lead.';
COMMENT ON COLUMN painel_entrada.leads.email IS 'E-mail digitado, em minúsculas (um lead por e-mail; o pedido de novo atualiza).';
COMMENT ON COLUMN painel_entrada.leads.nome IS 'Nome digitado.';
COMMENT ON COLUMN painel_entrada.leads.whatsapp IS 'WhatsApp digitado, só os dígitos (com o DDD).';
COMMENT ON COLUMN painel_entrada.leads.etapa IS 'comecou (pediu o código) ou conta_criada (confirmou o código e a conta nasceu).';
COMMENT ON COLUMN painel_entrada.leads.aceite_em IS 'Quando marcou o aceite (os Termos e a Política) no "Criar conta".';
COMMENT ON COLUMN painel_entrada.leads.aceite_versao IS 'As versões aceitas (config aceite).';
COMMENT ON COLUMN painel_entrada.leads.origem IS 'De onde veio: a página e a origem (utm_source), sem o que vem depois do ?.';
COMMENT ON COLUMN painel_entrada.leads.campanha IS 'A campanha (utm_campaign), quando houver.';
COMMENT ON COLUMN painel_entrada.leads.base_legal IS 'A base legal do tratamento (config lead_base_legal), gravada com o lead.';
COMMENT ON COLUMN painel_entrada.leads.ip IS 'IP do pedido (a prova do aceite).';
COMMENT ON COLUMN painel_entrada.leads.conta_id IS 'A conta que nasceu deste lead; vazio enquanto a pessoa não confirmou o código.';
COMMENT ON COLUMN painel_entrada.leads.criado_em IS 'O primeiro pedido.';
COMMENT ON COLUMN painel_entrada.leads.atualizado_em IS 'O último pedido ou a conta criada (a limpeza conta daqui).';
COMMENT ON COLUMN painel_entrada.leads.maria_em IS 'Quando o lead foi entregue à Maria (vazio com a Maria desligada).';

CREATE TABLE IF NOT EXISTS painel_entrada.passkeys (
  id            bigserial   PRIMARY KEY,
  pessoa_id     bigint      NOT NULL REFERENCES painel_entrada.pessoas (id),
  credencial    text        NOT NULL UNIQUE,
  chave_publica text        NOT NULL,
  algoritmo     int         NOT NULL CHECK (algoritmo IN (-7, -8, -257)),
  contador      bigint      NOT NULL DEFAULT 0,
  aparelho      text        NOT NULL DEFAULT '',
  criada_em     timestamptz NOT NULL DEFAULT now(),
  ultimo_uso_em timestamptz,
  removida_em   timestamptz
);
COMMENT ON TABLE painel_entrada.passkeys IS 'As chaves de acesso (passkeys): só a chave pública; a privada nunca sai do aparelho.';
COMMENT ON COLUMN painel_entrada.passkeys.id IS 'Número da chave (aparece em Segurança › Chaves de acesso).';
COMMENT ON COLUMN painel_entrada.passkeys.pessoa_id IS 'De quem é a chave.';
COMMENT ON COLUMN painel_entrada.passkeys.credencial IS 'O id da credencial (base64url), como o navegador manda.';
COMMENT ON COLUMN painel_entrada.passkeys.chave_publica IS 'A chave pública em SPKI (base64url), do getPublicKey() do navegador.';
COMMENT ON COLUMN painel_entrada.passkeys.algoritmo IS 'O algoritmo COSE: -7 (ES256), -8 (Ed25519) ou -257 (RS256).';
COMMENT ON COLUMN painel_entrada.passkeys.contador IS 'O último contador de assinaturas (a passkey sincronizada manda sempre 0).';
COMMENT ON COLUMN painel_entrada.passkeys.aparelho IS 'Aparelho e navegador quando a chave foi criada.';
COMMENT ON COLUMN painel_entrada.passkeys.criada_em IS 'Quando a chave foi criada.';
COMMENT ON COLUMN painel_entrada.passkeys.ultimo_uso_em IS 'A última entrada ou confirmação com esta chave.';
COMMENT ON COLUMN painel_entrada.passkeys.removida_em IS 'Quando saiu (Remover, chaves antigas, troca de e-mail); vazio = vale.';

CREATE TABLE IF NOT EXISTS painel_entrada.desafios (
  id          bigserial   PRIMARY KEY,
  para        text        NOT NULL CHECK (para IN ('codigo', 'conta', 'email_novo', 'convite', 'passkey', 'reconfirmar', 'criar')),
  pessoa_id   bigint,
  lead_id     bigint,
  sessao_id   bigint,
  email_hash  text,
  email_novo  text,
  nome        text,
  whatsapp    text,
  token_hash  text        NOT NULL UNIQUE,
  codigo_hash text,
  erros       int         NOT NULL DEFAULT 0,
  criado_em   timestamptz NOT NULL DEFAULT now(),
  expira_em   timestamptz NOT NULL,
  usado_em    timestamptz,
  ip          text        NOT NULL DEFAULT '',
  aparelho    text
);
COMMENT ON TABLE painel_entrada.desafios IS 'Os desafios de uso único: o código no e-mail (entrar, criar conta, trocar o e-mail) e os da passkey; só os resumos.';
COMMENT ON COLUMN painel_entrada.desafios.id IS 'Número do desafio.';
COMMENT ON COLUMN painel_entrada.desafios.para IS 'codigo (entrar, 10 min), conta (criar conta, 10 min), email_novo (trocar o próprio e-mail, 10 min), convite (um convite ou uma troca de e-mail pelo dono: só conta nos limites, nunca vale), passkey (entrar, 5 min), reconfirmar (Face ID de novo, 5 min) ou criar (nova passkey, 5 min).';
COMMENT ON COLUMN painel_entrada.desafios.pessoa_id IS 'A pessoa; vazio no e-mail desconhecido (o desafio não vale), na criação de conta e na passkey sugerida pelo teclado.';
COMMENT ON COLUMN painel_entrada.desafios.lead_id IS 'O lead da criação de conta (para = conta); vazio no e-mail que já tem conta (o desafio não vale).';
COMMENT ON COLUMN painel_entrada.desafios.sessao_id IS 'A sessão que pediu (reconfirmar, criar e email_novo).';
COMMENT ON COLUMN painel_entrada.desafios.email_hash IS 'SHA-256 do e-mail para onde o código foi (para os limites de envio, conhecido ou não).';
COMMENT ON COLUMN painel_entrada.desafios.email_novo IS 'O e-mail novo pedido em "Trocar o e-mail" (só no para = email_novo; a limpeza apaga).';
COMMENT ON COLUMN painel_entrada.desafios.nome IS 'O nome digitado no "Criar conta"; só vai ao lead e à conta com o código certo (a limpeza apaga).';
COMMENT ON COLUMN painel_entrada.desafios.whatsapp IS 'O WhatsApp digitado no "Criar conta", só os dígitos; só vai ao lead e à conta com o código certo (a limpeza apaga).';
COMMENT ON COLUMN painel_entrada.desafios.token_hash IS 'SHA-256 do desafio que só a aba recebeu (o token do código ou o challenge da passkey).';
COMMENT ON COLUMN painel_entrada.desafios.codigo_hash IS 'SHA-256 do código de 6 dígitos (nos desafios de código).';
COMMENT ON COLUMN painel_entrada.desafios.erros IS 'Erros neste desafio; com 5, ele não vale mais.';
COMMENT ON COLUMN painel_entrada.desafios.criado_em IS 'Quando foi sorteado (os limites de envio contam por aqui).';
COMMENT ON COLUMN painel_entrada.desafios.expira_em IS 'Até quando vale.';
COMMENT ON COLUMN painel_entrada.desafios.usado_em IS 'Quando foi usado (uso único).';
COMMENT ON COLUMN painel_entrada.desafios.ip IS 'IP de quem pediu.';
COMMENT ON COLUMN painel_entrada.desafios.aparelho IS 'O aparelho lembrado que pediu o código (l + o número da lembrança); vazio = aparelho desconhecido (os limites de envio contam pelo IP).';
CREATE INDEX IF NOT EXISTS desafios_email ON painel_entrada.desafios (email_hash, criado_em);
CREATE INDEX IF NOT EXISTS desafios_ip ON painel_entrada.desafios (ip, criado_em) WHERE codigo_hash IS NOT NULL;
CREATE TABLE IF NOT EXISTS painel_entrada.lembrancas (
  id             bigserial   PRIMARY KEY,
  pessoa_id      bigint      NOT NULL REFERENCES painel_entrada.pessoas (id),
  atual_hash     text        NOT NULL UNIQUE,
  atual_pendente text,
  anterior_hash  text,
  anterior_ate   timestamptz,
  tipo_aparelho  text        NOT NULL DEFAULT '',
  nome           text        NOT NULL DEFAULT '',
  como           text        NOT NULL DEFAULT '',
  criado_em      timestamptz NOT NULL DEFAULT now(),
  vence_em       timestamptz NOT NULL,
  ultimo_uso_em  timestamptz NOT NULL DEFAULT now(),
  ultimo_ip      text        NOT NULL DEFAULT '',
  desativado_em  timestamptz,
  motivo_fim     text        NOT NULL DEFAULT ''
);
COMMENT ON TABLE painel_entrada.lembrancas IS '"Lembrar este aparelho": só o SHA-256 da lembrança; ela muda a cada uso (o esquema da RXSync).';
COMMENT ON COLUMN painel_entrada.lembrancas.id IS 'Número do aparelho (aparece em Segurança › Aparelhos).';
COMMENT ON COLUMN painel_entrada.lembrancas.pessoa_id IS 'De quem é o aparelho.';
COMMENT ON COLUMN painel_entrada.lembrancas.atual_hash IS 'SHA-256 da lembrança atual.';
COMMENT ON COLUMN painel_entrada.lembrancas.atual_pendente IS 'A lembrança atual em claro, só até a página confirmar que guardou (folga de rede).';
COMMENT ON COLUMN painel_entrada.lembrancas.anterior_hash IS 'SHA-256 da lembrança anterior.';
COMMENT ON COLUMN painel_entrada.lembrancas.anterior_ate IS 'Até quando a anterior vale (24 horas, só enquanto a nova nunca foi usada).';
COMMENT ON COLUMN painel_entrada.lembrancas.tipo_aparelho IS 'iPad, iPhone, Mac… (a folga só vale do mesmo tipo).';
COMMENT ON COLUMN painel_entrada.lembrancas.nome IS 'Aparelho e navegador ao lembrar.';
COMMENT ON COLUMN painel_entrada.lembrancas.como IS 'Como entrou da última vez: passkey, codigo ou lembrado.';
COMMENT ON COLUMN painel_entrada.lembrancas.criado_em IS 'Quando foi lembrado.';
COMMENT ON COLUMN painel_entrada.lembrancas.vence_em IS 'criado_em + 90 dias (o máximo).';
COMMENT ON COLUMN painel_entrada.lembrancas.ultimo_uso_em IS 'Último uso (30 dias sem uso = vencido).';
COMMENT ON COLUMN painel_entrada.lembrancas.ultimo_ip IS 'IP do último uso.';
COMMENT ON COLUMN painel_entrada.lembrancas.desativado_em IS 'Esquecido, sair, cópia, sair de todos, troca de e-mail ou vencido.';
COMMENT ON COLUMN painel_entrada.lembrancas.motivo_fim IS 'esquecido, sair, copia, sair_todos, email_trocado, removida ou vencido.';

CREATE TABLE IF NOT EXISTS painel_entrada.sessoes (
  id              bigserial   PRIMARY KEY,
  pessoa_id       bigint      NOT NULL REFERENCES painel_entrada.pessoas (id),
  token_hash      text        NOT NULL UNIQUE,
  como            text        NOT NULL,
  lembranca_id    bigint,
  faceid_em       timestamptz,
  criada_em       timestamptz NOT NULL DEFAULT now(),
  expira_em       timestamptz NOT NULL,
  ultimo_uso_em   timestamptz NOT NULL DEFAULT now(),
  ip              text        NOT NULL DEFAULT '',
  navegador       text        NOT NULL DEFAULT '',
  encerrada_em    timestamptz,
  motivo_fim      text        NOT NULL DEFAULT ''
);
COMMENT ON TABLE painel_entrada.sessoes IS 'As sessões abertas (a página guarda o token só na aba); 8 horas no máximo, 2 horas sem uso (ADR 0022, Q2).';
COMMENT ON COLUMN painel_entrada.sessoes.id IS 'Número da sessão.';
COMMENT ON COLUMN painel_entrada.sessoes.pessoa_id IS 'De quem é a sessão.';
COMMENT ON COLUMN painel_entrada.sessoes.token_hash IS 'SHA-256 do token da sessão.';
COMMENT ON COLUMN painel_entrada.sessoes.como IS 'passkey, codigo, conta (acabou de criar a conta) ou lembrado.';
COMMENT ON COLUMN painel_entrada.sessoes.lembranca_id IS 'O aparelho lembrado desta sessão.';
COMMENT ON COLUMN painel_entrada.sessoes.faceid_em IS 'Último Face ID nesta sessão (a ação perigosa pede um recente; sem passkey, vale a entrada pelo código há pouco).';
COMMENT ON COLUMN painel_entrada.sessoes.criada_em IS 'Quando abriu (a passkey nova só é criada até 5 minutos depois).';
COMMENT ON COLUMN painel_entrada.sessoes.expira_em IS 'criada_em + 8 horas.';
COMMENT ON COLUMN painel_entrada.sessoes.ultimo_uso_em IS 'Último pedido (2 horas sem uso = encerrada).';
COMMENT ON COLUMN painel_entrada.sessoes.ip IS 'IP ao abrir.';
COMMENT ON COLUMN painel_entrada.sessoes.navegador IS 'Aparelho e navegador ao abrir.';
COMMENT ON COLUMN painel_entrada.sessoes.encerrada_em IS 'Quando foi encerrada; vazio = aberta (se dentro do prazo).';
COMMENT ON COLUMN painel_entrada.sessoes.motivo_fim IS 'sair, sair_todos, esquecido, email_trocado ou removida.';

CREATE TABLE IF NOT EXISTS painel_entrada.registro (
  id        bigserial   PRIMARY KEY,
  quando    timestamptz NOT NULL DEFAULT now(),
  evento    text        NOT NULL,
  pessoa_id bigint,
  detalhes  jsonb       NOT NULL DEFAULT '{}',
  ip        text        NOT NULL DEFAULT '',
  navegador text        NOT NULL DEFAULT '',
  email_hash text,
  aparelho  text
);
COMMENT ON TABLE painel_entrada.registro IS 'O registro da entrada (12 meses). Nunca o código, a lembrança, a sessão nem a chave.';
COMMENT ON COLUMN painel_entrada.registro.id IS 'Número do registro.';
COMMENT ON COLUMN painel_entrada.registro.quando IS 'Quando aconteceu.';
COMMENT ON COLUMN painel_entrada.registro.evento IS 'entrada, erro, bloqueio, conta_pedida, conta_criada, passkey_criada, passkey_removida, aparelho_lembrado, aparelho_esquecido, copia, saida, saida_todos, convite, email_trocado, conta_convidada, pessoa_removida ou aceite (o convidado aceitou os Termos e a Política no primeiro acesso).';
COMMENT ON COLUMN painel_entrada.registro.pessoa_id IS 'A pessoa, quando se sabe.';
COMMENT ON COLUMN painel_entrada.registro.detalhes IS 'O que ajuda a entender (o motivo do erro, como entrou); nunca segredo.';
COMMENT ON COLUMN painel_entrada.registro.ip IS 'IP do pedido (os limites por IP contam por aqui).';
COMMENT ON COLUMN painel_entrada.registro.navegador IS 'Aparelho e navegador do pedido.';
COMMENT ON COLUMN painel_entrada.registro.email_hash IS 'SHA-256 do e-mail do erro, quando se sabe (o limite por e-mail conta por aqui).';
COMMENT ON COLUMN painel_entrada.registro.aparelho IS 'O aparelho lembrado do erro (l + o número da lembrança); vazio = aparelho desconhecido.';
CREATE INDEX IF NOT EXISTS registro_erros ON painel_entrada.registro (quando) WHERE evento = 'erro';
CREATE INDEX IF NOT EXISTS registro_erros_ip ON painel_entrada.registro (ip, quando) WHERE evento = 'erro';
CREATE INDEX IF NOT EXISTS registro_erros_email ON painel_entrada.registro (email_hash, quando) WHERE evento = 'erro';
CREATE INDEX IF NOT EXISTS registro_erros_aparelho ON painel_entrada.registro (aparelho, quando) WHERE evento = 'erro';

-- ============================================================ 3) ajudantes

CREATE OR REPLACE FUNCTION painel_entrada.sha(t text) RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT encode(digest(COALESCE(t, ''), 'sha256'), 'hex');
$$;
CREATE OR REPLACE FUNCTION painel_entrada.sorteio(n int) RETURNS text LANGUAGE sql VOLATILE AS $$
  SELECT encode(gen_random_bytes(n), 'hex');   -- n bytes = 2n letras
$$;
CREATE OR REPLACE FUNCTION painel_entrada.b64url(b bytea) RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT translate(rtrim(replace(encode(b, 'base64'), E'\n', ''), '='), '+/', '-_');
$$;
CREATE OR REPLACE FUNCTION painel_entrada.de_b64url(t text) RETURNS bytea LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE WHEN COALESCE(t, '') ~ '^[A-Za-z0-9_-]+$'
    THEN decode(rpad(translate(t, '-_', '+/'), ((length(t) + 3) / 4) * 4, '='), 'base64') END;
$$;
CREATE OR REPLACE FUNCTION painel_entrada.cfg(p text) RETURNS text LANGUAGE sql STABLE AS $$
  SELECT valor FROM painel_entrada.config WHERE chave = p;
$$;
CREATE OR REPLACE FUNCTION painel_entrada.mascarar(p_email text) RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT left(split_part(p_email, '@', 1), 1) || '•••@' || split_part(p_email, '@', 2);
$$;
CREATE OR REPLACE FUNCTION painel_entrada.hora(t timestamptz) RETURNS text LANGUAGE sql STABLE AS $$
  SELECT replace(to_char(t AT TIME ZONE 'America/Sao_Paulo', 'HH24"h"MI'), 'h00', 'h');
$$;
CREATE OR REPLACE FUNCTION painel_entrada.registrar(p_evento text, p_pessoa bigint, p_det jsonb, p_ip text, p_nav text) RETURNS void LANGUAGE sql AS $$
  INSERT INTO painel_entrada.registro (evento, pessoa_id, detalhes, ip, navegador)
  VALUES (p_evento, p_pessoa, COALESCE(p_det, '{}'), left(COALESCE(p_ip, ''), 80), left(COALESCE(p_nav, ''), 120));
$$;
CREATE OR REPLACE FUNCTION painel_entrada.r(p jsonb) RETURNS jsonb LANGUAGE sql IMMUTABLE AS $$
  SELECT jsonb_build_object('resposta', p);
$$;

CREATE OR REPLACE FUNCTION painel_entrada.bloqueado_ate(p_ip text, p_email_hash text, p_aparelho text) RETURNS timestamptz LANGUAGE sql STABLE AS $$
  SELECT max(ate) FROM (
    SELECT (SELECT quando FROM painel_entrada.registro WHERE evento = 'erro' AND aparelho = p_aparelho
              AND quando > now() - interval '15 minutes' ORDER BY quando DESC OFFSET 4 LIMIT 1) + interval '15 minutes' AS ate
     WHERE p_aparelho IS NOT NULL
    UNION ALL
    SELECT (SELECT quando FROM painel_entrada.registro WHERE evento = 'erro' AND email_hash = p_email_hash AND aparelho IS NULL
              AND quando > now() - interval '15 minutes' ORDER BY quando DESC OFFSET 9 LIMIT 1) + interval '15 minutes'
     WHERE p_aparelho IS NULL AND p_email_hash IS NOT NULL
    UNION ALL
    SELECT (SELECT quando FROM painel_entrada.registro WHERE evento = 'erro' AND ip = left(COALESCE(p_ip, ''), 80) AND aparelho IS NULL
              AND quando > now() - interval '15 minutes' ORDER BY quando DESC OFFSET 49 LIMIT 1) + interval '15 minutes'
     WHERE p_aparelho IS NULL
  ) x WHERE ate > now();
$$;
CREATE OR REPLACE FUNCTION painel_entrada.resposta_bloqueio(p_ip text, p_email_hash text, p_aparelho text) RETURNS jsonb LANGUAGE sql STABLE AS $$
  SELECT CASE WHEN b IS NOT NULL THEN painel_entrada.r(jsonb_build_object('ok', false, 'bloqueado', true, 'ate', b,
    'ate_hora', painel_entrada.hora(b))) END
    FROM (SELECT painel_entrada.bloqueado_ate(p_ip, p_email_hash, p_aparelho) AS b) x;
$$;
CREATE OR REPLACE FUNCTION painel_entrada.errou(p_motivo text, p_pessoa bigint, p_ip text, p_nav text, p_email_hash text, p_aparelho text)
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO painel_entrada.registro (evento, pessoa_id, detalhes, ip, navegador, email_hash, aparelho)
  VALUES ('erro', p_pessoa, jsonb_build_object('motivo', p_motivo), left(COALESCE(p_ip, ''), 80), left(COALESCE(p_nav, ''), 120),
          p_email_hash, p_aparelho);
  IF painel_entrada.bloqueado_ate(p_ip, p_email_hash, p_aparelho) IS NOT NULL THEN
    INSERT INTO painel_entrada.registro (evento, pessoa_id, detalhes, ip, navegador, email_hash, aparelho)
    VALUES ('bloqueio', p_pessoa, jsonb_build_object('ate', painel_entrada.bloqueado_ate(p_ip, p_email_hash, p_aparelho),
            'por', CASE WHEN p_aparelho IS NOT NULL THEN 'aparelho' ELSE 'email_ou_ip' END),
            left(COALESCE(p_ip, ''), 80), left(COALESCE(p_nav, ''), 120), p_email_hash, p_aparelho);
  END IF;
END $$;

-- O aparelho lembrado que fez o pedido (a lembrança do localStorage, atual ou a anterior na folga de rede), como
-- 'l' + o número; vazio = aparelho desconhecido. Com p_pessoa, só vale o aparelho daquela pessoa.
CREATE OR REPLACE FUNCTION painel_entrada.aparelho_de(p_pessoa bigint, p_lembranca text) RETURNS text LANGUAGE sql STABLE AS $$
  SELECT 'l' || id FROM painel_entrada.lembrancas
   WHERE COALESCE(p_lembranca, '') ~ '^[0-9a-f]{64}$'
     AND (atual_hash = painel_entrada.sha(p_lembranca) OR (anterior_hash = painel_entrada.sha(p_lembranca) AND anterior_ate > now()))
     AND desativado_em IS NULL AND vence_em > now() AND ultimo_uso_em > now() - interval '30 days'
     AND (p_pessoa IS NULL OR pessoa_id = p_pessoa)
   LIMIT 1;
$$;

-- A sessão pelo token: aberta, dentro das 8 horas e com uso nas últimas 2 horas (ADR 0022, Q2). Marca o uso.
CREATE OR REPLACE FUNCTION painel_entrada.sessao(p_token text) RETURNS painel_entrada.sessoes LANGUAGE plpgsql AS $$
DECLARE s painel_entrada.sessoes;
BEGIN
  SELECT * INTO s FROM painel_entrada.sessoes
   WHERE token_hash = painel_entrada.sha(p_token) AND encerrada_em IS NULL AND expira_em > now()
     AND ultimo_uso_em > now() - interval '2 hours';
  IF FOUND THEN UPDATE painel_entrada.sessoes SET ultimo_uso_em = now() WHERE id = s.id; END IF;
  RETURN s;
END $$;

-- Lembra o aparelho (depois de uma entrada completa). Devolve a lembrança em claro: só a página guarda.
CREATE OR REPLACE FUNCTION painel_entrada.lembrar(p_pessoa bigint, p_sessao bigint, p_como text, p_ip text, p_nav text) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v text := painel_entrada.sorteio(32); v_id bigint;
BEGIN
  INSERT INTO painel_entrada.lembrancas (pessoa_id, atual_hash, atual_pendente, tipo_aparelho, nome, como, vence_em, ultimo_ip)
  VALUES (p_pessoa, painel_entrada.sha(v), v, split_part(COALESCE(p_nav, ''), ' · ', 1), left(COALESCE(p_nav, ''), 80), p_como,
          now() + interval '90 days', left(COALESCE(p_ip, ''), 80))
  RETURNING id INTO v_id;
  UPDATE painel_entrada.sessoes SET lembranca_id = v_id WHERE id = p_sessao;
  PERFORM painel_entrada.registrar('aparelho_lembrado', p_pessoa, jsonb_build_object('aparelho', v_id), p_ip, p_nav);
  RETURN v;
END $$;

-- Encerra as sessões e esquece os aparelhos de uma pessoa (sair de todos, troca de e-mail).
-- p_menos_sessao: a sessão que fica (na troca do próprio e-mail, a desta aba); vazio = todas.
CREATE OR REPLACE FUNCTION painel_entrada.encerrar_tudo(p_pessoa bigint, p_motivo text, p_menos_sessao bigint) RETURNS int LANGUAGE plpgsql AS $$
DECLARE n int;
BEGIN
  UPDATE painel_entrada.sessoes SET encerrada_em = now(), motivo_fim = p_motivo
   WHERE pessoa_id = p_pessoa AND encerrada_em IS NULL AND id IS DISTINCT FROM p_menos_sessao;
  UPDATE painel_entrada.lembrancas SET desativado_em = now(), motivo_fim = p_motivo
   WHERE pessoa_id = p_pessoa AND desativado_em IS NULL;
  GET DIAGNOSTICS n = ROW_COUNT;
  UPDATE painel_entrada.desafios SET usado_em = now() WHERE pessoa_id = p_pessoa AND usado_em IS NULL;
  RETURN n;
END $$;

-- O e-mail que o workflow manda: sempre para o endereço do banco.
CREATE OR REPLACE FUNCTION painel_entrada.email(p_pessoa bigint, p_assunto text, p_texto text) RETURNS jsonb LANGUAGE sql STABLE AS $$
  SELECT jsonb_build_object('para', email, 'assunto', painel_entrada.cfg('marca') || ': ' || p_assunto, 'texto', p_texto)
    FROM painel_entrada.pessoas WHERE id = p_pessoa;
$$;
-- O e-mail para um endereço que o banco já tinha e vai deixar de ter (o aviso ao e-mail antigo numa troca). O workflow
-- manda o "email" e cada um dos "emails" da resposta.
CREATE OR REPLACE FUNCTION painel_entrada.email_para(p_para text, p_assunto text, p_texto text) RETURNS jsonb LANGUAGE sql STABLE AS $$
  SELECT jsonb_build_object('para', p_para, 'assunto', painel_entrada.cfg('marca') || ': ' || p_assunto, 'texto', p_texto);
$$;

-- O Face ID foi confirmado nesta sessão há pouco (a ação perigosa pede). Remover uma chave, trocar o e-mail e
-- tirar as chaves antigas pedem os últimos 5 minutos (fluxo, seção 4).
CREATE OR REPLACE FUNCTION painel_entrada.faceid_recente(p_sessao bigint, p_prazo interval) RETURNS boolean LANGUAGE sql STABLE AS $$
  SELECT COALESCE((SELECT faceid_em > now() - p_prazo FROM painel_entrada.sessoes WHERE id = p_sessao), false);
$$;

CREATE OR REPLACE FUNCTION painel_entrada.limite_envio(p_email text, p_eh text, p_aparelho text, p_ip text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v_ip text := left(COALESCE(p_ip, ''), 80); v_n1 int; v_n60 int; v_n24 int; v_ate timestamptz; v_total int; v_ipn int;
BEGIN
  SELECT count(*) FILTER (WHERE criado_em > now() - interval '1 minute'), count(*) FILTER (WHERE criado_em > now() - interval '1 hour'), count(*),
         CASE WHEN count(*) >= 10 THEN min(criado_em) + interval '1 day'
              WHEN count(*) FILTER (WHERE criado_em > now() - interval '1 hour') >= 3
                THEN (array_agg(criado_em ORDER BY criado_em DESC) FILTER (WHERE criado_em > now() - interval '1 hour'))[3] + interval '1 hour'
              ELSE max(criado_em) + interval '1 minute' END
    INTO v_n1, v_n60, v_n24, v_ate
    FROM painel_entrada.desafios
   WHERE email_hash = p_eh AND codigo_hash IS NOT NULL AND criado_em > now() - interval '1 day'
     AND CASE WHEN p_aparelho IS NOT NULL THEN aparelho = p_aparelho ELSE aparelho IS NULL AND ip = v_ip END;
  IF NOT (v_n1 >= 1 OR v_n60 >= 3 OR v_n24 >= 10) AND p_aparelho IS NULL THEN
    SELECT count(*), min(criado_em) + interval '1 day' INTO v_total, v_ate FROM painel_entrada.desafios
     WHERE email_hash = p_eh AND codigo_hash IS NOT NULL AND aparelho IS NULL AND criado_em > now() - interval '1 day';
    IF v_total < 30 THEN
      SELECT count(*), min(criado_em) + interval '1 hour' INTO v_ipn, v_ate FROM painel_entrada.desafios
       WHERE ip = v_ip AND codigo_hash IS NOT NULL AND aparelho IS NULL AND criado_em > now() - interval '1 hour';
      IF v_ipn < 20 THEN RETURN NULL; END IF;
    END IF;
  ELSIF NOT (v_n1 >= 1 OR v_n60 >= 3 OR v_n24 >= 10) THEN
    RETURN NULL;
  END IF;
  RETURN painel_entrada.r(jsonb_build_object('ok', false, 'limite', true, 'por_hora', v_n60 >= 3, 'ate', v_ate,
    'ate_hora', painel_entrada.hora(v_ate), 'email_mascarado', painel_entrada.mascarar(p_email)));
END $$;

-- A pessoa pode entrar: ativa (ou convidada no prazo) e a conta dela ativa.
CREATE OR REPLACE FUNCTION painel_entrada.pode_entrar(p_pessoa bigint) RETURNS boolean LANGUAGE sql STABLE AS $$
  SELECT COALESCE((SELECT (p.situacao = 'ativa' OR (p.situacao = 'convidada' AND p.convite_ate > now())) AND c.situacao = 'ativa'
                     FROM painel_entrada.pessoas p JOIN painel_entrada.contas c ON c.id = p.conta_id WHERE p.id = p_pessoa), false);
$$;

-- Abre uma sessão (no painel, nunca restrita: a passkey é oferecida, não obrigatória).
CREATE OR REPLACE FUNCTION painel_entrada.abrir_sessao(p_pessoa bigint, p_como text, p_lembranca bigint, p_faceid boolean, p_ip text, p_nav text)
RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v_token text := painel_entrada.sorteio(32); v_id bigint;
BEGIN
  INSERT INTO painel_entrada.sessoes (pessoa_id, token_hash, como, lembranca_id, faceid_em, expira_em, ip, navegador)
  VALUES (p_pessoa, painel_entrada.sha(v_token), p_como, p_lembranca, CASE WHEN p_faceid THEN now() END,
          now() + interval '8 hours', left(COALESCE(p_ip, ''), 80), left(COALESCE(p_nav, ''), 120))
  RETURNING id INTO v_id;
  UPDATE painel_entrada.pessoas SET situacao = 'ativa', convite_ate = NULL WHERE id = p_pessoa AND situacao = 'convidada';
  PERFORM painel_entrada.registrar('entrada', p_pessoa, jsonb_build_object('como', p_como, 'sessao', v_id), p_ip, p_nav);
  RETURN jsonb_build_object('sessao', v_token, 'sessao_id', v_id);
END $$;

-- A confirmação recente para a ação perigosa (fluxo, seção 4): o Face ID nos últimos 5 minutos; sem passkey, a entrada
-- pelo código no e-mail nos últimos 10 minutos vale no lugar.
CREATE OR REPLACE FUNCTION painel_entrada.confirmado_recente(s painel_entrada.sessoes) RETURNS boolean LANGUAGE sql STABLE AS $$
  SELECT painel_entrada.faceid_recente(s.id, interval '5 minutes')
      OR (s.como IN ('codigo', 'conta') AND s.criada_em > now() - interval '10 minutes'
          AND NOT EXISTS (SELECT 1 FROM painel_entrada.passkeys WHERE pessoa_id = s.pessoa_id AND removida_em IS NULL));
$$;

-- O lead para a Maria (brainstorm 5.1; ADR 0014): só com a config maria = ligada. A empresa liga o nó "Avisar a
-- Maria" do workflow, com a chave dela nas credenciais do n8n (nunca no repositório). Desligada: vazio.
CREATE OR REPLACE FUNCTION painel_entrada.maria(p_lead bigint) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE l painel_entrada.leads;
BEGIN
  IF painel_entrada.cfg('maria') IS DISTINCT FROM 'ligada' THEN RETURN NULL; END IF;
  UPDATE painel_entrada.leads SET maria_em = now() WHERE id = p_lead RETURNING * INTO l;
  IF l.id IS NULL THEN RETURN NULL; END IF;
  RETURN jsonb_build_object('marca', painel_entrada.cfg('marca'), 'nome', l.nome, 'email', l.email, 'whatsapp', l.whatsapp,
    'etapa', l.etapa, 'origem', l.origem, 'campanha', l.campanha, 'base_legal', l.base_legal, 'quando', l.atualizado_em);
END $$;

-- ============================================================ 4) as ações sem sessão

-- Abrir o painel num aparelho lembrado: confere e troca a lembrança e abre a sessão (no painel, 0 toques: a lembrança
-- basta; na Central, ela ainda pede o Face ID). d.lembranca = 64 letras do localStorage.
CREATE OR REPLACE FUNCTION painel_entrada.retomar(d jsonb, p_ip text, p_nav text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE r jsonb; l painel_entrada.lembrancas; v_lembr text; p painel_entrada.pessoas; s jsonb;
BEGIN
  r := painel_entrada.resposta_bloqueio(p_ip, NULL, painel_entrada.aparelho_de(NULL, d->>'lembranca')); IF r IS NOT NULL THEN RETURN r; END IF;
  IF COALESCE(d->>'lembranca', '') !~ '^[0-9a-f]{64}$' THEN
    PERFORM painel_entrada.errou('lembranca_errada', NULL, p_ip, p_nav, NULL, NULL);   -- conta no limite do IP (50 em 15 minutos)
    RETURN painel_entrada.r('{"ok": false, "esquecer": true}');
  END IF;
  SELECT * INTO l FROM painel_entrada.lembrancas WHERE atual_hash = painel_entrada.sha(d->>'lembranca') AND desativado_em IS NULL FOR UPDATE;
  IF FOUND THEN
    v_lembr := painel_entrada.sorteio(32);
    UPDATE painel_entrada.lembrancas SET anterior_hash = atual_hash, anterior_ate = now() + interval '24 hours',
           atual_hash = painel_entrada.sha(v_lembr), atual_pendente = v_lembr WHERE id = l.id;
  ELSE
    -- Folga de rede: a anterior vale enquanto a nova nunca foi usada, por 24 horas, do mesmo tipo de aparelho, e devolve
    -- a MESMA nova. Fora disso é cópia: esquece o aparelho e avisa.
    SELECT * INTO l FROM painel_entrada.lembrancas WHERE anterior_hash = painel_entrada.sha(d->>'lembranca') AND desativado_em IS NULL FOR UPDATE;
    IF NOT FOUND THEN
      PERFORM painel_entrada.errou('lembranca_errada', NULL, p_ip, p_nav, NULL, NULL);   -- conta no limite do IP (50 em 15 minutos)
      RETURN painel_entrada.r('{"ok": false, "esquecer": true}');
    END IF;
    IF l.atual_pendente IS NULL OR l.anterior_ate <= now() OR l.tipo_aparelho <> split_part(COALESCE(p_nav, ''), ' · ', 1) THEN
      UPDATE painel_entrada.lembrancas SET desativado_em = now(), motivo_fim = 'copia' WHERE id = l.id;
      PERFORM painel_entrada.registrar('copia', l.pessoa_id, jsonb_build_object('aparelho', l.id), p_ip, p_nav);
      RETURN painel_entrada.r('{"ok": false, "esquecer": true}') || jsonb_build_object('email', painel_entrada.email(l.pessoa_id,
        'aparelho esquecido por segurança',
        'Um aparelho tentou entrar com uma lembrança antiga (' || COALESCE(NULLIF(p_nav, ''), 'aparelho ?') || ', IP ' || COALESCE(NULLIF(p_ip, ''), '?')
        || '). O aparelho lembrado "' || l.nome || '" foi esquecido. Se não foi você, abra Segurança › Aparelhos e toque em "Sair de todos os aparelhos".'));
    END IF;
    v_lembr := l.atual_pendente;
  END IF;
  IF l.vence_em <= now() OR l.ultimo_uso_em <= now() - interval '30 days' THEN
    UPDATE painel_entrada.lembrancas SET desativado_em = now(), motivo_fim = 'vencido' WHERE id = l.id;
    RETURN painel_entrada.r('{"ok": false, "esquecer": true}');
  END IF;
  UPDATE painel_entrada.lembrancas SET ultimo_uso_em = now(), ultimo_ip = left(COALESCE(p_ip, ''), 80), como = 'lembrado' WHERE id = l.id;
  SELECT * INTO p FROM painel_entrada.pessoas WHERE id = l.pessoa_id;
  IF NOT painel_entrada.pode_entrar(p.id) THEN RETURN painel_entrada.r('{"ok": false, "esquecer": true}'); END IF;
  s := painel_entrada.abrir_sessao(p.id, 'lembrado', l.id, false, p_ip, p_nav);
  RETURN painel_entrada.r(jsonb_build_object('ok', true, 'lembranca', v_lembr, 'nome', p.nome, 'sessao', s->>'sessao'));
END $$;

-- A página guardou a lembrança nova: a anterior deixa de valer.
CREATE OR REPLACE FUNCTION painel_entrada.lembranca_usada(d jsonb) RETURNS jsonb LANGUAGE plpgsql AS $$
BEGIN
  UPDATE painel_entrada.lembrancas SET atual_pendente = NULL, anterior_ate = LEAST(anterior_ate, now())
   WHERE atual_hash = painel_entrada.sha(COALESCE(d->>'lembranca', '')) AND desativado_em IS NULL;
  RETURN painel_entrada.r('{"ok": true}');
END $$;

-- O desafio da passkey sugerida pelo teclado (tela Entrar): sem pessoa; 5 minutos, uso único.
CREATE OR REPLACE FUNCTION painel_entrada.passkey_desafio(d jsonb, p_ip text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE r jsonb; v_chal text := painel_entrada.b64url(gen_random_bytes(32));
BEGIN
  -- Sem o bloqueio aqui (saas-standards#111): a passkey nunca para pelo contador do aparelho nem pelo do IP; o teto
  -- abaixo segura os desafios, e só o desafio gasto com a resposta errada conta erro (passkey_entrar).
  -- Teto por IP: 60 desafios sem pessoa por hora (a tela Entrar pede um a cada abertura; mais que isso é robô).
  IF (SELECT count(*) FROM painel_entrada.desafios WHERE para = 'passkey' AND pessoa_id IS NULL AND ip = left(COALESCE(p_ip, ''), 80)
        AND criado_em > now() - interval '1 hour') >= 60 THEN
    RETURN painel_entrada.r(jsonb_build_object('ok', false, 'limite', true));
  END IF;
  INSERT INTO painel_entrada.desafios (para, token_hash, expira_em, ip)
  VALUES ('passkey', painel_entrada.sha(v_chal), now() + interval '5 minutes', left(COALESCE(p_ip, ''), 80));
  RETURN painel_entrada.r(jsonb_build_object('ok', true, 'desafio', v_chal, 'rp_id', painel_entrada.cfg('rp_id')));
END $$;

-- "Continuar" na tela Entrar: sorteia o código (10 minutos, uso único, 5 erros) e devolve o token que só esta aba
-- recebe. E-mail desconhecido: a mesma resposta, com um desafio que não vale (não diz se a conta existe).
-- Os limites de envio: painel_entrada.limite_envio (por e-mail e por quem pede).
CREATE OR REPLACE FUNCTION painel_entrada.entrar_email(d jsonb, p_ip text, p_nav text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE r jsonb; v_email text := lower(btrim(COALESCE(d->>'email', ''))); v_eh text; p painel_entrada.pessoas;
        v_token text := painel_entrada.sorteio(32); v_cod text; v_ap text; v_lead bigint;
BEGIN
  IF v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' OR length(v_email) > 200 THEN
    RETURN painel_entrada.r('{"ok": false, "email_invalido": true}');
  END IF;
  v_eh := painel_entrada.sha(v_email);
  PERFORM painel_entrada.liberar_vencidos(v_email);
  SELECT * INTO p FROM painel_entrada.pessoas WHERE email = v_email AND painel_entrada.pode_entrar(id);
  -- O convite pendente (painel_entrada.convites) de um e-mail que ficou livre no prazo vira o convite de verdade agora.
  IF p.id IS NULL AND NOT EXISTS (SELECT 1 FROM painel_entrada.pessoas WHERE email = v_email AND situacao <> 'removida') THEN
    p := painel_entrada.convite_usar(v_email);
  END IF;
  -- Quem parou no "Criar conta" (o lead que ainda não virou conta) retoma de onde parou (decisão do Jean de 21/12/2026,
  -- saas-standards#113): o e-mail digitado em Entrar recebe o código que termina a criação da conta (um desafio "conta",
  -- como o do "Criar conta"), e o "Entrar" da tela Código cria a conta. A página recebe a mesma resposta de sempre.
  IF p.id IS NULL THEN
    SELECT id INTO v_lead FROM painel_entrada.leads WHERE email = v_email AND etapa = 'comecou' AND conta_id IS NULL
       AND NOT EXISTS (SELECT 1 FROM painel_entrada.pessoas WHERE email = v_email AND situacao <> 'removida');
  END IF;
  -- E-mail sem conta: sempre aparelho desconhecido (senão o limite diferente diria que a conta não existe).
  v_ap := CASE WHEN p.id IS NOT NULL THEN painel_entrada.aparelho_de(p.id, d->>'lembranca') END;
  r := painel_entrada.limite_envio(v_email, v_eh, v_ap, p_ip); IF r IS NOT NULL THEN RETURN r; END IF;
  r := painel_entrada.resposta_bloqueio(p_ip, v_eh, v_ap); IF r IS NOT NULL THEN RETURN r; END IF;
  v_cod := lpad(((('x' || encode(gen_random_bytes(4), 'hex'))::bit(32)::bigint) % 1000000)::text, 6, '0');
  INSERT INTO painel_entrada.desafios (para, pessoa_id, lead_id, email_hash, token_hash, codigo_hash, expira_em, ip, aparelho)
  VALUES (CASE WHEN v_lead IS NOT NULL THEN 'conta' ELSE 'codigo' END, p.id, v_lead, v_eh, painel_entrada.sha(v_token), painel_entrada.sha(v_cod),
          now() + interval '10 minutes', left(COALESCE(p_ip, ''), 80), v_ap);
  r := painel_entrada.r(jsonb_build_object('ok', true, 'desafio', v_token, 'email_mascarado', painel_entrada.mascarar(v_email),
    'reenviar_em', now() + interval '60 seconds'));
  IF v_lead IS NOT NULL THEN
    UPDATE painel_entrada.leads SET atualizado_em = now() WHERE id = v_lead;
    RETURN r || jsonb_build_object('email', painel_entrada.email_para(v_email, 'código para terminar a conta ' || v_cod,
      'Você começou a criar a sua conta e parou no código. Para terminar, o código é ' || v_cod
      || '. Ele vale 10 minutos e só uma vez. Se não foi você que pediu, ignore este e-mail.'));
  END IF;
  IF p.id IS NOT NULL THEN
    r := r || jsonb_build_object('email', painel_entrada.email(p.id, 'código de entrada ' || v_cod,
      'Seu código de entrada é ' || v_cod || '. Ele vale 10 minutos e só uma vez. Se não foi você que pediu, ignore este e-mail.'));
  END IF;
  RETURN r;
END $$;

-- Confere um desafio de código (entrar, criar conta, trocar o e-mail): devolve a linha se o código está certo; senão,
-- a resposta de erro (errado, vencido ou bloqueado) em p_erro.
CREATE OR REPLACE FUNCTION painel_entrada.conferir_desafio(p_para text, p_token text, p_hash_certo boolean, p_lembranca text, p_ip text, p_nav text,
  OUT linha painel_entrada.desafios, OUT erro jsonb) LANGUAGE plpgsql AS $$
DECLARE v_ap text;
BEGIN
  SELECT * INTO linha FROM painel_entrada.desafios WHERE token_hash = painel_entrada.sha(p_token) AND para = p_para FOR UPDATE;
  -- O limite conta pelo e-mail do desafio e pelo aparelho lembrado da pessoa (nunca para todos).
  -- Desafio sem pessoa (e-mail sem conta, ou a criação de conta): sempre aparelho desconhecido, com os mesmos limites de qualquer e-mail.
  v_ap := CASE WHEN linha.pessoa_id IS NOT NULL THEN painel_entrada.aparelho_de(linha.pessoa_id, p_lembranca) END;
  erro := painel_entrada.resposta_bloqueio(p_ip, linha.email_hash, v_ap); IF erro IS NOT NULL THEN linha := NULL; RETURN; END IF;
  IF linha.id IS NULL OR linha.usado_em IS NOT NULL OR linha.expira_em <= now() OR linha.erros >= 5 THEN
    erro := painel_entrada.r('{"ok": false, "vencido": true}'); linha := NULL; RETURN;
  END IF;
  IF NOT p_hash_certo OR (linha.pessoa_id IS NULL AND linha.lead_id IS NULL) THEN
    UPDATE painel_entrada.desafios SET erros = erros + 1 WHERE id = linha.id;
    PERFORM painel_entrada.errou(p_para || '_errado', linha.pessoa_id, p_ip, p_nav, linha.email_hash, v_ap);
    erro := COALESCE(painel_entrada.resposta_bloqueio(p_ip, linha.email_hash, v_ap),
      painel_entrada.r(jsonb_build_object('ok', false, 'errado', true, 'restam', 4 - linha.erros,
        'vencido', linha.erros + 1 >= 5)));
    linha := NULL; RETURN;
  END IF;
  UPDATE painel_entrada.desafios SET usado_em = now() WHERE id = linha.id;
END $$;

-- "Entrar" na tela Código. No painel, o código no e-mail entra sempre (com ou sem passkey: ADR 0022, decisão 3), abre a
-- sessão, lembra o aparelho (a entrada foi completa) e a página oferece ativar o Face ID ("Agora não" é permitido).
CREATE OR REPLACE FUNCTION painel_entrada.entrar_codigo(d jsonb, p_ip text, p_nav text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE c record; s jsonb; v_lid bigint; v_lembr text;
BEGIN
  -- O código da retomada do "Criar conta" (entrar_email, o lead que parou): o "Entrar" termina a criação da conta.
  IF EXISTS (SELECT 1 FROM painel_entrada.desafios WHERE token_hash = painel_entrada.sha(d->>'desafio') AND para = 'conta') THEN
    RETURN painel_entrada.conta_confirmar(d, p_ip, p_nav);
  END IF;
  SELECT * INTO c FROM painel_entrada.conferir_desafio('codigo', d->>'desafio',
    EXISTS (SELECT 1 FROM painel_entrada.desafios WHERE token_hash = painel_entrada.sha(d->>'desafio')
              AND codigo_hash = painel_entrada.sha(regexp_replace(COALESCE(d->>'codigo', ''), '\D', '', 'g'))), d->>'lembranca', p_ip, p_nav);
  IF c.erro IS NOT NULL THEN RETURN c.erro; END IF;
  IF NOT painel_entrada.pode_entrar((c.linha).pessoa_id) THEN RETURN painel_entrada.r('{"ok": false, "vencido": true}'); END IF;
  v_lid := substring(painel_entrada.aparelho_de((c.linha).pessoa_id, d->>'lembranca') FROM 2)::bigint;
  s := painel_entrada.abrir_sessao((c.linha).pessoa_id, 'codigo', v_lid, false, p_ip, p_nav);
  IF v_lid IS NULL THEN v_lembr := painel_entrada.lembrar((c.linha).pessoa_id, (s->>'sessao_id')::bigint, 'codigo', p_ip, p_nav); END IF;
  RETURN painel_entrada.r(jsonb_build_object('ok', true, 'sessao', s->>'sessao', 'lembranca', v_lembr, 'oferecer_faceid', true))
    || jsonb_build_object('email', painel_entrada.email((c.linha).pessoa_id, 'entrada nova',
      'Entrada pelo código no e-mail em ' || COALESCE(NULLIF(p_nav, ''), 'aparelho ?') || ', IP ' || COALESCE(NULLIF(p_ip, ''), '?')
      || '. Se não foi você, abra Segurança › Aparelhos e toque em "Sair de todos os aparelhos".'));
END $$;

-- "Criar conta", passo 1 (o cadastro progressivo da RXSync, DEC-280 do rxsync-sistema): o nome, o e-mail, o WhatsApp e
-- um aceite (os Termos e a Política, com as versões da config). O lead fica gravado já aqui, mesmo que a pessoa pare no
-- código (brainstorm 5.1; ADR 0022, Q5), com a origem e a base legal. O código vai só ao e-mail digitado.
-- E-mail que já tem conta: a mesma resposta na página (ninguém descobre pela tela quem é cliente), nenhum lead, e o
-- e-mail que sai diz onde entrar, sem código. Os limites de envio são os do entrar (painel_entrada.limite_envio).
-- d: {nome, email, whatsapp, aceite (true), origem, campanha}.
CREATE OR REPLACE FUNCTION painel_entrada.conta_pedir(d jsonb, p_ip text, p_nav text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE r jsonb; v_email text := lower(btrim(COALESCE(d->>'email', ''))); v_nome text := btrim(COALESCE(d->>'nome', ''));
        v_zap text := regexp_replace(COALESCE(d->>'whatsapp', ''), '\D', '', 'g'); v_eh text; v_ja boolean;
        v_token text := painel_entrada.sorteio(32); v_cod text; v_lead bigint; v_novo boolean;
BEGIN
  IF length(v_nome) NOT BETWEEN 1 AND 120 THEN RETURN painel_entrada.r('{"ok": false, "nome_invalido": true}'); END IF;
  IF v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' OR length(v_email) > 200 THEN RETURN painel_entrada.r('{"ok": false, "email_invalido": true}'); END IF;
  v_zap := regexp_replace(v_zap, '^55(\d{10,11})$', '\1');   -- o +55 do Brasil sai; guarda o DDD e o número
  IF length(v_zap) NOT BETWEEN 10 AND 11 THEN RETURN painel_entrada.r('{"ok": false, "whatsapp_invalido": true}'); END IF;
  IF COALESCE(d->>'aceite', '') <> 'true' THEN RETURN painel_entrada.r('{"ok": false, "aceite_falta": true}'); END IF;
  v_eh := painel_entrada.sha(v_email);
  r := painel_entrada.limite_envio(v_email, v_eh, NULL, p_ip); IF r IS NOT NULL THEN RETURN r; END IF;
  r := painel_entrada.resposta_bloqueio(p_ip, v_eh, NULL); IF r IS NOT NULL THEN RETURN r; END IF;
  PERFORM painel_entrada.liberar_vencidos(v_email);
  v_ja := EXISTS (SELECT 1 FROM painel_entrada.pessoas WHERE email = v_email AND situacao <> 'removida');
  v_cod := lpad(((('x' || encode(gen_random_bytes(4), 'hex'))::bit(32)::bigint) % 1000000)::text, 6, '0');
  IF NOT v_ja THEN
    INSERT INTO painel_entrada.leads (email, nome, whatsapp, aceite_em, aceite_versao, origem, campanha, base_legal, ip)
    VALUES (v_email, v_nome, v_zap, now(), painel_entrada.cfg('aceite'), left(split_part(COALESCE(d->>'origem', ''), '?', 1), 200),
            left(COALESCE(d->>'campanha', ''), 120), painel_entrada.cfg('lead_base_legal'), left(COALESCE(p_ip, ''), 80))
    -- O lead que já existe só marca a novidade: o nome e o WhatsApp novos ficam no desafio e só chegam ao lead com o
    -- código certo (antes disso, ninguém provou que é dono do e-mail).
    ON CONFLICT (email) DO UPDATE SET atualizado_em = now()
    RETURNING id, (xmax = 0) INTO v_lead, v_novo;
  END IF;
  -- O e-mail que já tem conta também gasta um envio (com um código que nunca vale): os limites ficam iguais.
  INSERT INTO painel_entrada.desafios (para, lead_id, email_hash, token_hash, codigo_hash, expira_em, ip, nome, whatsapp)
  VALUES ('conta', v_lead, v_eh, painel_entrada.sha(v_token), painel_entrada.sha(CASE WHEN v_ja THEN painel_entrada.sorteio(8) ELSE v_cod END),
          now() + interval '10 minutes', left(COALESCE(p_ip, ''), 80), CASE WHEN NOT v_ja THEN v_nome END, CASE WHEN NOT v_ja THEN v_zap END);
  PERFORM painel_entrada.registrar('conta_pedida', NULL, jsonb_build_object('lead', v_lead), p_ip, p_nav);
  r := painel_entrada.r(jsonb_build_object('ok', true, 'desafio', v_token, 'email_mascarado', painel_entrada.mascarar(v_email),
    'reenviar_em', now() + interval '60 seconds'));
  IF v_ja THEN
    RETURN r || jsonb_build_object('email', painel_entrada.email_para(v_email, 'você já tem conta',
      'Este e-mail já tem conta no painel. Para entrar, abra ' || painel_entrada.cfg('origem')
      || ', digite este e-mail e toque em "Continuar". Se não foi você que pediu, ignore este e-mail.'));
  END IF;
  RETURN r || jsonb_build_object('email', painel_entrada.email_para(v_email, 'código para criar a conta ' || v_cod,
      'Seu código para criar a conta é ' || v_cod || '. Ele vale 10 minutos e só uma vez. Se não foi você que pediu, ignore este e-mail.'))
    || CASE WHEN v_novo THEN jsonb_strip_nulls(jsonb_build_object('maria', painel_entrada.maria(v_lead))) ELSE '{}' END;
END $$;

-- "Criar conta", passo 2: o código certo cria a conta (com o mínimo) e o dono, abre a sessão e lembra o aparelho. O
-- lead passa a conta_criada. O resto dos dados a empresa pede depois, dentro do painel (o cadastro progressivo).
CREATE OR REPLACE FUNCTION painel_entrada.conta_confirmar(d jsonb, p_ip text, p_nav text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE c record; l painel_entrada.leads; v_conta bigint; v_pessoa bigint; s jsonb; v_lembr text;
BEGIN
  SELECT * INTO c FROM painel_entrada.conferir_desafio('conta', d->>'desafio',
    EXISTS (SELECT 1 FROM painel_entrada.desafios WHERE token_hash = painel_entrada.sha(d->>'desafio')
              AND codigo_hash = painel_entrada.sha(regexp_replace(COALESCE(d->>'codigo', ''), '\D', '', 'g'))), NULL, p_ip, p_nav);
  IF c.erro IS NOT NULL THEN RETURN c.erro; END IF;
  SELECT * INTO l FROM painel_entrada.leads WHERE id = (c.linha).lead_id FOR UPDATE;
  -- O lead de uma conta antiga (o e-mail saiu dela) não trava: o que vale é não haver ninguém com o e-mail agora.
  IF l.id IS NULL OR EXISTS (SELECT 1 FROM painel_entrada.pessoas WHERE email = l.email AND situacao <> 'removida') THEN
    RETURN painel_entrada.r('{"ok": false, "vencido": true}');
  END IF;
  -- O código certo prova o e-mail: só agora o nome, o WhatsApp e o aceite deste pedido vão ao lead e à conta. Na
  -- retomada pelo Entrar (o desafio sem nome), nada do lead passa à conta: o nome, o WhatsApp e o aceite do lead foram
  -- digitados antes de alguém provar o e-mail, talvez por outra pessoa. A conta nasce sem nome, sem WhatsApp e sem
  -- aceite, e a pessoa aceita no primeiro acesso (pedido, aceitar_termos); o resto o painel pede depois.
  IF (c.linha).nome IS NOT NULL THEN
    UPDATE painel_entrada.leads SET nome = (c.linha).nome, whatsapp = COALESCE((c.linha).whatsapp, whatsapp),
           aceite_em = (c.linha).criado_em, aceite_versao = painel_entrada.cfg('aceite'), ip = (c.linha).ip
     WHERE id = l.id RETURNING * INTO l;
  END IF;
  INSERT INTO painel_entrada.contas (origem) VALUES ('criar_conta') RETURNING id INTO v_conta;
  INSERT INTO painel_entrada.pessoas (conta_id, email, nome, whatsapp, papel, situacao, aceite_em, aceite_versao)
  VALUES (v_conta, l.email,
          CASE WHEN (c.linha).nome IS NOT NULL THEN l.nome ELSE '' END,
          CASE WHEN (c.linha).nome IS NOT NULL THEN l.whatsapp ELSE '' END, 'dono', 'ativa',
          CASE WHEN (c.linha).nome IS NOT NULL THEN l.aceite_em END,
          CASE WHEN (c.linha).nome IS NOT NULL THEN l.aceite_versao ELSE '' END) RETURNING id INTO v_pessoa;
  UPDATE painel_entrada.leads SET etapa = 'conta_criada', conta_id = v_conta, atualizado_em = now() WHERE id = l.id;
  PERFORM painel_entrada.registrar('conta_criada', v_pessoa, jsonb_build_object('conta', v_conta, 'lead', l.id), p_ip, p_nav);
  s := painel_entrada.abrir_sessao(v_pessoa, 'conta', NULL, false, p_ip, p_nav);
  v_lembr := painel_entrada.lembrar(v_pessoa, (s->>'sessao_id')::bigint, 'codigo', p_ip, p_nav);
  RETURN painel_entrada.r(jsonb_build_object('ok', true, 'sessao', s->>'sessao', 'lembranca', v_lembr, 'oferecer_faceid', true))
    || jsonb_strip_nulls(jsonb_build_object('maria', painel_entrada.maria(l.id)));
END $$;

-- ============================================================ 5) a passkey (o n8n confere a assinatura com o crypto)

-- A chave pública da credencial, para o workflow conferir a assinatura (nada secreto).
CREATE OR REPLACE FUNCTION painel_entrada.passkey_chave(p_credencial text) RETURNS jsonb LANGUAGE sql STABLE AS $$
  SELECT COALESCE((SELECT jsonb_build_object('chave', chave_publica, 'algoritmo', algoritmo)
                     FROM painel_entrada.passkeys WHERE credencial = p_credencial AND removida_em IS NULL), '{}');
$$;

-- Entrar (ou confirmar o Face ID de novo, com sessão) com a passkey. O workflow já conferiu a assinatura sobre
-- authenticatorData + SHA-256(clientDataJSON) e manda p_assinatura_ok; aqui vai o resto, na ordem da OWASP: o desafio
-- (uso único, 5 minutos), o type, o challenge e a origem do clientDataJSON, o rpIdHash, as marcas UP e UV, o dono da
-- credencial (userHandle) e o contador (0 e 0 vale: a passkey sincronizada manda sempre 0).
-- d: {credencial, cliente (clientDataJSON em base64url), autenticador (authenticatorData em base64url), usuario
--     (userHandle em base64url, pode faltar), lembranca (do aparelho, pode faltar)}.
CREATE OR REPLACE FUNCTION painel_entrada.passkey_entrar(d jsonb, p_assinatura_ok boolean, p_sessao text, p_ip text, p_nav text)
RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE r jsonb; cd jsonb; ad bytea; k painel_entrada.passkeys; x painel_entrada.desafios; p painel_entrada.pessoas;
        v_flags int; v_cont bigint; s painel_entrada.sessoes; v_lid bigint; v_lembr text; nova jsonb; v_nova boolean := false; v_ap text;
BEGIN
  BEGIN
    cd := convert_from(painel_entrada.de_b64url(d->>'cliente'), 'UTF8')::jsonb;
    ad := painel_entrada.de_b64url(d->>'autenticador');
  EXCEPTION WHEN OTHERS THEN cd := NULL;
  END;
  SELECT * INTO k FROM painel_entrada.passkeys WHERE credencial = d->>'credencial' AND removida_em IS NULL FOR UPDATE;
  -- O bloqueio nunca para a passkey (decisão do Jean de 21/12/2026, saas-standards#111): ela resiste a phishing e não se
  -- adivinha, então nem o contador do aparelho nem o do IP recusam a passkey certa. E só conta erro o pedido que gastou
  -- um desafio válido (de uso único, 5 minutos, com o teto de 60 por hora por IP do passkey_desafio): o POST com uma
  -- credencial qualquer, sem desafio, é recusado sem contar, e ninguém enche os contadores de graça.
  v_ap := painel_entrada.aparelho_de(k.pessoa_id, d->>'lembranca');
  IF cd IS NOT NULL THEN
    SELECT * INTO x FROM painel_entrada.desafios
     WHERE token_hash = painel_entrada.sha(cd->>'challenge') AND para IN ('passkey', 'reconfirmar') FOR UPDATE;
  END IF;
  IF x.id IS NULL OR x.usado_em IS NOT NULL OR x.expira_em <= now() THEN
    RETURN painel_entrada.r('{"ok": false, "faceid": true}');
  END IF;
  UPDATE painel_entrada.desafios SET usado_em = now() WHERE id = x.id;   -- gasto agora, com a resposta certa ou errada
  IF ad IS NULL OR length(ad) < 37 OR k.id IS NULL THEN
    PERFORM painel_entrada.errou('passkey_invalida', k.pessoa_id, p_ip, p_nav, NULL, v_ap);
    RETURN painel_entrada.r('{"ok": false, "faceid": true}');
  END IF;
  v_flags := get_byte(ad, 32);
  v_cont := (get_byte(ad, 33)::bigint << 24) | (get_byte(ad, 34) << 16) | (get_byte(ad, 35) << 8) | get_byte(ad, 36);
  SELECT * INTO p FROM painel_entrada.pessoas WHERE id = k.pessoa_id;
  IF NOT COALESCE(p_assinatura_ok, false)
     OR cd->>'type' IS DISTINCT FROM 'webauthn.get' OR cd->>'origin' IS DISTINCT FROM painel_entrada.cfg('origem')
     OR substring(ad FROM 1 FOR 32) <> digest(painel_entrada.cfg('rp_id'), 'sha256')
     OR (v_flags & 1) = 0 OR (v_flags & 4) = 0
     OR (x.pessoa_id IS NOT NULL AND x.pessoa_id <> k.pessoa_id)
     OR (COALESCE(d->>'usuario', '') <> '' AND d->>'usuario' <> p.user_handle)
     OR ((k.contador > 0 OR v_cont > 0) AND v_cont <= k.contador)
     OR NOT painel_entrada.pode_entrar(p.id) THEN
    PERFORM painel_entrada.errou('passkey_recusada', k.pessoa_id, p_ip, p_nav, NULL, v_ap);
    RETURN painel_entrada.r('{"ok": false, "faceid": true}');
  END IF;
  UPDATE painel_entrada.passkeys SET contador = v_cont, ultimo_uso_em = now() WHERE id = k.id;

  -- Confirmar o Face ID de novo (ação perigosa), dentro de uma sessão da mesma pessoa.
  IF x.para = 'reconfirmar' THEN
    s := painel_entrada.sessao(p_sessao);
    IF s.id IS NULL OR s.id <> x.sessao_id OR s.pessoa_id <> k.pessoa_id THEN RETURN painel_entrada.r('{"ok": false, "sair": true}'); END IF;
    UPDATE painel_entrada.sessoes SET faceid_em = now() WHERE id = s.id;
    RETURN painel_entrada.r('{"ok": true}');
  END IF;

  -- Entrar: o aparelho já lembrado desta pessoa fica; senão, lembra agora.
  SELECT id INTO v_lid FROM painel_entrada.lembrancas
   WHERE atual_hash = painel_entrada.sha(COALESCE(d->>'lembranca', '')) AND pessoa_id = k.pessoa_id AND desativado_em IS NULL;
  nova := painel_entrada.abrir_sessao(k.pessoa_id, CASE WHEN v_lid IS NULL THEN 'passkey' ELSE 'lembrado' END, v_lid, true, p_ip, p_nav);
  IF v_lid IS NULL THEN
    v_lembr := painel_entrada.lembrar(k.pessoa_id, (nova->>'sessao_id')::bigint, 'passkey', p_ip, p_nav); v_nova := true;
  ELSE
    UPDATE painel_entrada.lembrancas SET como = 'lembrado' WHERE id = v_lid;
  END IF;
  RETURN painel_entrada.r(jsonb_build_object('ok', true, 'sessao', nova->>'sessao', 'lembranca', v_lembr))
    || CASE WHEN v_nova THEN jsonb_build_object('email', painel_entrada.email(k.pessoa_id, 'entrada nova',
      'Entrada com a chave de acesso num aparelho novo: ' || COALESCE(NULLIF(p_nav, ''), 'aparelho ?') || ', IP ' || COALESCE(NULLIF(p_ip, ''), '?')
      || '. Se não foi você, abra Segurança › Aparelhos e toque em "Sair de todos os aparelhos".')) ELSE '{}' END;
END $$;

-- ============================================================ 6) as ações com sessão

-- As opções para criar a passkey (tela Ativar o Face ID): só até 5 minutos depois de uma entrada completa.
CREATE OR REPLACE FUNCTION painel_entrada.passkey_opcoes(s painel_entrada.sessoes, p_ip text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v_chal text := painel_entrada.b64url(gen_random_bytes(32)); p painel_entrada.pessoas;
BEGIN
  IF s.criada_em <= now() - interval '5 minutes' THEN RETURN painel_entrada.r('{"ok": false, "prazo": true}'); END IF;
  SELECT * INTO p FROM painel_entrada.pessoas WHERE id = s.pessoa_id;
  INSERT INTO painel_entrada.desafios (para, pessoa_id, sessao_id, token_hash, expira_em, ip)
  VALUES ('criar', p.id, s.id, painel_entrada.sha(v_chal), LEAST(now() + interval '5 minutes', s.criada_em + interval '5 minutes'), left(COALESCE(p_ip, ''), 80));
  RETURN painel_entrada.r(jsonb_build_object('ok', true, 'desafio', v_chal, 'rp_id', painel_entrada.cfg('rp_id'),
    'rp_nome', painel_entrada.cfg('marca'), 'usuario', p.user_handle, 'email', p.email,
    'excluir', (SELECT COALESCE(jsonb_agg(credencial), '[]') FROM painel_entrada.passkeys WHERE pessoa_id = p.id AND removida_em IS NULL)));
END $$;

-- Grava a passkey nova (attestation "none": o servidor confia na chave que a página manda; por isso só logo depois de
-- uma entrada completa, com desafio de uso único, o type, a origem, o rpIdHash, UP e UV conferidos, o id da credencial
-- igual ao do authenticatorData, e o e-mail "Chave de acesso nova" sempre). Lembra o aparelho, se ainda não estava.
-- d: {credencial, chave (SPKI em base64url), algoritmo, cliente, autenticador}.
CREATE OR REPLACE FUNCTION painel_entrada.passkey_criar(s painel_entrada.sessoes, d jsonb, p_ip text, p_nav text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE cd jsonb; ad bytea; x painel_entrada.desafios; v_flags int; v_len int; v_cred bytea; v_lembr text;
BEGIN
  BEGIN
    cd := convert_from(painel_entrada.de_b64url(d->>'cliente'), 'UTF8')::jsonb;
    ad := painel_entrada.de_b64url(d->>'autenticador');
    v_cred := painel_entrada.de_b64url(d->>'credencial');
  EXCEPTION WHEN OTHERS THEN cd := NULL;
  END;
  IF cd IS NULL OR ad IS NULL OR v_cred IS NULL OR length(ad) < 55 THEN RETURN painel_entrada.r('{"ok": false, "cancelado": true}'); END IF;
  SELECT * INTO x FROM painel_entrada.desafios WHERE token_hash = painel_entrada.sha(cd->>'challenge') AND para = 'criar' FOR UPDATE;
  IF x.id IS NULL OR x.sessao_id <> s.id OR x.usado_em IS NOT NULL OR x.expira_em <= now() OR s.criada_em <= now() - interval '5 minutes' THEN
    RETURN painel_entrada.r('{"ok": false, "prazo": true}');
  END IF;
  UPDATE painel_entrada.desafios SET usado_em = now() WHERE id = x.id;
  v_flags := get_byte(ad, 32);
  v_len := (get_byte(ad, 53) << 8) | get_byte(ad, 54);
  IF cd->>'type' IS DISTINCT FROM 'webauthn.create' OR cd->>'origin' IS DISTINCT FROM painel_entrada.cfg('origem')
     OR substring(ad FROM 1 FOR 32) <> digest(painel_entrada.cfg('rp_id'), 'sha256')
     OR (v_flags & 1) = 0 OR (v_flags & 4) = 0 OR (v_flags & 64) = 0
     OR length(ad) < 55 + v_len OR substring(ad FROM 56 FOR v_len) <> v_cred
     OR COALESCE(d->>'algoritmo', '') NOT IN ('-7', '-8', '-257')
     OR COALESCE(d->>'chave', '') !~ '^[A-Za-z0-9_-]+$' OR length(d->>'chave') NOT BETWEEN 40 AND 1200
     OR EXISTS (SELECT 1 FROM painel_entrada.passkeys WHERE credencial = d->>'credencial') THEN
    PERFORM painel_entrada.errou('passkey_criar_recusada', s.pessoa_id, p_ip, p_nav, NULL, CASE WHEN s.lembranca_id IS NOT NULL THEN 'l' || s.lembranca_id END);
    RETURN painel_entrada.r('{"ok": false, "cancelado": true}');
  END IF;
  INSERT INTO painel_entrada.passkeys (pessoa_id, credencial, chave_publica, algoritmo, contador, aparelho, ultimo_uso_em)
  VALUES (s.pessoa_id, d->>'credencial', d->>'chave', (d->>'algoritmo')::int,
          (get_byte(ad, 33)::bigint << 24) | (get_byte(ad, 34) << 16) | (get_byte(ad, 35) << 8) | get_byte(ad, 36),
          left(COALESCE(p_nav, ''), 80), now());
  UPDATE painel_entrada.sessoes SET faceid_em = now() WHERE id = s.id;
  IF s.lembranca_id IS NULL THEN v_lembr := painel_entrada.lembrar(s.pessoa_id, s.id, s.como, p_ip, p_nav); END IF;
  PERFORM painel_entrada.registrar('passkey_criada', s.pessoa_id, jsonb_build_object('sessao', s.id), p_ip, p_nav);
  -- Entrou pelo código (o caminho de "Perdi o aparelho"): a resposta lista as chaves antigas, e a página oferece tirá-las
  -- na hora quando a pessoa veio por "Perdi o aparelho ou o Face ID" (saas-standards#112).
  RETURN painel_entrada.r(jsonb_build_object('ok', true, 'lembranca', v_lembr,
      'chaves_antigas', CASE WHEN s.como = 'codigo' THEN painel_entrada.chaves_antigas(s) END))
    || jsonb_build_object('email', painel_entrada.email(s.pessoa_id, 'chave de acesso nova',
      'Uma chave de acesso nova foi criada em ' || COALESCE(NULLIF(p_nav, ''), 'aparelho ?') || ', IP ' || COALESCE(NULLIF(p_ip, ''), '?')
      || '. Se não foi você, abra Segurança › Chaves de acesso e remova a chave.'));
END $$;

-- As chaves de acesso de antes desta sessão (a do aparelho perdido está entre elas), para a tela "Tirar as chaves
-- antigas" logo depois de entrar pelo código em "Perdi o aparelho" (saas-standards#112). Só o aparelho e as datas, nunca a chave.
CREATE OR REPLACE FUNCTION painel_entrada.chaves_antigas(s painel_entrada.sessoes) RETURNS jsonb LANGUAGE sql STABLE AS $$
  SELECT COALESCE(jsonb_agg(jsonb_build_object('id', id, 'aparelho', aparelho, 'criada_em', criada_em, 'ultimo_uso_em', ultimo_uso_em)
           ORDER BY criada_em), '[]')
    FROM painel_entrada.passkeys WHERE pessoa_id = s.pessoa_id AND removida_em IS NULL AND criada_em < s.criada_em;
$$;

-- Segurança › Aparelhos e Segurança › Chaves de acesso (sem lembrança, sessão nem chave).
CREATE OR REPLACE FUNCTION painel_entrada.seguranca(s painel_entrada.sessoes) RETURNS jsonb LANGUAGE sql STABLE AS $$
  SELECT painel_entrada.r(jsonb_build_object('ok', true,
    'aparelhos', (SELECT COALESCE(jsonb_agg(jsonb_build_object('id', id, 'nome', nome, 'como', como, 'ultimo_uso_em', ultimo_uso_em,
                    'este', id = s.lembranca_id) ORDER BY id = s.lembranca_id DESC, ultimo_uso_em DESC), '[]')
                    FROM painel_entrada.lembrancas WHERE pessoa_id = s.pessoa_id AND desativado_em IS NULL
                     AND vence_em > now() AND ultimo_uso_em > now() - interval '30 days'),
    'chaves', (SELECT COALESCE(jsonb_agg(jsonb_build_object('id', id, 'aparelho', aparelho, 'criada_em', criada_em,
                    'ultimo_uso_em', ultimo_uso_em) ORDER BY criada_em DESC), '[]')
                 FROM painel_entrada.passkeys WHERE pessoa_id = s.pessoa_id AND removida_em IS NULL)));
$$;

-- O desafio para confirmar o Face ID de novo (Remover uma chave, Trocar o e-mail, tirar as chaves antigas).
CREATE OR REPLACE FUNCTION painel_entrada.reconfirmar_desafio(s painel_entrada.sessoes, p_ip text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v_chal text := painel_entrada.b64url(gen_random_bytes(32));
BEGIN
  INSERT INTO painel_entrada.desafios (para, pessoa_id, sessao_id, token_hash, expira_em, ip)
  VALUES ('reconfirmar', s.pessoa_id, s.id, painel_entrada.sha(v_chal), now() + interval '5 minutes', left(COALESCE(p_ip, ''), 80));
  RETURN painel_entrada.r(jsonb_build_object('ok', true, 'desafio', v_chal, 'rp_id', painel_entrada.cfg('rp_id'),
    'chaves', (SELECT COALESCE(jsonb_agg(credencial), '[]') FROM painel_entrada.passkeys WHERE pessoa_id = s.pessoa_id AND removida_em IS NULL)));
END $$;

-- O e-mail para quem já entra numa conta e foi convidado (ou pedido como e-mail novo) noutra: só ele fica sabendo.
CREATE OR REPLACE FUNCTION painel_entrada.ja_entra_email(p_email text) RETURNS jsonb LANGUAGE sql STABLE AS $$
  SELECT painel_entrada.email_para(p_email, 'este e-mail já entra numa conta',
    'Alguém pediu para usar este e-mail numa conta do painel da ' || painel_entrada.cfg('marca') || ', mas ele já entra numa conta, '
    || 'e um e-mail entra numa conta só. Nada mudou. Se você esperava o convite, peça a quem convidou para usar outro e-mail.');
$$;

-- Os limites do "Convidar" e do "Trocar o e-mail" pelo dono: os mesmos envios do entrar (painel_entrada.limite_envio,
-- pelo e-mail e pelo IP) e mais um teto por conta, 20 por dia. Cada um grava um desafio que nunca vale (para =
-- convite), só para contar. Devolve a resposta de limite ou vazio.
CREATE OR REPLACE FUNCTION painel_entrada.limite_convite(p painel_entrada.pessoas, p_email text, p_ip text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE r jsonb; v_ate timestamptz;
BEGIN
  SELECT CASE WHEN count(*) >= 20 THEN min(x.criado_em) + interval '1 day' END INTO v_ate
    FROM painel_entrada.desafios x JOIN painel_entrada.pessoas q ON q.id = x.pessoa_id
   WHERE x.para = 'convite' AND q.conta_id = p.conta_id AND x.criado_em > now() - interval '1 day';
  IF v_ate IS NOT NULL THEN
    RETURN painel_entrada.r(jsonb_build_object('ok', false, 'limite', true, 'por_conta', true, 'ate', v_ate, 'ate_hora', painel_entrada.hora(v_ate)));
  END IF;
  r := painel_entrada.limite_envio(p_email, painel_entrada.sha(p_email), NULL, p_ip); IF r IS NOT NULL THEN RETURN r; END IF;
  INSERT INTO painel_entrada.desafios (para, pessoa_id, email_hash, token_hash, codigo_hash, expira_em, ip)
  VALUES ('convite', p.id, painel_entrada.sha(p_email), painel_entrada.sha(painel_entrada.sorteio(32)), painel_entrada.sha(painel_entrada.sorteio(8)),
          now(), left(COALESCE(p_ip, ''), 80));
  RETURN NULL;
END $$;

-- ============================================================ 7) o pedido (a única entrada do workflow, fora a passkey)

-- p_acao: uma da lista fixa abaixo; qualquer outra é recusada. Devolve {resposta, email?, emails?, maria?}: o workflow
-- responde a página com a resposta, manda cada e-mail só para o "para" que veio daqui e, se a empresa ligou, entrega
-- o "maria" à API da Maria.
CREATE OR REPLACE FUNCTION painel_entrada.pedido(p_acao text, p_sessao text, p_dados jsonb, p_ip text, p_nav text)
RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE d jsonb := COALESCE(p_dados, '{}'); s painel_entrada.sessoes; p painel_entrada.pessoas; v_id bigint; v_email text; n int;
        v_antigo text; c record; v_token text; v_cod text; r jsonb; v_lembr text; v_ja boolean; v_sit text;
BEGIN
  -- ---------- sem sessão
  IF p_acao = 'retomar' THEN RETURN painel_entrada.retomar(d, p_ip, p_nav);
  ELSIF p_acao = 'lembranca_usada' THEN RETURN painel_entrada.lembranca_usada(d);
  ELSIF p_acao = 'passkey_desafio' THEN RETURN painel_entrada.passkey_desafio(d, p_ip);
  ELSIF p_acao = 'entrar_email' THEN RETURN painel_entrada.entrar_email(d, p_ip, p_nav);
  ELSIF p_acao = 'entrar_codigo' THEN RETURN painel_entrada.entrar_codigo(d, p_ip, p_nav);
  ELSIF p_acao = 'conta_pedir' THEN RETURN painel_entrada.conta_pedir(d, p_ip, p_nav);
  ELSIF p_acao = 'conta_confirmar' THEN RETURN painel_entrada.conta_confirmar(d, p_ip, p_nav);
  ELSIF p_acao NOT IN ('eu', 'passkey_opcoes', 'passkey_criar', 'seguranca', 'reconfirmar_desafio', 'aparelho_esquecer', 'sair',
                       'sair_todos', 'passkey_remover', 'chaves_antigas_remover', 'pessoas', 'convidar', 'pessoa_trocar_email',
                       'pessoa_remover', 'email_trocar', 'email_confirmar', 'aceitar_termos') THEN
    RETURN painel_entrada.r('{"ok": false, "acao_invalida": true}');
  END IF;

  -- ---------- com sessão
  s := painel_entrada.sessao(p_sessao);
  IF s.id IS NULL OR NOT painel_entrada.pode_entrar(s.pessoa_id) THEN RETURN painel_entrada.r('{"ok": false, "sair": true}'); END IF;
  SELECT * INTO p FROM painel_entrada.pessoas WHERE id = s.pessoa_id;
  -- Quem entrou sem ter aceitado os Termos e a Política (o convidado pelo dono ou pela Central, e quem retomou o "Criar
  -- conta" depois de as versões mudarem) aceita no primeiro acesso, antes de tudo (decisão do Jean de 21/12/2026,
  -- saas-standards#113): até lá, só o "eu", o aceite e o "Sair".
  IF p.aceite_em IS NULL AND p_acao NOT IN ('eu', 'aceitar_termos', 'sair') THEN
    RETURN painel_entrada.r('{"ok": false, "aceitar_termos": true}');
  END IF;

  IF p_acao = 'eu' THEN
    RETURN painel_entrada.r(jsonb_build_object('ok', true, 'nome', p.nome, 'email', p.email, 'papel', p.papel, 'conta_id', p.conta_id,
      'tem_chave', EXISTS (SELECT 1 FROM painel_entrada.passkeys WHERE pessoa_id = p.id AND removida_em IS NULL),
      'aceitar_termos', p.aceite_em IS NULL, 'aceite', painel_entrada.cfg('aceite')));
  ELSIF p_acao = 'aceitar_termos' THEN
    -- O aceite do primeiro acesso: a marca na tela é obrigatória (d.aceite = true); grava quando e as versões (a prova).
    IF COALESCE(d->>'aceite', '') <> 'true' THEN RETURN painel_entrada.r('{"ok": false, "aceite_falta": true}'); END IF;
    UPDATE painel_entrada.pessoas SET aceite_em = now(), aceite_versao = painel_entrada.cfg('aceite') WHERE id = p.id AND aceite_em IS NULL;
    GET DIAGNOSTICS n = ROW_COUNT;
    IF n > 0 THEN PERFORM painel_entrada.registrar('aceite', p.id, jsonb_build_object('versao', painel_entrada.cfg('aceite')), p_ip, p_nav); END IF;
    RETURN painel_entrada.r('{"ok": true}');
  ELSIF p_acao = 'passkey_opcoes' THEN RETURN painel_entrada.passkey_opcoes(s, p_ip);
  ELSIF p_acao = 'passkey_criar' THEN RETURN painel_entrada.passkey_criar(s, d, p_ip, p_nav);
  ELSIF p_acao = 'sair' THEN
    UPDATE painel_entrada.sessoes SET encerrada_em = now(), motivo_fim = 'sair' WHERE id = s.id;
    UPDATE painel_entrada.lembrancas SET desativado_em = now(), motivo_fim = 'sair' WHERE id = s.lembranca_id AND desativado_em IS NULL;
    PERFORM painel_entrada.registrar('saida', s.pessoa_id, '{}', p_ip, p_nav);
    RETURN painel_entrada.r('{"ok": true, "sair": true, "esquecer": true}');
  ELSIF p_acao = 'seguranca' THEN RETURN painel_entrada.seguranca(s);
  ELSIF p_acao = 'reconfirmar_desafio' THEN RETURN painel_entrada.reconfirmar_desafio(s, p_ip);
  ELSIF p_acao = 'aparelho_esquecer' THEN
    v_id := CASE WHEN COALESCE(d->>'id', '') ~ '^\d{1,18}$' THEN (d->>'id')::bigint END;
    UPDATE painel_entrada.lembrancas SET desativado_em = now(), motivo_fim = 'esquecido'
     WHERE id = v_id AND pessoa_id = s.pessoa_id AND desativado_em IS NULL;
    UPDATE painel_entrada.sessoes SET encerrada_em = now(), motivo_fim = 'esquecido'
     WHERE lembranca_id = v_id AND pessoa_id = s.pessoa_id AND encerrada_em IS NULL;
    PERFORM painel_entrada.registrar('aparelho_esquecido', s.pessoa_id, jsonb_build_object('aparelho', v_id), p_ip, p_nav);
    RETURN painel_entrada.r(jsonb_build_object('ok', true, 'sair', v_id = s.lembranca_id));
  ELSIF p_acao = 'sair_todos' THEN
    n := painel_entrada.encerrar_tudo(s.pessoa_id, 'sair_todos', NULL);
    PERFORM painel_entrada.registrar('saida_todos', s.pessoa_id, jsonb_build_object('aparelhos', n), p_ip, p_nav);
    RETURN painel_entrada.r('{"ok": true, "sair": true, "esquecer": true}')
      || jsonb_build_object('email', painel_entrada.email(s.pessoa_id, 'saída de todos os aparelhos',
        '"Sair de todos os aparelhos" foi usado em ' || COALESCE(NULLIF(p_nav, ''), 'aparelho ?') || '. As chaves de acesso continuam valendo.'));
  ELSIF p_acao = 'passkey_remover' THEN
    -- No painel, a última chave também sai (o código no e-mail continua entrando).
    IF NOT painel_entrada.confirmado_recente(s) THEN RETURN painel_entrada.r('{"ok": false, "pedir_faceid": true}'); END IF;
    UPDATE painel_entrada.passkeys SET removida_em = now()
     WHERE id = CASE WHEN COALESCE(d->>'id', '') ~ '^\d{1,18}$' THEN (d->>'id')::bigint END AND pessoa_id = s.pessoa_id AND removida_em IS NULL;
    GET DIAGNOSTICS n = ROW_COUNT;
    IF n = 0 THEN RETURN painel_entrada.r('{"ok": false}'); END IF;
    PERFORM painel_entrada.registrar('passkey_removida', s.pessoa_id, jsonb_build_object('chave', d->>'id'), p_ip, p_nav);
    RETURN painel_entrada.r('{"ok": true}') || jsonb_build_object('email', painel_entrada.email(s.pessoa_id, 'chave de acesso removida',
      'Uma chave de acesso foi removida em ' || COALESCE(NULLIF(p_nav, ''), 'aparelho ?') || '.'));
  ELSIF p_acao = 'chaves_antigas_remover' THEN
    -- "Tirar as chaves antigas", logo depois de entrar pelo código em "Perdi o aparelho" (saas-standards#112): só na
    -- sessão aberta pelo código, até 30 minutos depois, com a chave nova já criada nela. A nova fica.
    IF s.como <> 'codigo' OR s.criada_em <= now() - interval '30 minutes' THEN RETURN painel_entrada.r('{"ok": false, "prazo": true}'); END IF;
    IF NOT painel_entrada.faceid_recente(s.id, interval '30 minutes')
       OR NOT EXISTS (SELECT 1 FROM painel_entrada.passkeys WHERE pessoa_id = s.pessoa_id AND removida_em IS NULL AND criada_em >= s.criada_em) THEN
      RETURN painel_entrada.r('{"ok": false, "pedir_faceid": true}');
    END IF;
    UPDATE painel_entrada.passkeys SET removida_em = now() WHERE pessoa_id = s.pessoa_id AND removida_em IS NULL AND criada_em < s.criada_em;
    GET DIAGNOSTICS n = ROW_COUNT;
    PERFORM painel_entrada.registrar('passkey_removida', s.pessoa_id, jsonb_build_object('antigas', n), p_ip, p_nav);
    RETURN painel_entrada.r(jsonb_build_object('ok', true, 'removidas', n)) || CASE WHEN n > 0 THEN jsonb_build_object('email',
      painel_entrada.email(s.pessoa_id, 'chaves de acesso antigas removidas',
      n || CASE WHEN n = 1 THEN ' chave de acesso antiga foi removida' ELSE ' chaves de acesso antigas foram removidas' END
      || ' em ' || COALESCE(NULLIF(p_nav, ''), 'aparelho ?') || '. Vale só a chave nova.')) ELSE '{}' END;
  ELSIF p_acao = 'pessoas' THEN
    -- A lista junta as pessoas da conta e os convites pendentes (painel_entrada.convites) no mesmo formato: o convidado
    -- que já tem conta noutra aparece igual a quem não tem: o id é o ref sorteado nas duas tabelas (nada diz a origem),
    -- o nome só vai de quem já entra, e a ordem é o dono e depois o e-mail (não a data, que diria qual tabela é).
    RETURN painel_entrada.r(jsonb_build_object('ok', true, 'dono', p.papel = 'dono',
      'pessoas', (SELECT COALESCE(jsonb_agg(jsonb_build_object('id', x.id, 'email', x.email, 'nome', x.nome, 'papel', x.papel,
                   'situacao', x.situacao, 'convite_ate', x.convite_ate) ORDER BY x.papel = 'dono' DESC, x.email), '[]')
                   FROM (SELECT ref AS id, email, CASE WHEN situacao = 'ativa' THEN nome ELSE '' END AS nome, papel, situacao, convite_ate FROM painel_entrada.pessoas
                          WHERE conta_id = p.conta_id AND (situacao = 'ativa' OR (situacao = 'convidada' AND convite_ate > now()))
                         UNION ALL
                         SELECT ref, email, '', 'equipe', 'convidada', convite_ate FROM painel_entrada.convites
                          WHERE conta_id = p.conta_id AND fim_em IS NULL AND convite_ate > now()) x)));
  ELSIF p_acao = 'convidar' THEN
    -- O dono convida a equipe (fluxo, seção 6): o convite vale 7 dias. Um e-mail entra numa conta só.
    IF p.papel <> 'dono' THEN RETURN painel_entrada.r('{"ok": false, "so_dono": true}'); END IF;
    v_email := lower(btrim(COALESCE(d->>'email', '')));
    IF v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' OR length(v_email) > 200 THEN RETURN painel_entrada.r('{"ok": false, "email_invalido": true}'); END IF;
    r := painel_entrada.limite_convite(p, v_email, p_ip); IF r IS NOT NULL THEN RETURN r; END IF;
    PERFORM painel_entrada.liberar_vencidos(v_email);
    -- Já está nesta conta (ativo): a mesma resposta; ele já aparece na lista, e o e-mail diz que já entra.
    IF EXISTS (SELECT 1 FROM painel_entrada.pessoas WHERE email = v_email AND conta_id = p.conta_id AND situacao = 'ativa') THEN
      RETURN painel_entrada.r('{"ok": true}') || jsonb_build_object('email', painel_entrada.ja_entra_email(v_email));
    END IF;
    -- Já entra noutra conta (ou tem convite noutra): a mesma resposta, e o convite fica pendente na tabela própria, para
    -- aparecer na lista como "Convidado", igual a quem não tem conta (a lista nunca diz quem é cliente). Só o dono
    -- daquele e-mail fica sabendo, pelo e-mail.
    IF EXISTS (SELECT 1 FROM painel_entrada.pessoas WHERE email = v_email AND conta_id <> p.conta_id AND situacao <> 'removida') THEN
      PERFORM painel_entrada.convite_pendente(p, v_email);
      PERFORM painel_entrada.registrar('convite', s.pessoa_id, '{"pendente": true}', p_ip, p_nav);
      RETURN painel_entrada.r('{"ok": true}') || jsonb_build_object('email', painel_entrada.ja_entra_email(v_email));
    END IF;
    INSERT INTO painel_entrada.pessoas (conta_id, email, papel, situacao, convite_ate, convidado_por)
    VALUES (p.conta_id, v_email, 'equipe', 'convidada', now() + interval '7 days', p.id)
    ON CONFLICT (email) WHERE situacao <> 'removida' DO UPDATE SET papel = 'equipe', situacao = 'convidada', convite_ate = now() + interval '7 days', convidado_por = p.id
    RETURNING id INTO v_id;
    PERFORM painel_entrada.registrar('convite', s.pessoa_id, jsonb_build_object('convidado', v_id), p_ip, p_nav);
    RETURN painel_entrada.r('{"ok": true}') || jsonb_build_object('email', painel_entrada.email(v_id, 'convite para o painel',
      'Você foi convidado para o painel da ' || painel_entrada.cfg('marca') || '. Abra ' || painel_entrada.cfg('origem')
      || ', digite este e-mail e toque em "Continuar". O convite vale até ' || to_char(now() AT TIME ZONE 'America/Sao_Paulo' + interval '7 days', 'DD/MM') || '.'));
  ELSIF p_acao = 'pessoa_trocar_email' THEN
    -- Alguém da equipe perdeu o e-mail: o dono da conta troca o e-mail de entrada dele (fluxo, seção 5). Pede a
    -- confirmação recente do dono; as chaves, os aparelhos e as sessões do e-mail antigo saem; o convite vai ao novo
    -- (7 dias) e o aviso, também ao antigo (saas-standards#112).
    IF p.papel <> 'dono' THEN RETURN painel_entrada.r('{"ok": false, "so_dono": true}'); END IF;
    IF NOT painel_entrada.confirmado_recente(s) THEN RETURN painel_entrada.r('{"ok": false, "pedir_faceid": true}'); END IF;
    v_email := lower(btrim(COALESCE(d->>'email_novo', '')));
    IF v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' OR length(v_email) > 200 THEN RETURN painel_entrada.r('{"ok": false, "email_invalido": true}'); END IF;
    SELECT id, email INTO v_id, v_antigo FROM painel_entrada.pessoas WHERE email = lower(btrim(COALESCE(d->>'email_atual', '')))
       AND conta_id = p.conta_id AND papel = 'equipe' AND situacao <> 'removida' FOR UPDATE;
    IF v_id IS NULL THEN RETURN painel_entrada.r('{"ok": false}'); END IF;
    r := painel_entrada.limite_convite(p, v_email, p_ip); IF r IS NOT NULL THEN RETURN r; END IF;
    PERFORM painel_entrada.liberar_vencidos(v_email);
    -- O e-mail novo que já tem conta: a mesma resposta e o mesmo efeito na lista (o e-mail antigo sai, com tudo dele, e o
    -- novo aparece como "Convidado", pelo convite pendente); só o dono do e-mail novo recebe o aviso de que já entra
    -- noutra conta. Assim a lista do dono não diz quem é cliente.
    IF EXISTS (SELECT 1 FROM painel_entrada.pessoas WHERE email = v_email AND situacao <> 'removida') THEN
      PERFORM painel_entrada.remover_pessoa(v_id, p.id, p_ip, p_nav);
      PERFORM painel_entrada.convite_pendente(p, v_email);
      PERFORM painel_entrada.registrar('email_trocado', v_id, jsonb_build_object('por', 'O dono da conta', 'pendente', true), p_ip, p_nav);
      RETURN painel_entrada.r('{"ok": true}') || jsonb_build_object('email', painel_entrada.ja_entra_email(v_email),
        'emails', jsonb_build_array(painel_entrada.email_para(v_antigo, 'e-mail de entrada trocado',
        'O dono da conta trocou o seu e-mail de entrada no painel para ' || painel_entrada.mascarar(v_email)
        || '. Este e-mail não entra mais, e as chaves de acesso e os aparelhos dele saíram. Se você não pediu a troca, fale com a '
        || painel_entrada.cfg('marca') || '.')));
    END IF;
    RETURN painel_entrada.trocar_email_de(v_id, v_email, 'O dono da conta', p_ip, p_nav);
  ELSIF p_acao = 'pessoa_remover' THEN
    -- O dono remove alguém da equipe, ou um convite (fluxo, seção 6.1). Pede a confirmação recente do dono (a ação
    -- perigosa, ADR 0022, decisão 4). A pessoa perde a entrada na hora: as sessões, os aparelhos lembrados, os códigos
    -- em aberto e as chaves dela saem (NIST SP 800-63B-4, a invalidação; OWASP, Session Management). O e-mail fica
    -- livre para criar conta ou ser convidado de novo; o histórico fica no registro.
    IF p.papel <> 'dono' THEN RETURN painel_entrada.r('{"ok": false, "so_dono": true}'); END IF;
    IF NOT painel_entrada.confirmado_recente(s) THEN RETURN painel_entrada.r('{"ok": false, "pedir_faceid": true}'); END IF;
    UPDATE painel_entrada.convites SET fim_em = now(), motivo_fim = 'removido'
     WHERE ref = COALESCE(d->>'id', '') AND conta_id = p.conta_id AND fim_em IS NULL RETURNING id INTO v_id;
    IF v_id IS NOT NULL THEN
      PERFORM painel_entrada.registrar('pessoa_removida', s.pessoa_id, jsonb_build_object('convite', v_id), p_ip, p_nav);
      RETURN painel_entrada.r('{"ok": true}');
    END IF;
    SELECT id, email, situacao INTO v_id, v_antigo, v_sit FROM painel_entrada.pessoas
     WHERE ref = COALESCE(d->>'id', '')
       AND conta_id = p.conta_id AND papel = 'equipe' AND situacao <> 'removida' FOR UPDATE;
    IF v_id IS NULL THEN RETURN painel_entrada.r('{"ok": false, "nao_achou": true}'); END IF;
    PERFORM painel_entrada.remover_pessoa(v_id, p.id, p_ip, p_nav);
    -- Quem já entrava recebe o aviso (como o GitHub avisa quem sai de uma organização); o convite que nunca foi usado, não.
    RETURN painel_entrada.r('{"ok": true}') || CASE WHEN v_sit = 'ativa' THEN jsonb_build_object('email',
      painel_entrada.email_para(v_antigo, 'você saiu da equipe',
      'O dono da conta tirou você da equipe no painel da ' || painel_entrada.cfg('marca') || '. Este e-mail não entra mais nesta conta, '
      || 'e as sessões, os aparelhos lembrados e as chaves de acesso dele saíram. Se isso não era esperado, fale com o dono da conta.'))
      ELSE '{}' END;
  ELSIF p_acao = 'email_trocar' THEN
    -- "Trocar o e-mail" (Segurança): a própria pessoa troca o e-mail de entrada. Pede a confirmação recente (o Face ID,
    -- ou a entrada pelo código há pouco) e confirma o e-mail novo com um código mandado a ele. Os limites de envio são
    -- os do entrar, contados pelo e-mail novo.
    IF NOT painel_entrada.confirmado_recente(s) THEN RETURN painel_entrada.r('{"ok": false, "pedir_faceid": true}'); END IF;
    v_email := lower(btrim(COALESCE(d->>'email_novo', '')));
    IF v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' OR length(v_email) > 200 OR v_email = p.email THEN RETURN painel_entrada.r('{"ok": false, "email_invalido": true}'); END IF;
    r := painel_entrada.limite_envio(v_email, painel_entrada.sha(v_email), NULL, p_ip); IF r IS NOT NULL THEN RETURN r; END IF;
    v_token := painel_entrada.sorteio(32);
    v_cod := lpad(((('x' || encode(gen_random_bytes(4), 'hex'))::bit(32)::bigint) % 1000000)::text, 6, '0');
    -- O e-mail novo que já tem conta: a mesma resposta, com um código que nunca vale (como no "Criar conta"), e só ele
    -- recebe o aviso de que já entra noutra conta (a resposta nunca diz quem é cliente).
    PERFORM painel_entrada.liberar_vencidos(v_email);
    v_ja := EXISTS (SELECT 1 FROM painel_entrada.pessoas WHERE email = v_email AND situacao <> 'removida');
    INSERT INTO painel_entrada.desafios (para, pessoa_id, sessao_id, email_hash, email_novo, token_hash, codigo_hash, expira_em, ip)
    VALUES ('email_novo', p.id, s.id, painel_entrada.sha(v_email), v_email, painel_entrada.sha(v_token),
            painel_entrada.sha(CASE WHEN v_ja THEN painel_entrada.sorteio(8) ELSE v_cod END), now() + interval '10 minutes', left(COALESCE(p_ip, ''), 80));
    IF v_ja THEN
      RETURN painel_entrada.r(jsonb_build_object('ok', true, 'desafio', v_token, 'email_mascarado', painel_entrada.mascarar(v_email)))
        || jsonb_build_object('email', painel_entrada.ja_entra_email(v_email));
    END IF;
    RETURN painel_entrada.r(jsonb_build_object('ok', true, 'desafio', v_token, 'email_mascarado', painel_entrada.mascarar(v_email)))
      || jsonb_build_object('email', painel_entrada.email_para(v_email, 'código para confirmar o e-mail novo ' || v_cod,
        'Seu código para confirmar este e-mail como o novo e-mail de entrada é ' || v_cod || '. Ele vale 10 minutos e só uma vez. '
        || 'Se não foi você que pediu, ignore este e-mail.'));
  ELSIF p_acao = 'email_confirmar' THEN
    SELECT * INTO c FROM painel_entrada.conferir_desafio('email_novo', d->>'desafio',
      EXISTS (SELECT 1 FROM painel_entrada.desafios WHERE token_hash = painel_entrada.sha(d->>'desafio') AND sessao_id = s.id
                AND codigo_hash = painel_entrada.sha(regexp_replace(COALESCE(d->>'codigo', ''), '\D', '', 'g'))), NULL, p_ip, p_nav);
    IF c.erro IS NOT NULL THEN RETURN c.erro; END IF;
    IF (c.linha).pessoa_id <> p.id OR EXISTS (SELECT 1 FROM painel_entrada.pessoas WHERE email = (c.linha).email_novo AND situacao <> 'removida') THEN
      RETURN painel_entrada.r('{"ok": false, "vencido": true}');
    END IF;
    v_antigo := p.email;
    UPDATE painel_entrada.pessoas SET email = (c.linha).email_novo WHERE id = p.id;
    -- As outras sessões e os aparelhos lembrados saem; esta aba fica, e este aparelho é lembrado de novo. As chaves
    -- ficam (são da pessoa, não do e-mail).
    PERFORM painel_entrada.encerrar_tudo(p.id, 'email_trocado', s.id);
    v_lembr := painel_entrada.lembrar(p.id, s.id, 'codigo', p_ip, p_nav);
    PERFORM painel_entrada.registrar('email_trocado', p.id, jsonb_build_object('por', p.id), p_ip, p_nav);
    RETURN painel_entrada.r(jsonb_build_object('ok', true, 'lembranca', v_lembr))
      || jsonb_build_object('email', painel_entrada.email(p.id, 'e-mail de entrada trocado',
        'Este é agora o seu e-mail de entrada no painel. Os outros aparelhos saíram; entre neles de novo.'),
        'emails', jsonb_build_array(painel_entrada.email_para(v_antigo, 'e-mail de entrada trocado',
        'O e-mail de entrada no painel foi trocado para ' || painel_entrada.mascarar((c.linha).email_novo) || ' em '
        || COALESCE(NULLIF(p_nav, ''), 'aparelho ?') || ', IP ' || COALESCE(NULLIF(p_ip, ''), '?')
        || '. Este e-mail não entra mais. Se não foi você, fale com a ' || painel_entrada.cfg('marca') || ' agora.')));
  END IF;
  RETURN painel_entrada.r('{"ok": false, "acao_invalida": true}');
END $$;

-- O convite da equipe que venceu sem uso não trava o e-mail: ele sai (fica removido, sem dono de quem removeu) antes
-- de qualquer conferência de "o e-mail já tem conta". O dono convidado pela Central não sai: a Central convida de novo.
CREATE OR REPLACE FUNCTION painel_entrada.liberar_vencidos(p_email text) RETURNS void LANGUAGE sql AS $$
  UPDATE painel_entrada.pessoas SET situacao = 'removida', removida_em = now()
   WHERE email = p_email AND papel = 'equipe' AND situacao = 'convidada' AND convite_ate <= now();
$$;

-- Tira alguém da equipe (o "Remover" do dono, e a troca para um e-mail que já tem conta): na hora, as sessões, os
-- aparelhos lembrados, os códigos em aberto e as chaves dela saem, e a pessoa fica removida, com o e-mail livre.
CREATE OR REPLACE FUNCTION painel_entrada.remover_pessoa(p_pessoa bigint, p_por bigint, p_ip text, p_nav text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  PERFORM painel_entrada.encerrar_tudo(p_pessoa, 'removida', NULL);
  UPDATE painel_entrada.passkeys SET removida_em = now() WHERE pessoa_id = p_pessoa AND removida_em IS NULL;
  UPDATE painel_entrada.pessoas SET situacao = 'removida', convite_ate = NULL, removida_em = now(), removida_por = p_por WHERE id = p_pessoa;
  PERFORM painel_entrada.registrar('pessoa_removida', p_pessoa, jsonb_build_object('por', p_por), p_ip, p_nav);
END $$;

-- Grava (ou renova por 7 dias) o convite pendente de um e-mail que já entra noutra conta (painel_entrada.convites).
CREATE OR REPLACE FUNCTION painel_entrada.convite_pendente(p painel_entrada.pessoas, p_email text) RETURNS void LANGUAGE sql AS $$
  INSERT INTO painel_entrada.convites (conta_id, email, convidado_por, convite_ate)
  VALUES (p.conta_id, p_email, p.id, now() + interval '7 days')
  ON CONFLICT (conta_id, email) WHERE fim_em IS NULL DO UPDATE SET convite_ate = now() + interval '7 days', convidado_por = p.id;
$$;

-- O e-mail ficou livre e tem um convite pendente no prazo: o mais novo vira o convite de verdade (a pessoa convidada,
-- no mesmo prazo) e os outros saem. Devolve a pessoa (vazia se não havia convite).
CREATE OR REPLACE FUNCTION painel_entrada.convite_usar(p_email text) RETURNS painel_entrada.pessoas LANGUAGE plpgsql AS $$
DECLARE k painel_entrada.convites; p painel_entrada.pessoas;
BEGIN
  SELECT * INTO k FROM painel_entrada.convites x WHERE x.email = p_email AND x.fim_em IS NULL AND x.convite_ate > now()
     AND EXISTS (SELECT 1 FROM painel_entrada.contas c WHERE c.id = x.conta_id AND c.situacao = 'ativa')
   ORDER BY x.criado_em DESC LIMIT 1 FOR UPDATE;
  IF k.id IS NULL THEN RETURN p; END IF;
  UPDATE painel_entrada.convites SET fim_em = now(), motivo_fim = CASE WHEN id = k.id THEN 'usado' ELSE 'substituido' END
   WHERE email = p_email AND fim_em IS NULL;
  -- O ref do convite passa à pessoa: na lista do dono, o convite pendente vira o convite comum sem mudar nada.
  INSERT INTO painel_entrada.pessoas (conta_id, email, papel, situacao, convite_ate, convidado_por, ref)
  VALUES (k.conta_id, p_email, 'equipe', 'convidada', k.convite_ate, k.convidado_por, k.ref) RETURNING * INTO p;
  RETURN p;
END $$;

-- Troca o e-mail de entrada de uma pessoa por outra (o dono, para a equipe; a Central, para o dono): tudo do e-mail
-- antigo sai (as sessões, os aparelhos e as chaves), o convite vai ao novo (7 dias) e o aviso, ao antigo (#112).
CREATE OR REPLACE FUNCTION painel_entrada.trocar_email_de(p_pessoa bigint, p_email_novo text, p_quem text, p_ip text, p_nav text)
RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v_antigo text := (SELECT email FROM painel_entrada.pessoas WHERE id = p_pessoa);
BEGIN
  PERFORM painel_entrada.encerrar_tudo(p_pessoa, 'email_trocado', NULL);
  UPDATE painel_entrada.passkeys SET removida_em = now() WHERE pessoa_id = p_pessoa AND removida_em IS NULL;
  -- O ref é sorteado de novo: na lista, a troca comum e a troca para um e-mail que já tem conta (que vira convite
  -- pendente, com ref novo) ficam iguais.
  UPDATE painel_entrada.pessoas SET email = p_email_novo, situacao = 'convidada', convite_ate = now() + interval '7 days',
         ref = translate(rtrim(encode(gen_random_bytes(12), 'base64'), '='), '+/', '-_') WHERE id = p_pessoa;
  PERFORM painel_entrada.registrar('email_trocado', p_pessoa, jsonb_build_object('por', p_quem), p_ip, p_nav);
  RETURN painel_entrada.r('{"ok": true}') || jsonb_build_object('email', painel_entrada.email(p_pessoa, 'convite para o painel',
      p_quem || ' trocou o seu e-mail de entrada no painel da ' || painel_entrada.cfg('marca') || ' para este. Abra ' || painel_entrada.cfg('origem')
      || ', digite este e-mail e toque em "Continuar". O convite vale até ' || to_char(now() AT TIME ZONE 'America/Sao_Paulo' + interval '7 days', 'DD/MM') || '.'),
    'emails', jsonb_build_array(painel_entrada.email_para(v_antigo, 'e-mail de entrada trocado',
      p_quem || ' trocou o seu e-mail de entrada no painel para ' || painel_entrada.mascarar(p_email_novo)
      || '. Este e-mail não entra mais, e as chaves de acesso e os aparelhos dele saíram. Se você não pediu a troca, fale com a '
      || painel_entrada.cfg('marca') || '.')));
END $$;

-- ============================================================ 8) o que só a Central da empresa chama (nunca a página)

-- A Central convida o titular de uma conta nova (na AVX, o titular da casa; fluxo, seção 6). Devolve {conta_id, email}:
-- o workflow da Central manda o convite. O titular entra pelo mesmo caminho: e-mail, código e, se quiser, o Face ID.
CREATE OR REPLACE FUNCTION painel_entrada.conta_convidar(p_email text, p_nome_conta text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v_email text := lower(btrim(COALESCE(p_email, ''))); v_conta bigint; v_id bigint;
BEGIN
  IF v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' OR length(v_email) > 200 THEN RAISE EXCEPTION 'E-mail inválido.'; END IF;
  PERFORM painel_entrada.liberar_vencidos(v_email);
  IF EXISTS (SELECT 1 FROM painel_entrada.pessoas WHERE email = v_email AND situacao <> 'removida') THEN RAISE EXCEPTION 'Este e-mail já está numa conta.'; END IF;
  INSERT INTO painel_entrada.contas (nome, origem) VALUES (COALESCE(btrim(p_nome_conta), ''), 'convite_central') RETURNING id INTO v_conta;
  INSERT INTO painel_entrada.pessoas (conta_id, email, papel, situacao, convite_ate)
  VALUES (v_conta, v_email, 'dono', 'convidada', now() + interval '7 days') RETURNING id INTO v_id;
  PERFORM painel_entrada.registrar('conta_convidada', v_id, jsonb_build_object('conta', v_conta), '', 'Central');
  RETURN jsonb_build_object('conta_id', v_conta, 'email', painel_entrada.email(v_id, 'convite para o painel',
    'A ' || painel_entrada.cfg('marca') || ' abriu a sua conta no painel. Abra ' || painel_entrada.cfg('origem')
    || ', digite este e-mail e toque em "Continuar". O convite vale até ' || to_char(now() AT TIME ZONE 'America/Sao_Paulo' + interval '7 days', 'DD/MM') || '.'));
END $$;

-- O dono da conta perdeu o acesso ao e-mail: a Central troca o e-mail de entrada dele (fluxo, seção 5), depois de a
-- empresa conferir quem pede. Devolve {resposta, email, emails}: o convite ao novo e o aviso ao antigo.
CREATE OR REPLACE FUNCTION painel_entrada.dono_trocar_email(p_conta bigint, p_email_novo text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v_email text := lower(btrim(COALESCE(p_email_novo, ''))); v_id bigint;
BEGIN
  IF v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' OR length(v_email) > 200 THEN RAISE EXCEPTION 'E-mail inválido.'; END IF;
  PERFORM painel_entrada.liberar_vencidos(v_email);
  IF EXISTS (SELECT 1 FROM painel_entrada.pessoas WHERE email = v_email AND situacao <> 'removida') THEN RAISE EXCEPTION 'Este e-mail já está numa conta.'; END IF;
  SELECT id INTO v_id FROM painel_entrada.pessoas WHERE conta_id = p_conta AND papel = 'dono' AND situacao <> 'removida' FOR UPDATE;
  IF v_id IS NULL THEN RAISE EXCEPTION 'A conta não tem dono.'; END IF;
  RETURN painel_entrada.trocar_email_de(v_id, v_email, 'A ' || painel_entrada.cfg('marca'), '', 'Central');
END $$;

-- ============================================================ 9) a limpeza

-- Uma vez por dia, pela rotina da empresa: o registro 12 meses; desafios, sessões e aparelhos 30 dias depois do fim;
-- as chaves que saíram, 30 dias depois; o lead que parou antes de criar a conta, lead_dias depois da última novidade
-- (na RXSync, 30 dias depois do último contato da retomada, DEC-265).
CREATE OR REPLACE FUNCTION painel_entrada.limpar() RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE r jsonb := '{}'; n int;
BEGIN
  DELETE FROM painel_entrada.registro WHERE quando < now() - interval '12 months'; GET DIAGNOSTICS n = ROW_COUNT; r := r || jsonb_build_object('registro', n);
  UPDATE painel_entrada.desafios SET email_novo = NULL, nome = NULL, whatsapp = NULL
   WHERE (email_novo IS NOT NULL OR nome IS NOT NULL OR whatsapp IS NOT NULL) AND (usado_em IS NOT NULL OR expira_em < now());
  DELETE FROM painel_entrada.desafios WHERE expira_em < now() - interval '30 days'; GET DIAGNOSTICS n = ROW_COUNT; r := r || jsonb_build_object('desafios', n);
  DELETE FROM painel_entrada.sessoes WHERE COALESCE(encerrada_em, LEAST(expira_em, ultimo_uso_em + interval '2 hours')) < now() - interval '30 days';
  GET DIAGNOSTICS n = ROW_COUNT; r := r || jsonb_build_object('sessoes', n);
  DELETE FROM painel_entrada.lembrancas WHERE COALESCE(desativado_em, LEAST(vence_em, ultimo_uso_em + interval '30 days')) < now() - interval '30 days';
  GET DIAGNOSTICS n = ROW_COUNT; r := r || jsonb_build_object('aparelhos', n);
  DELETE FROM painel_entrada.passkeys WHERE removida_em < now() - interval '30 days';
  DELETE FROM painel_entrada.convites WHERE COALESCE(fim_em, convite_ate) < now() - interval '30 days';
  -- A pessoa removida some 12 meses depois (o mesmo prazo do registro), quando nada mais aponta para ela.
  DELETE FROM painel_entrada.pessoas x WHERE x.situacao = 'removida' AND x.removida_em < now() - interval '12 months'
     AND NOT EXISTS (SELECT 1 FROM painel_entrada.passkeys WHERE pessoa_id = x.id)
     AND NOT EXISTS (SELECT 1 FROM painel_entrada.lembrancas WHERE pessoa_id = x.id)
     AND NOT EXISTS (SELECT 1 FROM painel_entrada.sessoes WHERE pessoa_id = x.id)
     AND NOT EXISTS (SELECT 1 FROM painel_entrada.desafios WHERE pessoa_id = x.id);
  GET DIAGNOSTICS n = ROW_COUNT; r := r || jsonb_build_object('removidas', n);
  DELETE FROM painel_entrada.leads WHERE conta_id IS NULL
     AND atualizado_em < now() - make_interval(days => COALESCE(NULLIF(painel_entrada.cfg('lead_dias'), '')::int, 30));
  GET DIAGNOSTICS n = ROW_COUNT; r := r || jsonb_build_object('leads', n);
  RETURN r;
END $$;
