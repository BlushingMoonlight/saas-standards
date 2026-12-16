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
  r := central_entrada.pedido('passkey_criar', v_sessao, jsonb_build_object('credencial', central_entrada.b64url(v_cred),
         'chave', pg_temp.chave_falsa(), 'algoritmo', -7,
         'cliente', pg_temp.cliente('webauthn.create', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 69, 0, v_cred)), '10.0.0.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'passkey criada: ' || r::text;
  ASSERT jsonb_array_length(r->'resposta'->'codigos') = 10, 'os 10 códigos de recuperação, uma vez';
  ASSERT r->'resposta'->>'lembranca' ~ '^[0-9a-f]{64}$', 'o aparelho ficou lembrado';
  ASSERT r->'email'->>'assunto' LIKE '%chave de acesso nova', 'o e-mail "Chave de acesso nova" sai sempre';
  -- O mesmo desafio de criação não vale duas vezes.
  r := central_entrada.pedido('passkey_criar', v_sessao, jsonb_build_object('credencial', central_entrada.b64url(gen_random_bytes(16)),
         'chave', pg_temp.chave_falsa(), 'algoritmo', -7,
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

-- ===================================================================== 4) muitas tentativas
DO $$
DECLARE r jsonb; v_des text; i int;
BEGIN
  DELETE FROM central_entrada.desafios WHERE email_hash = central_entrada.sha('bruno@exemplo.com.br');
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "bruno@exemplo.com.br"}', '10.0.0.4', 'Mac · Safari');
  v_des := r->'resposta'->>'desafio';
  FOR i IN 1..4 LOOP
    r := central_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo', 'abc'), '10.0.0.4', 'Mac · Safari');
    ASSERT r->'resposta'->>'errado' = 'true', 'erro ' || i;
  END LOOP;
  r := central_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo', 'abc'), '10.0.0.4', 'Mac · Safari');
  ASSERT r->'resposta'->>'bloqueado' = 'true', '5 erros do mesmo IP em 15 minutos: bloqueado ' || r::text;
  ASSERT r->'resposta'->>'ate_hora' ~ '^\d{2}h\d{0,2}$', 'diz a hora de tentar de novo';
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "ana@exemplo.com.br"}', '10.0.0.4', 'Mac · Safari');
  ASSERT r->'resposta'->>'bloqueado' = 'true', 'o IP bloqueado não pede código';
  ASSERT (SELECT erros FROM central_entrada.desafios WHERE token_hash = central_entrada.sha(v_des)) = 5, 'o desafio morreu com 5 erros';
  DELETE FROM central_entrada.desafios WHERE email_hash = central_entrada.sha('ana@exemplo.com.br');
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "ana@exemplo.com.br"}', '10.0.0.40', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'outro IP não fica bloqueado';
  DELETE FROM central_entrada.registro WHERE ip = '10.0.0.4';
  RAISE NOTICE 'ok: muitas tentativas (5 erros, desafio morto e o IP parado por 15 minutos)';
END $$;

-- ===================================================================== 5) a conta com passkey: o código sozinho não entra
DO $$
DECLARE r jsonb; v_des text; v_cod text; v_rec text; v_sessao text;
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
  UPDATE central_entrada.recuperacao SET codigo_hash = crypt('TEST2345', gen_salt('bf', 8))
   WHERE id = (SELECT min(id) FROM central_entrada.recuperacao WHERE usado_em IS NULL AND cancelado_em IS NULL
                 AND pessoa_id = (SELECT id FROM central_entrada.pessoas WHERE email = 'ana@exemplo.com.br'));
  r := central_entrada.pedido('recuperar', NULL, jsonb_build_object('desafio', v_des, 'codigo', 'test-2345'), '10.0.0.5', 'Mac · Chrome');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta'->>'ativar_faceid' = 'true', 'recuperação certa: entra e ativa o Face ID';
  ASSERT (SELECT count(*) FROM central_entrada.sessoes s JOIN central_entrada.pessoas p ON p.id = s.pessoa_id
           WHERE p.email = 'ana@exemplo.com.br' AND s.encerrada_em IS NULL) = 1, 'a recuperação encerra as outras sessões';
  ASSERT (SELECT count(*) FROM central_entrada.lembrancas l JOIN central_entrada.pessoas p ON p.id = l.pessoa_id
           WHERE p.email = 'ana@exemplo.com.br' AND l.desativado_em IS NULL) = 0, 'a recuperação esquece os outros aparelhos';
  ASSERT r->'email'->>'texto' LIKE '%Restam 9 códigos%', 'o código usado sai';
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
DECLARE r jsonb; v_ana bigint := (SELECT id FROM central_entrada.pessoas WHERE email = 'ana@exemplo.com.br');
BEGIN
  ASSERT (central_entrada.pedido('acao_que_nao_existe', NULL, '{}', '10.0.0.8', ''))->'resposta'->>'acao_invalida' = 'true', 'ação fora da lista: recusada';
  PERFORM central_entrada.reiniciar_dono();
  ASSERT (SELECT count(*) FROM central_entrada.passkeys WHERE pessoa_id = v_ana) = 0
     AND (SELECT count(*) FROM central_entrada.recuperacao WHERE pessoa_id = v_ana) = 0, 'emergência: apaga as chaves e os códigos do dono';
  PERFORM central_entrada.dono_definir('carla@exemplo.com.br', 'Carla');
  ASSERT (SELECT situacao FROM central_entrada.pessoas WHERE id = v_ana) = 'removida', 'troca do dono: o antigo sai';
  ASSERT (SELECT count(*) FROM central_entrada.pessoas WHERE papel = 'dono' AND situacao <> 'removida') = 1, 'só um dono';
  r := central_entrada.pedido('entrar_email', NULL, '{"email": "ana@exemplo.com.br"}', '10.0.0.8', 'Mac · Safari');
  ASSERT NOT r ? 'email', 'o dono antigo não recebe mais código';
  ASSERT (SELECT count(*) FROM central_entrada.registro WHERE detalhes::text ~ '\d{6}' AND evento <> 'entrada') = 0, 'o registro nunca guarda o código';
  RAISE NOTICE 'ok: o dono (ação fora da lista, emergência e troca do dono)';
END $$;

SELECT central_entrada.limpar();
\echo 'Todos os testes do kit da Central passaram.'
