-- Kit da Central (ADR 0022): a entrada do dono e dos administradores, com passkey, código no e-mail e "lembrar este aparelho".
-- O que é: o esquema central_entrada inteiro (as tabelas, as regras e uma função fixa por ação). A regra mora aqui; o
--   workflow "NN - Sistema - Entrada da Central" só chama estas funções com parâmetros ($1, $2…), nunca SQL montado com o
--   pedido, e manda o e-mail só para o endereço que o banco devolve.
-- O fluxo: templates/entrada/fluxo.md do saas-standards (seções 3 a 9). As telas: templates/entrada/central/index.html.
-- Quem usa: o workflow da entrada da Central (central_entrada.pedido, central_entrada.passkey_chave e
--   central_entrada.passkey_entrar) e a limpeza da empresa (central_entrada.limpar, uma vez por dia, pelo workflow
--   "NN - Sistema - Limpeza da Central" do kit). O usuário do banco do n8n só executa essas quatro funções (seção 9).
-- Pode rodar de novo sem problema: CREATE SCHEMA/TABLE/INDEX IF NOT EXISTS, CREATE OR REPLACE FUNCTION e a config com
--   ON CONFLICT DO NOTHING (o valor que a empresa já gravou fica).
-- Na empresa: copie para o sql/ do repositório -sistema com o próximo número livre e troque os três valores da config
--   (seção 1). Sem BEGIN/COMMIT: o arquivo inteiro roda numa transação.
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';
SET LOCAL client_min_messages = warning;

CREATE EXTENSION IF NOT EXISTS pgcrypto;   -- digest (SHA-256) e gen_random_bytes (sorteio)
CREATE SCHEMA IF NOT EXISTS central_entrada;
COMMENT ON SCHEMA central_entrada IS 'Entrada da Central (kit do saas-standards, ADR 0022): o dono e os administradores.';

-- ============================================================ 1) a configuração (troque na empresa)

CREATE TABLE IF NOT EXISTS central_entrada.config (
  chave  text PRIMARY KEY,   -- nome do ajuste
  valor  text NOT NULL       -- valor do ajuste
);
COMMENT ON TABLE central_entrada.config IS 'Ajustes da entrada da Central: o domínio da passkey, o endereço da Central e o nome da marca.';
COMMENT ON COLUMN central_entrada.config.chave IS 'rp_id (o domínio da passkey), origem (o endereço https da Central) ou marca (o nome que vai no e-mail).';
COMMENT ON COLUMN central_entrada.config.valor IS 'O valor do ajuste; a empresa troca no seu SQL (o kit traz só exemplos inventados).';
INSERT INTO central_entrada.config (chave, valor) VALUES
  ('rp_id',  'exemplo.com.br'),            -- TROQUE: o domínio do site onde a Central abre (sem https e sem caminho)
  ('origem', 'https://exemplo.com.br'),    -- TROQUE: o endereço da Central, só o https e o domínio (sem barra no fim)
  ('marca',  'Central Exemplo')            -- TROQUE: o nome que aparece no assunto dos e-mails
ON CONFLICT (chave) DO NOTHING;

-- ============================================================ 2) as tabelas

CREATE TABLE IF NOT EXISTS central_entrada.pessoas (
  id            bigserial   PRIMARY KEY,
  email         text        NOT NULL,
  nome          text        NOT NULL DEFAULT '',
  papel         text        NOT NULL CHECK (papel IN ('dono', 'administrador')),
  situacao      text        NOT NULL DEFAULT 'ativa' CHECK (situacao IN ('ativa', 'convidada', 'removida')),
  convite_ate   timestamptz,
  convidado_por bigint,
  removida_em   timestamptz,
  removida_por  bigint,
  user_handle   text        NOT NULL UNIQUE DEFAULT translate(rtrim(encode(gen_random_bytes(16), 'base64'), '='), '+/', '-_'),
  criada_em     timestamptz NOT NULL DEFAULT now()
);
-- Quem instalou o kit antes destas colunas: o ADD COLUMN vem antes dos COMMENT (que exigem a coluna). O e-mail único na
-- tabela inteira sai: o e-mail é único só entre quem não saiu (o índice pessoas_email, abaixo), e o de quem saiu fica livre.
ALTER TABLE central_entrada.pessoas DROP CONSTRAINT IF EXISTS pessoas_email_key;
ALTER TABLE central_entrada.pessoas ADD COLUMN IF NOT EXISTS removida_em timestamptz;
ALTER TABLE central_entrada.pessoas ADD COLUMN IF NOT EXISTS removida_por bigint;
COMMENT ON TABLE central_entrada.pessoas IS 'Quem entra na Central: o dono (gravado por SQL num PR) e os administradores (por convite).';
COMMENT ON COLUMN central_entrada.pessoas.id IS 'Número da pessoa.';
COMMENT ON COLUMN central_entrada.pessoas.email IS 'E-mail de entrada, em minúsculas; o código só vai para este endereço. Único entre quem não foi removido (pessoas_email): o e-mail de quem saiu fica livre para ser convidado de novo.';
COMMENT ON COLUMN central_entrada.pessoas.nome IS 'Primeiro nome para o "Olá" do aparelho lembrado; vazio = só "Olá".';
COMMENT ON COLUMN central_entrada.pessoas.papel IS 'dono (só um ativo, pelo SQL do dono) ou administrador (por convite).';
COMMENT ON COLUMN central_entrada.pessoas.situacao IS 'ativa, convidada (até entrar pela primeira vez) ou removida.';
COMMENT ON COLUMN central_entrada.pessoas.convite_ate IS 'Até quando o convite vale (7 dias); vazio para quem já entrou.';
COMMENT ON COLUMN central_entrada.pessoas.convidado_por IS 'Quem convidou (pessoas.id); vazio para o dono.';
COMMENT ON COLUMN central_entrada.pessoas.removida_em IS 'Quando saiu (o "Remover" do dono em Pessoas, ou a troca do dono por SQL); vazio = não saiu.';
COMMENT ON COLUMN central_entrada.pessoas.removida_por IS 'Quem removeu (pessoas.id do dono); vazio na troca do dono por SQL.';
COMMENT ON COLUMN central_entrada.pessoas.user_handle IS 'Identificador aleatório da pessoa na passkey (user.id do WebAuthn); nunca o e-mail.';
COMMENT ON COLUMN central_entrada.pessoas.criada_em IS 'Quando a pessoa foi gravada.';
CREATE UNIQUE INDEX IF NOT EXISTS pessoas_um_dono ON central_entrada.pessoas ((papel)) WHERE papel = 'dono' AND situacao <> 'removida';
CREATE UNIQUE INDEX IF NOT EXISTS pessoas_email ON central_entrada.pessoas (email) WHERE situacao <> 'removida';

CREATE TABLE IF NOT EXISTS central_entrada.passkeys (
  id            bigserial   PRIMARY KEY,
  pessoa_id     bigint      NOT NULL REFERENCES central_entrada.pessoas (id),
  credencial    text        NOT NULL UNIQUE,
  chave_publica text        NOT NULL,
  algoritmo     int         NOT NULL CHECK (algoritmo IN (-7, -8, -257)),
  contador      bigint      NOT NULL DEFAULT 0,
  aparelho      text        NOT NULL DEFAULT '',
  criada_em     timestamptz NOT NULL DEFAULT now(),
  ultimo_uso_em timestamptz,
  removida_em   timestamptz
);
COMMENT ON TABLE central_entrada.passkeys IS 'As chaves de acesso (passkeys): só a chave pública; a privada nunca sai do aparelho.';
COMMENT ON COLUMN central_entrada.passkeys.id IS 'Número da chave (aparece em Segurança › Chaves de acesso).';
COMMENT ON COLUMN central_entrada.passkeys.pessoa_id IS 'De quem é a chave.';
COMMENT ON COLUMN central_entrada.passkeys.credencial IS 'O id da credencial (base64url), como o navegador manda.';
COMMENT ON COLUMN central_entrada.passkeys.chave_publica IS 'A chave pública em SPKI (base64url), do getPublicKey() do navegador.';
COMMENT ON COLUMN central_entrada.passkeys.algoritmo IS 'O algoritmo COSE: -7 (ES256), -8 (Ed25519) ou -257 (RS256).';
COMMENT ON COLUMN central_entrada.passkeys.contador IS 'O último contador de assinaturas (a passkey sincronizada manda sempre 0).';
COMMENT ON COLUMN central_entrada.passkeys.aparelho IS 'Aparelho e navegador quando a chave foi criada.';
COMMENT ON COLUMN central_entrada.passkeys.criada_em IS 'Quando a chave foi criada.';
COMMENT ON COLUMN central_entrada.passkeys.ultimo_uso_em IS 'A última entrada ou confirmação com esta chave.';
COMMENT ON COLUMN central_entrada.passkeys.removida_em IS 'Quando saiu (Remover, troca do dono ou reinício); vazio = vale.';

CREATE TABLE IF NOT EXISTS central_entrada.desafios (
  id          bigserial   PRIMARY KEY,
  para        text        NOT NULL CHECK (para IN ('codigo', 'recuperar', 'passkey', 'reconfirmar', 'criar')),
  pessoa_id   bigint,
  sessao_id   bigint,
  email_hash  text,
  token_hash  text        NOT NULL UNIQUE,
  codigo_hash text,
  erros       int         NOT NULL DEFAULT 0,
  criado_em   timestamptz NOT NULL DEFAULT now(),
  expira_em   timestamptz NOT NULL,
  usado_em    timestamptz,
  ip          text        NOT NULL DEFAULT ''
);
COMMENT ON TABLE central_entrada.desafios IS 'Os desafios de uso único: o código no e-mail, a recuperação e os da passkey; só os resumos.';
COMMENT ON COLUMN central_entrada.desafios.id IS 'Número do desafio.';
COMMENT ON COLUMN central_entrada.desafios.para IS 'codigo (e-mail, 10 min), recuperar (10 min), passkey (entrar, 5 min), reconfirmar (Face ID de novo, 5 min) ou criar (nova passkey, 5 min).';
COMMENT ON COLUMN central_entrada.desafios.pessoa_id IS 'A pessoa; vazio no e-mail desconhecido (o desafio não vale) e na passkey sugerida pelo teclado.';
COMMENT ON COLUMN central_entrada.desafios.sessao_id IS 'A sessão que pediu (reconfirmar e criar).';
COMMENT ON COLUMN central_entrada.desafios.email_hash IS 'SHA-256 do e-mail digitado (para os limites de envio, conhecido ou não).';
COMMENT ON COLUMN central_entrada.desafios.token_hash IS 'SHA-256 do desafio que só a aba recebeu (o token do código ou o challenge da passkey).';
COMMENT ON COLUMN central_entrada.desafios.codigo_hash IS 'SHA-256 do código de 6 dígitos (só no para = codigo).';
COMMENT ON COLUMN central_entrada.desafios.erros IS 'Erros neste desafio; com 5, ele não vale mais.';
COMMENT ON COLUMN central_entrada.desafios.criado_em IS 'Quando foi sorteado (os limites de envio contam por aqui).';
COMMENT ON COLUMN central_entrada.desafios.expira_em IS 'Até quando vale.';
COMMENT ON COLUMN central_entrada.desafios.usado_em IS 'Quando foi usado (uso único).';
COMMENT ON COLUMN central_entrada.desafios.ip IS 'IP de quem pediu.';
ALTER TABLE central_entrada.desafios ADD COLUMN IF NOT EXISTS aparelho text;
COMMENT ON COLUMN central_entrada.desafios.aparelho IS 'O aparelho lembrado que pediu o código (l + o número da lembrança); vazio = aparelho desconhecido (os limites de envio contam pelo IP).';
CREATE INDEX IF NOT EXISTS desafios_email ON central_entrada.desafios (email_hash, criado_em);
CREATE INDEX IF NOT EXISTS desafios_ip ON central_entrada.desafios (ip, criado_em) WHERE para = 'codigo';

