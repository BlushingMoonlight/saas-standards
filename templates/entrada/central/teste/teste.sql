-- Kit da Central (ADR 0022): o teste do SQL num Postgres local, só com dados inventados.
-- Roda pelo teste/rodar.sh (sobe um Postgres temporário, aplica os SQLs do kit e roda este arquivo). Cada bloco termina
-- com "ok: …"; qualquer ASSERT que falhar para o teste com o erro.
-- A assinatura da passkey é conferida pelo workflow (o crypto do Node), não aqui: o teste manda p_assinatura_ok e
-- confere tudo o que o banco confere (o desafio, o type, a origem, o rpIdHash, UP e UV, o dono da chave e o contador).
\set ON_ERROR_STOP on
SET client_min_messages = notice;

-- Ajudantes do teste: o código que foi no e-mail e os dados que o navegador mandaria.
CREATE OR REPLACE FUNCTION pg_temp.codigo_do_email(r jsonb) RETURNS text LANGUAGE sql AS $$
  SELECT substring(r->'email'->>'texto' FROM 'é (\d{6})');
$$;
CREATE OR REPLACE FUNCTION pg_temp.cliente(p_tipo text, p_desafio text, p_origem text) RETURNS text LANGUAGE sql AS $$
  SELECT central_entrada.b64url(convert_to(jsonb_build_object('type', p_tipo, 'challenge', p_desafio, 'origin', p_origem)::text, 'UTF8'));
$$;
-- authenticatorData: SHA-256(rp_id) + marcas + contador (+ na criação: aaguid, tamanho e id da credencial).
CREATE OR REPLACE FUNCTION pg_temp.autenticador(p_rp text, p_marcas int, p_contador int, p_cred bytea) RETURNS text LANGUAGE sql AS $$
  SELECT central_entrada.b64url(digest(p_rp, 'sha256') || set_byte('\x00'::bytea, 0, p_marcas) || int4send(p_contador)
    || CASE WHEN p_cred IS NULL THEN ''::bytea ELSE '\x00000000000000000000000000000000'::bytea || substring(int4send(length(p_cred)) FROM 3 FOR 2) || p_cred END);
$$;
CREATE OR REPLACE FUNCTION pg_temp.chave_falsa() RETURNS text LANGUAGE sql AS $$
  SELECT central_entrada.b64url(gen_random_bytes(91));   -- do tamanho de uma chave ES256 em SPKI
$$;

-- O dono inventado e a origem do teste.
SELECT central_entrada.dono_definir('ana@exemplo.com.br', 'Ana');
SELECT central_entrada.dono_definir('ana@exemplo.com.br', 'Ana');   -- de novo: não muda nada

