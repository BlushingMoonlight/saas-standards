-- Kit do painel (ADR 0022): o teste do SQL num Postgres local, só com dados inventados.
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
  SELECT painel_entrada.b64url(convert_to(jsonb_build_object('type', p_tipo, 'challenge', p_desafio, 'origin', p_origem)::text, 'UTF8'));
$$;
-- authenticatorData: SHA-256(rp_id) + marcas + contador (+ na criação: aaguid, tamanho e id da credencial).
CREATE OR REPLACE FUNCTION pg_temp.autenticador(p_rp text, p_marcas int, p_contador int, p_cred bytea) RETURNS text LANGUAGE sql AS $$
  SELECT painel_entrada.b64url(digest(p_rp, 'sha256') || set_byte('\x00'::bytea, 0, p_marcas) || int4send(p_contador)
    || CASE WHEN p_cred IS NULL THEN ''::bytea ELSE '\x00000000000000000000000000000000'::bytea || substring(int4send(length(p_cred)) FROM 3 FOR 2) || p_cred END);
$$;
CREATE OR REPLACE FUNCTION pg_temp.chave_falsa() RETURNS text LANGUAGE sql AS $$
  SELECT painel_entrada.b64url(gen_random_bytes(91));   -- do tamanho de uma chave ES256 em SPKI
$$;