CREATE TABLE IF NOT EXISTS central_entrada.lembrancas (
  id             bigserial   PRIMARY KEY,
  pessoa_id      bigint      NOT NULL REFERENCES central_entrada.pessoas (id),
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
COMMENT ON TABLE central_entrada.lembrancas IS '"Lembrar este aparelho": só o SHA-256 da lembrança; ela muda a cada uso (o esquema da RXSync).';
COMMENT ON COLUMN central_entrada.lembrancas.id IS 'Número do aparelho (aparece em Segurança › Aparelhos).';
COMMENT ON COLUMN central_entrada.lembrancas.pessoa_id IS 'De quem é o aparelho.';
COMMENT ON COLUMN central_entrada.lembrancas.atual_hash IS 'SHA-256 da lembrança atual.';
COMMENT ON COLUMN central_entrada.lembrancas.atual_pendente IS 'A lembrança atual em claro, só até a página confirmar que guardou (folga de rede).';
COMMENT ON COLUMN central_entrada.lembrancas.anterior_hash IS 'SHA-256 da lembrança anterior.';
COMMENT ON COLUMN central_entrada.lembrancas.anterior_ate IS 'Até quando a anterior vale (24 horas, só enquanto a nova nunca foi usada).';
COMMENT ON COLUMN central_entrada.lembrancas.tipo_aparelho IS 'iPad, iPhone, Mac… (a folga só vale do mesmo tipo).';
COMMENT ON COLUMN central_entrada.lembrancas.nome IS 'Aparelho e navegador ao lembrar.';
COMMENT ON COLUMN central_entrada.lembrancas.como IS 'Como entrou da última vez: passkey, codigo ou lembrado.';
COMMENT ON COLUMN central_entrada.lembrancas.criado_em IS 'Quando foi lembrado.';
COMMENT ON COLUMN central_entrada.lembrancas.vence_em IS 'criado_em + 90 dias (o máximo).';
COMMENT ON COLUMN central_entrada.lembrancas.ultimo_uso_em IS 'Último uso (30 dias sem uso = vencido).';
COMMENT ON COLUMN central_entrada.lembrancas.ultimo_ip IS 'IP do último uso.';
COMMENT ON COLUMN central_entrada.lembrancas.desativado_em IS 'Esquecido, sair, cópia, sair de todos, recuperação, troca do dono, reinício ou vencido.';
COMMENT ON COLUMN central_entrada.lembrancas.motivo_fim IS 'esquecido, sair, copia, sair_todos, recuperacao, email_trocado, dono_trocado, reinicio, removida ou vencido.';

CREATE TABLE IF NOT EXISTS central_entrada.sessoes (
  id              bigserial   PRIMARY KEY,
  pessoa_id       bigint      NOT NULL REFERENCES central_entrada.pessoas (id),
  token_hash      text        NOT NULL UNIQUE,
  como            text        NOT NULL,
  restrita        boolean     NOT NULL DEFAULT false,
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
COMMENT ON TABLE central_entrada.sessoes IS 'As sessões abertas (a página guarda o token só na aba); 8 horas no máximo, 30 minutos sem uso.';
COMMENT ON COLUMN central_entrada.sessoes.id IS 'Número da sessão.';
COMMENT ON COLUMN central_entrada.sessoes.pessoa_id IS 'De quem é a sessão.';
COMMENT ON COLUMN central_entrada.sessoes.token_hash IS 'SHA-256 do token da sessão.';
COMMENT ON COLUMN central_entrada.sessoes.como IS 'passkey, codigo, recuperacao ou lembrado (lembrança + Face ID).';
COMMENT ON COLUMN central_entrada.sessoes.restrita IS 'Aberta sem passkey: só cria a passkey (obrigatória na Central) ou sai.';
COMMENT ON COLUMN central_entrada.sessoes.lembranca_id IS 'O aparelho lembrado desta sessão.';
COMMENT ON COLUMN central_entrada.sessoes.faceid_em IS 'Último Face ID nesta sessão (a ação perigosa pede um recente).';
COMMENT ON COLUMN central_entrada.sessoes.criada_em IS 'Quando abriu (a passkey nova só é criada até 5 minutos depois).';
COMMENT ON COLUMN central_entrada.sessoes.expira_em IS 'criada_em + 8 horas.';
COMMENT ON COLUMN central_entrada.sessoes.ultimo_uso_em IS 'Último pedido (30 minutos sem uso = encerrada).';
COMMENT ON COLUMN central_entrada.sessoes.ip IS 'IP ao abrir.';
COMMENT ON COLUMN central_entrada.sessoes.navegador IS 'Aparelho e navegador ao abrir.';
COMMENT ON COLUMN central_entrada.sessoes.encerrada_em IS 'Quando foi encerrada; vazio = aberta (se dentro do prazo).';
COMMENT ON COLUMN central_entrada.sessoes.motivo_fim IS 'sair, sair_todos, esquecido, recuperacao, email_trocado, dono_trocado, reinicio ou removida.';

CREATE TABLE IF NOT EXISTS central_entrada.recuperacao (
  id           bigserial   PRIMARY KEY,
  pessoa_id    bigint      NOT NULL REFERENCES central_entrada.pessoas (id),
  codigo_hash  text        NOT NULL,
  criado_em    timestamptz NOT NULL DEFAULT now(),
  usado_em     timestamptz,
  cancelado_em timestamptz
);
COMMENT ON TABLE central_entrada.recuperacao IS 'Os 10 códigos de recuperação de cada pessoa: só o SHA-256; mostrados uma vez.';
COMMENT ON COLUMN central_entrada.recuperacao.id IS 'Número do código.';
COMMENT ON COLUMN central_entrada.recuperacao.pessoa_id IS 'De quem é o código.';
COMMENT ON COLUMN central_entrada.recuperacao.codigo_hash IS 'Resumo bcrypt com sal (crypt e gen_salt do pgcrypto) do código sem o traço, em maiúsculas: o código tem 16 letras de 32 (80 bits; o NIST SP 800-63B-4, 4.2.1.1, pede 64 ou mais), e o resumo lento com sal impede descobri-lo a partir de uma cópia do banco (NIST SP 800-63B).';
COMMENT ON COLUMN central_entrada.recuperacao.criado_em IS 'Quando foi gerado.';
COMMENT ON COLUMN central_entrada.recuperacao.usado_em IS 'Quando foi usado (cada um vale uma vez).';
COMMENT ON COLUMN central_entrada.recuperacao.cancelado_em IS 'Quando saiu ("Gerar códigos novos", troca do dono ou reinício).';

CREATE TABLE IF NOT EXISTS central_entrada.registro (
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
ALTER TABLE central_entrada.registro ADD COLUMN IF NOT EXISTS email_hash text;
ALTER TABLE central_entrada.registro ADD COLUMN IF NOT EXISTS aparelho text;
COMMENT ON TABLE central_entrada.registro IS 'O registro da entrada (12 meses). Nunca o código, a lembrança, a sessão nem a chave.';
COMMENT ON COLUMN central_entrada.registro.id IS 'Número do registro.';
COMMENT ON COLUMN central_entrada.registro.quando IS 'Quando aconteceu.';
COMMENT ON COLUMN central_entrada.registro.evento IS 'entrada, erro, bloqueio, recuperacao, passkey_criada, passkey_removida, codigos_novos, aparelho_lembrado, aparelho_esquecido, copia, saida, saida_todos, convite, email_trocado, dono_definido, dono_trocado, reinicio ou pessoa_removida.';
COMMENT ON COLUMN central_entrada.registro.pessoa_id IS 'A pessoa, quando se sabe.';
COMMENT ON COLUMN central_entrada.registro.detalhes IS 'O que ajuda a entender (o motivo do erro, como entrou); nunca segredo.';
COMMENT ON COLUMN central_entrada.registro.ip IS 'IP do pedido (os limites por IP contam por aqui).';
COMMENT ON COLUMN central_entrada.registro.navegador IS 'Aparelho e navegador do pedido.';
COMMENT ON COLUMN central_entrada.registro.email_hash IS 'SHA-256 do e-mail do erro, quando se sabe (o limite por e-mail conta por aqui).';
COMMENT ON COLUMN central_entrada.registro.aparelho IS 'O aparelho lembrado do erro (l + o número da lembrança); vazio = aparelho desconhecido.';
CREATE INDEX IF NOT EXISTS registro_erros ON central_entrada.registro (quando) WHERE evento = 'erro';
CREATE INDEX IF NOT EXISTS registro_erros_ip ON central_entrada.registro (ip, quando) WHERE evento = 'erro';
CREATE INDEX IF NOT EXISTS registro_erros_email ON central_entrada.registro (email_hash, quando) WHERE evento = 'erro';
CREATE INDEX IF NOT EXISTS registro_erros_aparelho ON central_entrada.registro (aparelho, quando) WHERE evento = 'erro';

-- A cidade aproximada de Segurança › Aparelhos (fluxo, seção 7), sem mandar o IP para fora: a empresa carrega aqui,
-- se quiser, uma base de faixas de IP baixada (o LEIA-ME diz como). Vazia (o normal do kit), a cidade não aparece.
CREATE TABLE IF NOT EXISTS central_entrada.ip_cidades (
  inicio  inet PRIMARY KEY,   -- primeiro IP da faixa
  fim     inet NOT NULL,      -- último IP da faixa
  cidade  text NOT NULL       -- a cidade (a base é aproximada: a do provedor, não a da pessoa)
);
COMMENT ON TABLE central_entrada.ip_cidades IS 'Faixas de IP e a cidade aproximada (base baixada pela empresa; vazia = sem cidade). O IP nunca sai do banco.';
COMMENT ON COLUMN central_entrada.ip_cidades.inicio IS 'Primeiro IP da faixa (IPv4 ou IPv6).';
COMMENT ON COLUMN central_entrada.ip_cidades.fim IS 'Último IP da faixa.';
COMMENT ON COLUMN central_entrada.ip_cidades.cidade IS 'A cidade, como aparece em Segurança › Aparelhos ("Itajaí (aprox.)").';

-- ============================================================ 3) ajudantes

CREATE OR REPLACE FUNCTION central_entrada.sha(t text) RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT encode(digest(COALESCE(t, ''), 'sha256'), 'hex');
$$;
CREATE OR REPLACE FUNCTION central_entrada.sorteio(n int) RETURNS text LANGUAGE sql VOLATILE AS $$
  SELECT encode(gen_random_bytes(n), 'hex');   -- n bytes = 2n letras
$$;
CREATE OR REPLACE FUNCTION central_entrada.b64url(b bytea) RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT translate(rtrim(replace(encode(b, 'base64'), E'\n', ''), '='), '+/', '-_');
$$;
CREATE OR REPLACE FUNCTION central_entrada.de_b64url(t text) RETURNS bytea LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE WHEN COALESCE(t, '') ~ '^[A-Za-z0-9_-]+$'
    THEN decode(rpad(translate(t, '-_', '+/'), ((length(t) + 3) / 4) * 4, '='), 'base64') END;
$$;
CREATE OR REPLACE FUNCTION central_entrada.cfg(p text) RETURNS text LANGUAGE sql STABLE AS $$
  SELECT valor FROM central_entrada.config WHERE chave = p;
$$;
-- A cidade aproximada de um IP, pela tabela ip_cidades (a faixa de início mais próximo abaixo dele). Sem base, IP
-- privado ou fora do formato: nada.
CREATE OR REPLACE FUNCTION central_entrada.cidade_do_ip(p_ip text) RETURNS text LANGUAGE plpgsql STABLE AS $$
DECLARE v inet; c text;
BEGIN
  BEGIN v := btrim(COALESCE(p_ip, ''))::inet; EXCEPTION WHEN OTHERS THEN RETURN NULL; END;
  SELECT x.cidade INTO c FROM (SELECT cidade, fim FROM central_entrada.ip_cidades WHERE inicio <= v ORDER BY inicio DESC LIMIT 1) x
   WHERE x.fim >= v;
  RETURN c;
END $$;
-- A config da passkey está completa e coerente? O rp_id é um domínio, a origem é o https dele (ou de um subdomínio
-- dele). Faltou um dos dois, ou estão errados: a entrada recusa tudo (sem isso, a comparação com NULL passaria calada).
CREATE OR REPLACE FUNCTION central_entrada.config_ok() RETURNS boolean LANGUAGE sql STABLE AS $$
  SELECT COALESCE(r ~ '^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$'
     AND o ~ '^https://[a-z0-9.-]+(:[0-9]{1,5})?$'
     AND (h = r OR right(h, length(r) + 1) = '.' || r), false)
    FROM (SELECT central_entrada.cfg('rp_id') AS r, central_entrada.cfg('origem') AS o,
                 substring(central_entrada.cfg('origem') FROM '^https://([^:/]+)') AS h) c;
$$;
CREATE OR REPLACE FUNCTION central_entrada.mascarar(p_email text) RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT left(split_part(p_email, '@', 1), 1) || '•••@' || split_part(p_email, '@', 2);
$$;
CREATE OR REPLACE FUNCTION central_entrada.hora(t timestamptz) RETURNS text LANGUAGE sql STABLE AS $$
  SELECT replace(to_char(t AT TIME ZONE 'America/Sao_Paulo', 'HH24"h"MI'), 'h00', 'h');
$$;
CREATE OR REPLACE FUNCTION central_entrada.registrar(p_evento text, p_pessoa bigint, p_det jsonb, p_ip text, p_nav text) RETURNS void LANGUAGE sql AS $$
  INSERT INTO central_entrada.registro (evento, pessoa_id, detalhes, ip, navegador)
  VALUES (p_evento, p_pessoa, COALESCE(p_det, '{}'), left(COALESCE(p_ip, ''), 80), left(COALESCE(p_nav, ''), 120));
$$;
CREATE OR REPLACE FUNCTION central_entrada.r(p jsonb) RETURNS jsonb LANGUAGE sql IMMUTABLE AS $$
  SELECT jsonb_build_object('resposta', p);
$$;

-- Bloqueio (fluxo, seção 5; decisão do Jean de 15/12/2026): o erro de um nunca trava a entrada de outro. Nada vale
-- para todos. Três contadores, como a OWASP pede (o limite conta pela conta, e o aparelho conhecido tem o seu, o "device
-- cookie") e o NIST SP 800-63B-4 (3.2.2) deixa (o endereço de rede como sinal de risco):
--   aparelho lembrado (p_aparelho preenchido): só o contador dele; 5 erros em 15 minutos param esse aparelho 15 minutos.
--     Ele não para pelo e-mail nem pelo IP: quem erra de fora não trava o iPad do dono.
--   aparelho desconhecido, por e-mail: 10 erros no mesmo e-mail em 15 minutos param os aparelhos desconhecidos naquele
--     e-mail por 15 minutos (o e-mail que não tem conta conta igual: a resposta não diz se a conta existe).
--   aparelho desconhecido, por IP, com folga larga: 50 erros do mesmo IP em 15 minutos param esse IP 15 minutos (a rede
--     do celular põe muita gente atrás do mesmo IP).
-- A passkey certa não se adivinha: a entrada por ela nunca para por contador nenhum, e só o desafio gasto com a resposta
-- errada conta erro (decisão do Jean de 21/12/2026, saas-standards#111; central_entrada.passkey_entrar). Devolve até
-- quando, ou vazio.
DROP FUNCTION IF EXISTS central_entrada.resposta_bloqueio(text);
DROP FUNCTION IF EXISTS central_entrada.bloqueado_ate(text);
DROP FUNCTION IF EXISTS central_entrada.errou(text, bigint, text, text);
CREATE OR REPLACE FUNCTION central_entrada.bloqueado_ate(p_ip text, p_email_hash text, p_aparelho text) RETURNS timestamptz LANGUAGE sql STABLE AS $$
  SELECT max(ate) FROM (
    SELECT (SELECT quando FROM central_entrada.registro WHERE evento = 'erro' AND aparelho = p_aparelho
              AND quando > now() - interval '15 minutes' ORDER BY quando DESC OFFSET 4 LIMIT 1) + interval '15 minutes' AS ate
     WHERE p_aparelho IS NOT NULL
    UNION ALL
    SELECT (SELECT quando FROM central_entrada.registro WHERE evento = 'erro' AND email_hash = p_email_hash AND aparelho IS NULL
              AND quando > now() - interval '15 minutes' ORDER BY quando DESC OFFSET 9 LIMIT 1) + interval '15 minutes'
     WHERE p_aparelho IS NULL AND p_email_hash IS NOT NULL
    UNION ALL
    SELECT (SELECT quando FROM central_entrada.registro WHERE evento = 'erro' AND ip = left(COALESCE(p_ip, ''), 80) AND aparelho IS NULL
              AND quando > now() - interval '15 minutes' ORDER BY quando DESC OFFSET 49 LIMIT 1) + interval '15 minutes'
     WHERE p_aparelho IS NULL
  ) x WHERE ate > now();
$$;
CREATE OR REPLACE FUNCTION central_entrada.resposta_bloqueio(p_ip text, p_email_hash text, p_aparelho text) RETURNS jsonb LANGUAGE sql STABLE AS $$
  SELECT CASE WHEN b IS NOT NULL THEN central_entrada.r(jsonb_build_object('ok', false, 'bloqueado', true, 'ate', b,
    'ate_hora', central_entrada.hora(b))) END
    FROM (SELECT central_entrada.bloqueado_ate(p_ip, p_email_hash, p_aparelho) AS b) x;
$$;
CREATE OR REPLACE FUNCTION central_entrada.errou(p_motivo text, p_pessoa bigint, p_ip text, p_nav text, p_email_hash text, p_aparelho text)
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO central_entrada.registro (evento, pessoa_id, detalhes, ip, navegador, email_hash, aparelho)
  VALUES ('erro', p_pessoa, jsonb_build_object('motivo', p_motivo), left(COALESCE(p_ip, ''), 80), left(COALESCE(p_nav, ''), 120),
          p_email_hash, p_aparelho);
  IF central_entrada.bloqueado_ate(p_ip, p_email_hash, p_aparelho) IS NOT NULL THEN
    INSERT INTO central_entrada.registro (evento, pessoa_id, detalhes, ip, navegador, email_hash, aparelho)
    VALUES ('bloqueio', p_pessoa, jsonb_build_object('ate', central_entrada.bloqueado_ate(p_ip, p_email_hash, p_aparelho),
            'por', CASE WHEN p_aparelho IS NOT NULL THEN 'aparelho' ELSE 'email_ou_ip' END),
            left(COALESCE(p_ip, ''), 80), left(COALESCE(p_nav, ''), 120), p_email_hash, p_aparelho);
  END IF;
END $$;

-- O aparelho lembrado que fez o pedido (a lembrança do localStorage, atual ou a anterior na folga de rede), como
-- 'l' + o número; vazio = aparelho desconhecido. Com p_pessoa, só vale o aparelho daquela pessoa.
CREATE OR REPLACE FUNCTION central_entrada.aparelho_de(p_pessoa bigint, p_lembranca text) RETURNS text LANGUAGE sql STABLE AS $$
  SELECT 'l' || id FROM central_entrada.lembrancas
   WHERE COALESCE(p_lembranca, '') ~ '^[0-9a-f]{64}$'
     AND (atual_hash = central_entrada.sha(p_lembranca) OR (anterior_hash = central_entrada.sha(p_lembranca) AND anterior_ate > now()))
     AND desativado_em IS NULL AND vence_em > now() AND ultimo_uso_em > now() - interval '30 days'
     AND (p_pessoa IS NULL OR pessoa_id = p_pessoa)
   LIMIT 1;
$$;

-- A sessão pelo token: aberta, dentro das 8 horas e com uso nos últimos 30 minutos. Marca o uso.
CREATE OR REPLACE FUNCTION central_entrada.sessao(p_token text) RETURNS central_entrada.sessoes LANGUAGE plpgsql AS $$
DECLARE s central_entrada.sessoes;
BEGIN
  SELECT * INTO s FROM central_entrada.sessoes
   WHERE token_hash = central_entrada.sha(p_token) AND encerrada_em IS NULL AND expira_em > now()
     AND ultimo_uso_em > now() - interval '30 minutes';
  IF FOUND THEN UPDATE central_entrada.sessoes SET ultimo_uso_em = now() WHERE id = s.id; END IF;
  RETURN s;
END $$;

-- Abre uma sessão; restrita quando a pessoa ainda não tem passkey (na Central ela é obrigatória).
CREATE OR REPLACE FUNCTION central_entrada.abrir_sessao(p_pessoa bigint, p_como text, p_lembranca bigint, p_faceid boolean, p_ip text, p_nav text)
RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v_token text := central_entrada.sorteio(32); v_id bigint; v_restrita boolean;
BEGIN
  v_restrita := NOT p_faceid;
  INSERT INTO central_entrada.sessoes (pessoa_id, token_hash, como, restrita, lembranca_id, faceid_em, expira_em, ip, navegador)
  VALUES (p_pessoa, central_entrada.sha(v_token), p_como, v_restrita, p_lembranca, CASE WHEN p_faceid THEN now() END,
          now() + interval '8 hours', left(COALESCE(p_ip, ''), 80), left(COALESCE(p_nav, ''), 120))
  RETURNING id INTO v_id;
  UPDATE central_entrada.pessoas SET situacao = 'ativa', convite_ate = NULL WHERE id = p_pessoa AND situacao = 'convidada';
  PERFORM central_entrada.registrar('entrada', p_pessoa, jsonb_build_object('como', p_como, 'sessao', v_id), p_ip, p_nav);
  RETURN jsonb_build_object('sessao', v_token, 'sessao_id', v_id, 'restrita', v_restrita);
END $$;

-- Lembra o aparelho (depois de uma entrada completa). Devolve a lembrança em claro: só a página guarda.
CREATE OR REPLACE FUNCTION central_entrada.lembrar(p_pessoa bigint, p_sessao bigint, p_como text, p_ip text, p_nav text) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v text := central_entrada.sorteio(32); v_id bigint;
BEGIN
  INSERT INTO central_entrada.lembrancas (pessoa_id, atual_hash, atual_pendente, tipo_aparelho, nome, como, vence_em, ultimo_ip)
  VALUES (p_pessoa, central_entrada.sha(v), v, split_part(COALESCE(p_nav, ''), ' · ', 1), left(COALESCE(p_nav, ''), 80), p_como,
          now() + interval '90 days', left(COALESCE(p_ip, ''), 80))
  RETURNING id INTO v_id;
  UPDATE central_entrada.sessoes SET lembranca_id = v_id WHERE id = p_sessao;
  PERFORM central_entrada.registrar('aparelho_lembrado', p_pessoa, jsonb_build_object('aparelho', v_id), p_ip, p_nav);
  RETURN v;
END $$;

-- Encerra as sessões e esquece os aparelhos de uma pessoa (sair de todos, recuperação, troca do dono, reinício).
-- p_menos_sessao: a sessão que fica (na recuperação, a nova); vazio = todas.
CREATE OR REPLACE FUNCTION central_entrada.encerrar_tudo(p_pessoa bigint, p_motivo text, p_menos_sessao bigint) RETURNS int LANGUAGE plpgsql AS $$
DECLARE n int;
BEGIN
  UPDATE central_entrada.sessoes SET encerrada_em = now(), motivo_fim = p_motivo
   WHERE pessoa_id = p_pessoa AND encerrada_em IS NULL AND id IS DISTINCT FROM p_menos_sessao;
  UPDATE central_entrada.lembrancas SET desativado_em = now(), motivo_fim = p_motivo
   WHERE pessoa_id = p_pessoa AND desativado_em IS NULL;
  GET DIAGNOSTICS n = ROW_COUNT;
  UPDATE central_entrada.desafios SET usado_em = now() WHERE pessoa_id = p_pessoa AND usado_em IS NULL;
  RETURN n;
END $$;

-- O e-mail que o workflow manda: sempre para o endereço do banco.
CREATE OR REPLACE FUNCTION central_entrada.email(p_pessoa bigint, p_assunto text, p_texto text) RETURNS jsonb LANGUAGE sql STABLE AS $$
  SELECT jsonb_build_object('para', email, 'assunto', central_entrada.cfg('marca') || ': ' || p_assunto, 'texto', p_texto)
    FROM central_entrada.pessoas WHERE id = p_pessoa;
$$;
-- O e-mail para um endereço que o banco já tinha e vai deixar de ter (o aviso ao e-mail antigo numa troca). O workflow
-- manda o "email" e cada um dos "emails" da resposta.
CREATE OR REPLACE FUNCTION central_entrada.email_para(p_para text, p_assunto text, p_texto text) RETURNS jsonb LANGUAGE sql STABLE AS $$
  SELECT jsonb_build_object('para', p_para, 'assunto', central_entrada.cfg('marca') || ': ' || p_assunto, 'texto', p_texto);
$$;

-- Os 10 códigos de recuperação novos (cancela os antigos). Devolve os códigos em claro, só desta vez.
CREATE OR REPLACE FUNCTION central_entrada.gerar_codigos(p_pessoa bigint) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v_letras text := '23456789ABCDEFGHJKLMNPQRSTUVWXYZ'; v_lista jsonb := '[]'; v_cod text; b bytea; i int; j int;
BEGIN
  UPDATE central_entrada.recuperacao SET cancelado_em = now() WHERE pessoa_id = p_pessoa AND usado_em IS NULL AND cancelado_em IS NULL;
  FOR i IN 1..10 LOOP
    b := gen_random_bytes(16); v_cod := '';
    FOR j IN 0..15 LOOP v_cod := v_cod || substr(v_letras, (get_byte(b, j) % 32) + 1, 1); END LOOP;
    INSERT INTO central_entrada.recuperacao (pessoa_id, codigo_hash) VALUES (p_pessoa, crypt(v_cod, gen_salt('bf', 8)));
    v_lista := v_lista || to_jsonb(substr(v_cod, 1, 4) || '-' || substr(v_cod, 5, 4) || '-' || substr(v_cod, 9, 4) || '-' || substr(v_cod, 13, 4));
  END LOOP;
  RETURN v_lista;
END $$;

-- O Face ID foi confirmado nesta sessão há pouco (a ação perigosa pede). Na Central, remover chave e gerar códigos
-- novos pedem os últimos 5 minutos; o nível 3 da empresa pode chamar com 12 horas (fluxo, seção 4).
CREATE OR REPLACE FUNCTION central_entrada.faceid_recente(p_sessao bigint, p_prazo interval) RETURNS boolean LANGUAGE sql STABLE AS $$
  SELECT COALESCE((SELECT faceid_em > now() - p_prazo FROM central_entrada.sessoes WHERE id = p_sessao), false);
$$;

-- ============================================================ 4) as ações sem sessão

-- Abrir a Central num aparelho lembrado: confere e troca a lembrança e devolve o desafio do Face ID (na Central, a
-- lembrança sozinha não entra: só pula o e-mail e o código). d.lembranca = 64 letras do localStorage.
CREATE OR REPLACE FUNCTION central_entrada.retomar(d jsonb, p_ip text, p_nav text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE r jsonb; l central_entrada.lembrancas; v_lembr text; v_chal text := central_entrada.b64url(gen_random_bytes(32)); p central_entrada.pessoas;
BEGIN
  r := central_entrada.resposta_bloqueio(p_ip, NULL, central_entrada.aparelho_de(NULL, d->>'lembranca')); IF r IS NOT NULL THEN RETURN r; END IF;
  IF COALESCE(d->>'lembranca', '') !~ '^[0-9a-f]{64}$' THEN
    PERFORM central_entrada.errou('lembranca_errada', NULL, p_ip, p_nav, NULL, NULL);   -- conta no limite do IP (50 em 15 minutos)
    RETURN central_entrada.r('{"ok": false, "esquecer": true}');
  END IF;
  SELECT * INTO l FROM central_entrada.lembrancas WHERE atual_hash = central_entrada.sha(d->>'lembranca') AND desativado_em IS NULL FOR UPDATE;
  IF FOUND THEN
    v_lembr := central_entrada.sorteio(32);
    UPDATE central_entrada.lembrancas SET anterior_hash = atual_hash, anterior_ate = now() + interval '24 hours',
           atual_hash = central_entrada.sha(v_lembr), atual_pendente = v_lembr WHERE id = l.id;
  ELSE
    -- Folga de rede: a anterior vale enquanto a nova nunca foi usada, por 24 horas, do mesmo tipo de aparelho, e devolve
    -- a MESMA nova. Fora disso é cópia: esquece o aparelho e avisa.
    SELECT * INTO l FROM central_entrada.lembrancas WHERE anterior_hash = central_entrada.sha(d->>'lembranca') AND desativado_em IS NULL FOR UPDATE;
    IF NOT FOUND THEN
      PERFORM central_entrada.errou('lembranca_errada', NULL, p_ip, p_nav, NULL, NULL);   -- conta no limite do IP (50 em 15 minutos)
      RETURN central_entrada.r('{"ok": false, "esquecer": true}');
    END IF;
    IF l.atual_pendente IS NULL OR l.anterior_ate <= now() OR l.tipo_aparelho <> split_part(COALESCE(p_nav, ''), ' · ', 1) THEN
      UPDATE central_entrada.lembrancas SET desativado_em = now(), motivo_fim = 'copia' WHERE id = l.id;
      PERFORM central_entrada.registrar('copia', l.pessoa_id, jsonb_build_object('aparelho', l.id), p_ip, p_nav);
      RETURN central_entrada.r('{"ok": false, "esquecer": true}') || jsonb_build_object('email', central_entrada.email(l.pessoa_id,
        'aparelho esquecido por segurança',
        'Um aparelho tentou entrar com uma lembrança antiga (' || COALESCE(NULLIF(p_nav, ''), 'aparelho ?') || ', IP ' || COALESCE(NULLIF(p_ip, ''), '?')
        || '). O aparelho lembrado "' || l.nome || '" foi esquecido. Se não foi você, abra Segurança › Aparelhos e toque em "Sair de todos os aparelhos".'));
    END IF;
    v_lembr := l.atual_pendente;
  END IF;
  IF l.vence_em <= now() OR l.ultimo_uso_em <= now() - interval '30 days' THEN
    UPDATE central_entrada.lembrancas SET desativado_em = now(), motivo_fim = 'vencido' WHERE id = l.id;
    RETURN central_entrada.r('{"ok": false, "esquecer": true}');
  END IF;
  UPDATE central_entrada.lembrancas SET ultimo_uso_em = now(), ultimo_ip = left(COALESCE(p_ip, ''), 80) WHERE id = l.id;
  SELECT * INTO p FROM central_entrada.pessoas WHERE id = l.pessoa_id;
  IF p.situacao <> 'ativa' THEN RETURN central_entrada.r('{"ok": false, "esquecer": true}'); END IF;
  INSERT INTO central_entrada.desafios (para, pessoa_id, token_hash, expira_em, ip)
  VALUES ('passkey', p.id, central_entrada.sha(v_chal), now() + interval '5 minutes', left(COALESCE(p_ip, ''), 80));
  RETURN central_entrada.r(jsonb_build_object('ok', true, 'lembranca', v_lembr, 'nome', p.nome, 'desafio', v_chal,
    'rp_id', central_entrada.cfg('rp_id'),
    'chaves', (SELECT COALESCE(jsonb_agg(credencial), '[]') FROM central_entrada.passkeys WHERE pessoa_id = p.id AND removida_em IS NULL)));
END $$;

-- A página guardou a lembrança nova: a anterior deixa de valer.
CREATE OR REPLACE FUNCTION central_entrada.lembranca_usada(d jsonb) RETURNS jsonb LANGUAGE plpgsql AS $$
BEGIN
  UPDATE central_entrada.lembrancas SET atual_pendente = NULL, anterior_ate = LEAST(anterior_ate, now())
   WHERE atual_hash = central_entrada.sha(COALESCE(d->>'lembranca', '')) AND desativado_em IS NULL;
  RETURN central_entrada.r('{"ok": true}');
END $$;

-- O desafio da passkey sugerida pelo teclado (tela Entrar): sem pessoa; 5 minutos, uso único.
DROP FUNCTION IF EXISTS central_entrada.passkey_desafio(text);
CREATE OR REPLACE FUNCTION central_entrada.passkey_desafio(d jsonb, p_ip text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE r jsonb; v_chal text := central_entrada.b64url(gen_random_bytes(32));
BEGIN
  -- Sem o bloqueio aqui (saas-standards#111): a passkey nunca para pelo contador do aparelho nem pelo do IP; o teto
  -- abaixo segura os desafios, e só o desafio gasto com a resposta errada conta erro (passkey_entrar).
  -- Teto por IP: 60 desafios sem pessoa por hora (a tela Entrar pede um a cada abertura; mais que isso é robô).
  IF (SELECT count(*) FROM central_entrada.desafios WHERE para = 'passkey' AND pessoa_id IS NULL AND ip = left(COALESCE(p_ip, ''), 80)
        AND criado_em > now() - interval '1 hour') >= 60 THEN
    RETURN central_entrada.r(jsonb_build_object('ok', false, 'limite', true));
  END IF;
  INSERT INTO central_entrada.desafios (para, token_hash, expira_em, ip)
  VALUES ('passkey', central_entrada.sha(v_chal), now() + interval '5 minutes', left(COALESCE(p_ip, ''), 80));
  RETURN central_entrada.r(jsonb_build_object('ok', true, 'desafio', v_chal, 'rp_id', central_entrada.cfg('rp_id')));
END $$;

-- Os limites de envio do código (saas-standards#112): contam por e-mail E por quem pede, nunca só pelo e-mail. Antes,
-- alguém de fora gastava os envios do dia de um e-mail e travava o código da pessoa num aparelho novo. Agora:
--   por e-mail e por quem pede (o aparelho lembrado da pessoa, senão o IP): 1 por minuto, 3 por hora e 10 por dia;
--   por e-mail, de todos os aparelhos e IPs juntos: 30 por dia (só para a caixa de quem recebe não ser inundada; o
--     aparelho lembrado da pessoa não conta nem para neste teto);
--   por IP, somando os e-mails: 20 por hora (quem pede de um IP só não manda e-mail a muita gente).
-- Devolve a resposta de limite (com a hora de pedir de novo) ou vazio.
DROP FUNCTION IF EXISTS central_entrada.limite_envio(text, text, text, text);
CREATE OR REPLACE FUNCTION central_entrada.limite_envio(p_email text, p_eh text, p_aparelho text, p_ip text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v_ip text := left(COALESCE(p_ip, ''), 80); v_n1 int; v_n60 int; v_n24 int; v_ate timestamptz; v_total int; v_ipn int;
BEGIN
  SELECT count(*) FILTER (WHERE criado_em > now() - interval '1 minute'), count(*) FILTER (WHERE criado_em > now() - interval '1 hour'), count(*),
         CASE WHEN count(*) >= 10 THEN min(criado_em) + interval '1 day'
              WHEN count(*) FILTER (WHERE criado_em > now() - interval '1 hour') >= 3
                THEN (array_agg(criado_em ORDER BY criado_em DESC) FILTER (WHERE criado_em > now() - interval '1 hour'))[3] + interval '1 hour'
              ELSE max(criado_em) + interval '1 minute' END
    INTO v_n1, v_n60, v_n24, v_ate
    FROM central_entrada.desafios
   WHERE email_hash = p_eh AND para = 'codigo' AND criado_em > now() - interval '1 day'
     AND CASE WHEN p_aparelho IS NOT NULL THEN aparelho = p_aparelho ELSE aparelho IS NULL AND ip = v_ip END;
  IF NOT (v_n1 >= 1 OR v_n60 >= 3 OR v_n24 >= 10) AND p_aparelho IS NULL THEN
    SELECT count(*), min(criado_em) + interval '1 day' INTO v_total, v_ate FROM central_entrada.desafios
     WHERE email_hash = p_eh AND para = 'codigo' AND aparelho IS NULL AND criado_em > now() - interval '1 day';
    IF v_total < 30 THEN
      SELECT count(*), min(criado_em) + interval '1 hour' INTO v_ipn, v_ate FROM central_entrada.desafios
       WHERE ip = v_ip AND para = 'codigo' AND aparelho IS NULL AND criado_em > now() - interval '1 hour';
      IF v_ipn < 20 THEN RETURN NULL; END IF;
    END IF;
  ELSIF NOT (v_n1 >= 1 OR v_n60 >= 3 OR v_n24 >= 10) THEN
    RETURN NULL;
  END IF;
  RETURN central_entrada.r(jsonb_build_object('ok', false, 'limite', true, 'por_hora', v_n60 >= 3, 'ate', v_ate,
    'ate_hora', central_entrada.hora(v_ate), 'email_mascarado', central_entrada.mascarar(p_email)));
END $$;

-- "Continuar" na tela Entrar: sorteia o código (10 minutos, uso único, 5 erros) e devolve o token que só esta aba
-- recebe. E-mail desconhecido: a mesma resposta, com um desafio que não vale (não diz se a conta existe).
-- Os limites de envio: central_entrada.limite_envio (por e-mail e por quem pede).
CREATE OR REPLACE FUNCTION central_entrada.entrar_email(d jsonb, p_ip text, p_nav text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE r jsonb; v_email text := lower(btrim(COALESCE(d->>'email', ''))); v_eh text; p central_entrada.pessoas;
        v_token text := central_entrada.sorteio(32); v_cod text; v_ap text;
BEGIN
  IF v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' OR length(v_email) > 200 THEN
    RETURN central_entrada.r('{"ok": false, "email_invalido": true}');
  END IF;
  v_eh := central_entrada.sha(v_email);
  SELECT * INTO p FROM central_entrada.pessoas WHERE email = v_email
     AND (situacao = 'ativa' OR (situacao = 'convidada' AND convite_ate > now()));
  -- E-mail sem conta: sempre aparelho desconhecido (senão o limite diferente diria que a conta não existe).
  v_ap := CASE WHEN p.id IS NOT NULL THEN central_entrada.aparelho_de(p.id, d->>'lembranca') END;
  r := central_entrada.limite_envio(v_email, v_eh, v_ap, p_ip); IF r IS NOT NULL THEN RETURN r; END IF;
  r := central_entrada.resposta_bloqueio(p_ip, v_eh, v_ap); IF r IS NOT NULL THEN RETURN r; END IF;
  v_cod := lpad(((('x' || encode(gen_random_bytes(4), 'hex'))::bit(32)::bigint) % 1000000)::text, 6, '0');
  INSERT INTO central_entrada.desafios (para, pessoa_id, email_hash, token_hash, codigo_hash, expira_em, ip, aparelho)
  VALUES ('codigo', p.id, v_eh, central_entrada.sha(v_token), central_entrada.sha(v_cod), now() + interval '10 minutes', left(COALESCE(p_ip, ''), 80), v_ap);
  r := central_entrada.r(jsonb_build_object('ok', true, 'desafio', v_token, 'email_mascarado', central_entrada.mascarar(v_email),
    'reenviar_em', now() + interval '60 seconds'));
  IF p.id IS NOT NULL THEN
    r := r || jsonb_build_object('email', central_entrada.email(p.id, 'código de entrada ' || v_cod,
      'Seu código de entrada é ' || v_cod || '. Ele vale 10 minutos e só uma vez. Se não foi você que pediu, ignore este e-mail.'));
  END IF;
  RETURN r;
END $$;

-- Confere um desafio de código (o do e-mail ou o de recuperação): devolve a linha se o código está certo; senão,
-- a resposta de erro (errado, vencido ou bloqueado) em p_erro.
DROP FUNCTION IF EXISTS central_entrada.conferir_desafio(text, text, boolean, text, text);
CREATE OR REPLACE FUNCTION central_entrada.conferir_desafio(p_para text, p_token text, p_hash_certo boolean, p_lembranca text, p_ip text, p_nav text,
  OUT linha central_entrada.desafios, OUT erro jsonb) LANGUAGE plpgsql AS $$
DECLARE v_ap text;
BEGIN
  SELECT * INTO linha FROM central_entrada.desafios WHERE token_hash = central_entrada.sha(p_token) AND para = p_para FOR UPDATE;
  -- O limite conta pelo e-mail do desafio e pelo aparelho lembrado da pessoa (nunca para todos).
  -- Desafio sem pessoa (e-mail sem conta): sempre aparelho desconhecido, com os mesmos limites de qualquer e-mail.
  v_ap := CASE WHEN linha.pessoa_id IS NOT NULL THEN central_entrada.aparelho_de(linha.pessoa_id, p_lembranca) END;
  erro := central_entrada.resposta_bloqueio(p_ip, linha.email_hash, v_ap); IF erro IS NOT NULL THEN linha := NULL; RETURN; END IF;
  IF linha.id IS NULL OR linha.usado_em IS NOT NULL OR linha.expira_em <= now() OR linha.erros >= 5 THEN
    erro := central_entrada.r('{"ok": false, "vencido": true}'); linha := NULL; RETURN;
  END IF;
  IF NOT p_hash_certo OR linha.pessoa_id IS NULL THEN
    UPDATE central_entrada.desafios SET erros = erros + 1 WHERE id = linha.id;
    PERFORM central_entrada.errou(p_para || '_errado', linha.pessoa_id, p_ip, p_nav, linha.email_hash, v_ap);
    erro := COALESCE(central_entrada.resposta_bloqueio(p_ip, linha.email_hash, v_ap),
      central_entrada.r(jsonb_build_object('ok', false, 'errado', true, 'restam', 4 - linha.erros,
        'vencido', linha.erros + 1 >= 5)));
    linha := NULL; RETURN;
  END IF;
  UPDATE central_entrada.desafios SET usado_em = now() WHERE id = linha.id;
END $$;

-- "Entrar" na tela Código. Conta sem passkey: abre a sessão restrita (só ativa o Face ID, obrigatório). Conta com
-- passkey: o código sozinho não entra; devolve o desafio da tela Recuperar.
CREATE OR REPLACE FUNCTION central_entrada.entrar_codigo(d jsonb, p_ip text, p_nav text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE c record; v_token text := central_entrada.sorteio(32); s jsonb;
BEGIN
  SELECT * INTO c FROM central_entrada.conferir_desafio('codigo', d->>'desafio',
    EXISTS (SELECT 1 FROM central_entrada.desafios WHERE token_hash = central_entrada.sha(d->>'desafio')
              AND codigo_hash = central_entrada.sha(regexp_replace(COALESCE(d->>'codigo', ''), '\D', '', 'g'))), d->>'lembranca', p_ip, p_nav);
  IF c.erro IS NOT NULL THEN RETURN c.erro; END IF;
  IF EXISTS (SELECT 1 FROM central_entrada.passkeys WHERE pessoa_id = (c.linha).pessoa_id AND removida_em IS NULL) THEN
    INSERT INTO central_entrada.desafios (para, pessoa_id, email_hash, token_hash, expira_em, ip)
    VALUES ('recuperar', (c.linha).pessoa_id, (c.linha).email_hash, central_entrada.sha(v_token), now() + interval '10 minutes', left(COALESCE(p_ip, ''), 80));
    RETURN central_entrada.r(jsonb_build_object('ok', true, 'recuperar', true, 'desafio', v_token));
  END IF;
  s := central_entrada.abrir_sessao((c.linha).pessoa_id, 'codigo', NULL, false, p_ip, p_nav);
  RETURN central_entrada.r(jsonb_build_object('ok', true, 'sessao', s->>'sessao', 'ativar_faceid', true))
    || jsonb_build_object('email', central_entrada.email((c.linha).pessoa_id, 'entrada nova',
      'Entrada pelo código no e-mail em ' || COALESCE(NULLIF(p_nav, ''), 'aparelho ?') || ', IP ' || COALESCE(NULLIF(p_ip, ''), '?')
      || '. Se não foi você, avise o dono da Central.'));
END $$;

-- "Entrar" na tela Recuperar: um dos 10 códigos de recuperação. Certo: encerra as outras sessões, esquece os outros
-- aparelhos, gasta o código e abre a sessão restrita (ativar o Face ID de novo).
CREATE OR REPLACE FUNCTION central_entrada.recuperar(d jsonb, p_ip text, p_nav text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE c record; v_cod text := upper(regexp_replace(COALESCE(d->>'codigo', ''), '[^A-Za-z0-9]', '', 'g')); v_rec bigint; s jsonb;
BEGIN
  SELECT r.id INTO v_rec FROM central_entrada.recuperacao r JOIN central_entrada.desafios x ON x.pessoa_id = r.pessoa_id
   WHERE x.token_hash = central_entrada.sha(d->>'desafio') AND x.para = 'recuperar' AND x.pessoa_id IS NOT NULL
     AND x.usado_em IS NULL AND x.expira_em > now() AND x.erros < 5
     AND r.usado_em IS NULL AND r.cancelado_em IS NULL
     AND r.codigo_hash = crypt(v_cod, r.codigo_hash);   -- o bcrypt só roda nos códigos da pessoa de um desafio válido
  SELECT * INTO c FROM central_entrada.conferir_desafio('recuperar', d->>'desafio', v_rec IS NOT NULL, d->>'lembranca', p_ip, p_nav);
  IF c.erro IS NOT NULL THEN RETURN c.erro; END IF;
  UPDATE central_entrada.recuperacao SET usado_em = now() WHERE id = v_rec;
  s := central_entrada.abrir_sessao((c.linha).pessoa_id, 'recuperacao', NULL, false, p_ip, p_nav);
  PERFORM central_entrada.encerrar_tudo((c.linha).pessoa_id, 'recuperacao', (s->>'sessao_id')::bigint);
  PERFORM central_entrada.registrar('recuperacao', (c.linha).pessoa_id, '{}', p_ip, p_nav);
  RETURN central_entrada.r(jsonb_build_object('ok', true, 'sessao', s->>'sessao', 'ativar_faceid', true))
    || jsonb_build_object('email', central_entrada.email((c.linha).pessoa_id, 'acesso recuperado',
      'O acesso foi recuperado com um código de recuperação em ' || COALESCE(NULLIF(p_nav, ''), 'aparelho ?') || ', IP '
      || COALESCE(NULLIF(p_ip, ''), '?') || '. As outras sessões foram encerradas e os outros aparelhos foram esquecidos. '
      || 'Restam ' || (SELECT count(*) FROM central_entrada.recuperacao WHERE pessoa_id = (c.linha).pessoa_id AND usado_em IS NULL AND cancelado_em IS NULL)
      || ' códigos de recuperação.'));
END $$;

-- ============================================================ 5) a passkey (o n8n confere a assinatura com o crypto)

-- A chave pública da credencial, para o workflow conferir a assinatura (nada secreto).
CREATE OR REPLACE FUNCTION central_entrada.passkey_chave(p_credencial text) RETURNS jsonb LANGUAGE sql STABLE AS $$
  SELECT COALESCE((SELECT jsonb_build_object('chave', chave_publica, 'algoritmo', algoritmo)
                     FROM central_entrada.passkeys WHERE credencial = p_credencial AND removida_em IS NULL), '{}');
$$;

-- Entrar (ou confirmar o Face ID de novo, com sessão) com a passkey. O workflow já conferiu a assinatura sobre
-- authenticatorData + SHA-256(clientDataJSON) e manda p_assinatura_ok; aqui vai o resto, na ordem da OWASP: o desafio
-- (uso único, 5 minutos), o type, o challenge e a origem do clientDataJSON, o rpIdHash, as marcas UP e UV, o dono da
-- credencial (userHandle) e o contador (0 e 0 vale: a passkey sincronizada manda sempre 0).
-- d: {credencial, cliente (clientDataJSON em base64url), autenticador (authenticatorData em base64url), usuario
--     (userHandle em base64url, pode faltar), lembranca (do aparelho, pode faltar)}.
CREATE OR REPLACE FUNCTION central_entrada.passkey_entrar(d jsonb, p_assinatura_ok boolean, p_sessao text, p_ip text, p_nav text)
RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE r jsonb; cd jsonb; ad bytea; k central_entrada.passkeys; x central_entrada.desafios; p central_entrada.pessoas;
        v_flags int; v_cont bigint; s central_entrada.sessoes; v_lid bigint; v_lembr text; nova jsonb; v_nova boolean := false; v_ap text;
BEGIN
  BEGIN
    cd := convert_from(central_entrada.de_b64url(d->>'cliente'), 'UTF8')::jsonb;
    ad := central_entrada.de_b64url(d->>'autenticador');
  EXCEPTION WHEN OTHERS THEN cd := NULL;
  END;
  IF NOT central_entrada.config_ok() THEN RETURN central_entrada.r('{"ok": false, "falha": true}'); END IF;
  SELECT * INTO k FROM central_entrada.passkeys WHERE credencial = d->>'credencial' AND removida_em IS NULL FOR UPDATE;
  -- O bloqueio nunca para a passkey (decisão do Jean de 21/12/2026, saas-standards#111): ela resiste a phishing e não se
  -- adivinha, então nem o contador do aparelho nem o do IP recusam a passkey certa. E só conta erro o pedido que gastou
  -- um desafio válido (de uso único, 5 minutos, com o teto de 60 por hora por IP do passkey_desafio): o POST com uma
  -- credencial qualquer, sem desafio, é recusado sem contar, e ninguém enche os contadores de graça.
  v_ap := central_entrada.aparelho_de(k.pessoa_id, d->>'lembranca');
  IF cd IS NOT NULL THEN
    SELECT * INTO x FROM central_entrada.desafios
     WHERE token_hash = central_entrada.sha(cd->>'challenge') AND para IN ('passkey', 'reconfirmar') FOR UPDATE;
  END IF;
  IF x.id IS NULL OR x.usado_em IS NOT NULL OR x.expira_em <= now() THEN
    RETURN central_entrada.r('{"ok": false, "faceid": true}');
  END IF;
  UPDATE central_entrada.desafios SET usado_em = now() WHERE id = x.id;   -- gasto agora, com a resposta certa ou errada
  IF ad IS NULL OR length(ad) < 37 OR k.id IS NULL THEN
    PERFORM central_entrada.errou('passkey_invalida', k.pessoa_id, p_ip, p_nav, NULL, v_ap);
    RETURN central_entrada.r('{"ok": false, "faceid": true}');
  END IF;
  v_flags := get_byte(ad, 32);
  v_cont := (get_byte(ad, 33)::bigint << 24) | (get_byte(ad, 34) << 16) | (get_byte(ad, 35) << 8) | get_byte(ad, 36);
  SELECT * INTO p FROM central_entrada.pessoas WHERE id = k.pessoa_id;
  IF NOT COALESCE(p_assinatura_ok, false)
     OR cd->>'type' IS DISTINCT FROM 'webauthn.get' OR cd->>'origin' IS DISTINCT FROM central_entrada.cfg('origem')
     OR substring(ad FROM 1 FOR 32) IS DISTINCT FROM digest(central_entrada.cfg('rp_id'), 'sha256')
     OR (v_flags & 1) = 0 OR (v_flags & 4) = 0
     OR (x.pessoa_id IS NOT NULL AND x.pessoa_id <> k.pessoa_id)
     OR (COALESCE(d->>'usuario', '') <> '' AND d->>'usuario' <> p.user_handle)
     OR ((k.contador > 0 OR v_cont > 0) AND v_cont <= k.contador)
     OR p.situacao <> 'ativa' THEN
    PERFORM central_entrada.errou('passkey_recusada', k.pessoa_id, p_ip, p_nav, NULL, v_ap);
    RETURN central_entrada.r('{"ok": false, "faceid": true}');
  END IF;
  UPDATE central_entrada.passkeys SET contador = v_cont, ultimo_uso_em = now() WHERE id = k.id;

  -- Confirmar o Face ID de novo (ação perigosa), dentro de uma sessão da mesma pessoa.
  IF x.para = 'reconfirmar' THEN
    s := central_entrada.sessao(p_sessao);
    IF s.id IS NULL OR s.id <> x.sessao_id OR s.pessoa_id <> k.pessoa_id THEN RETURN central_entrada.r('{"ok": false, "sair": true}'); END IF;
    UPDATE central_entrada.sessoes SET faceid_em = now() WHERE id = s.id;
    RETURN central_entrada.r('{"ok": true}');
  END IF;

  -- Entrar: o aparelho já lembrado desta pessoa fica; senão, lembra agora.
  SELECT id INTO v_lid FROM central_entrada.lembrancas
   WHERE atual_hash = central_entrada.sha(COALESCE(d->>'lembranca', '')) AND pessoa_id = k.pessoa_id AND desativado_em IS NULL;
  nova := central_entrada.abrir_sessao(k.pessoa_id, CASE WHEN v_lid IS NULL THEN 'passkey' ELSE 'lembrado' END, v_lid, true, p_ip, p_nav);
  IF v_lid IS NULL THEN
    v_lembr := central_entrada.lembrar(k.pessoa_id, (nova->>'sessao_id')::bigint, 'passkey', p_ip, p_nav); v_nova := true;
  ELSE
    UPDATE central_entrada.lembrancas SET como = 'lembrado' WHERE id = v_lid;
  END IF;
  RETURN central_entrada.r(jsonb_build_object('ok', true, 'sessao', nova->>'sessao', 'lembranca', v_lembr))
    || CASE WHEN v_nova THEN jsonb_build_object('email', central_entrada.email(k.pessoa_id, 'entrada nova',
      'Entrada com a chave de acesso num aparelho novo: ' || COALESCE(NULLIF(p_nav, ''), 'aparelho ?') || ', IP ' || COALESCE(NULLIF(p_ip, ''), '?')
      || '. Se não foi você, abra Segurança › Aparelhos e toque em "Sair de todos os aparelhos".')) ELSE '{}' END;
END $$;

-- ============================================================ 6) as ações com sessão

-- As opções para criar a passkey (tela Ativar o Face ID): só até 5 minutos depois de uma entrada completa.
CREATE OR REPLACE FUNCTION central_entrada.passkey_opcoes(s central_entrada.sessoes, p_ip text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v_chal text := central_entrada.b64url(gen_random_bytes(32)); p central_entrada.pessoas;
BEGIN
  IF s.criada_em <= now() - interval '5 minutes' THEN RETURN central_entrada.r('{"ok": false, "prazo": true}'); END IF;
  SELECT * INTO p FROM central_entrada.pessoas WHERE id = s.pessoa_id;
  INSERT INTO central_entrada.desafios (para, pessoa_id, sessao_id, token_hash, expira_em, ip)
  VALUES ('criar', p.id, s.id, central_entrada.sha(v_chal), LEAST(now() + interval '5 minutes', s.criada_em + interval '5 minutes'), left(COALESCE(p_ip, ''), 80));
  RETURN central_entrada.r(jsonb_build_object('ok', true, 'desafio', v_chal, 'rp_id', central_entrada.cfg('rp_id'),
    'rp_nome', central_entrada.cfg('marca'), 'usuario', p.user_handle, 'email', p.email,
    'excluir', (SELECT COALESCE(jsonb_agg(credencial), '[]') FROM central_entrada.passkeys WHERE pessoa_id = p.id AND removida_em IS NULL)));
END $$;

-- Grava a passkey nova (attestation "none": o servidor confia na chave que a página manda; por isso só logo depois de
-- uma entrada completa, com desafio de uso único, o type, a origem, o rpIdHash, UP e UV conferidos, o id da credencial
-- igual ao do authenticatorData, a chave pública igual à do authenticatorData (o workflow converte a chave COSE de lá e
-- compara com a que a página mandou; só ele manda chave_ok) e o e-mail "Chave de acesso nova" sempre). A primeira chave tira a sessão do modo
-- restrito, lembra o aparelho e, se a pessoa não tem códigos de recuperação, devolve os 10 (só desta vez).
-- d: {credencial, chave (SPKI em base64url), algoritmo, cliente, autenticador, chave_ok (do workflow, nunca da página)}.
CREATE OR REPLACE FUNCTION central_entrada.passkey_criar(s central_entrada.sessoes, d jsonb, p_ip text, p_nav text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE cd jsonb; ad bytea; x central_entrada.desafios; v_flags int; v_len int; v_cred bytea; v_lembr text; v_codigos jsonb;
BEGIN
  BEGIN
    cd := convert_from(central_entrada.de_b64url(d->>'cliente'), 'UTF8')::jsonb;
    ad := central_entrada.de_b64url(d->>'autenticador');
    v_cred := central_entrada.de_b64url(d->>'credencial');
  EXCEPTION WHEN OTHERS THEN cd := NULL;
  END;
  IF cd IS NULL OR ad IS NULL OR v_cred IS NULL OR length(ad) < 55 THEN RETURN central_entrada.r('{"ok": false, "cancelado": true}'); END IF;
  SELECT * INTO x FROM central_entrada.desafios WHERE token_hash = central_entrada.sha(cd->>'challenge') AND para = 'criar' FOR UPDATE;
  IF x.id IS NULL OR x.sessao_id <> s.id OR x.usado_em IS NOT NULL OR x.expira_em <= now() OR s.criada_em <= now() - interval '5 minutes' THEN
    RETURN central_entrada.r('{"ok": false, "prazo": true}');
  END IF;
  UPDATE central_entrada.desafios SET usado_em = now() WHERE id = x.id;
  v_flags := get_byte(ad, 32);
  v_len := (get_byte(ad, 53) << 8) | get_byte(ad, 54);
  IF cd->>'type' IS DISTINCT FROM 'webauthn.create' OR cd->>'origin' IS DISTINCT FROM central_entrada.cfg('origem')
     OR substring(ad FROM 1 FOR 32) IS DISTINCT FROM digest(central_entrada.cfg('rp_id'), 'sha256')
     OR (v_flags & 1) = 0 OR (v_flags & 4) = 0 OR (v_flags & 64) = 0
     OR COALESCE(d->>'chave_ok', '') <> 'true'
     OR length(ad) < 55 + v_len OR substring(ad FROM 56 FOR v_len) <> v_cred
     OR COALESCE(d->>'algoritmo', '') NOT IN ('-7', '-8', '-257')
     OR COALESCE(d->>'chave', '') !~ '^[A-Za-z0-9_-]+$' OR length(d->>'chave') NOT BETWEEN 40 AND 1200
     OR EXISTS (SELECT 1 FROM central_entrada.passkeys WHERE credencial = d->>'credencial') THEN
    PERFORM central_entrada.errou('passkey_criar_recusada', s.pessoa_id, p_ip, p_nav, NULL, CASE WHEN s.lembranca_id IS NOT NULL THEN 'l' || s.lembranca_id END);
    RETURN central_entrada.r('{"ok": false, "cancelado": true}');
  END IF;
  INSERT INTO central_entrada.passkeys (pessoa_id, credencial, chave_publica, algoritmo, contador, aparelho, ultimo_uso_em)
  VALUES (s.pessoa_id, d->>'credencial', d->>'chave', (d->>'algoritmo')::int,
          (get_byte(ad, 33)::bigint << 24) | (get_byte(ad, 34) << 16) | (get_byte(ad, 35) << 8) | get_byte(ad, 36),
          left(COALESCE(p_nav, ''), 80), now());
  UPDATE central_entrada.sessoes SET restrita = false, faceid_em = now() WHERE id = s.id;
  IF s.lembranca_id IS NULL THEN v_lembr := central_entrada.lembrar(s.pessoa_id, s.id, s.como, p_ip, p_nav); END IF;
  -- Sem códigos, ou depois de entrar por um código de recuperação: 10 novos (o NIST, 4.2.1.1: o código usado sai e
  -- outro é dado no lugar; aqui a lista inteira é trocada, para a pessoa guardar uma lista só).
  IF (s.como = 'recuperacao' AND s.restrita) OR NOT EXISTS (SELECT 1 FROM central_entrada.recuperacao WHERE pessoa_id = s.pessoa_id AND usado_em IS NULL AND cancelado_em IS NULL) THEN
    v_codigos := central_entrada.gerar_codigos(s.pessoa_id);
  END IF;
  PERFORM central_entrada.registrar('passkey_criada', s.pessoa_id, jsonb_build_object('sessao', s.id), p_ip, p_nav);
  -- Depois de uma recuperação, a página oferece tirar na hora as chaves antigas (a do aparelho perdido; #112).
  RETURN central_entrada.r(jsonb_build_object('ok', true, 'lembranca', v_lembr, 'codigos', v_codigos,
      'chaves_antigas', CASE WHEN s.como = 'recuperacao' THEN central_entrada.chaves_antigas(s) END))
    || jsonb_build_object('email', central_entrada.email(s.pessoa_id, 'chave de acesso nova',
      'Uma chave de acesso nova foi criada em ' || COALESCE(NULLIF(p_nav, ''), 'aparelho ?') || ', IP ' || COALESCE(NULLIF(p_ip, ''), '?')
      || '. Se não foi você, abra Segurança › Chaves de acesso e remova a chave.'));
END $$;

-- As chaves de acesso de antes desta sessão (a do aparelho perdido está entre elas), para a tela "Tirar as chaves
-- antigas" logo depois de uma recuperação (saas-standards#112). Só o aparelho e as datas, nunca a chave.
CREATE OR REPLACE FUNCTION central_entrada.chaves_antigas(s central_entrada.sessoes) RETURNS jsonb LANGUAGE sql STABLE AS $$
  SELECT COALESCE(jsonb_agg(jsonb_build_object('id', id, 'aparelho', aparelho, 'criada_em', criada_em, 'ultimo_uso_em', ultimo_uso_em)
           ORDER BY criada_em), '[]')
    FROM central_entrada.passkeys WHERE pessoa_id = s.pessoa_id AND removida_em IS NULL AND criada_em < s.criada_em;
$$;

-- Segurança › Aparelhos e Segurança › Chaves de acesso (sem lembrança, sessão nem chave; nem o IP: só a cidade
-- aproximada, da tabela ip_cidades, quando a empresa a carregou).
CREATE OR REPLACE FUNCTION central_entrada.seguranca(s central_entrada.sessoes) RETURNS jsonb LANGUAGE sql STABLE AS $$
  SELECT central_entrada.r(jsonb_build_object('ok', true,
    'aparelhos', (SELECT COALESCE(jsonb_agg(jsonb_build_object('id', id, 'nome', nome, 'como', como, 'ultimo_uso_em', ultimo_uso_em,
                    'cidade', central_entrada.cidade_do_ip(ultimo_ip), 'este', id = s.lembranca_id) ORDER BY id = s.lembranca_id DESC, ultimo_uso_em DESC), '[]')
                    FROM central_entrada.lembrancas WHERE pessoa_id = s.pessoa_id AND desativado_em IS NULL
                     AND vence_em > now() AND ultimo_uso_em > now() - interval '30 days'),
    'chaves', (SELECT COALESCE(jsonb_agg(jsonb_build_object('id', id, 'aparelho', aparelho, 'criada_em', criada_em,
                    'ultimo_uso_em', ultimo_uso_em) ORDER BY criada_em DESC), '[]')
                 FROM central_entrada.passkeys WHERE pessoa_id = s.pessoa_id AND removida_em IS NULL)));
$$;

-- O desafio para confirmar o Face ID de novo (Remover uma chave, Gerar códigos novos).
CREATE OR REPLACE FUNCTION central_entrada.reconfirmar_desafio(s central_entrada.sessoes, p_ip text) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v_chal text := central_entrada.b64url(gen_random_bytes(32));
BEGIN
  INSERT INTO central_entrada.desafios (para, pessoa_id, sessao_id, token_hash, expira_em, ip)
  VALUES ('reconfirmar', s.pessoa_id, s.id, central_entrada.sha(v_chal), now() + interval '5 minutes', left(COALESCE(p_ip, ''), 80));
  RETURN central_entrada.r(jsonb_build_object('ok', true, 'desafio', v_chal, 'rp_id', central_entrada.cfg('rp_id'),
    'chaves', (SELECT COALESCE(jsonb_agg(credencial), '[]') FROM central_entrada.passkeys WHERE pessoa_id = s.pessoa_id AND removida_em IS NULL)));
END $$;

-- ============================================================ 7) o pedido (a única entrada do workflow, fora a passkey)

-- p_acao: uma da lista fixa abaixo; qualquer outra é recusada. Devolve {resposta, email?}: o workflow responde a
-- página com a resposta e manda o e-mail só para o "para" que veio daqui.
CREATE OR REPLACE FUNCTION central_entrada.pedido(p_acao text, p_sessao text, p_dados jsonb, p_ip text, p_nav text)
RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE d jsonb := COALESCE(p_dados, '{}'); s central_entrada.sessoes; p central_entrada.pessoas; v_id bigint; v_email text; n int; v_antigo text;
        v_sit text;
BEGIN
  -- Sem o rp_id e a origem certos na config, nada entra (a página mostra "Tente de novo").
  IF NOT central_entrada.config_ok() THEN RETURN central_entrada.r('{"ok": false, "falha": true}'); END IF;
  -- ---------- sem sessão
  IF p_acao = 'retomar' THEN RETURN central_entrada.retomar(d, p_ip, p_nav);
  ELSIF p_acao = 'lembranca_usada' THEN RETURN central_entrada.lembranca_usada(d);
  ELSIF p_acao = 'passkey_desafio' THEN RETURN central_entrada.passkey_desafio(d, p_ip);
  ELSIF p_acao = 'entrar_email' THEN RETURN central_entrada.entrar_email(d, p_ip, p_nav);
  ELSIF p_acao = 'entrar_codigo' THEN RETURN central_entrada.entrar_codigo(d, p_ip, p_nav);
  ELSIF p_acao = 'recuperar' THEN RETURN central_entrada.recuperar(d, p_ip, p_nav);
  ELSIF p_acao NOT IN ('eu', 'passkey_opcoes', 'passkey_criar', 'seguranca', 'reconfirmar_desafio', 'aparelho_esquecer', 'sair',
                       'sair_todos', 'passkey_remover', 'codigos_novos', 'pessoas', 'convidar', 'pessoa_trocar_email',
                       'pessoa_remover', 'chaves_antigas_remover') THEN
    RETURN central_entrada.r('{"ok": false, "acao_invalida": true}');
  END IF;

  -- ---------- com sessão
  s := central_entrada.sessao(p_sessao);
  IF s.id IS NULL THEN RETURN central_entrada.r('{"ok": false, "sair": true}'); END IF;
  SELECT * INTO p FROM central_entrada.pessoas WHERE id = s.pessoa_id;

  IF p_acao = 'passkey_opcoes' THEN RETURN central_entrada.passkey_opcoes(s, p_ip);
  ELSIF p_acao = 'passkey_criar' THEN RETURN central_entrada.passkey_criar(s, d, p_ip, p_nav);
  ELSIF p_acao = 'sair' THEN
    UPDATE central_entrada.sessoes SET encerrada_em = now(), motivo_fim = 'sair' WHERE id = s.id;
    UPDATE central_entrada.lembrancas SET desativado_em = now(), motivo_fim = 'sair' WHERE id = s.lembranca_id AND desativado_em IS NULL;
    PERFORM central_entrada.registrar('saida', s.pessoa_id, '{}', p_ip, p_nav);
    RETURN central_entrada.r('{"ok": true, "sair": true, "esquecer": true}');
  END IF;

  -- Sessão restrita (sem passkey ainda): na Central, a chave é obrigatória para continuar.
  IF s.restrita THEN RETURN central_entrada.r('{"ok": false, "ativar_faceid": true}'); END IF;

  IF p_acao = 'eu' THEN
    RETURN central_entrada.r(jsonb_build_object('ok', true, 'nome', p.nome, 'email', p.email, 'papel', p.papel));
  ELSIF p_acao = 'seguranca' THEN RETURN central_entrada.seguranca(s);
  ELSIF p_acao = 'reconfirmar_desafio' THEN RETURN central_entrada.reconfirmar_desafio(s, p_ip);
  ELSIF p_acao = 'aparelho_esquecer' THEN
    v_id := CASE WHEN COALESCE(d->>'id', '') ~ '^\d{1,18}$' THEN (d->>'id')::bigint END;
    UPDATE central_entrada.lembrancas SET desativado_em = now(), motivo_fim = 'esquecido'
     WHERE id = v_id AND pessoa_id = s.pessoa_id AND desativado_em IS NULL;
    UPDATE central_entrada.sessoes SET encerrada_em = now(), motivo_fim = 'esquecido'
     WHERE lembranca_id = v_id AND pessoa_id = s.pessoa_id AND encerrada_em IS NULL;
    PERFORM central_entrada.registrar('aparelho_esquecido', s.pessoa_id, jsonb_build_object('aparelho', v_id), p_ip, p_nav);
    RETURN central_entrada.r(jsonb_build_object('ok', true, 'sair', v_id = s.lembranca_id));
  ELSIF p_acao = 'sair_todos' THEN
    n := central_entrada.encerrar_tudo(s.pessoa_id, 'sair_todos', NULL);
    PERFORM central_entrada.registrar('saida_todos', s.pessoa_id, jsonb_build_object('aparelhos', n), p_ip, p_nav);
    RETURN central_entrada.r('{"ok": true, "sair": true, "esquecer": true}')
      || jsonb_build_object('email', central_entrada.email(s.pessoa_id, 'saída de todos os aparelhos',
        '"Sair de todos os aparelhos" foi usado em ' || COALESCE(NULLIF(p_nav, ''), 'aparelho ?') || '. As chaves de acesso continuam valendo.'));
  ELSIF p_acao = 'passkey_remover' THEN
    IF NOT central_entrada.faceid_recente(s.id, interval '5 minutes') THEN RETURN central_entrada.r('{"ok": false, "pedir_faceid": true}'); END IF;
    -- Trava a pessoa: dois "Remover" ao mesmo tempo esperam um pelo outro, e o segundo já conta sem a chave do
    -- primeiro (sem isso, os dois contavam 2 chaves e a conta ficava sem nenhuma).
    PERFORM 1 FROM central_entrada.pessoas WHERE id = s.pessoa_id FOR UPDATE;
    IF (SELECT count(*) FROM central_entrada.passkeys WHERE pessoa_id = s.pessoa_id AND removida_em IS NULL) <= 1 THEN
      RETURN central_entrada.r('{"ok": false, "ultima": true}');
    END IF;
    UPDATE central_entrada.passkeys SET removida_em = now()
     WHERE id = CASE WHEN COALESCE(d->>'id', '') ~ '^\d{1,18}$' THEN (d->>'id')::bigint END AND pessoa_id = s.pessoa_id AND removida_em IS NULL;
    GET DIAGNOSTICS n = ROW_COUNT;
    IF n = 0 THEN RETURN central_entrada.r('{"ok": false}'); END IF;
    PERFORM central_entrada.registrar('passkey_removida', s.pessoa_id, jsonb_build_object('chave', d->>'id'), p_ip, p_nav);
    RETURN central_entrada.r('{"ok": true}') || jsonb_build_object('email', central_entrada.email(s.pessoa_id, 'chave de acesso removida',
      'Uma chave de acesso foi removida em ' || COALESCE(NULLIF(p_nav, ''), 'aparelho ?') || '.'));
  ELSIF p_acao = 'codigos_novos' THEN
    IF NOT central_entrada.faceid_recente(s.id, interval '5 minutes') THEN RETURN central_entrada.r('{"ok": false, "pedir_faceid": true}'); END IF;
    PERFORM central_entrada.registrar('codigos_novos', s.pessoa_id, '{}', p_ip, p_nav);
    RETURN central_entrada.r(jsonb_build_object('ok', true, 'codigos', central_entrada.gerar_codigos(s.pessoa_id)))
      || jsonb_build_object('email', central_entrada.email(s.pessoa_id, 'códigos de recuperação novos',
        'Os códigos de recuperação foram trocados em ' || COALESCE(NULLIF(p_nav, ''), 'aparelho ?') || '. Os antigos não valem mais.'));
  ELSIF p_acao = 'pessoas' THEN
    RETURN central_entrada.r(jsonb_build_object('ok', true, 'dono', p.papel = 'dono',
      'pessoas', (SELECT COALESCE(jsonb_agg(jsonb_build_object('id', id::text, 'email', email, 'papel', papel, 'situacao', situacao, 'convite_ate', convite_ate)
                   ORDER BY papel = 'dono' DESC, criada_em), '[]')
                   FROM central_entrada.pessoas WHERE situacao = 'ativa' OR (situacao = 'convidada' AND convite_ate > now()))));
  ELSIF p_acao = 'convidar' THEN
    IF p.papel <> 'dono' THEN RETURN central_entrada.r('{"ok": false, "so_dono": true}'); END IF;
    v_email := lower(btrim(COALESCE(d->>'email', '')));
    IF v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' OR length(v_email) > 200 THEN RETURN central_entrada.r('{"ok": false, "email_invalido": true}'); END IF;
    IF EXISTS (SELECT 1 FROM central_entrada.pessoas WHERE email = v_email AND situacao = 'ativa') THEN
      RETURN central_entrada.r('{"ok": false, "ja_entra": true}');
    END IF;
    INSERT INTO central_entrada.pessoas (email, papel, situacao, convite_ate, convidado_por)
    VALUES (v_email, 'administrador', 'convidada', now() + interval '7 days', p.id)
    ON CONFLICT (email) WHERE situacao <> 'removida' DO UPDATE SET papel = 'administrador', situacao = 'convidada', convite_ate = now() + interval '7 days', convidado_por = p.id
    RETURNING id INTO v_id;
    PERFORM central_entrada.registrar('convite', s.pessoa_id, jsonb_build_object('convidado', v_id), p_ip, p_nav);
    RETURN central_entrada.r('{"ok": true}') || jsonb_build_object('email', central_entrada.email(v_id, 'convite para a Central',
      'Você foi convidado para a ' || central_entrada.cfg('marca') || '. Abra ' || central_entrada.cfg('origem')
      || ', digite este e-mail e toque em "Continuar". O convite vale até ' || to_char(now() AT TIME ZONE 'America/Sao_Paulo' + interval '7 days', 'DD/MM') || '.'));
  ELSIF p_acao = 'chaves_antigas_remover' THEN
    -- "Tirar as chaves antigas", logo depois de uma recuperação (saas-standards#112): só na sessão aberta pela
    -- recuperação, até 30 minutos depois, com a chave nova já criada nela (o Face ID de agora). Tira todas as chaves
    -- de antes desta sessão; a nova fica.
    IF s.como <> 'recuperacao' OR s.criada_em <= now() - interval '30 minutes' THEN RETURN central_entrada.r('{"ok": false, "prazo": true}'); END IF;
    -- A trava vem ANTES da conferência da chave nova: um "Remover" da chave nova, em outra conexão, pode já ter a trava
    -- e tirá-la; conferindo antes de travar, a antiga sairia também e a conta ficaria sem nenhuma chave.
    PERFORM 1 FROM central_entrada.pessoas WHERE id = s.pessoa_id FOR UPDATE;   -- a mesma trava do "Remover"
    IF NOT central_entrada.faceid_recente(s.id, interval '30 minutes')
       OR NOT EXISTS (SELECT 1 FROM central_entrada.passkeys WHERE pessoa_id = s.pessoa_id AND removida_em IS NULL AND criada_em >= s.criada_em) THEN
      RETURN central_entrada.r('{"ok": false, "pedir_faceid": true}');
    END IF;
    UPDATE central_entrada.passkeys SET removida_em = now() WHERE pessoa_id = s.pessoa_id AND removida_em IS NULL AND criada_em < s.criada_em;
    GET DIAGNOSTICS n = ROW_COUNT;
    PERFORM central_entrada.registrar('passkey_removida', s.pessoa_id, jsonb_build_object('antigas', n), p_ip, p_nav);
    RETURN central_entrada.r(jsonb_build_object('ok', true, 'removidas', n)) || CASE WHEN n > 0 THEN jsonb_build_object('email',
      central_entrada.email(s.pessoa_id, 'chaves de acesso antigas removidas',
      'Depois da recuperação do acesso, ' || n || CASE WHEN n = 1 THEN ' chave de acesso antiga foi removida' ELSE ' chaves de acesso antigas foram removidas' END
      || ' em ' || COALESCE(NULLIF(p_nav, ''), 'aparelho ?') || '. Vale só a chave nova.')) ELSE '{}' END;
  ELSIF p_acao = 'pessoa_trocar_email' THEN
    -- O administrador perdeu o e-mail: o dono é o contato de recuperação dele (NIST SP 800-63B-4, 4.2, "recovery
    -- contacts"). Pede o Face ID do dono; tudo do e-mail antigo sai e o convite vai para o novo (vale 7 dias).
    IF p.papel <> 'dono' THEN RETURN central_entrada.r('{"ok": false, "so_dono": true}'); END IF;
    IF NOT central_entrada.faceid_recente(s.id, interval '5 minutes') THEN RETURN central_entrada.r('{"ok": false, "pedir_faceid": true}'); END IF;
    v_email := lower(btrim(COALESCE(d->>'email_novo', '')));
    IF v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' OR length(v_email) > 200 THEN RETURN central_entrada.r('{"ok": false, "email_invalido": true}'); END IF;
    SELECT id, email INTO v_id, v_antigo FROM central_entrada.pessoas WHERE email = lower(btrim(COALESCE(d->>'email_atual', '')))
       AND papel = 'administrador' AND situacao <> 'removida' FOR UPDATE;
    IF v_id IS NULL THEN RETURN central_entrada.r('{"ok": false}'); END IF;
    IF EXISTS (SELECT 1 FROM central_entrada.pessoas WHERE email = v_email AND situacao <> 'removida') THEN RETURN central_entrada.r('{"ok": false, "ja_entra": true}'); END IF;
    PERFORM central_entrada.encerrar_tudo(v_id, 'email_trocado', NULL);
    UPDATE central_entrada.passkeys SET removida_em = now() WHERE pessoa_id = v_id AND removida_em IS NULL;
    UPDATE central_entrada.recuperacao SET cancelado_em = now() WHERE pessoa_id = v_id AND usado_em IS NULL AND cancelado_em IS NULL;
    UPDATE central_entrada.pessoas SET email = v_email, situacao = 'convidada', convite_ate = now() + interval '7 days', convidado_por = p.id
     WHERE id = v_id;
    PERFORM central_entrada.registrar('email_trocado', v_id, jsonb_build_object('por', p.id), p_ip, p_nav);
    -- O aviso vai também ao e-mail antigo (saas-standards#112): se a troca não foi pedida, a pessoa fica sabendo.
    RETURN central_entrada.r('{"ok": true}') || jsonb_build_object('email', central_entrada.email(v_id, 'convite para a Central',
      'O dono da ' || central_entrada.cfg('marca') || ' trocou o seu e-mail de entrada para este. Abra ' || central_entrada.cfg('origem')
      || ', digite este e-mail e toque em "Continuar". O convite vale até ' || to_char(now() AT TIME ZONE 'America/Sao_Paulo' + interval '7 days', 'DD/MM') || '.'),
      'emails', jsonb_build_array(central_entrada.email_para(v_antigo, 'e-mail de entrada trocado',
      'O dono da ' || central_entrada.cfg('marca') || ' trocou o seu e-mail de entrada para ' || central_entrada.mascarar(v_email)
      || '. Este e-mail não entra mais na Central, e as chaves de acesso e os aparelhos dele saíram. Se você não pediu a troca, fale com o dono da Central.')));
  ELSIF p_acao = 'pessoa_remover' THEN
    -- O dono remove um administrador, ou um convite (fluxo, seção 6.1). Pede o Face ID do dono (a ação perigosa, ADR
    -- 0022, decisão 4). A pessoa perde a entrada na hora: as sessões, os aparelhos lembrados, os códigos em aberto, as
    -- chaves e os códigos de recuperação dela saem (NIST SP 800-63B-4, a invalidação; OWASP, Session Management). O
    -- e-mail fica livre para ser convidado de novo; o histórico fica no registro.
    IF p.papel <> 'dono' THEN RETURN central_entrada.r('{"ok": false, "so_dono": true}'); END IF;
    IF NOT central_entrada.faceid_recente(s.id, interval '5 minutes') THEN RETURN central_entrada.r('{"ok": false, "pedir_faceid": true}'); END IF;
    SELECT id, email, situacao INTO v_id, v_antigo, v_sit FROM central_entrada.pessoas
     WHERE id = CASE WHEN COALESCE(d->>'id', '') ~ '^\d{1,18}$' THEN (d->>'id')::bigint END
       AND papel = 'administrador' AND situacao <> 'removida' FOR UPDATE;
    IF v_id IS NULL THEN RETURN central_entrada.r('{"ok": false, "nao_achou": true}'); END IF;
    PERFORM central_entrada.encerrar_tudo(v_id, 'removida', NULL);
    UPDATE central_entrada.passkeys SET removida_em = now() WHERE pessoa_id = v_id AND removida_em IS NULL;
    UPDATE central_entrada.recuperacao SET cancelado_em = now() WHERE pessoa_id = v_id AND usado_em IS NULL AND cancelado_em IS NULL;
    UPDATE central_entrada.pessoas SET situacao = 'removida', convite_ate = NULL, removida_em = now(), removida_por = p.id WHERE id = v_id;
    PERFORM central_entrada.registrar('pessoa_removida', v_id, jsonb_build_object('por', p.id), p_ip, p_nav);
    -- Quem já entrava recebe o aviso; o convite que nunca foi usado, não.
    RETURN central_entrada.r('{"ok": true}') || CASE WHEN v_sit = 'ativa' THEN jsonb_build_object('email',
      central_entrada.email_para(v_antigo, 'você saiu da Central',
      'O dono da ' || central_entrada.cfg('marca') || ' tirou você dos administradores. Este e-mail não entra mais na Central, e as '
      || 'sessões, os aparelhos lembrados, as chaves de acesso e os códigos de recuperação dele saíram. Se isso não era esperado, fale com o dono.'))
      ELSE '{}' END;
  END IF;
  RETURN central_entrada.r('{"ok": false, "acao_invalida": true}');
END $$;

-- ============================================================ 8) o dono (só por SQL num PR) e a limpeza

-- Grava o dono (o SQL NNN_central_dono.sql do kit chama esta função, num PR do -sistema da empresa). Se já havia outro
-- dono, ele sai: as sessões, as lembranças, as passkeys e os códigos dele.
CREATE OR REPLACE FUNCTION central_entrada.dono_definir(p_email text, p_nome text) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_email text := lower(btrim(COALESCE(p_email, ''))); v_antigo central_entrada.pessoas; v_id bigint;
BEGIN
  IF v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' THEN RAISE EXCEPTION 'E-mail do dono inválido.'; END IF;
  SELECT * INTO v_antigo FROM central_entrada.pessoas WHERE papel = 'dono' AND situacao <> 'removida' FOR UPDATE;
  IF FOUND AND v_antigo.email = v_email THEN
    UPDATE central_entrada.pessoas SET nome = COALESCE(NULLIF(btrim(p_nome), ''), nome) WHERE id = v_antigo.id;
    RETURN 'O dono já é este e-mail.';
  END IF;
  IF FOUND THEN
    PERFORM central_entrada.encerrar_tudo(v_antigo.id, 'dono_trocado', NULL);
    UPDATE central_entrada.passkeys SET removida_em = now() WHERE pessoa_id = v_antigo.id AND removida_em IS NULL;
    UPDATE central_entrada.recuperacao SET cancelado_em = now() WHERE pessoa_id = v_antigo.id AND usado_em IS NULL AND cancelado_em IS NULL;
    UPDATE central_entrada.pessoas SET situacao = 'removida', removida_em = now() WHERE id = v_antigo.id;
  END IF;
  INSERT INTO central_entrada.pessoas (email, nome, papel, situacao)
  VALUES (v_email, COALESCE(btrim(p_nome), ''), 'dono', 'ativa')
  ON CONFLICT (email) WHERE situacao <> 'removida' DO UPDATE SET papel = 'dono', situacao = 'ativa', convite_ate = NULL, nome = COALESCE(NULLIF(btrim(p_nome), ''), central_entrada.pessoas.nome)
  RETURNING id INTO v_id;
  PERFORM central_entrada.registrar(CASE WHEN v_antigo.id IS NULL THEN 'dono_definido' ELSE 'dono_trocado' END, v_id,
    jsonb_build_object('antigo', v_antigo.id), '', 'SQL por PR');
  RETURN CASE WHEN v_antigo.id IS NULL THEN 'Dono gravado.' ELSE 'Dono trocado; o antigo saiu.' END;
END $$;

-- A emergência (sem passkey e sem nenhum código de recuperação): apaga as passkeys, os códigos e as sessões do dono.
-- Depois, o dono entra de novo: e-mail, código e o Face ID. Só por SQL num PR (NNN_central_reiniciar.sql do kit).
CREATE OR REPLACE FUNCTION central_entrada.reiniciar_dono() RETURNS text LANGUAGE plpgsql AS $$
DECLARE v bigint;
BEGIN
  SELECT id INTO v FROM central_entrada.pessoas WHERE papel = 'dono' AND situacao = 'ativa';
  IF v IS NULL THEN RAISE EXCEPTION 'Não há dono gravado.'; END IF;
  PERFORM central_entrada.encerrar_tudo(v, 'reinicio', NULL);
  DELETE FROM central_entrada.passkeys WHERE pessoa_id = v;
  DELETE FROM central_entrada.recuperacao WHERE pessoa_id = v;
  PERFORM central_entrada.registrar('reinicio', v, '{}', '', 'SQL por PR');
  RETURN 'Acesso do dono reiniciado: entre de novo com o e-mail, o código e o Face ID.';
END $$;

-- A limpeza (uma vez por dia, pelo workflow de limpeza da empresa): registro 12 meses; desafios, sessões e aparelhos
-- 30 dias depois do fim; passkeys e códigos que saíram, 30 dias depois.
CREATE OR REPLACE FUNCTION central_entrada.limpar() RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE r jsonb := '{}'; n int;
BEGIN
  DELETE FROM central_entrada.registro WHERE quando < now() - interval '12 months'; GET DIAGNOSTICS n = ROW_COUNT; r := r || jsonb_build_object('registro', n);
  DELETE FROM central_entrada.desafios WHERE expira_em < now() - interval '30 days'; GET DIAGNOSTICS n = ROW_COUNT; r := r || jsonb_build_object('desafios', n);
  DELETE FROM central_entrada.sessoes WHERE COALESCE(encerrada_em, LEAST(expira_em, ultimo_uso_em + interval '30 minutes')) < now() - interval '30 days';
  GET DIAGNOSTICS n = ROW_COUNT; r := r || jsonb_build_object('sessoes', n);
  DELETE FROM central_entrada.lembrancas WHERE COALESCE(desativado_em, LEAST(vence_em, ultimo_uso_em + interval '30 days')) < now() - interval '30 days';
  GET DIAGNOSTICS n = ROW_COUNT; r := r || jsonb_build_object('aparelhos', n);
  DELETE FROM central_entrada.passkeys WHERE removida_em < now() - interval '30 days';
  DELETE FROM central_entrada.recuperacao WHERE COALESCE(usado_em, cancelado_em) < now() - interval '30 days';
  -- A pessoa removida some 12 meses depois (o mesmo prazo do registro), quando nada mais aponta para ela.
  DELETE FROM central_entrada.pessoas x WHERE x.situacao = 'removida' AND x.removida_em < now() - interval '12 months'
     AND NOT EXISTS (SELECT 1 FROM central_entrada.passkeys WHERE pessoa_id = x.id)
     AND NOT EXISTS (SELECT 1 FROM central_entrada.lembrancas WHERE pessoa_id = x.id)
     AND NOT EXISTS (SELECT 1 FROM central_entrada.sessoes WHERE pessoa_id = x.id)
     AND NOT EXISTS (SELECT 1 FROM central_entrada.recuperacao WHERE pessoa_id = x.id)
     AND NOT EXISTS (SELECT 1 FROM central_entrada.desafios WHERE pessoa_id = x.id);
  GET DIAGNOSTICS n = ROW_COUNT; r := r || jsonb_build_object('removidas', n);
  RETURN r;
END $$;

-- ============================================================ 9) a conferência da config e quem pode chamar

-- Recusa instalar com o rp_id ou a origem faltando ou errados (a entrada também recusa, a cada pedido).
DO $$
BEGIN
  IF NOT central_entrada.config_ok() THEN
    RAISE EXCEPTION 'A config da Central está incompleta: o rp_id tem de ser o domínio (exemplo.com.br) e a origem, o https dele ou de um subdomínio dele (https://exemplo.com.br).';
  END IF;
END $$;

-- O usuário do banco do n8n só executa as quatro funções da porta (o pedido, a chave da passkey, a entrada com a
-- passkey e a limpeza); nada de ler ou gravar as tabelas direto. Elas rodam com os direitos do dono do esquema
-- (SECURITY DEFINER), com o search_path fixo (o pg_catalog, o esquema do pgcrypto e o pg_temp por último, como pede
-- a documentação do Postgres). O grupo central_entrada_executar nasce aqui, sem login; o usuário com senha é criado à
-- mão no terminal do Postgres (o LEIA-ME, passo 4), e a senha nunca entra no repositório.
DO $$
DECLARE v_cripto text := (SELECT quote_ident(extnamespace::regnamespace::text) FROM pg_extension WHERE extname = 'pgcrypto');
        f text;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'central_entrada_executar') THEN
    CREATE ROLE central_entrada_executar NOLOGIN;
  END IF;
  REVOKE ALL ON ALL TABLES IN SCHEMA central_entrada FROM PUBLIC;
  REVOKE ALL ON ALL SEQUENCES IN SCHEMA central_entrada FROM PUBLIC;
  REVOKE ALL ON ALL FUNCTIONS IN SCHEMA central_entrada FROM PUBLIC;
  REVOKE ALL ON ALL TABLES IN SCHEMA central_entrada FROM central_entrada_executar;
  REVOKE ALL ON ALL FUNCTIONS IN SCHEMA central_entrada FROM central_entrada_executar;
  GRANT USAGE ON SCHEMA central_entrada TO central_entrada_executar;
  FOREACH f IN ARRAY ARRAY['central_entrada.pedido(text, text, jsonb, text, text)', 'central_entrada.passkey_chave(text)',
                           'central_entrada.passkey_entrar(jsonb, boolean, text, text, text)', 'central_entrada.limpar()'] LOOP
    EXECUTE format('ALTER FUNCTION %s SECURITY DEFINER SET search_path = pg_catalog, %s, pg_temp', f, v_cripto);
    EXECUTE format('GRANT EXECUTE ON FUNCTION %s TO central_entrada_executar', f);
  END LOOP;
END $$;