-- ===================================================================== 1) o caso normal (primeiro acesso do dono)
DO $$
DECLARE r jsonb; v_des text; v_sessao text; v_cred bytea := gen_random_bytes(16); v_lembr text; v_chal text; v_sessao2 text;
BEGIN
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "Ana@Exemplo.com.br "}', '10.0.0.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'entrar_email deveria dar ok';
  ASSERT r->'email'->>'para' = 'ana@exemplo.com.br', 'o e-mail vai só para o endereço do banco';
  ASSERT r->'resposta'->>'email_mascarado' = 'a•••@exemplo.com.br', 'e-mail mascarado';
  v_des := r->'resposta'->>'desafio';
  r := central_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo', pg_temp.codigo_do_email(
         jsonb_build_object('email', r->'email'))), '10.0.0.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta'->>'ativar_faceid' = 'true', 'código certo, sem passkey: ativar o Face ID';
  v_sessao := r->'resposta'->>'sessao';
  -- A sessão sem passkey é restrita: Segurança não abre.
  r := central_entrada.pedido('seguranca', v_sessao, '{}', '10.0.0.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ativar_faceid' = 'true', 'sessão restrita só ativa o Face ID';
  -- Ativar o Face ID.
  r := central_entrada.pedido('passkey_opcoes', v_sessao, '{}', '10.0.0.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'opções da passkey';
  v_chal := r->'resposta'->>'desafio';
  -- Sem a chave conferida pelo workflow (chave_ok: a da página igual à do authenticatorData), não grava.
  r := central_entrada.pedido('passkey_criar', v_sessao, jsonb_build_object('credencial', central_entrada.b64url(v_cred),
         'chave', pg_temp.chave_falsa(), 'algoritmo', -7,
         'cliente', pg_temp.cliente('webauthn.create', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 69, 0, v_cred)), '10.0.0.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'false', 'sem chave_ok, a passkey não é gravada';
  v_chal := (central_entrada.pedido('passkey_opcoes', v_sessao, '{}', '10.0.0.1', 'iPad · Safari'))->'resposta'->>'desafio';
  r := central_entrada.pedido('passkey_criar', v_sessao, jsonb_build_object('credencial', central_entrada.b64url(v_cred),
         'chave', pg_temp.chave_falsa(), 'chave_ok', 'true', 'algoritmo', -7,
         'cliente', pg_temp.cliente('webauthn.create', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 69, 0, v_cred)), '10.0.0.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'passkey criada: ' || r::text;
  ASSERT jsonb_array_length(r->'resposta'->'codigos') = 10, 'os 10 códigos de recuperação, uma vez';
  ASSERT r->'resposta'->'codigos'->>0 ~ '^[2-9A-HJ-NP-Z]{4}(-[2-9A-HJ-NP-Z]{4}){3}$', 'cada código tem 16 letras (80 bits, o NIST pede 64 ou mais)';
  ASSERT r->'resposta'->>'lembranca' ~ '^[0-9a-f]{64}$', 'o aparelho ficou lembrado';
  ASSERT r->'email'->>'assunto' LIKE '%chave de acesso nova', 'o e-mail "Chave de acesso nova" sai sempre';
  -- O mesmo desafio de criação não vale duas vezes.
  r := central_entrada.pedido('passkey_criar', v_sessao, jsonb_build_object('credencial', central_entrada.b64url(gen_random_bytes(16)),
         'chave', pg_temp.chave_falsa(), 'chave_ok', 'true', 'algoritmo', -7,
         'cliente', pg_temp.cliente('webauthn.create', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 69, 0, gen_random_bytes(16))), '10.0.0.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'false', 'desafio de criação é de uso único';
  r := central_entrada.pedido('seguranca', v_sessao, '{}', '10.0.0.1', 'iPad · Safari');
  ASSERT jsonb_array_length(r->'resposta'->'chaves') = 1 AND jsonb_array_length(r->'resposta'->'aparelhos') = 1, 'Segurança lista 1 chave e 1 aparelho';
  ASSERT (SELECT count(*) FROM central_entrada.recuperacao WHERE codigo_hash !~ '^\$2a\$08\$') = 0, 'o banco guarda só o resumo bcrypt com sal dos códigos';

  -- Entrar com a passkey sugerida pelo teclado (outro aparelho).
  r := central_entrada.pedido('passkey_desafio', NULL, '{}', '10.0.0.1', 'iPhone · Safari');
  v_chal := r->'resposta'->>'desafio';
  r := central_entrada.passkey_entrar(jsonb_build_object('credencial', central_entrada.b64url(v_cred),
         'cliente', pg_temp.cliente('webauthn.get', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 5, 0, NULL),
         'usuario', (SELECT user_handle FROM central_entrada.pessoas WHERE email = 'ana@exemplo.com.br')), true, NULL, '10.0.0.1', 'iPhone · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta'->>'lembranca' ~ '^[0-9a-f]{64}$', 'passkey: entra e lembra o aparelho';
  v_sessao2 := r->'resposta'->>'sessao';
  -- O mesmo challenge de novo é recusado (uso único).
  r := central_entrada.passkey_entrar(jsonb_build_object('credencial', central_entrada.b64url(v_cred),
         'cliente', pg_temp.cliente('webauthn.get', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 5, 0, NULL)), true, NULL, '10.0.0.9', 'iPhone · Safari');
  ASSERT r->'resposta'->>'ok' = 'false', 'challenge de uso único';
  -- Assinatura errada, origem errada, domínio errado e sem Face ID (UV) são recusados.
  r := central_entrada.pedido('passkey_desafio', NULL, '{}', '10.0.0.9', 'iPhone · Safari'); v_chal := r->'resposta'->>'desafio';
  r := central_entrada.passkey_entrar(jsonb_build_object('credencial', central_entrada.b64url(v_cred),
         'cliente', pg_temp.cliente('webauthn.get', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 5, 0, NULL)), false, NULL, '10.0.0.9', 'iPhone · Safari');
  ASSERT r->'resposta'->>'ok' = 'false', 'assinatura errada';
  r := central_entrada.pedido('passkey_desafio', NULL, '{}', '10.0.0.9', 'iPhone · Safari'); v_chal := r->'resposta'->>'desafio';
  r := central_entrada.passkey_entrar(jsonb_build_object('credencial', central_entrada.b64url(v_cred),
         'cliente', pg_temp.cliente('webauthn.get', v_chal, 'https://outro.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 5, 0, NULL)), true, NULL, '10.0.0.9', 'iPhone · Safari');
  ASSERT r->'resposta'->>'ok' = 'false', 'origem errada';
  r := central_entrada.pedido('passkey_desafio', NULL, '{}', '10.0.0.9', 'iPhone · Safari'); v_chal := r->'resposta'->>'desafio';
  r := central_entrada.passkey_entrar(jsonb_build_object('credencial', central_entrada.b64url(v_cred),
         'cliente', pg_temp.cliente('webauthn.get', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('outro.com.br', 5, 0, NULL)), true, NULL, '10.0.0.9', 'iPhone · Safari');
  ASSERT r->'resposta'->>'ok' = 'false', 'rpIdHash errado';
  r := central_entrada.pedido('passkey_desafio', NULL, '{}', '10.0.0.9', 'iPhone · Safari'); v_chal := r->'resposta'->>'desafio';
  r := central_entrada.passkey_entrar(jsonb_build_object('credencial', central_entrada.b64url(v_cred),
         'cliente', pg_temp.cliente('webauthn.get', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 1, 0, NULL)), true, NULL, '10.0.0.9', 'iPhone · Safari');
  ASSERT r->'resposta'->>'ok' = 'false', 'sem UV (Face ID) não entra';
  DELETE FROM central_entrada.registro WHERE ip = '10.0.0.9';   -- os erros de propósito não contam para os blocos seguintes
  RAISE NOTICE 'ok: o caso normal (código, ativar o Face ID, códigos de recuperação, passkey e as recusas)';
END $$;

-- ===================================================================== 2) o código errado
DO $$
DECLARE r jsonb; v_des text; v_cod text;
BEGIN
  INSERT INTO central_entrada.pessoas (email, papel, situacao, convite_ate) VALUES ('bruno@exemplo.com.br', 'administrador', 'convidada', now() + interval '7 days');
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "bruno@exemplo.com.br"}', '10.0.0.2', 'Mac · Safari');
  v_des := r->'resposta'->>'desafio'; v_cod := pg_temp.codigo_do_email(r);
  r := central_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo',
         lpad(((v_cod::int + 1) % 1000000)::text, 6, '0')), '10.0.0.2', 'Mac · Safari');
  ASSERT r->'resposta'->>'errado' = 'true' AND r->'resposta'->>'restam' = '4', 'código errado: restam 4';
  r := central_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo', v_cod), '10.0.0.2', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'depois do erro, o código certo entra';
  ASSERT (SELECT situacao FROM central_entrada.pessoas WHERE email = 'bruno@exemplo.com.br') = 'ativa', 'o convidado vira ativo ao entrar';
  -- E-mail desconhecido: a mesma resposta, sem e-mail, e nenhum código entra.
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "ninguem@exemplo.com.br"}', '10.0.0.2', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta' ? 'desafio' AND NOT r ? 'email', 'desconhecido: mesma tela, nenhum e-mail';
  r := central_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', r->'resposta'->>'desafio', 'codigo', '000000'), '10.0.0.2', 'Mac · Safari');
  ASSERT r->'resposta'->>'errado' = 'true', 'desconhecido: o código nunca vale';
  RAISE NOTICE 'ok: o código errado (restam 4, depois entra) e o e-mail desconhecido';
END $$;

-- ===================================================================== 3) o código vencido
DO $$
DECLARE r jsonb; v_des text; v_cod text;
BEGIN
  DELETE FROM central_entrada.desafios WHERE email_hash = central_entrada.sha('bruno@exemplo.com.br');   -- zera o limite de envios
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "bruno@exemplo.com.br"}', '10.0.0.3', 'Mac · Safari');
  v_des := r->'resposta'->>'desafio'; v_cod := pg_temp.codigo_do_email(r);
  UPDATE central_entrada.desafios SET expira_em = now() - interval '1 second' WHERE token_hash = central_entrada.sha(v_des);
  r := central_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo', v_cod), '10.0.0.3', 'Mac · Safari');
  ASSERT r->'resposta'->>'vencido' = 'true', 'código depois dos 10 minutos: vencido';
  -- Uso único: um código já usado também vence.
  DELETE FROM central_entrada.desafios WHERE email_hash = central_entrada.sha('bruno@exemplo.com.br');
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "bruno@exemplo.com.br"}', '10.0.0.3', 'Mac · Safari');
  v_des := r->'resposta'->>'desafio'; v_cod := pg_temp.codigo_do_email(r);
  r := central_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo', v_cod), '10.0.0.3', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'primeiro uso entra';
  r := central_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo', v_cod), '10.0.0.3', 'Mac · Safari');
  ASSERT r->'resposta'->>'vencido' = 'true', 'segundo uso: vencido (uso único)';
  -- Limite de envios: 1 por minuto.
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "bruno@exemplo.com.br"}', '10.0.0.3', 'Mac · Safari');
  ASSERT r->'resposta'->>'limite' = 'true', 'outro código antes de 1 minuto: limite';
  RAISE NOTICE 'ok: o código vencido, o uso único e o limite de envios';
END $$;

-- ===================================================================== 4) muitas tentativas: o erro de um não trava o outro
-- Decisão do Jean de 15/12/2026: nada para todos. Um de fora erra de propósito no e-mail da Ana; a Ana continua entrando
-- pelo aparelho lembrado dela e pela passkey, e o Bruno continua pedindo código.
DO $$
DECLARE r jsonb; v_des text; i int; v_ana bigint := (SELECT id FROM central_entrada.pessoas WHERE email = 'ana@exemplo.com.br');
        v_lembr text; v_bruno text;