-- ===================================================================== 1) criar conta: o lead fica mesmo que a pessoa pare
DO $$
DECLARE r jsonb; v_des text; v_cod text; v_s text;
BEGIN
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Ana", "email": "ana@exemplo.com.br", "whatsapp": "(47) 99999-0000", "aceite": false}', '10.1.0.1', 'iPhone · Safari');
  ASSERT r->'resposta'->>'aceite_falta' = 'true', 'sem o aceite, não começa';
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Ana", "email": "ana@exemplo.com.br", "whatsapp": "123", "aceite": true}', '10.1.0.1', 'iPhone · Safari');
  ASSERT r->'resposta'->>'whatsapp_invalido' = 'true', 'WhatsApp com DDD';
  -- O Bruno começa e para no código: o lead fica, com a origem e a base legal.
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Bruno", "email": "Bruno@Exemplo.com.br", "whatsapp": "+55 (47) 98888-0000", "aceite": true, "origem": "/precos?utm_source=x", "campanha": "verao"}', '10.1.0.2', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'email'->>'para' = 'bruno@exemplo.com.br', 'o código vai ao e-mail digitado';
  ASSERT NOT r ? 'maria', 'a Maria desligada: nada vai para ela';
  ASSERT (SELECT etapa = 'comecou' AND whatsapp = '47988880000' AND origem = '/precos' AND campanha = 'verao' AND base_legal LIKE '%art. 7º, V%'
                 AND aceite_versao <> '' AND conta_id IS NULL FROM painel_entrada.leads WHERE email = 'bruno@exemplo.com.br'),
    'o lead fica no primeiro passo, com a origem sem o ?, a campanha, o aceite e a base legal';
  -- A Ana cria a conta inteira.
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Ana", "email": "ana@exemplo.com.br", "whatsapp": "47999990000", "aceite": true}', '10.1.0.1', 'iPhone · Safari');
  v_des := r->'resposta'->>'desafio'; v_cod := pg_temp.codigo_do_email(r);
  r := painel_entrada.pedido('conta_confirmar', NULL, jsonb_build_object('desafio', v_des, 'codigo', lpad(((v_cod::int + 1) % 1000000)::text, 6, '0')), '10.1.0.1', 'iPhone · Safari');
  ASSERT r->'resposta'->>'errado' = 'true' AND r->'resposta'->>'restam' = '4', 'código errado na criação: restam 4';
  r := painel_entrada.pedido('conta_confirmar', NULL, jsonb_build_object('desafio', v_des, 'codigo', v_cod), '10.1.0.1', 'iPhone · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta'->>'oferecer_faceid' = 'true' AND r->'resposta'->>'lembranca' ~ '^[0-9a-f]{64}$',
    'conta criada: entra, lembra o aparelho e oferece o Face ID ' || r::text;
  v_s := r->'resposta'->>'sessao';
  r := painel_entrada.pedido('eu', v_s, '{}', '10.1.0.1', 'iPhone · Safari');
  ASSERT r->'resposta'->>'papel' = 'dono' AND r->'resposta'->>'nome' = 'Ana', 'a Ana é a dona da conta nova';
  ASSERT (SELECT etapa = 'conta_criada' AND conta_id IS NOT NULL FROM painel_entrada.leads WHERE email = 'ana@exemplo.com.br'), 'o lead passa a conta_criada';
  ASSERT (SELECT whatsapp = '47999990000' AND aceite_em IS NOT NULL FROM painel_entrada.pessoas WHERE email = 'ana@exemplo.com.br'), 'o mínimo e a prova do aceite na pessoa';
  r := painel_entrada.pedido('conta_confirmar', NULL, jsonb_build_object('desafio', v_des, 'codigo', v_cod), '10.1.0.1', 'iPhone · Safari');
  ASSERT r->'resposta'->>'vencido' = 'true', 'o código da criação é de uso único';
  -- O e-mail que já tem conta: a mesma resposta, nenhum lead novo, e o e-mail diz onde entrar, sem código.
  DELETE FROM painel_entrada.desafios WHERE email_hash = painel_entrada.sha('ana@exemplo.com.br');
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Ana", "email": "ana@exemplo.com.br", "whatsapp": "47999990000", "aceite": true}', '10.1.0.3', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta' ? 'desafio' AND r->'email'->>'texto' LIKE '%já tem conta%'
     AND pg_temp.codigo_do_email(r) IS NULL, 'já tem conta: mesma tela, e-mail sem código';
  r := painel_entrada.pedido('conta_confirmar', NULL, jsonb_build_object('desafio', r->'resposta'->>'desafio', 'codigo', '000000'), '10.1.0.3', 'Mac · Safari');
  ASSERT r->'resposta'->>'errado' = 'true', 'e nenhum código cria outra conta';
  -- A Maria ligada: o lead novo vai na resposta, para o nó "Avisar a Maria".
  UPDATE painel_entrada.config SET valor = 'ligada' WHERE chave = 'maria';
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Caio", "email": "caio@exemplo.com.br", "whatsapp": "4733334444", "aceite": true}', '10.1.0.4', 'Mac · Safari');
  ASSERT r->'maria'->>'email' = 'caio@exemplo.com.br' AND r->'maria'->>'etapa' = 'comecou' AND r->'maria'->>'marca' = 'Clínica Exemplo', 'a Maria recebe o lead ' || r::text;
  ASSERT (SELECT maria_em IS NOT NULL FROM painel_entrada.leads WHERE email = 'caio@exemplo.com.br'), 'marca quando foi entregue';
  UPDATE painel_entrada.config SET valor = 'desligada' WHERE chave = 'maria';
  RAISE NOTICE 'ok: criar conta (o lead no primeiro passo, a conta com o mínimo, o e-mail que já tem conta e a Maria desligada e ligada)';
END $$;

-- ===================================================================== 2) entrar: código, aparelho lembrado (0 toques) e passkey oferecida
DO $$
DECLARE r jsonb; v_des text; v_s text; v_lembr text; v_nova text; v_chal text; v_cred bytea := gen_random_bytes(16);
BEGIN
  r := painel_entrada.pedido('entrar_email', NULL, '{"email": "ana@exemplo.com.br"}', '10.1.1.1', 'Mac · Chrome');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'email'->>'para' = 'ana@exemplo.com.br', 'código de entrada';
  r := painel_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', r->'resposta'->>'desafio', 'codigo', pg_temp.codigo_do_email(r)), '10.1.1.1', 'Mac · Chrome');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta'->>'oferecer_faceid' = 'true', 'o código entra e oferece o Face ID';
  v_s := r->'resposta'->>'sessao'; v_lembr := r->'resposta'->>'lembranca';
  ASSERT v_lembr ~ '^[0-9a-f]{64}$', 'a entrada completa lembra o aparelho';
  -- "Agora não" é permitido: a sessão já vale sem passkey.
  ASSERT (painel_entrada.pedido('seguranca', v_s, '{}', '10.1.1.1', 'Mac · Chrome'))->'resposta'->>'ok' = 'true', 'sem passkey, Segurança abre';
  -- Ativar o Face ID.
  r := painel_entrada.pedido('passkey_opcoes', v_s, '{}', '10.1.1.1', 'Mac · Chrome');
  r := painel_entrada.pedido('passkey_criar', v_s, jsonb_build_object('credencial', painel_entrada.b64url(v_cred), 'chave', pg_temp.chave_falsa(), 'algoritmo', -7,
         'cliente', pg_temp.cliente('webauthn.create', r->'resposta'->>'desafio', 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 69, 0, v_cred)), '10.1.1.1', 'Mac · Chrome');
  ASSERT r->'resposta'->>'ok' = 'true' AND NOT r->'resposta' ? 'codigos' AND r->'email'->>'assunto' LIKE '%chave de acesso nova', 'a chave nasce, sem códigos de recuperação, com o aviso';
  -- O aparelho lembrado abre direto (0 toques), com a lembrança trocada.
  PERFORM painel_entrada.pedido('lembranca_usada', NULL, jsonb_build_object('lembranca', v_lembr), '10.1.1.1', 'Mac · Chrome');
  r := painel_entrada.pedido('retomar', NULL, jsonb_build_object('lembranca', v_lembr), '10.1.1.1', 'Mac · Chrome');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta'->>'sessao' ~ '^[0-9a-f]{64}$' AND r->'resposta'->>'nome' = 'Ana', 'lembrado: abre direto ' || r::text;
  v_nova := r->'resposta'->>'lembranca';
  ASSERT v_nova <> v_lembr, 'a lembrança muda a cada uso';
  PERFORM painel_entrada.pedido('lembranca_usada', NULL, jsonb_build_object('lembranca', v_nova), '10.1.1.1', 'Mac · Chrome');
  r := painel_entrada.pedido('retomar', NULL, jsonb_build_object('lembranca', v_lembr), '10.1.1.9', 'Mac · Chrome');
  ASSERT r->'resposta'->>'esquecer' = 'true' AND r->'email'->>'assunto' LIKE '%esquecido%', 'lembrança antiga: cópia, esquece e avisa';
  -- A passkey de outro aparelho (a sugerida pelo teclado).
  r := painel_entrada.pedido('passkey_desafio', NULL, '{}', '10.1.1.2', 'iPhone · Safari'); v_chal := r->'resposta'->>'desafio';
  r := painel_entrada.passkey_entrar(jsonb_build_object('credencial', painel_entrada.b64url(v_cred),
         'cliente', pg_temp.cliente('webauthn.get', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 5, 0, NULL)), true, NULL, '10.1.1.2', 'iPhone · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta'->>'lembranca' ~ '^[0-9a-f]{64}$', 'passkey: entra e lembra';
  -- No painel, o código entra mesmo com passkey (a Central pediria o código de recuperação).
  DELETE FROM painel_entrada.desafios WHERE email_hash = painel_entrada.sha('ana@exemplo.com.br');
  r := painel_entrada.pedido('entrar_email', NULL, '{"email": "ana@exemplo.com.br"}', '10.1.1.3', 'Windows · Edge');
  r := painel_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', r->'resposta'->>'desafio', 'codigo', pg_temp.codigo_do_email(r)), '10.1.1.3', 'Windows · Edge');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta' ? 'sessao', 'conta com passkey: o código no e-mail entra no painel';
  -- A sessão cai com 2 horas sem uso.
  UPDATE painel_entrada.sessoes SET ultimo_uso_em = now() - interval '121 minutes' WHERE token_hash = painel_entrada.sha(r->'resposta'->>'sessao');
  ASSERT (painel_entrada.pedido('eu', r->'resposta'->>'sessao', '{}', '10.1.1.3', 'Windows · Edge'))->'resposta'->>'sair' = 'true', '2 horas sem uso: sai';
  RAISE NOTICE 'ok: entrar (o código, o Face ID oferecido, o aparelho lembrado em 0 toques, a cópia, a passkey e as 2 horas)';
END $$;

-- ===================================================================== 3) os limites de envio por e-mail e por quem pede (#112)
DO $$
DECLARE r jsonb; i int; v_ana bigint := (SELECT id FROM painel_entrada.pessoas WHERE email = 'ana@exemplo.com.br'); v_lembr text;
BEGIN
  DELETE FROM painel_entrada.desafios;
  FOR i IN 1..10 LOOP
    INSERT INTO painel_entrada.desafios (para, pessoa_id, email_hash, token_hash, codigo_hash, expira_em, ip, criado_em)
    VALUES ('codigo', v_ana, painel_entrada.sha('ana@exemplo.com.br'), painel_entrada.sha('t' || i), 'x', now(), '10.1.3.1', now() - interval '3 hours');
  END LOOP;
  r := painel_entrada.pedido('entrar_email', NULL, '{"email": "ana@exemplo.com.br"}', '10.1.3.1', 'Mac · Safari');
  ASSERT r->'resposta'->>'limite' = 'true', 'de fora, 10 no dia do mesmo IP: este IP para';
  r := painel_entrada.pedido('entrar_email', NULL, '{"email": "ana@exemplo.com.br"}', '10.1.3.2', 'iPhone · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'a Ana, num aparelho novo noutro IP, recebe o código';
  v_lembr := painel_entrada.lembrar(v_ana, NULL, 'codigo', '10.1.3.1', 'iPad · Safari');
  r := painel_entrada.pedido('entrar_email', NULL, jsonb_build_object('email', 'ana@exemplo.com.br', 'lembranca', v_lembr), '10.1.3.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'no aparelho lembrado, até no IP de quem gastou';
  -- A criação de conta gasta do mesmo limite (o e-mail recebe código igual).
  FOR i IN 1..9 LOOP
    INSERT INTO painel_entrada.desafios (para, email_hash, token_hash, codigo_hash, expira_em, ip, criado_em)
    VALUES ('conta', painel_entrada.sha('dani@exemplo.com.br'), painel_entrada.sha('c' || i), 'x', now(), '10.1.3.5', now() - interval '3 hours');
  END LOOP;
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Dani", "email": "dani@exemplo.com.br", "whatsapp": "4733335555", "aceite": true}', '10.1.3.5', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', '10º envio do dia';
  UPDATE painel_entrada.desafios SET criado_em = now() - interval '2 hours' WHERE criado_em > now() - interval '1 minute' AND ip = '10.1.3.5';
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Dani", "email": "dani@exemplo.com.br", "whatsapp": "4733335555", "aceite": true}', '10.1.3.5', 'Mac · Safari');
  ASSERT r->'resposta'->>'limite' = 'true', 'o 11º do mesmo IP: limite';
  DELETE FROM painel_entrada.desafios;
  RAISE NOTICE 'ok: os limites de envio por e-mail e por quem pede (o aparelho lembrado ou o IP)';
END $$;

-- ===================================================================== 4) muitas tentativas: o erro de um não trava o outro
DO $$
DECLARE r jsonb; v_des text; i int;
BEGIN
  r := painel_entrada.pedido('entrar_email', NULL, '{"email": "ana@exemplo.com.br"}', '10.1.4.1', 'Mac · Safari');
  v_des := r->'resposta'->>'desafio';
  FOR i IN 1..5 LOOP r := painel_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo', 'abc'), '10.1.4.1', 'Mac · Safari'); END LOOP;
  ASSERT r->'resposta'->>'vencido' = 'true', '5 erros: o desafio morre';
  UPDATE painel_entrada.desafios SET criado_em = criado_em - interval '2 hours';
  r := painel_entrada.pedido('entrar_email', NULL, '{"email": "ana@exemplo.com.br"}', '10.1.4.2', 'Mac · Safari');
  v_des := r->'resposta'->>'desafio';
  FOR i IN 1..5 LOOP r := painel_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo', 'abc'), '10.1.4.2', 'Mac · Safari'); END LOOP;
  ASSERT r->'resposta'->>'bloqueado' = 'true', '10 erros no e-mail: para os aparelhos desconhecidos';
  r := painel_entrada.pedido('passkey_desafio', NULL, '{}', '10.1.4.3', 'iPhone · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'a passkey não para pelo e-mail';
  r := painel_entrada.pedido('entrar_email', NULL, '{"email": "bruno@exemplo.com.br"}', '10.1.4.2', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'o outro e-mail segue';
  DELETE FROM painel_entrada.registro WHERE evento IN ('erro', 'bloqueio'); DELETE FROM painel_entrada.desafios;
  RAISE NOTICE 'ok: muitas tentativas (o desafio morre com 5; o e-mail para só para os desconhecidos; a passkey e o outro e-mail seguem)';
END $$;

-- ===================================================================== 5) trocar o e-mail: o próprio e o da equipe, com o aviso ao antigo (#112)
DO $$
DECLARE r jsonb; v_ana bigint := (SELECT id FROM painel_entrada.pessoas WHERE email = 'ana@exemplo.com.br'); v_s text; v_s2 text; v_des text; v_eva bigint;
BEGIN
  v_s := painel_entrada.abrir_sessao(v_ana, 'passkey', NULL, true, '10.1.5.1', 'iPad · Safari')->>'sessao';
  v_s2 := painel_entrada.abrir_sessao(v_ana, 'lembrado', NULL, false, '10.1.5.2', 'Mac · Safari')->>'sessao';
  -- O dono convida a equipe e troca o e-mail de alguém dela.
  r := painel_entrada.pedido('convidar', v_s, '{"email": "eva@exemplo.com.br"}', '10.1.5.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'email'->>'para' = 'eva@exemplo.com.br', 'convite à equipe';
  ASSERT (painel_entrada.pedido('convidar', v_s, '{"email": "bruno@exemplo.com.br"}', '10.1.5.1', 'iPad · Safari'))->'resposta'->>'ok' = 'true', 'convite a quem só é lead';
  v_eva := (SELECT id FROM painel_entrada.pessoas WHERE email = 'eva@exemplo.com.br');
  UPDATE painel_entrada.pessoas SET aceite_em = now() WHERE id = v_eva;   -- o aceite do primeiro acesso (testado no bloco dos Termos)
  r := painel_entrada.pedido('pessoa_trocar_email', v_s, '{"email_atual": "eva@exemplo.com.br", "email_novo": "eva.nova@exemplo.com.br"}', '10.1.5.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'email'->>'para' = 'eva.nova@exemplo.com.br' AND r->'emails'->0->>'para' = 'eva@exemplo.com.br',
    'a equipe: o convite ao novo e o aviso ao antigo ' || r::text;
  ASSERT (painel_entrada.pedido('pessoa_trocar_email', painel_entrada.abrir_sessao(v_eva, 'passkey', NULL, true, '', '')->>'sessao',
           '{"email_atual": "ana@exemplo.com.br", "email_novo": "x@exemplo.com.br"}', '10.1.5.3', 'Mac · Safari'))->'resposta'->>'so_dono' = 'true', 'só o dono troca o e-mail da equipe';
  -- A própria Ana troca o e-mail: pede a confirmação recente, confirma o novo com código e o antigo recebe o aviso.
  UPDATE painel_entrada.sessoes SET faceid_em = now() - interval '1 hour' WHERE token_hash = painel_entrada.sha(v_s);
  r := painel_entrada.pedido('email_trocar', v_s, '{"email_novo": "ana.nova@exemplo.com.br"}', '10.1.5.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'pedir_faceid' = 'true', 'trocar o e-mail pede o Face ID de novo';
  UPDATE painel_entrada.sessoes SET faceid_em = now() WHERE token_hash = painel_entrada.sha(v_s);
  UPDATE painel_entrada.desafios SET criado_em = now() - interval '2 minutes';   -- passou o minuto do convite
  r := painel_entrada.pedido('email_trocar', v_s, '{"email_novo": "eva.nova@exemplo.com.br"}', '10.1.5.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta' ? 'desafio' AND r->'email'->>'para' = 'eva.nova@exemplo.com.br'
     AND r->'email'->>'texto' LIKE '%já entra numa conta%' AND pg_temp.codigo_do_email(r) IS NULL,
    'e-mail que já tem conta: a mesma resposta, e só ele recebe o aviso, sem código';
  r := painel_entrada.pedido('email_confirmar', v_s, jsonb_build_object('desafio', r->'resposta'->>'desafio', 'codigo', '000000'), '10.1.5.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'false', 'o código sorteado para quem já tem conta nunca vale';
  r := painel_entrada.pedido('email_trocar', v_s, '{"email_novo": "Ana.Nova@exemplo.com.br"}', '10.1.5.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'email'->>'para' = 'ana.nova@exemplo.com.br', 'o código vai ao e-mail novo';
  v_des := r->'resposta'->>'desafio';
  ASSERT (painel_entrada.pedido('email_confirmar', v_s2, jsonb_build_object('desafio', v_des, 'codigo', pg_temp.codigo_do_email(r)), '10.1.5.2', 'Mac · Safari'))->'resposta'->>'ok' = 'false',
    'o código só vale na aba que pediu';
  r := painel_entrada.pedido('email_confirmar', v_s, jsonb_build_object('desafio', v_des, 'codigo', pg_temp.codigo_do_email(r)), '10.1.5.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'email'->>'para' = 'ana.nova@exemplo.com.br', 'confirmado: o aviso ao novo ' || r::text;
  ASSERT r->'emails'->0->>'para' = 'ana@exemplo.com.br' AND r->'emails'->0->>'texto' LIKE '%a•••@exemplo.com.br%', 'e o aviso ao antigo, com o novo mascarado';
  ASSERT (painel_entrada.pedido('eu', v_s2, '{}', '10.1.5.2', 'Mac · Safari'))->'resposta'->>'sair' = 'true', 'as outras sessões saem';
  ASSERT (painel_entrada.pedido('eu', v_s, '{}', '10.1.5.1', 'iPad · Safari'))->'resposta'->>'email' = 'ana.nova@exemplo.com.br', 'esta aba fica, com o e-mail novo';
  r := painel_entrada.pedido('entrar_email', NULL, '{"email": "ana@exemplo.com.br"}', '10.1.5.4', 'Mac · Safari');
  ASSERT NOT r ? 'email', 'o e-mail antigo não recebe mais código';
  -- A Central troca o e-mail do dono que perdeu o acesso ao e-mail (o aviso também ao antigo).
  r := painel_entrada.dono_trocar_email((SELECT conta_id FROM painel_entrada.pessoas WHERE id = v_ana), 'ana.outra@exemplo.com.br');
  ASSERT r->'emails'->0->>'para' = 'ana.nova@exemplo.com.br' AND r->'email'->>'para' = 'ana.outra@exemplo.com.br', 'pela Central: convite ao novo e aviso ao antigo';
  ASSERT (SELECT count(*) FROM painel_entrada.passkeys WHERE pessoa_id = v_ana AND removida_em IS NULL) = 0, 'as chaves do e-mail antigo saem';
  -- A Central convida o titular de uma conta nova (a AVX).
  r := painel_entrada.conta_convidar('fabio@exemplo.com.br', 'Casa Exemplo');
  ASSERT r->'email'->>'para' = 'fabio@exemplo.com.br' AND (SELECT papel = 'dono' AND situacao = 'convidada' FROM painel_entrada.pessoas WHERE email = 'fabio@exemplo.com.br'), 'convite da Central ao titular';
  RAISE NOTICE 'ok: trocar o e-mail (o próprio, com código no novo; o da equipe pelo dono; o do dono pela Central), sempre com o aviso ao antigo';
END $$;

-- ===================================================================== 6) perdi o aparelho: tirar as chaves antigas na hora (#112) e sair de todos
DO $$
DECLARE r jsonb; v_carla bigint; v_s text; v_cred bytea := gen_random_bytes(16); v_old bigint; v_id bigint;
BEGIN
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Carla", "email": "carla@exemplo.com.br", "whatsapp": "4733336666", "aceite": true}', '10.1.6.1', 'iPhone · Safari');
  r := painel_entrada.pedido('conta_confirmar', NULL, jsonb_build_object('desafio', r->'resposta'->>'desafio', 'codigo', pg_temp.codigo_do_email(r)), '10.1.6.1', 'iPhone · Safari');
  v_carla := (SELECT id FROM painel_entrada.pessoas WHERE email = 'carla@exemplo.com.br');
  INSERT INTO painel_entrada.passkeys (pessoa_id, credencial, chave_publica, algoritmo, aparelho, criada_em)
  VALUES (v_carla, 'cred-carla-perdido', 'x', -7, 'iPhone · Safari', now() - interval '20 days') RETURNING id INTO v_old;
  -- Perdeu o iPhone: entra pelo código num aparelho novo e ativa o Face ID nele.
  r := painel_entrada.pedido('entrar_email', NULL, '{"email": "carla@exemplo.com.br"}', '10.1.6.2', 'Android · Chrome');
  r := painel_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', r->'resposta'->>'desafio', 'codigo', pg_temp.codigo_do_email(r)), '10.1.6.2', 'Android · Chrome');
  v_s := r->'resposta'->>'sessao';
  ASSERT (painel_entrada.pedido('chaves_antigas_remover', v_s, '{}', '10.1.6.2', 'Android · Chrome'))->'resposta'->>'pedir_faceid' = 'true', 'antes da chave nova, nada sai';
  r := painel_entrada.pedido('passkey_opcoes', v_s, '{}', '10.1.6.2', 'Android · Chrome');
  r := painel_entrada.pedido('passkey_criar', v_s, jsonb_build_object('credencial', painel_entrada.b64url(v_cred), 'chave', pg_temp.chave_falsa(), 'algoritmo', -7,
         'cliente', pg_temp.cliente('webauthn.create', r->'resposta'->>'desafio', 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 69, 0, v_cred)), '10.1.6.2', 'Android · Chrome');
  ASSERT jsonb_array_length(r->'resposta'->'chaves_antigas') = 1, 'a resposta lista a chave antiga';
  r := painel_entrada.pedido('chaves_antigas_remover', v_s, '{}', '10.1.6.2', 'Android · Chrome');
  ASSERT r->'resposta'->>'removidas' = '1' AND r->'email'->>'assunto' LIKE '%antigas removidas', 'a antiga sai, com aviso';
  ASSERT (SELECT removida_em IS NOT NULL FROM painel_entrada.passkeys WHERE id = v_old), 'a chave do aparelho perdido saiu';
  -- Remover a última chave pode no painel (o código continua entrando).
  r := painel_entrada.pedido('seguranca', v_s, '{}', '10.1.6.2', 'Android · Chrome');
  r := painel_entrada.pedido('passkey_remover', v_s, jsonb_build_object('id', r->'resposta'->'chaves'->0->>'id'), '10.1.6.2', 'Android · Chrome');
  ASSERT r->'resposta'->>'ok' = 'true', 'no painel, a última chave também sai';
  -- Esquecer um aparelho e sair de todos.
  r := painel_entrada.pedido('seguranca', v_s, '{}', '10.1.6.2', 'Android · Chrome');
  v_id := (SELECT (a->>'id')::bigint FROM jsonb_array_elements(r->'resposta'->'aparelhos') a WHERE a->>'este' = 'false' LIMIT 1);
  ASSERT (painel_entrada.pedido('aparelho_esquecer', v_s, jsonb_build_object('id', v_id), '10.1.6.2', 'Android · Chrome'))->'resposta'->>'ok' = 'true', 'esquecer um';
  r := painel_entrada.pedido('sair_todos', v_s, '{}', '10.1.6.2', 'Android · Chrome');
  ASSERT r->'resposta'->>'sair' = 'true' AND (SELECT count(*) FROM painel_entrada.lembrancas WHERE pessoa_id = v_carla AND desativado_em IS NULL) = 0, 'sair de todos';
  ASSERT (painel_entrada.pedido('acao_que_nao_existe', NULL, '{}', '', ''))->'resposta'->>'acao_invalida' = 'true', 'ação fora da lista: recusada';
  ASSERT (SELECT count(*) FROM painel_entrada.registro WHERE detalhes::text ~ '\d{6}' AND evento NOT IN ('entrada', 'conta_pedida', 'conta_criada')) = 0, 'o registro nunca guarda o código';
  RAISE NOTICE 'ok: perdi o aparelho (tirar as chaves antigas na hora), remover a última chave, esquecer um e sair de todos';
END $$;

-- ===================================================================== 7) a limpeza: o lead que parou sai depois de lead_dias
DO $$
DECLARE r jsonb;
BEGIN
  UPDATE painel_entrada.leads SET atualizado_em = now() - interval '31 days' WHERE email IN ('bruno@exemplo.com.br', 'ana@exemplo.com.br');
  r := painel_entrada.limpar();
  ASSERT NOT EXISTS (SELECT 1 FROM painel_entrada.leads WHERE email = 'bruno@exemplo.com.br'), 'o lead que parou sai depois de 30 dias';
  ASSERT EXISTS (SELECT 1 FROM painel_entrada.leads WHERE email = 'ana@exemplo.com.br'), 'o lead que virou conta fica';
  RAISE NOTICE 'ok: a limpeza (o lead que parou sai; o que virou conta fica)';
END $$;

-- ===================================================================== 8) a revisão do #113: nada diz quem é cliente, os limites e o lead
DO $$
DECLARE r jsonb; i int; v_s text; v_gil bigint; v_conta bigint; v_des text; v_cod text; v_n int;
BEGIN
  -- O Gil cria uma conta (qualquer um vira dono) e tenta descobrir se a Ana Outra é cliente.
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Gil", "email": "gil@exemplo.com.br", "whatsapp": "4733337777", "aceite": true}', '10.1.8.1', 'Mac · Safari');
  r := painel_entrada.pedido('conta_confirmar', NULL, jsonb_build_object('desafio', r->'resposta'->>'desafio', 'codigo', pg_temp.codigo_do_email(r)), '10.1.8.1', 'Mac · Safari');
  v_s := r->'resposta'->>'sessao';
  v_gil := (SELECT id FROM painel_entrada.pessoas WHERE email = 'gil@exemplo.com.br'); v_conta := (SELECT conta_id FROM painel_entrada.pessoas WHERE id = v_gil);
  -- 1) "Convidar" um e-mail que já tem conta: a mesma resposta de um e-mail livre; a pessoa não muda de conta; o e-mail
  --    que sai é o aviso; e a lista do Gil mostra o convite igual ao de quem não tem conta (saas-standards#113).
  v_n := (SELECT count(*) FROM painel_entrada.pessoas);
  r := painel_entrada.pedido('convidar', v_s, '{"email": "ana.outra@exemplo.com.br"}', '10.1.8.1', 'Mac · Safari');
  ASSERT r->'resposta' = '{"ok": true}'::jsonb AND r->'email'->>'texto' LIKE '%já entra numa conta%', 'convidar quem já tem conta: ok e o aviso ' || r::text;
  ASSERT (SELECT count(*) FROM painel_entrada.pessoas) = v_n AND (SELECT conta_id <> v_conta FROM painel_entrada.pessoas WHERE email = 'ana.outra@exemplo.com.br'), 'nada muda no banco';
  r := painel_entrada.pedido('convidar', v_s, '{"email": "hugo@exemplo.com.br"}', '10.1.8.1', 'Mac · Safari');
  ASSERT r->'resposta' = '{"ok": true}'::jsonb AND r->'email'->>'texto' LIKE '%Você foi convidado%', 'e-mail livre: a mesma resposta, com o convite';
  r := painel_entrada.pedido('pessoas', v_s, '{}', '10.1.8.1', 'Mac · Safari');
  ASSERT (SELECT count(*) FROM jsonb_array_elements(r->'resposta'->'pessoas') e
           WHERE e->>'email' IN ('ana.outra@exemplo.com.br', 'hugo@exemplo.com.br') AND e->>'situacao' = 'convidada' AND e->>'papel' = 'equipe' AND e->>'nome' = '') = 2,
    'na lista, o convidado que já tem conta e o que não tem aparecem iguais ' || r::text;
  -- 1) "Trocar o e-mail" de alguém da equipe para um e-mail que já tem conta: a mesma resposta e o mesmo efeito na lista
  --    (o e-mail antigo sai, o novo aparece como convidado); só o dono do e-mail novo recebe o aviso de que já entra.
  UPDATE painel_entrada.sessoes SET faceid_em = now() WHERE token_hash = painel_entrada.sha(v_s);
  r := painel_entrada.pedido('pessoa_trocar_email', v_s, '{"email_atual": "hugo@exemplo.com.br", "email_novo": "ana.outra@exemplo.com.br"}', '10.1.8.5', 'Mac · Safari');
  ASSERT r->'resposta' = '{"ok": true}'::jsonb AND r->'email'->>'para' = 'ana.outra@exemplo.com.br' AND r->'email'->>'texto' LIKE '%já entra numa conta%'
     AND r->'emails'->0->>'para' = 'hugo@exemplo.com.br', 'troca para quem já tem conta: a mesma resposta, e o aviso ao antigo ' || r::text;
  ASSERT (SELECT situacao = 'removida' FROM painel_entrada.pessoas WHERE email = 'hugo@exemplo.com.br'), 'o e-mail antigo sai, como numa troca';
  ASSERT (SELECT conta_id <> v_conta FROM painel_entrada.pessoas WHERE email = 'ana.outra@exemplo.com.br' AND situacao <> 'removida'), 'a Ana Outra não muda de conta';
  r := painel_entrada.pedido('pessoas', v_s, '{}', '10.1.8.1', 'Mac · Safari');
  ASSERT NOT r->'resposta'->'pessoas' @> '[{"email": "hugo@exemplo.com.br"}]' AND r->'resposta'->'pessoas' @> '[{"email": "ana.outra@exemplo.com.br", "situacao": "convidada"}]',
    'na lista: o Hugo saiu e o e-mail novo aparece como convidado ' || r::text;
  ASSERT (SELECT e->>'id' FROM jsonb_array_elements(r->'resposta'->'pessoas') e WHERE e->>'email' = 'ana.outra@exemplo.com.br') ~ '^[A-Za-z0-9_-]{16}$',
    'o convite pendente da troca tem um id sorteado';
  -- 2) Os limites: o mesmo e-mail (1 por minuto) e o teto de 20 convites por dia por conta.
  r := painel_entrada.pedido('convidar', v_s, '{"email": "hugo@exemplo.com.br"}', '10.1.8.1', 'Mac · Safari');
  ASSERT r->'resposta'->>'limite' = 'true', 'convidar de novo antes de 1 minuto: limite';
  FOR i IN 1..17 LOOP
    r := painel_entrada.pedido('convidar', v_s, jsonb_build_object('email', 'p' || i || '@exemplo.com.br'), '10.1.8.' || (10 + i), 'Mac · Safari');
    ASSERT r->'resposta'->>'ok' = 'true', 'convite ' || i || ' ' || r::text;
  END LOOP;
  r := painel_entrada.pedido('convidar', v_s, '{"email": "p99@exemplo.com.br"}', '10.1.8.99', 'Mac · Safari');
  ASSERT r->'resposta'->>'limite' = 'true' AND r->'resposta'->>'por_conta' = 'true', '20 convites (e trocas) por dia por conta ' || r::text;
  ASSERT NOT EXISTS (SELECT 1 FROM painel_entrada.pessoas WHERE email = 'p99@exemplo.com.br'), 'o 21º não grava ninguém';
  -- O limite vale igual para o convite pendente (quem já tem conta): nada grava depois do teto.
  ASSERT (SELECT count(*) FROM painel_entrada.convites WHERE conta_id = v_conta AND fim_em IS NULL) = 1, 'um convite pendente só, renovado';
  RAISE NOTICE 'ok: 8.1 e 8.2 o convidar e a troca pelo dono não dizem quem é cliente e têm limite (e-mail, IP e 20 por dia por conta)';

  -- 3) O "Criar conta" de novo, com outro nome e outro WhatsApp, não muda o lead antes do código certo.
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Iara", "email": "iara@exemplo.com.br", "whatsapp": "4733338888", "aceite": true}', '10.1.8.2', 'Mac · Safari');
  UPDATE painel_entrada.desafios SET criado_em = now() - interval '2 minutes' WHERE email_hash = painel_entrada.sha('iara@exemplo.com.br');
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Outro Nome", "email": "iara@exemplo.com.br", "whatsapp": "4799990000", "aceite": true}', '10.1.8.3', 'Mac · Safari');
  ASSERT (SELECT nome = 'Iara' AND whatsapp = '4733338888' FROM painel_entrada.leads WHERE email = 'iara@exemplo.com.br'), 'o pedido sem código não sobrescreve o lead';
  v_des := r->'resposta'->>'desafio'; v_cod := pg_temp.codigo_do_email(r);
  r := painel_entrada.pedido('conta_confirmar', NULL, jsonb_build_object('desafio', v_des, 'codigo', v_cod), '10.1.8.3', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'o código certo cria a conta';
  ASSERT (SELECT nome = 'Outro Nome' AND whatsapp = '4799990000' FROM painel_entrada.leads WHERE email = 'iara@exemplo.com.br')
     AND (SELECT nome = 'Outro Nome' AND whatsapp = '4799990000' FROM painel_entrada.pessoas WHERE email = 'iara@exemplo.com.br'),
    'com o código certo, os dados deste pedido vão ao lead e à conta';
  RAISE NOTICE 'ok: 8.3 o lead só muda com o código certo';

  -- 5) O teto por IP do desafio da passkey e a lembrança errada que conta erro.
  INSERT INTO painel_entrada.desafios (para, token_hash, expira_em, ip) SELECT 'passkey', painel_entrada.sha('k' || g), now(), '10.1.8.200' FROM generate_series(1, 60) g;
  ASSERT (painel_entrada.pedido('passkey_desafio', NULL, '{}', '10.1.8.200', 'Mac · Safari'))->'resposta'->>'limite' = 'true', '60 desafios por hora do mesmo IP: limite';
  PERFORM painel_entrada.pedido('retomar', NULL, jsonb_build_object('lembranca', repeat('a', 64)), '10.1.8.201', 'Mac · Safari');
  ASSERT (SELECT count(*) FROM painel_entrada.registro WHERE evento = 'erro' AND ip = '10.1.8.201') = 1, 'a lembrança errada conta erro no IP';
  RAISE NOTICE 'ok: 8.5 o teto por IP da passkey e a lembrança errada';
END $$;

-- ===================================================================== 9) remover alguém da equipe e o e-mail livre de novo
DO $$
DECLARE r jsonb; v_lia text; v_mo text; v_rui text; v_tom text; v_lembr text; v_conta_lia bigint; v_rui_id bigint; v_id text;
BEGIN
  -- Duas contas: a da Lia e a do Mo. O Mo convida o Tom, e o Tom entra (fica ativo na conta do Mo).
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Lia", "email": "lia@exemplo.com.br", "whatsapp": "4733331111", "aceite": true}', '10.1.9.1', 'iPad · Safari');
  v_lia := (painel_entrada.pedido('conta_confirmar', NULL, jsonb_build_object('desafio', r->'resposta'->>'desafio', 'codigo', pg_temp.codigo_do_email(r)), '10.1.9.1', 'iPad · Safari'))->'resposta'->>'sessao';
  v_conta_lia := (SELECT conta_id FROM painel_entrada.pessoas WHERE email = 'lia@exemplo.com.br');
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Mo", "email": "mo@exemplo.com.br", "whatsapp": "4733332222", "aceite": true}', '10.1.9.2', 'iPad · Safari');
  v_mo := (painel_entrada.pedido('conta_confirmar', NULL, jsonb_build_object('desafio', r->'resposta'->>'desafio', 'codigo', pg_temp.codigo_do_email(r)), '10.1.9.2', 'iPad · Safari'))->'resposta'->>'sessao';
  PERFORM painel_entrada.pedido('convidar', v_mo, '{"email": "tom@exemplo.com.br"}', '10.1.9.2', 'iPad · Safari');
  UPDATE painel_entrada.desafios SET criado_em = now() - interval '2 minutes' WHERE email_hash = painel_entrada.sha('tom@exemplo.com.br');
  r := painel_entrada.pedido('entrar_email', NULL, '{"email": "tom@exemplo.com.br"}', '10.1.9.3', 'iPhone · Safari');
  v_tom := (painel_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', r->'resposta'->>'desafio', 'codigo', pg_temp.codigo_do_email(r)), '10.1.9.3', 'iPhone · Safari'))->'resposta'->>'sessao';
  ASSERT v_tom IS NOT NULL, 'o Tom entra na conta do Mo';

  -- A Lia convida o Rui (sem conta) e o Tom (já entra na conta do Mo): os dois aparecem iguais, como convidados.
  PERFORM painel_entrada.pedido('convidar', v_lia, '{"email": "rui@exemplo.com.br"}', '10.1.9.1', 'iPad · Safari');
  UPDATE painel_entrada.desafios SET criado_em = now() - interval '2 minutes' WHERE email_hash = painel_entrada.sha('tom@exemplo.com.br');
  r := painel_entrada.pedido('convidar', v_lia, '{"email": "tom@exemplo.com.br"}', '10.1.9.1', 'iPad · Safari');
  ASSERT r->'resposta' = '{"ok": true}'::jsonb, 'convidar o Tom: a mesma resposta';
  r := painel_entrada.pedido('pessoas', v_lia, '{}', '10.1.9.1', 'iPad · Safari');
  ASSERT r->'resposta'->'pessoas' @> '[{"email": "rui@exemplo.com.br", "situacao": "convidada", "papel": "equipe", "nome": ""}, {"email": "tom@exemplo.com.br", "situacao": "convidada", "papel": "equipe", "nome": ""}]',
    'o convidado que já tem conta aparece igual ' || r::text;
  ASSERT (SELECT count(DISTINCT (SELECT array_agg(k ORDER BY k) FROM jsonb_object_keys(e) k)) FROM jsonb_array_elements(r->'resposta'->'pessoas') e) = 1, 'os mesmos campos em todos';
  -- A resposta é igual nos dois casos (saas-standards#114): tirando o e-mail e o id, os valores batem, e o id dos dois é
  -- um sorteado do mesmo formato, que não diz de qual tabela veio.
  ASSERT (SELECT count(DISTINCT (e - 'email' - 'id')) FROM jsonb_array_elements(r->'resposta'->'pessoas') e
           WHERE e->>'email' IN ('rui@exemplo.com.br', 'tom@exemplo.com.br')) = 1, 'o Rui (sem conta) e o Tom (com conta) iguais ' || r::text;
  ASSERT (SELECT bool_and(e->>'id' ~ '^[A-Za-z0-9_-]{16}$') FROM jsonb_array_elements(r->'resposta'->'pessoas') e), 'todo id é sorteado, no mesmo formato';
  ASSERT (SELECT array_agg(x.e->>'email' ORDER BY x.n) FROM jsonb_array_elements(r->'resposta'->'pessoas') WITH ORDINALITY x(e, n)) =
         ARRAY['lia@exemplo.com.br', 'rui@exemplo.com.br', 'tom@exemplo.com.br']::text[], 'a ordem é o dono e depois o e-mail, não a data';

  -- O Rui entra e ativa uma chave; fica com o aparelho lembrado.
  UPDATE painel_entrada.desafios SET criado_em = now() - interval '2 minutes' WHERE email_hash = painel_entrada.sha('rui@exemplo.com.br');
  r := painel_entrada.pedido('entrar_email', NULL, '{"email": "rui@exemplo.com.br"}', '10.1.9.4', 'iPhone · Safari');
  r := painel_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', r->'resposta'->>'desafio', 'codigo', pg_temp.codigo_do_email(r)), '10.1.9.4', 'iPhone · Safari');
  v_rui := r->'resposta'->>'sessao'; v_lembr := r->'resposta'->>'lembranca';
  PERFORM painel_entrada.pedido('lembranca_usada', NULL, jsonb_build_object('lembranca', v_lembr), '10.1.9.4', 'iPhone · Safari');
  v_rui_id := (SELECT id FROM painel_entrada.pessoas WHERE email = 'rui@exemplo.com.br' AND situacao = 'ativa');
  UPDATE painel_entrada.pessoas SET aceite_em = now() WHERE id = v_rui_id;   -- o aceite do primeiro acesso (testado no bloco dos Termos)
  INSERT INTO painel_entrada.passkeys (pessoa_id, credencial, chave_publica, algoritmo, aparelho) VALUES (v_rui_id, 'cred-rui', pg_temp.chave_falsa(), -7, 'iPhone');

  -- Os casos de erro: sem a confirmação recente, pede o Face ID; quem é da equipe não remove; o dono não sai por aqui.
  UPDATE painel_entrada.sessoes SET criada_em = now() - interval '1 hour', faceid_em = NULL WHERE token_hash = painel_entrada.sha(v_lia);
  r := painel_entrada.pedido('pessoa_remover', v_lia, jsonb_build_object('id', (SELECT ref FROM painel_entrada.pessoas WHERE id = v_rui_id)), '10.1.9.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'pedir_faceid' = 'true', 'remover pede o Face ID ' || r::text;
  ASSERT (painel_entrada.pedido('pessoa_remover', v_rui, jsonb_build_object('id', (SELECT ref FROM painel_entrada.pessoas WHERE id = v_rui_id)), '10.1.9.4', 'iPhone · Safari'))->'resposta'->>'so_dono' = 'true', 'só o dono remove';
  UPDATE painel_entrada.sessoes SET faceid_em = now() WHERE token_hash = painel_entrada.sha(v_lia);
  ASSERT (painel_entrada.pedido('pessoa_remover', v_lia, jsonb_build_object('id', (SELECT ref FROM painel_entrada.pessoas WHERE email = 'lia@exemplo.com.br')), '10.1.9.1', 'iPad · Safari'))->'resposta'->>'nao_achou' = 'true', 'o dono não se remove';
  ASSERT (painel_entrada.pedido('pessoa_remover', v_lia, jsonb_build_object('id', (SELECT ref FROM painel_entrada.pessoas WHERE email = 'tom@exemplo.com.br' AND situacao = 'ativa')), '10.1.9.1', 'iPad · Safari'))->'resposta'->>'nao_achou' = 'true', 'nem alguém de outra conta';

  -- O caso normal: a Lia remove o Rui, que perde a entrada na hora (a sessão, o aparelho lembrado e a chave) e recebe o aviso.
  r := painel_entrada.pedido('pessoa_remover', v_lia, jsonb_build_object('id', (SELECT ref FROM painel_entrada.pessoas WHERE id = v_rui_id)), '10.1.9.1', 'iPad · Safari');
  ASSERT r->'resposta' = '{"ok": true}'::jsonb AND r->'email'->>'para' = 'rui@exemplo.com.br' AND r->'email'->>'assunto' LIKE '%saiu da equipe', 'remover: ok e o aviso ' || r::text;
  ASSERT (painel_entrada.pedido('eu', v_rui, '{}', '10.1.9.4', 'iPhone · Safari'))->'resposta'->>'sair' = 'true', 'a sessão do Rui cai na hora';
  ASSERT (painel_entrada.pedido('retomar', NULL, jsonb_build_object('lembranca', v_lembr), '10.1.9.4', 'iPhone · Safari'))->'resposta'->>'ok' = 'false', 'o aparelho lembrado não abre mais';
  ASSERT painel_entrada.passkey_chave('cred-rui') = '{}'::jsonb, 'a chave do Rui sai';
  ASSERT NOT (painel_entrada.pedido('pessoas', v_lia, '{}', '10.1.9.1', 'iPad · Safari'))->'resposta'->'pessoas' @> '[{"email": "rui@exemplo.com.br"}]', 'o Rui sai da lista';
  ASSERT EXISTS (SELECT 1 FROM painel_entrada.registro WHERE evento = 'pessoa_removida' AND pessoa_id = v_rui_id), 'o registro guarda o histórico';

  -- O e-mail fica livre: a Lia convida o Rui de novo; o convite nunca usado sai sem aviso; e o Rui cria a conta dele.
  UPDATE painel_entrada.desafios SET criado_em = now() - interval '2 minutes' WHERE email_hash = painel_entrada.sha('rui@exemplo.com.br');
  r := painel_entrada.pedido('convidar', v_lia, '{"email": "rui@exemplo.com.br"}', '10.1.9.1', 'iPad · Safari');
  ASSERT r->'email'->>'texto' LIKE '%Você foi convidado%', 'o e-mail removido pode ser convidado de novo ' || r::text;
  v_id := (SELECT ref FROM painel_entrada.pessoas WHERE email = 'rui@exemplo.com.br' AND situacao = 'convidada');
  r := painel_entrada.pedido('pessoa_remover', v_lia, jsonb_build_object('id', v_id), '10.1.9.1', 'iPad · Safari');
  ASSERT r->'resposta' = '{"ok": true}'::jsonb AND NOT r ? 'email', 'tirar um convite não usado: sem aviso';
  UPDATE painel_entrada.desafios SET criado_em = now() - interval '2 minutes' WHERE email_hash = painel_entrada.sha('rui@exemplo.com.br');
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Rui", "email": "rui@exemplo.com.br", "whatsapp": "4733334444", "aceite": true}', '10.1.9.5', 'iPhone · Safari');
  ASSERT r->'email'->>'assunto' LIKE '%código para criar a conta%', 'o e-mail removido cria conta ' || r::text;
  r := painel_entrada.pedido('conta_confirmar', NULL, jsonb_build_object('desafio', r->'resposta'->>'desafio', 'codigo', pg_temp.codigo_do_email(r)), '10.1.9.5', 'iPhone · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND (SELECT papel = 'dono' AND conta_id <> v_conta_lia FROM painel_entrada.pessoas WHERE email = 'rui@exemplo.com.br' AND situacao = 'ativa'), 'o Rui é dono da conta nova';
  RAISE NOTICE 'ok: 9.1 remover alguém da equipe (o normal, os erros e o pedido do Face ID); a entrada cai na hora; o e-mail fica livre';

  -- O convite pendente do Tom: o Mo remove o Tom; o e-mail fica livre e o convite da Lia, ainda no prazo, vira de verdade.
  UPDATE painel_entrada.sessoes SET faceid_em = now() WHERE token_hash = painel_entrada.sha(v_mo);
  r := painel_entrada.pedido('pessoa_remover', v_mo, jsonb_build_object('id', (SELECT ref FROM painel_entrada.pessoas WHERE email = 'tom@exemplo.com.br' AND situacao = 'ativa')), '10.1.9.2', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'o Mo remove o Tom';
  UPDATE painel_entrada.desafios SET criado_em = now() - interval '2 minutes' WHERE email_hash = painel_entrada.sha('tom@exemplo.com.br');
  r := painel_entrada.pedido('entrar_email', NULL, '{"email": "tom@exemplo.com.br"}', '10.1.9.6', 'iPhone · Safari');
  r := painel_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', r->'resposta'->>'desafio', 'codigo', pg_temp.codigo_do_email(r)), '10.1.9.6', 'iPhone · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND (SELECT conta_id = v_conta_lia FROM painel_entrada.pessoas WHERE email = 'tom@exemplo.com.br' AND situacao = 'ativa'),
    'o convite pendente vira de verdade quando o e-mail fica livre ' || r::text;
  ASSERT NOT EXISTS (SELECT 1 FROM painel_entrada.convites WHERE email = 'tom@exemplo.com.br' AND fim_em IS NULL), 'o convite pendente sai da tabela';
  -- A troca comum sorteia outro id, como a troca para um e-mail que já tem conta (que vira convite pendente): iguais na lista.
  v_id := (SELECT ref FROM painel_entrada.pessoas WHERE email = 'tom@exemplo.com.br' AND situacao = 'ativa');
  UPDATE painel_entrada.sessoes SET faceid_em = now() WHERE token_hash = painel_entrada.sha(v_lia);
  r := painel_entrada.pedido('pessoa_trocar_email', v_lia, '{"email_atual": "tom@exemplo.com.br", "email_novo": "tom2@exemplo.com.br"}', '10.1.9.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND (SELECT ref <> v_id FROM painel_entrada.pessoas WHERE email = 'tom2@exemplo.com.br'), 'a troca sorteia outro id';
  -- Tirar um convite pendente (o id sorteado da lista).
  UPDATE painel_entrada.desafios SET criado_em = now() - interval '2 minutes' WHERE email_hash = painel_entrada.sha('mo@exemplo.com.br');
  PERFORM painel_entrada.pedido('convidar', v_lia, '{"email": "mo@exemplo.com.br"}', '10.1.9.1', 'iPad · Safari');
  v_id := (SELECT e->>'id' FROM jsonb_array_elements((painel_entrada.pedido('pessoas', v_lia, '{}', '10.1.9.1', 'iPad · Safari'))->'resposta'->'pessoas') e WHERE e->>'email' = 'mo@exemplo.com.br');
  ASSERT v_id ~ '^[A-Za-z0-9_-]{16}$', 'o convite pendente tem um id sorteado, como o de qualquer pessoa';
  ASSERT (painel_entrada.pedido('pessoa_remover', v_mo, jsonb_build_object('id', v_id), '10.1.9.2', 'iPad · Safari'))->'resposta'->>'nao_achou' = 'true', 'o Mo não tira o convite da conta da Lia';
  ASSERT (painel_entrada.pedido('pessoa_remover', v_lia, jsonb_build_object('id', v_id), '10.1.9.1', 'iPad · Safari'))->'resposta' = '{"ok": true}'::jsonb, 'a Lia tira o convite pendente';
  ASSERT NOT (painel_entrada.pedido('pessoas', v_lia, '{}', '10.1.9.1', 'iPad · Safari'))->'resposta'->'pessoas' @> '[{"email": "mo@exemplo.com.br"}]', 'o convite sai da lista';
  -- O convite que venceu sem uso também não trava o e-mail.
  UPDATE painel_entrada.desafios SET criado_em = now() - interval '2 minutes' WHERE email_hash = painel_entrada.sha('vel@exemplo.com.br');
  PERFORM painel_entrada.pedido('convidar', v_lia, '{"email": "vel@exemplo.com.br"}', '10.1.9.1', 'iPad · Safari');
  UPDATE painel_entrada.pessoas SET convite_ate = now() - interval '1 minute' WHERE email = 'vel@exemplo.com.br';
  UPDATE painel_entrada.desafios SET criado_em = now() - interval '2 minutes' WHERE email_hash = painel_entrada.sha('vel@exemplo.com.br');
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Vel", "email": "vel@exemplo.com.br", "whatsapp": "4733335555", "aceite": true}', '10.1.9.7', 'iPhone · Safari');
  ASSERT r->'email'->>'assunto' LIKE '%código para criar a conta%', 'o convite vencido não trava o e-mail ' || r::text;
  -- A limpeza tira a pessoa removida depois de 12 meses, quando nada mais aponta para ela.
  UPDATE painel_entrada.pessoas SET removida_em = now() - interval '13 months' WHERE id = v_rui_id;
  DELETE FROM painel_entrada.passkeys WHERE pessoa_id = v_rui_id; DELETE FROM painel_entrada.lembrancas WHERE pessoa_id = v_rui_id;
  DELETE FROM painel_entrada.sessoes WHERE pessoa_id = v_rui_id; DELETE FROM painel_entrada.desafios WHERE pessoa_id = v_rui_id;
  PERFORM painel_entrada.limpar();
  ASSERT NOT EXISTS (SELECT 1 FROM painel_entrada.pessoas WHERE id = v_rui_id), 'a limpeza tira a pessoa removida há 12 meses';
  RAISE NOTICE 'ok: 9.2 o convite pendente (igual na lista, vira de verdade com o e-mail livre, sai pelo "Remover"), o convite vencido e a limpeza';
END $$;

-- ===================================================================== os Termos do convidado e a retomada do "Criar conta" (#113, 21/12/2026)
DO $$
DECLARE r jsonb; v_des text; v_cod text; v_s text; v_p painel_entrada.pessoas; v_aceite text := painel_entrada.cfg('aceite');
BEGIN
  -- 1) O convidado (aqui, o titular que a Central convidou) aceita os Termos no primeiro acesso, antes de tudo.
  PERFORM painel_entrada.conta_convidar('olivia@exemplo.com.br', 'Casa Exemplo');
  r := painel_entrada.pedido('entrar_email', NULL, '{"email": "olivia@exemplo.com.br"}', '10.1.20.1', 'iPad · Safari');
  r := painel_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', r->'resposta'->>'desafio', 'codigo', pg_temp.codigo_do_email(r)), '10.1.20.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'o convidado entra pelo código ' || r::text;
  v_s := r->'resposta'->>'sessao';
  r := painel_entrada.pedido('eu', v_s, '{}', '10.1.20.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta'->>'aceitar_termos' = 'true', 'o "eu" diz que falta o aceite';
  r := painel_entrada.pedido('seguranca', v_s, '{}', '10.1.20.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'aceitar_termos' = 'true' AND r->'resposta'->>'ok' = 'false', 'sem o aceite, nada mais anda';
  r := painel_entrada.pedido('passkey_opcoes', v_s, '{}', '10.1.20.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'aceitar_termos' = 'true', 'nem o Face ID antes do aceite';
  r := painel_entrada.pedido('aceitar_termos', v_s, '{"aceite": false}', '10.1.20.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'aceite_falta' = 'true', 'sem a marca, não aceita';
  r := painel_entrada.pedido('aceitar_termos', v_s, '{"aceite": true}', '10.1.20.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'aceitou';
  SELECT * INTO v_p FROM painel_entrada.pessoas WHERE email = 'olivia@exemplo.com.br';
  ASSERT v_p.aceite_em IS NOT NULL AND v_p.aceite_versao = v_aceite, 'grava quando e as versões aceitas';
  ASSERT EXISTS (SELECT 1 FROM painel_entrada.registro WHERE evento = 'aceite' AND pessoa_id = v_p.id), 'o aceite fica no registro';
  r := painel_entrada.pedido('eu', v_s, '{}', '10.1.20.1', 'iPad · Safari');
  ASSERT r->'resposta'->>'aceitar_termos' = 'false', 'depois do aceite, o "eu" não pede mais';
  ASSERT (painel_entrada.pedido('seguranca', v_s, '{}', '10.1.20.1', 'iPad · Safari'))->'resposta'->>'ok' = 'true', 'e o resto anda';
  ASSERT NOT EXISTS (SELECT 1 FROM painel_entrada.pessoas WHERE papel = 'dono' AND aceite_em IS NULL
                       AND conta_id IN (SELECT id FROM painel_entrada.contas WHERE origem = 'criar_conta')), 'quem criou a conta já aceitou';
  RAISE NOTICE 'ok: o convidado aceita os Termos no primeiro acesso, antes de tudo';

  -- 2) Quem parou no código do "Criar conta" retoma de onde parou pelo Entrar: o código termina a conta.
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Lua", "email": "lua@exemplo.com.br", "whatsapp": "4733331111", "aceite": true}', '10.1.20.2', 'iPhone · Safari');
  ASSERT (SELECT etapa FROM painel_entrada.leads WHERE email = 'lua@exemplo.com.br') = 'comecou', 'parou no código';
  r := painel_entrada.pedido('entrar_email', NULL, '{"email": "lua@exemplo.com.br"}', '10.1.20.3', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta' ? 'desafio' AND r->'email'->>'assunto' LIKE '%terminar a conta%', 'o Entrar manda o código que termina a conta';
  ASSERT (SELECT array_agg(k ORDER BY k) FROM jsonb_object_keys(r->'resposta') k)
       = (SELECT array_agg(k ORDER BY k) FROM jsonb_object_keys((painel_entrada.pedido('entrar_email', NULL, '{"email": "ninguem@exemplo.com.br"}', '10.1.20.9', 'Mac · Safari'))->'resposta') k),
    'a página recebe a mesma resposta de um e-mail sem conta';
  v_des := r->'resposta'->>'desafio'; v_cod := pg_temp.codigo_do_email(r);
  r := painel_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo', '000000'), '10.1.20.3', 'Mac · Safari');
  ASSERT r->'resposta'->>'errado' = 'true' OR r->'resposta'->>'ok' = 'false', 'o código errado não cria a conta';
  r := painel_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', v_des, 'codigo', v_cod), '10.1.20.3', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta' ? 'sessao', 'o código certo cria a conta ' || r::text;
  SELECT * INTO v_p FROM painel_entrada.pessoas WHERE email = 'lua@exemplo.com.br';
  -- O lead foi digitado antes de alguém provar o e-mail (talvez por outra pessoa): nada dele passa à conta.
  ASSERT v_p.papel = 'dono' AND v_p.nome = '' AND v_p.whatsapp = '' AND v_p.aceite_em IS NULL AND v_p.aceite_versao = '',
    'na retomada, a conta nasce sem o nome, o WhatsApp e o aceite do lead';
  ASSERT (SELECT etapa FROM painel_entrada.leads WHERE email = 'lua@exemplo.com.br') = 'conta_criada', 'o lead vira conta';
  ASSERT (painel_entrada.pedido('eu', r->'resposta'->>'sessao', '{}', '10.1.20.3', 'Mac · Safari'))->'resposta'->>'aceitar_termos' = 'true', 'a retomada pede o aceite no primeiro acesso';
  -- Mesmo com as versões trocadas depois do primeiro passo, a retomada pede o aceite.
  r := painel_entrada.pedido('conta_pedir', NULL, '{"nome": "Noa", "email": "noa@exemplo.com.br", "whatsapp": "4733332222", "aceite": true}', '10.1.20.4', 'iPhone · Safari');
  UPDATE painel_entrada.config SET valor = 'Termos v2 · Política de Privacidade v2' WHERE chave = 'aceite';
  r := painel_entrada.pedido('entrar_email', NULL, '{"email": "noa@exemplo.com.br"}', '10.1.20.5', 'Mac · Safari');
  r := painel_entrada.pedido('entrar_codigo', NULL, jsonb_build_object('desafio', r->'resposta'->>'desafio', 'codigo', pg_temp.codigo_do_email(r)), '10.1.20.5', 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true', 'cria a conta';
  ASSERT (painel_entrada.pedido('eu', r->'resposta'->>'sessao', '{}', '10.1.20.5', 'Mac · Safari'))->'resposta'->>'aceitar_termos' = 'true', 'versões novas: pede o aceite';
  UPDATE painel_entrada.config SET valor = v_aceite WHERE chave = 'aceite';
  -- O e-mail que já tem conta continua no código de entrar, nunca no da retomada.
  r := painel_entrada.pedido('entrar_email', NULL, '{"email": "lua@exemplo.com.br"}', '10.1.20.6', 'Mac · Safari');
  ASSERT r->'email'->>'assunto' LIKE '%código de entrada%', 'quem já tem conta recebe o código de entrar';
  RAISE NOTICE 'ok: quem parou no "Criar conta" retoma pelo Entrar (o código termina a conta, sem os dados nem o aceite do lead)';
END $$;

-- ===================================================================== a passkey e o bloqueio (saas-standards#111, decisão de 21/12/2026)
-- Só conta erro o pedido que gastou um desafio válido, e o bloqueio (do aparelho ou do IP) nunca para a passkey certa.
DO $$
DECLARE r jsonb; v_cred text; v_cont bigint; v_chal text; v_ip text := '10.9.9.9';
BEGIN
  SELECT k.credencial, k.contador INTO v_cred, v_cont FROM painel_entrada.passkeys k JOIN painel_entrada.pessoas p ON p.id = k.pessoa_id
   WHERE k.removida_em IS NULL AND painel_entrada.pode_entrar(p.id) ORDER BY k.id LIMIT 1;
  IF v_cred IS NULL THEN   -- as chaves dos blocos de cima já saíram: uma chave nova para quem ainda entra
    v_cred := painel_entrada.b64url(gen_random_bytes(16)); v_cont := 0;
    INSERT INTO painel_entrada.passkeys (pessoa_id, credencial, chave_publica, algoritmo)
    SELECT p.id, v_cred, pg_temp.chave_falsa(), -7 FROM painel_entrada.pessoas p WHERE painel_entrada.pode_entrar(p.id) ORDER BY p.id LIMIT 1;
  END IF;
  ASSERT v_cred IS NOT NULL, 'há uma passkey para o teste';
  -- 1) Sem desafio válido (inventado, ou sem o clientDataJSON): recusa e não conta erro, nem com 100 pedidos.
  FOR i IN 1..100 LOOP
    r := painel_entrada.passkey_entrar(jsonb_build_object('credencial', v_cred,
           'cliente', pg_temp.cliente('webauthn.get', 'inventado' || i, 'https://exemplo.com.br'),
           'autenticador', pg_temp.autenticador('exemplo.com.br', 5, 0, NULL)), true, NULL, v_ip, 'Mac · Safari');
    ASSERT r->'resposta'->>'ok' = 'false', 'sem desafio válido: recusa';
  END LOOP;
  r := painel_entrada.passkey_entrar('{"credencial": "x"}', true, NULL, v_ip, 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'false', 'credencial qualquer, sem nada: recusa';
  ASSERT (SELECT count(*) FROM painel_entrada.registro WHERE evento = 'erro' AND ip = v_ip) = 0, 'o pedido sem desafio não conta erro';
  -- 2) O desafio gasto com a resposta errada conta 1 erro; o mesmo desafio de novo é recusado e não conta outra vez.
  r := painel_entrada.pedido('passkey_desafio', NULL, '{}', v_ip, 'Mac · Safari'); v_chal := r->'resposta'->>'desafio';
  r := painel_entrada.passkey_entrar(jsonb_build_object('credencial', v_cred, 'cliente', pg_temp.cliente('webauthn.get', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 5, v_cont::int + 1, NULL)), false, NULL, v_ip, 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'false', 'assinatura errada: recusa';
  r := painel_entrada.passkey_entrar(jsonb_build_object('credencial', v_cred, 'cliente', pg_temp.cliente('webauthn.get', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 5, v_cont::int + 1, NULL)), true, NULL, v_ip, 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'false', 'o desafio gasto não vale de novo';
  ASSERT (SELECT count(*) FROM painel_entrada.registro WHERE evento = 'erro' AND ip = v_ip) = 1, 'só o desafio gasto conta erro, uma vez';
  -- 3) O IP bloqueado (50 erros em 15 minutos) para o código, mas a passkey certa entra.
  INSERT INTO painel_entrada.registro (evento, detalhes, ip) SELECT 'erro', '{"motivo": "teste"}', v_ip FROM generate_series(1, 49);
  ASSERT painel_entrada.bloqueado_ate(v_ip, NULL, NULL) IS NOT NULL, 'o IP ficou bloqueado';
  r := painel_entrada.pedido('passkey_desafio', NULL, '{}', v_ip, 'Mac · Safari'); v_chal := r->'resposta'->>'desafio';
  ASSERT r->'resposta'->>'ok' = 'true', 'o IP bloqueado ainda recebe o desafio da passkey';
  r := painel_entrada.passkey_entrar(jsonb_build_object('credencial', v_cred, 'cliente', pg_temp.cliente('webauthn.get', v_chal, 'https://exemplo.com.br'),
         'autenticador', pg_temp.autenticador('exemplo.com.br', 5, v_cont::int + 1, NULL)), true, NULL, v_ip, 'Mac · Safari');
  ASSERT r->'resposta'->>'ok' = 'true' AND r->'resposta' ? 'sessao', 'o bloqueio do IP não para a passkey certa ' || r::text;
  DELETE FROM painel_entrada.registro WHERE ip = v_ip;
  RAISE NOTICE 'ok: a passkey e o bloqueio (só o desafio gasto conta erro; o bloqueio nunca para a passkey)';
END $$;
\echo 'Todos os testes do kit do painel passaram.'