BEGIN
  DELETE FROM central_entrada.desafios WHERE email_hash IN (central_entrada.sha('bruno@exemplo.com.br'), central_entrada.sha('ana@exemplo.com.br'));
  -- O aparelho lembrado da Ana (como depois de uma entrada completa).
  v_lembr := central_entrada.lembrar(v_ana, NULL, 'passkey', '10.0.0.41', 'iPad · Safari');
  -- 5 erros num desafio: ele morre (5 erros), mas nada para ainda (nem o e-mail, nem o IP).
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "ana@exemplo.com.br"}', '10.0.0.4', 'Mac · Safari');
  v_des := r->'resposta'->>'desafio';
  FOR i IN 1..4 LOOP
    r := central_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo', 'abc'), '10.0.0.4', 'Mac · Safari');
    ASSERT r->'resposta'->>'errado' = 'true', 'erro ' || i;
  END LOOP;
  r := central_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo', 'abc'), '10.0.0.4', 'Mac · Safari');
  ASSERT r->'resposta'->>'vencido' = 'true' AND NOT r->'resposta' ? 'bloqueado', '5 erros: o desafio morre, nada para ' || r::text;
  ASSERT (SELECT erros FROM central_entrada.desafios WHERE token_hash = central_entrada.sha(v_des)) = 5, 'o desafio morreu com 5 erros';
  -- Mais 5 erros no e-mail da Ana, de aparelhos desconhecidos (10 em 15 minutos): o e-mail da Ana para para eles.
  UPDATE central_entrada.desafios SET criado_em = criado_em - interval '2 hours' WHERE email_hash = central_entrada.sha('ana@exemplo.com.br');
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "ana@exemplo.com.br"}', '10.0.0.42', 'Mac · Safari');
  v_des := r->'resposta'->>'desafio';
  FOR i IN 1..5 LOOP
    r := central_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo', 'abc'), '10.0.0.42', 'Mac · Safari');
  END LOOP;
  ASSERT r->'resposta'->>'bloqueado' = 'true', '10 erros no mesmo e-mail em 15 minutos: parado ' || r::text;
  ASSERT r->'resposta'->>'ate_hora' ~ '^\d{2}h\d{0,2}$', 'diz a hora de tentar de novo';
  UPDATE central_entrada.desafios SET criado_em = criado_em - interval '2 hours' WHERE email_hash = central_entrada.sha('ana@exemplo.com.br');
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "ana@exemplo.com.br"}', '10.0.0.43', 'Mac · Safari');
  ASSERT r->'resposta'->>'bloqueado' = 'true', 'outro aparelho desconhecido, outro IP: o e-mail da Ana segue parado para ele';
  -- O erro de um não trava o outro: o Bruno, do mesmo IP de quem errou, pede código normalmente.
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "bruno@exemplo.com.br"}', '10.0.0.42', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'o e-mail do Bruno não para pelos erros no da Ana';
  v_bruno := r->'resposta'->>'desafio';
  -- A Ana, no aparelho lembrado dela, não para: pede o código e entra no fluxo dela.
  r := central_entrada.pedido('entrar_email', NULL, jsonb_build_object('email', 'ana@exemplo.com.br', 'lembranca', v_lembr), '10.0.0.43', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'o aparelho lembrado da Ana não para pelos erros de fora ' || r::text;
  -- E a passkey da Ana, de qualquer aparelho, nunca para pelo e-mail (ela não se adivinha).
  r := central_entrada.pedido('passkey_desafio', NULL, '{}', '10.0.0.44', 'iPhone · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'a passkey não para pelo limite do e-mail';
  ASSERT central_entrada.bloqueado_ate('10.0.0.44', NULL, NULL) IS NULL, 'a entrada pela passkey só olha o aparelho e o IP';
  -- O aparelho lembrado tem o contador dele: 5 erros param só ele.
  UPDATE central_entrada.desafios SET criado_em = criado_em - interval '2 hours' WHERE email_hash = central_entrada.sha('ana@exemplo.com.br');
  r := central_entrada.pedido('entrar_email', NULL, jsonb_build_object('email', 'ana@exemplo.com.br', 'lembranca', v_lembr), '10.0.0.43', 'iPad · Safari');
  v_des := r->'resposta'->>'desafio';
  FOR i IN 1..5 LOOP
    r := central_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo', 'abc', 'lembranca', v_lembr), '10.0.0.43', 'iPad · Safari');
  END LOOP;
  ASSERT r->'resposta'->>'bloqueado' = 'true', '5 erros no aparelho lembrado: ele para ' || r::text;
  ASSERT central_entrada.bloqueado_ate('10.0.0.43', NULL, NULL) IS NULL, 'os erros do aparelho lembrado não contam para o IP';
  -- O IP, com folga larga: 50 erros de aparelhos desconhecidos param o IP; o aparelho lembrado no mesmo IP segue.
  INSERT INTO central_entrada.registro (evento, detalhes, ip, email_hash)
  SELECT 'erro', '{"motivo": "teste"}', '10.0.0.45', central_entrada.sha('x' || g || '@exemplo.com.br') FROM generate_series(1, 49) g;
  ASSERT central_entrada.bloqueado_ate('10.0.0.45', NULL, NULL) IS NULL, '49 erros no IP: ainda não para (a rede do celular põe muita gente no mesmo IP)';
  INSERT INTO central_entrada.registro (evento, detalhes, ip, email_hash) VALUES ('erro', '{"motivo": "teste"}', '10.0.0.45', central_entrada.sha('y@exemplo.com.br'));
  r := central_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_bruno, 'codigo', 'abc'), '10.0.0.45', 'Mac · Safari');
  ASSERT r->'resposta'->>'bloqueado' = 'true', '50 erros no IP: o IP para';
  ASSERT central_entrada.bloqueado_ate('10.0.0.45', NULL, 'l0') IS NULL, 'o aparelho lembrado no mesmo IP segue';
  DELETE FROM central_entrada.registro WHERE evento IN ('erro', 'bloqueio');
  DELETE FROM central_entrada.desafios WHERE email_hash IN (central_entrada.sha('bruno@exemplo.com.br'), central_entrada.sha('ana@exemplo.com.br'));
  UPDATE central_entrada.lembrancas SET desativado_em = now(), motivo_fim = 'esquecido' WHERE pessoa_id = v_ana AND desativado_em IS NULL
     AND ultimo_ip = '10.0.0.41';
  RAISE NOTICE 'ok: muitas tentativas (o desafio morre com 5; o e-mail, o aparelho lembrado e o IP param cada um o seu, nunca todos)';
END $$;

-- ===================================================================== 5) a conta com passkey: o código sozinho não entra
DO $$
DECLARE r jsonb; v_des text; v_cod text; v_rec text; v_sessao text; v_cred bytea := gen_random_bytes(16);
BEGIN
  DELETE FROM central_entrada.desafios WHERE email_hash = central_entrada.sha('ana@exemplo.com.br');
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "ana@exemplo.com.br"}', '10.0.0.5', 'Mac · Chrome');
  v_des := r->'resposta'->>'desafio'; v_cod := pg_temp.codigo_do_email(r);
  r := central_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo', v_cod), '10.0.0.5', 'Mac · Chrome');
  ASSERT r->'resposta'->>'recuperar' = 'true' AND NOT r->'resposta' ? 'sessao', 'conta com passkey: o código leva a Recuperar, sem sessão';
  v_des := r->'resposta'->>'desafio';
  r := central_entrada.pedido('recuperar', NULL, jsonb_build_object('desafio', v_des, 'codigo', 'ZZZZ-ZZZZ'), '10.0.0.5', 'Mac · Chrome');
  ASSERT r->'resposta'->>'errado' = 'true' AND r->'resposta'->>'restam' = '4', 'código de recuperação errado: restam 4';
  -- Um código de recuperação de verdade: o teste troca o resumo de um deles por um código conhecido.
  UPDATE central_entrada.recuperacao SET codigo_hash = crypt('TEST2345TEST2345', gen_salt('bf', 8))
   WHERE id = (SELECT min(id) FROM central_entrada.recuperacao WHERE usado_em IS NULL AND cancelado_em IS NULL
                 AND pessoa_id = (SELECT id FROM central_entrada.pessoas WHERE email = 'ana@exemplo.com.br'));
  r := central_entrada.pedido('recuperar', NULL, jsonb_build_object('desafio', v_des, 'codigo', 'test-2345-test-2345'), '10.0.0.5', 'Mac · Chrome');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta'->>'ativar_faceid' = 'true', 'recuperação certa: entra e ativa o Face ID';
  ASSERT (SELECT count(*) FROM central_entrada.sessoes s JOIN central_entrada.pessoas p ON p.id = s.pessoa_id
           WHERE p.email = 'ana@exemplo.com.br' AND s.encerrada_em IS NULL) = 1, 'a recuperação encerra as outras sessões';
  ASSERT (SELECT count(*) FROM central_entrada.lembrancas l JOIN central_entrada.pessoas p ON p.id = l.pessoa_id
           WHERE p.email = 'ana@exemplo.com.br' AND l.desativado_em IS NULL) = 0, 'a recuperação esquece os outros aparelhos';
  ASSERT r->'email'->>'texto' LIKE '%Restam 9 códigos%', 'o código usado sai';
  -- Ativar o Face ID depois da recuperação: os códigos são trocados por 10 novos (NIST SP 800-63B-4, 4.2.1.1).
  v_sessao := r->'resposta'->>'sessao';
  r := central_entrada.pedido('passkey_opcoes', v_sessao, '{}', '10.0.0.5', 'Mac · Chrome');
  r := central_entrada.pedido('passkey_criar', v_sessao, jsonb_build_object('credencial', central_entrada.b64url(v_cred),
         'chave', pg_temp.chave_falsa(), 'chave_ok', 'true', 'algoritmo', -7,
         'cliente', pg_temp.cliente('webauthn.create', r->'resposta'->>'desafio', 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 69, 0, v_cred)), '10.0.0.5', 'Mac · Chrome');
  ASSERT r->'resposta'->>'ok' = 'true' AND jsonb_array_length(r->'resposta'->'codigos') = 10, 'depois da recuperação, 10 códigos novos';
  ASSERT (SELECT count(*) FROM central_entrada.recuperacao WHERE pessoa_id = (SELECT id FROM central_entrada.pessoas WHERE email = 'ana@exemplo.com.br')
           AND usado_em IS NULL AND cancelado_em IS NULL) = 10, 'os 9 que sobravam foram cancelados; valem só os 10 novos';
  UPDATE central_entrada.passkeys SET removida_em = now() WHERE credencial = central_entrada.b64url(v_cred);
  DELETE FROM central_entrada.registro WHERE ip = '10.0.0.5';
  RAISE NOTICE 'ok: a conta com passkey (o código sozinho não entra; a recuperação encerra e esquece o resto)';
END $$;

-- ===================================================================== 6) o aparelho lembrado
DO $$
DECLARE r jsonb; v_lembr text; v_nova text; v_cred text; v_chal text;
BEGIN
  -- Um aparelho lembrado inventado para a Ana (como depois de uma entrada completa).
  v_lembr := central_entrada.lembrar((SELECT id FROM central_entrada.pessoas WHERE email = 'ana@exemplo.com.br'), NULL, 'passkey', '10.0.0.6', 'iPad · Safari');
  r := central_entrada.pedido('retomar', NULL, jsonb_build_object('lembranca', v_lembr), '10.0.0.6', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND NOT r->'resposta' ? 'sessao', 'na Central, a lembrança sozinha não abre sessão';
  ASSERT r->'resposta'->>'nome' = 'Ana' AND jsonb_array_length(r->'resposta'->'chaves') = 1, 'devolve o "Olá, Ana" e o desafio do Face ID';
  v_nova := r->'resposta'->>'lembranca'; v_chal := r->'resposta'->>'desafio';
  ASSERT v_nova <> v_lembr, 'a lembrança muda a cada uso';
  -- Folga de rede: a anterior, de novo, devolve a MESMA nova.
  r := central_entrada.pedido('retomar', NULL, jsonb_build_object('lembranca', v_lembr), '10.0.0.6', 'iPad · Safari');
  ASSERT r->'resposta'->>'lembranca' = v_nova, 'folga: a anterior devolve a mesma nova';
  v_chal := r->'resposta'->>'desafio';
  -- O Face ID completa a entrada, no mesmo aparelho lembrado.
  v_cred := r->'resposta'->'chaves'->>0;
  r := central_entrada.passkey_entrar(jsonb_build_object('credencial', v_cred, 'lembranca', v_nova,
         'cliente', pg_temp.cliente('webauthn.get', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 5, 0, NULL)), true, NULL, '10.0.0.6', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta'->>'lembranca' IS NULL AND NOT r ? 'email', 'lembrado + Face ID: entra, sem lembrança nova nem aviso';
  PERFORM central_entrada.pedido('lembranca_usada', NULL, jsonb_build_object('lembranca', v_nova), '10.0.0.6', 'iPad · Safari');
  -- Depois de confirmada a nova, a anterior é cópia: esquece o aparelho e avisa.
  r := central_entrada.pedido('retomar', NULL, jsonb_build_object('lembranca', v_lembr), '10.0.0.66', 'iPad · Safari');
  ASSERT r->'resposta'->>'esquecer' = 'true' AND r->'email'->>'assunto' LIKE '%esquecido%', 'lembrança antiga: cópia, esquece e avisa';
  r := central_entrada.pedido('retomar', NULL, jsonb_build_object('lembranca', v_nova), '10.0.0.6', 'iPad · Safari');
  ASSERT r->'resposta'->>'esquecer' = 'true', 'depois da cópia, o aparelho fica esquecido';
  -- Vencido: 30 dias sem uso.
  v_lembr := central_entrada.lembrar((SELECT id FROM central_entrada.pessoas WHERE email = 'ana@exemplo.com.br'), NULL, 'passkey', '10.0.0.6', 'iPad · Safari');
  UPDATE central_entrada.lembrancas SET ultimo_uso_em = now() - interval '31 days' WHERE atual_hash = central_entrada.sha(v_lembr);
  r := central_entrada.pedido('retomar', NULL, jsonb_build_object('lembranca', v_lembr), '10.0.0.6', 'iPad · Safari');
  ASSERT r->'resposta'->>'esquecer' = 'true', '30 dias sem uso: vencido';
  RAISE NOTICE 'ok: o aparelho lembrado (Face ID ainda pedido, troca a cada uso, folga de rede, cópia e vencido)';
END $$;

-- ===================================================================== 7) sair de todos os aparelhos
DO $$
DECLARE r jsonb; v_cred text; v_chal text; v_s1 text; v_s2 text; v_id bigint;
BEGIN
  v_cred := (SELECT credencial FROM central_entrada.passkeys WHERE removida_em IS NULL LIMIT 1);
  r := central_entrada.pedido('passkey_desafio', NULL, '{}', '10.0.0.7', 'iPad · Safari'); v_chal := r->'resposta'->>'desafio';
  r := central_entrada.passkey_entrar(jsonb_build_object('credencial', v_cred, 'cliente', pg_temp.cliente('webauthn.get', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 5, 0, NULL)), true, NULL, '10.0.0.7', 'iPad · Safari');
  v_s1 := r->'resposta'->>'sessao';
  r := central_entrada.pedido('passkey_desafio', NULL, '{}', '10.0.0.7', 'iPhone · Safari'); v_chal := r->'resposta'->>'desafio';
  r := central_entrada.passkey_entrar(jsonb_build_object('credencial', v_cred, 'cliente', pg_temp.cliente('webauthn.get', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 5, 0, NULL)), true, NULL, '10.0.0.7', 'iPhone · Safari');
  v_s2 := r->'resposta'->>'sessao';
  -- "Esquecer" um aparelho encerra a sessão dele.
  r := central_entrada.pedido('seguranca', v_s1, '{}', '10.0.0.7', 'iPad · Safari');
  v_id := (SELECT (a->>'id')::bigint FROM jsonb_array_elements(r->'resposta'->'aparelhos') a WHERE a->>'este' = 'false' LIMIT 1);
  r := central_entrada.pedido('aparelho_esquecer', v_s1, jsonb_build_object('id', v_id), '10.0.0.7', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'esquecer um aparelho';
  -- Remover a única chave não pode; sem Face ID recente, pede o Face ID.
  UPDATE central_entrada.sessoes SET faceid_em = now() - interval '1 hour' WHERE token_hash = central_entrada.sha(v_s1);
  r := central_entrada.pedido('passkey_remover', v_s1, jsonb_build_object('id', 1), '10.0.0.7', 'iPad · Safari');
  ASSERT r->'resposta'->>'pedir_faceid' = 'true', 'remover chave pede o Face ID de novo';
  UPDATE central_entrada.sessoes SET faceid_em = now() WHERE token_hash = central_entrada.sha(v_s1);
  r := central_entrada.pedido('passkey_remover', v_s1, jsonb_build_object('id', 1), '10.0.0.7', 'iPad · Safari');
  ASSERT r->'resposta'->>'ultima' = 'true', 'a última chave da Central não sai';
  -- Sair de todos.
  r := central_entrada.pedido('sair_todos', v_s1, '{}', '10.0.0.7', 'iPad · Safari');
  ASSERT r->'resposta'->>'sair' = 'true' AND r->'email'->>'assunto' LIKE '%saída de todos%', 'sair de todos: sai e avisa';
  ASSERT (central_entrada.pedido('seguranca', v_s1, '{}', '10.0.0.7', 'iPad · Safari'))->'resposta'->>'sair' = 'true', 'esta sessão também saiu';
  ASSERT (central_entrada.pedido('seguranca', v_s2, '{}', '10.0.0.7', 'iPhone · Safari'))->'resposta'->>'sair' = 'true', 'a outra sessão saiu';
  ASSERT (SELECT count(*) FROM central_entrada.lembrancas WHERE desativado_em IS NULL) = 0, 'todos os aparelhos esquecidos';
  ASSERT (SELECT count(*) FROM central_entrada.passkeys WHERE removida_em IS NULL) = 1, 'as chaves de acesso ficam';
  RAISE NOTICE 'ok: sair de todos os aparelhos (e esquecer um, e a última chave que não sai)';
END $$;

-- ===================================================================== 8) o dono: convite, troca e emergência
DO $$
DECLARE r jsonb; v_ana bigint := (SELECT id FROM central_entrada.pessoas WHERE email = 'ana@exemplo.com.br'); v_s text; v_davi bigint;
BEGIN
  ASSERT (central_entrada.pedido('acao_que_nao_existe', NULL, '{}', '10.0.0.8', ''))->'resposta'->>'acao_invalida' = 'true', 'ação fora da lista: recusada';
  -- O administrador perdeu o e-mail: o dono troca o e-mail de entrada dele (o dono é o contato de recuperação).
  v_s := central_entrada.abrir_sessao(v_ana, 'passkey', NULL, true, '10.0.0.8', 'iPad · Safari')->>'sessao';
  r := central_entrada.pedido('convidar', v_s, '{"email": "davi@exemplo.com.br"}', '10.0.0.8', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'convite';
  v_davi := (SELECT id FROM central_entrada.pessoas WHERE email = 'davi@exemplo.com.br');
  INSERT INTO central_entrada.passkeys (pessoa_id, credencial, chave_publica, algoritmo) VALUES (v_davi, 'cred-davi', 'x', -7);
  UPDATE central_entrada.sessoes SET faceid_em = now() - interval '1 hour' WHERE token_hash = central_entrada.sha(v_s);
  r := central_entrada.pedido('pessoa_trocar_email', v_s, '{"email_atual": "davi@exemplo.com.br", "email_novo": "davi.novo@exemplo.com.br"}', '10.0.0.8', 'iPad · Safari');
  ASSERT r->'resposta'->>'pedir_faceid' = 'true', 'trocar o e-mail pede o Face ID do dono';
  UPDATE central_entrada.sessoes SET faceid_em = now() WHERE token_hash = central_entrada.sha(v_s);
  r := central_entrada.pedido('pessoa_trocar_email', v_s, '{"email_atual": "davi@exemplo.com.br", "email_novo": "ana@exemplo.com.br"}', '10.0.0.8', 'iPad · Safari');
  ASSERT r->'resposta'->>'ja_entra' = 'true', 'não troca para um e-mail que já está na lista';
  r := central_entrada.pedido('pessoa_trocar_email', v_s, '{"email_atual": "ana@exemplo.com.br", "email_novo": "ana2@exemplo.com.br"}', '10.0.0.8', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'false', 'o e-mail do dono só muda por SQL num PR';
  r := central_entrada.pedido('pessoa_trocar_email', v_s, '{"email_atual": "davi@exemplo.com.br", "email_novo": "Davi.Novo@exemplo.com.br"}', '10.0.0.8', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'email'->>'para' = 'davi.novo@exemplo.com.br', 'troca o e-mail e manda o convite para o novo';
  ASSERT (SELECT situacao FROM central_entrada.pessoas WHERE id = v_davi) = 'convidada', 'volta a convidado (7 dias)';
  ASSERT (SELECT count(*) FROM central_entrada.passkeys WHERE pessoa_id = v_davi AND removida_em IS NULL) = 0, 'as chaves do e-mail antigo saem';
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "davi@exemplo.com.br"}', '10.0.0.8', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND NOT r ? 'email', 'o e-mail antigo não recebe código (e a resposta é a mesma)';
  r := central_entrada.pedido('pessoa_trocar_email', (central_entrada.abrir_sessao(v_davi, 'passkey', NULL, true, '', '')->>'sessao'),
         '{"email_atual": "davi.novo@exemplo.com.br", "email_novo": "z@exemplo.com.br"}', '10.0.0.8', 'iPad · Safari');
  ASSERT r->'resposta'->>'so_dono' = 'true', 'só o dono troca';
  PERFORM central_entrada.reiniciar_dono();
  ASSERT (SELECT count(*) FROM central_entrada.passkeys WHERE pessoa_id = v_ana) = 0
     AND (SELECT count(*) FROM central_entrada.recuperacao WHERE pessoa_id = v_ana) = 0, 'emergência: apaga as chaves e os códigos do dono';
  PERFORM central_entrada.dono_definir('carla@exemplo.com.br', 'Carla');
  ASSERT (SELECT situacao FROM central_entrada.pessoas WHERE id = v_ana) = 'removida', 'troca do dono: o antigo sai';
  ASSERT (SELECT count(*) FROM central_entrada.pessoas WHERE papel = 'dono' AND situacao <> 'removida') = 1, 'só um dono';
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "ana@exemplo.com.br"}', '10.0.0.8', 'Mac · Safari');
  ASSERT NOT r ? 'email', 'o dono antigo não recebe mais código';
  ASSERT (SELECT count(*) FROM central_entrada.registro WHERE detalhes::text ~ '\d{6}' AND evento <> 'entrada') = 0, 'o registro nunca guarda o código';
  RAISE NOTICE 'ok: o dono (ação fora da lista, o e-mail do administrador trocado pelo dono, emergência e troca do dono)';
END $$;

-- ===================================================================== 9) as três pendências do kit (saas-standards#112)
DO $$
DECLARE r jsonb; i int; v_carla bigint := (SELECT id FROM central_entrada.pessoas WHERE email = 'carla@exemplo.com.br'); v_lembr text;
        v_des text; v_s text; v_cred bytea := gen_random_bytes(16); v_eve bigint; v_old bigint;
BEGIN
  -- 9.1 Os limites de envio contam por e-mail E por quem pede: alguém de fora gasta os envios do e-mail da Carla num
  -- IP; a Carla, noutro IP (aparelho novo) e no aparelho lembrado dela, ainda recebe o código.
  DELETE FROM central_entrada.desafios; DELETE FROM central_entrada.registro WHERE evento IN ('erro', 'bloqueio');
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "carla@exemplo.com.br"}', '10.0.9.1', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', '1º envio';
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "carla@exemplo.com.br"}', '10.0.9.1', 'Mac · Safari');
  ASSERT r->'resposta'->>'limite' = 'true', 'o mesmo IP, antes de 1 minuto: limite';
  UPDATE central_entrada.desafios SET criado_em = now() - interval '2 hours';
  FOR i IN 1..9 LOOP
    INSERT INTO central_entrada.desafios (para, pessoa_id, email_hash, token_hash, expira_em, ip, criado_em)
    VALUES ('codigo', v_carla, central_entrada.sha('carla@exemplo.com.br'), central_entrada.sha('t' || i), now(), '10.0.9.1', now() - interval '3 hours');
  END LOOP;
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "carla@exemplo.com.br"}', '10.0.9.1', 'Mac · Safari');
  ASSERT r->'resposta'->>'limite' = 'true', '10 no dia, do mesmo IP: o IP de fora para';
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "carla@exemplo.com.br"}', '10.0.9.2', 'iPhone · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r ? 'email', 'a Carla, num aparelho novo noutro IP, recebe o código ' || r::text;
  v_lembr := central_entrada.lembrar(v_carla, NULL, 'passkey', '10.0.9.1', 'iPad · Safari');
  r := central_entrada.pedido('entrar_email', NULL, jsonb_build_object('email', 'carla@exemplo.com.br', 'lembranca', v_lembr), '10.0.9.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'no aparelho lembrado, até no mesmo IP de quem gastou, o código sai';
  -- O teto da caixa (30 por dia de aparelhos desconhecidos) e o do IP (20 por hora, somando os e-mails).
  INSERT INTO central_entrada.desafios (para, email_hash, token_hash, expira_em, ip, criado_em)
  SELECT 'codigo', central_entrada.sha('carla@exemplo.com.br'), central_entrada.sha('u' || g), now(), '10.0.8.' || g, now() - interval '5 hours'
    FROM generate_series(1, 30) g;
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "carla@exemplo.com.br"}', '10.0.9.3', 'Mac · Safari');
  ASSERT r->'resposta'->>'limite' = 'true', '30 no dia de aparelhos desconhecidos: a caixa não é inundada';
  UPDATE central_entrada.desafios SET criado_em = now() - interval '2 minutes' WHERE aparelho IS NOT NULL;   -- passou o minuto
  r := central_entrada.pedido('entrar_email', NULL, jsonb_build_object('email', 'carla@exemplo.com.br', 'lembranca', v_lembr), '10.0.9.3', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'o aparelho lembrado da Carla não conta no teto da caixa';
  INSERT INTO central_entrada.desafios (para, email_hash, token_hash, expira_em, ip, criado_em)
  SELECT 'codigo', central_entrada.sha('z' || g || '@exemplo.com.br'), central_entrada.sha('v' || g), now(), '10.0.9.4', now() - interval '10 minutes'
    FROM generate_series(1, 20) g;
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "outra@exemplo.com.br"}', '10.0.9.4', 'Mac · Safari');
  ASSERT r->'resposta'->>'limite' = 'true', '20 por hora do mesmo IP, somando os e-mails: o IP para';
  DELETE FROM central_entrada.desafios;
  RAISE NOTICE 'ok: 9.1 os limites de envio por e-mail e por quem pede (o aparelho lembrado ou o IP), com o teto da caixa e o do IP';

  -- 9.2 O aviso também ao e-mail antigo, quando o dono troca o e-mail de um administrador.
  v_s := central_entrada.abrir_sessao(v_carla, 'passkey', NULL, true, '10.0.9.5', 'iPad · Safari')->>'sessao';
  PERFORM central_entrada.pedido('convidar', v_s, '{"email": "eva@exemplo.com.br"}', '10.0.9.5', 'iPad · Safari');
  r := central_entrada.pedido('pessoa_trocar_email', v_s, '{"email_atual": "eva@exemplo.com.br", "email_novo": "eva.nova@exemplo.com.br"}', '10.0.9.5', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'email'->>'para' = 'eva.nova@exemplo.com.br', 'o convite vai ao novo';
  ASSERT r->'emails'->0->>'para' = 'eva@exemplo.com.br' AND r->'emails'->0->>'texto' LIKE '%e•••@exemplo.com.br%', 'o aviso vai ao antigo, com o novo mascarado ' || r::text;
  RAISE NOTICE 'ok: 9.2 o aviso ao e-mail antigo na troca do e-mail de um administrador';

  -- 9.3 Depois de uma recuperação, a tela oferece tirar as chaves antigas (a do aparelho perdido) na hora.
  INSERT INTO central_entrada.passkeys (pessoa_id, credencial, chave_publica, algoritmo, aparelho, criada_em)
  VALUES (v_carla, 'cred-carla-perdido', 'x', -7, 'iPhone · Safari', now() - interval '20 days') RETURNING id INTO v_old;
  PERFORM central_entrada.gerar_codigos(v_carla);
  UPDATE central_entrada.recuperacao SET codigo_hash = crypt('CARL2345CARL2345', gen_salt('bf', 8))
   WHERE id = (SELECT min(id) FROM central_entrada.recuperacao WHERE pessoa_id = v_carla AND usado_em IS NULL AND cancelado_em IS NULL);
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "carla@exemplo.com.br"}', '10.0.9.6', 'Mac · Safari');
  v_des := r->'resposta'->>'desafio';
  r := central_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo', pg_temp.codigo_do_email(r)), '10.0.9.6', 'Mac · Safari');
  r := central_entrada.pedido('recuperar', NULL, jsonb_build_object('desafio', r->'resposta'->>'desafio', 'codigo', 'CARL-2345-CARL-2345'), '10.0.9.6', 'Mac · Safari');
  v_s := r->'resposta'->>'sessao';
  r := central_entrada.pedido('chaves_antigas_remover', v_s, '{}', '10.0.9.6', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'false', 'antes da chave nova, nada sai (a sessão restrita só ativa o Face ID)';
  r := central_entrada.pedido('passkey_opcoes', v_s, '{}', '10.0.9.6', 'Mac · Safari');
  r := central_entrada.pedido('passkey_criar', v_s, jsonb_build_object('credencial', central_entrada.b64url(v_cred),
         'chave', pg_temp.chave_falsa(), 'chave_ok', 'true', 'algoritmo', -7,
         'cliente', pg_temp.cliente('webauthn.create', r->'resposta'->>'desafio', 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 69, 0, v_cred)), '10.0.9.6', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND jsonb_array_length(r->'resposta'->'chaves_antigas') = 1, 'a resposta lista a chave antiga ' || r::text;
  r := central_entrada.pedido('chaves_antigas_remover', v_s, '{}', '10.0.9.6', 'Mac · Safari');
  ASSERT r->'resposta'->>'removidas' = '1' AND r->'email'->>'assunto' LIKE '%antigas removidas', 'a antiga sai, com aviso';
  ASSERT (SELECT removida_em IS NOT NULL FROM central_entrada.passkeys WHERE id = v_old), 'a chave do aparelho perdido saiu';
  ASSERT (SELECT count(*) FROM central_entrada.passkeys WHERE pessoa_id = v_carla AND removida_em IS NULL) = 1, 'a chave nova ficou';
  v_s := central_entrada.abrir_sessao(v_carla, 'passkey', NULL, true, '10.0.9.6', 'iPad · Safari')->>'sessao';
  ASSERT (central_entrada.pedido('chaves_antigas_remover', v_s, '{}', '10.0.9.6', 'iPad · Safari'))->'resposta'->>'prazo' = 'true',
    'fora de uma recuperação, as chaves saem uma a uma, em Segurança › Chaves de acesso';
  RAISE NOTICE 'ok: 9.3 tirar as chaves antigas na hora, depois da recuperação';
END $$;

-- ===================================================================== 10) remover um administrador e o e-mail livre de novo
DO $$
DECLARE r jsonb; v_carla bigint := (SELECT id FROM central_entrada.pessoas WHERE email = 'carla@exemplo.com.br' AND situacao = 'ativa');
        v_s text; v_rafa bigint; v_rs jsonb; v_lembr text; v_sim bigint;
BEGIN
  v_s := central_entrada.abrir_sessao(v_carla, 'passkey', NULL, true, '10.0.10.1', 'iPad · Safari')->>'sessao';
  PERFORM central_entrada.pedido('convidar', v_s, '{"email": "rafa@exemplo.com.br"}', '10.0.10.1', 'iPad · Safari');
  v_rafa := (SELECT id FROM central_entrada.pessoas WHERE email = 'rafa@exemplo.com.br' AND situacao <> 'removida');
  -- O Rafa entra, com a chave, os códigos de recuperação e o aparelho lembrado.
  v_rs := central_entrada.abrir_sessao(v_rafa, 'passkey', NULL, true, '10.0.10.2', 'iPhone · Safari');
  INSERT INTO central_entrada.passkeys (pessoa_id, credencial, chave_publica, algoritmo) VALUES (v_rafa, 'cred-rafa', 'x', -7);
  PERFORM central_entrada.gerar_codigos(v_rafa);
  v_lembr := central_entrada.lembrar(v_rafa, (v_rs->>'sessao_id')::bigint, 'passkey', '10.0.10.2', 'iPhone · Safari');
  r := central_entrada.pedido('pessoas', v_s, '{}', '10.0.10.1', 'iPad · Safari');
  ASSERT r->'resposta'->'pessoas' @> jsonb_build_array(jsonb_build_object('id', v_rafa::text, 'email', 'rafa@exemplo.com.br', 'situacao', 'ativa')), 'a lista leva o id ' || r::text;

  -- Os casos de erro: sem o Face ID de agora, pede; o administrador não remove; o dono não sai por aqui.
  UPDATE central_entrada.sessoes SET faceid_em = now() - interval '1 hour' WHERE token_hash = central_entrada.sha(v_s);
  ASSERT (central_entrada.pedido('pessoa_remover', v_s, jsonb_build_object('id', v_rafa), '10.0.10.1', 'iPad · Safari'))->'resposta'->>'pedir_faceid' = 'true', 'remover pede o Face ID';
  ASSERT (central_entrada.pedido('pessoa_remover', v_rs->>'sessao', jsonb_build_object('id', v_carla), '10.0.10.2', 'iPhone · Safari'))->'resposta'->>'so_dono' = 'true', 'só o dono remove';
  UPDATE central_entrada.sessoes SET faceid_em = now() WHERE token_hash = central_entrada.sha(v_s);
  ASSERT (central_entrada.pedido('pessoa_remover', v_s, jsonb_build_object('id', v_carla), '10.0.10.1', 'iPad · Safari'))->'resposta'->>'nao_achou' = 'true', 'o dono não se remove (só por SQL num PR)';

  -- O caso normal: o Rafa perde a entrada na hora (a sessão, o aparelho lembrado, a chave e os códigos) e recebe o aviso.
  r := central_entrada.pedido('pessoa_remover', v_s, jsonb_build_object('id', v_rafa), '10.0.10.1', 'iPad · Safari');
  ASSERT r->'resposta' = '{"ok": true}'::jsonb AND r->'email'->>'para' = 'rafa@exemplo.com.br' AND r->'email'->>'assunto' LIKE '%saiu da Central', 'remover: ok e o aviso ' || r::text;
  ASSERT (central_entrada.pedido('eu', v_rs->>'sessao', '{}', '10.0.10.2', 'iPhone · Safari'))->'resposta'->>'sair' = 'true', 'a sessão do Rafa cai na hora';
  ASSERT (central_entrada.pedido('retomar', NULL, jsonb_build_object('lembranca', v_lembr), '10.0.10.2', 'iPhone · Safari'))->'resposta'->>'ok' = 'false', 'o aparelho lembrado não abre mais';
  ASSERT central_entrada.passkey_chave('cred-rafa') = '{}'::jsonb, 'a chave do Rafa sai';
  ASSERT NOT EXISTS (SELECT 1 FROM central_entrada.recuperacao WHERE pessoa_id = v_rafa AND usado_em IS NULL AND cancelado_em IS NULL), 'os códigos de recuperação saem';
  ASSERT NOT (central_entrada.pedido('pessoas', v_s, '{}', '10.0.10.1', 'iPad · Safari'))->'resposta'->'pessoas' @> '[{"email": "rafa@exemplo.com.br"}]', 'o Rafa sai da lista';
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "rafa@exemplo.com.br"}', '10.0.10.3', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND NOT r ? 'email', 'o e-mail removido não recebe código (e a resposta é a mesma)';

  -- O e-mail fica livre: o dono convida de novo; o convite nunca usado sai sem aviso; e a troca para ele vale.
  r := central_entrada.pedido('convidar', v_s, '{"email": "rafa@exemplo.com.br"}', '10.0.10.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'email'->>'para' = 'rafa@exemplo.com.br', 'o e-mail removido pode ser convidado de novo ' || r::text;
  ASSERT (SELECT count(*) FROM central_entrada.pessoas WHERE email = 'rafa@exemplo.com.br') = 2, 'a linha antiga fica (o histórico), a nova é outra';
  r := central_entrada.pedido('pessoa_remover', v_s, jsonb_build_object('id', (SELECT id FROM central_entrada.pessoas WHERE email = 'rafa@exemplo.com.br' AND situacao = 'convidada')), '10.0.10.1', 'iPad · Safari');
  ASSERT r->'resposta' = '{"ok": true}'::jsonb AND NOT r ? 'email', 'tirar um convite não usado: sem aviso';
  PERFORM central_entrada.pedido('convidar', v_s, '{"email": "sim@exemplo.com.br"}', '10.0.10.1', 'iPad · Safari');
  r := central_entrada.pedido('pessoa_trocar_email', v_s, '{"email_atual": "sim@exemplo.com.br", "email_novo": "rafa@exemplo.com.br"}', '10.0.10.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'trocar para um e-mail removido: vale ' || r::text;
  -- A limpeza tira a pessoa removida depois de 12 meses, quando nada mais aponta para ela.
  UPDATE central_entrada.pessoas SET removida_em = now() - interval '13 months' WHERE id = v_rafa;
  DELETE FROM central_entrada.passkeys WHERE pessoa_id = v_rafa; DELETE FROM central_entrada.lembrancas WHERE pessoa_id = v_rafa;
  DELETE FROM central_entrada.sessoes WHERE pessoa_id = v_rafa; DELETE FROM central_entrada.recuperacao WHERE pessoa_id = v_rafa;
  DELETE FROM central_entrada.desafios WHERE pessoa_id = v_rafa;
  PERFORM central_entrada.limpar();
  ASSERT NOT EXISTS (SELECT 1 FROM central_entrada.pessoas WHERE id = v_rafa), 'a limpeza tira a pessoa removida há 12 meses';
  RAISE NOTICE 'ok: 10 remover um administrador (o normal, os erros e o pedido do Face ID); a entrada cai na hora; o e-mail fica livre';
END $$;

-- ===================================================================== 11) a config, a cidade e o usuário do n8n
DO $$
DECLARE r jsonb;
BEGIN
  -- Sem o rp_id (ou com a origem de outro domínio), nada entra: a página mostra "Tente de novo".
  UPDATE central_entrada.config SET valor = '' WHERE chave = 'rp_id';
  ASSERT NOT central_entrada.config_ok(), 'rp_id vazio: config incompleta';
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "ana@exemplo.com.br"}', '10.0.11.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'falha' = 'true' AND r->'email' IS NULL, 'sem rp_id: recusa, sem e-mail';
  r := central_entrada.passkey_entrar('{"credencial": "x"}', true, NULL, '10.0.11.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'falha' = 'true', 'sem rp_id: a passkey também recusa';
  DELETE FROM central_entrada.config WHERE chave = 'rp_id';
  ASSERT NOT central_entrada.config_ok(), 'sem a linha do rp_id: config incompleta';
  INSERT INTO central_entrada.config VALUES ('rp_id', 'exemplo.com.br');
  UPDATE central_entrada.config SET valor = 'https://outro.com.br' WHERE chave = 'origem';
  ASSERT NOT central_entrada.config_ok(), 'origem de outro domínio';
  UPDATE central_entrada.config SET valor = 'https://exemploXcom.br' WHERE chave = 'origem';
  ASSERT NOT central_entrada.config_ok(), 'o ponto do domínio não é qualquer letra';
  UPDATE central_entrada.config SET valor = 'http://exemplo.com.br' WHERE chave = 'origem';
  ASSERT NOT central_entrada.config_ok(), 'origem sem https';
  UPDATE central_entrada.config SET valor = 'https://central.exemplo.com.br' WHERE chave = 'origem';
  ASSERT central_entrada.config_ok(), 'origem num subdomínio do rp_id vale';
  UPDATE central_entrada.config SET valor = 'https://exemplo.com.br' WHERE chave = 'origem';
  ASSERT central_entrada.config_ok(), 'config de volta';

  -- A cidade aproximada: só com a base carregada, e só pelo banco.
  ASSERT central_entrada.cidade_do_ip('203.0.113.9') IS NULL, 'sem base, sem cidade';
  INSERT INTO central_entrada.ip_cidades VALUES ('203.0.113.0', '203.0.113.127', 'Itajaí'), ('203.0.113.200', '203.0.113.255', 'Florianópolis'),
    ('2001:db8::', '2001:db8::ffff', 'São Paulo') ON CONFLICT DO NOTHING;
  ASSERT central_entrada.cidade_do_ip('203.0.113.9') = 'Itajaí', 'IP na faixa';
  ASSERT central_entrada.cidade_do_ip('203.0.113.150') IS NULL, 'IP entre duas faixas: nada';
  ASSERT central_entrada.cidade_do_ip('203.0.113.250') = 'Florianópolis', 'outra faixa';
  ASSERT central_entrada.cidade_do_ip('2001:db8::1') = 'São Paulo', 'IPv6';
  ASSERT central_entrada.cidade_do_ip('') IS NULL AND central_entrada.cidade_do_ip('lixo') IS NULL AND central_entrada.cidade_do_ip(NULL) IS NULL, 'fora do formato: nada';
  DELETE FROM central_entrada.ip_cidades;
  RAISE NOTICE 'ok: 11.1 a config incompleta recusa tudo; 11.2 a cidade aproximada pela base local';
END $$;

-- O usuário do n8n só executa as quatro funções da porta.
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'teste_n8n') THEN CREATE ROLE teste_n8n LOGIN IN ROLE central_entrada_executar; END IF;
END $$;
SET ROLE teste_n8n;
DO $$
DECLARE r jsonb; v_negado int := 0;
BEGIN
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "ninguem@exemplo.com.br"}', '10.0.11.2', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'o pedido roda com o usuário do n8n: ' || r::text;
  ASSERT central_entrada.passkey_chave('nada') = '{}', 'a chave da passkey também';
  PERFORM central_entrada.limpar();
  BEGIN PERFORM 1 FROM central_entrada.pessoas; EXCEPTION WHEN insufficient_privilege THEN v_negado := v_negado + 1; END;
  BEGIN UPDATE central_entrada.config SET valor = 'x' WHERE chave = 'marca'; EXCEPTION WHEN insufficient_privilege THEN v_negado := v_negado + 1; END;
  BEGIN PERFORM central_entrada.dono_definir('eu@exemplo.com.br', 'Eu'); EXCEPTION WHEN insufficient_privilege THEN v_negado := v_negado + 1; END;
  BEGIN PERFORM central_entrada.gerar_codigos(1); EXCEPTION WHEN insufficient_privilege THEN v_negado := v_negado + 1; END;
  BEGIN PERFORM central_entrada.reiniciar_dono(); EXCEPTION WHEN insufficient_privilege THEN v_negado := v_negado + 1; END;
  ASSERT v_negado = 5, 'ler, gravar e as outras funções: negado (' || v_negado || ' de 5)';
  RAISE NOTICE 'ok: 11.3 o usuário do n8n só executa o pedido, a chave, a entrada com a passkey e a limpeza';
END $$;
RESET ROLE;

-- ===================================================================== a passkey e o bloqueio (saas-standards#111, decisão de 21/12/2026)
-- Só conta erro o pedido que gastou um desafio válido, e o bloqueio (do aparelho ou do IP) nunca para a passkey certa.
DO $$
DECLARE r jsonb; v_cred text; v_cont bigint; v_chal text; v_ip text := '10.9.9.9';
BEGIN
  SELECT k.credencial, k.contador INTO v_cred, v_cont FROM central_entrada.passkeys k JOIN central_entrada.pessoas p ON p.id = k.pessoa_id
   WHERE k.removida_em IS NULL AND p.situacao = 'ativa' ORDER BY k.id LIMIT 1;
  ASSERT v_cred IS NOT NULL, 'há uma passkey para o teste';
  -- 1) Sem desafio válido (inventado, ou sem o clientDataJSON): recusa e não conta erro, nem com 100 pedidos.
  FOR i IN 1..100 LOOP
    r := central_entrada.passkey_entrar(jsonb_build_object('credencial', v_cred,
           'cliente', pg_temp.cliente('webauthn.get', 'inventado' || i, 'https://exemplo.com.br'),
           'autenticador', pg_temp.autenticador('exemplo.com.br', 5, 0, NULL)), true, NULL, v_ip, 'Mac · Safari');
    ASSERT r->'resposta'->>'ok' = 'false', 'sem desafio válido: recusa';
  END LOOP;
  r := central_entrada.passkey_entrar('{"credencial": "x"}', true, NULL, v_ip, 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'false', 'credencial qualquer, sem nada: recusa';
  ASSERT (SELECT count(*) FROM central_entrada.registro WHERE evento = 'erro' AND ip = v_ip) = 0, 'o pedido sem desafio não conta erro';
  -- 2) O desafio gasto com a resposta errada conta 1 erro; o mesmo desafio de novo é recusado e não conta outra vez.
  r := central_entrada.pedido('passkey_desafio', NULL, '{}', v_ip, 'Mac · Safari'); v_chal := r->'resposta'->>'desafio';
  r := central_entrada.passkey_entrar(jsonb_build_object('credencial', v_cred, 'cliente', pg_temp.cliente('webauthn.get', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 5, v_cont::int + 1, NULL)), false, NULL, v_ip, 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'false', 'assinatura errada: recusa';
  r := central_entrada.passkey_entrar(jsonb_build_object('credencial', v_cred, 'cliente', pg_temp.cliente('webauthn.get', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 5, v_cont::int + 1, NULL)), true, NULL, v_ip, 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'false', 'o desafio gasto não vale de novo';
  ASSERT (SELECT count(*) FROM central_entrada.registro WHERE evento = 'erro' AND ip = v_ip) = 1, 'só o desafio gasto conta erro, uma vez';
  -- 3) O IP bloqueado (50 erros em 15 minutos) para o código, mas a passkey certa entra.
  INSERT INTO central_entrada.registro (evento, detalhes, ip) SELECT 'erro', '{"motivo": "teste"}', v_ip FROM generate_series(1, 49);
  ASSERT central_entrada.bloqueado_ate(v_ip, NULL, NULL) IS NOT NULL, 'o IP ficou bloqueado';
  r := central_entrada.pedido('passkey_desafio', NULL, '{}', v_ip, 'Mac · Safari'); v_chal := r->'resposta'->>'desafio';
  ASSERT r->'resposta'->>'ok' = 'true', 'o IP bloqueado ainda recebe o desafio da passkey';
  r := central_entrada.passkey_entrar(jsonb_build_object('credencial', v_cred, 'cliente', pg_temp.cliente('webauthn.get', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 5, v_cont::int + 1, NULL)), true, NULL, v_ip, 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta' ? 'sessao', 'o bloqueio do IP não para a passkey certa ' || r::text;
  DELETE FROM central_entrada.registro WHERE ip = v_ip;
  RAISE NOTICE 'ok: a passkey e o bloqueio (só o desafio gasto conta erro; o bloqueio nunca para a passkey)';
END $$;


SELECT central_entrada.limpar();
\echo 'Todos os testes do kit da Central passaram.'
