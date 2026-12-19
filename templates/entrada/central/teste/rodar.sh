#!/usr/bin/env bash
# Kit da Central (ADR 0022): roda o teste do SQL num Postgres local e temporário (nada fica depois).
# Uso: bash templates/entrada/central/teste/rodar.sh   (precisa do Postgres 14 ou mais novo instalado: initdb, pg_ctl, psql;
#      o Postgres não roda como root: num contêiner, use su postgres -c "bash …/rodar.sh")
set -euo pipefail
aqui="$(cd "$(dirname "$0")" && pwd)"
kit="$(dirname "$aqui")"
bin="$(dirname "$(command -v pg_ctl 2>/dev/null || ls -d /usr/lib/postgresql/*/bin/pg_ctl | tail -1)")"
pasta="$(mktemp -d)"
trap '"$bin/pg_ctl" -D "$pasta/dados" -m immediate stop >/dev/null 2>&1 || true; rm -rf -- "$pasta"' EXIT
# A atualização: o SQL da main (o que uma empresa já rodou) e depois o novo, para pegar coluna nova que um COMMENT ou uma
# função usa antes do ADD COLUMN. Sem o git (por exemplo, numa cópia fora do repositório), passe o arquivo antigo em
# SQL_ANTERIOR=/caminho/do/NNN_central_entrada.sql.
anterior="${SQL_ANTERIOR:-}"
if [ -z "$anterior" ]; then
  anterior="$pasta/anterior.sql"
  git -C "$kit" show "origin/main:templates/entrada/central/sql/NNN_central_entrada.sql" > "$anterior" 2>/dev/null \
    || { echo "Sem o SQL da main (o git não achou origin/main): rode no repositório ou passe SQL_ANTERIOR=…" >&2; exit 1; }
fi
"$bin/initdb" -D "$pasta/dados" -U teste -A trust >/dev/null
"$bin/pg_ctl" -D "$pasta/dados" -o "-k $pasta -c listen_addresses=''" -l "$pasta/log" start >/dev/null
psql=(psql -h "$pasta" -U teste -d postgres -v ON_ERROR_STOP=1 -q)
"${psql[@]}" -c "CREATE DATABASE kit_teste;"
psql=(psql -h "$pasta" -U teste -d kit_teste -v ON_ERROR_STOP=1 -q)
"${psql[@]}" -1 -f "$kit/sql/NNN_central_entrada.sql"
"${psql[@]}" -1 -f "$kit/sql/NNN_central_entrada.sql"   # pode rodar de novo
"${psql[@]}" -f "$aqui/teste.sql"
# A corrida: dois "Remover" ao mesmo tempo, de dois aparelhos da mesma pessoa, com 2 chaves. Sem a trava, os dois
# contavam 2 e a conta ficava sem nenhuma; com ela, o segundo espera o primeiro e recebe "a última não sai".
"${psql[@]}" -c "
  INSERT INTO central_entrada.pessoas (email, papel) VALUES ('corrida@exemplo.com.br', 'administrador');
  INSERT INTO central_entrada.passkeys (pessoa_id, credencial, chave_publica, algoritmo)
    SELECT id, 'corrida-' || n, 'chave', -7 FROM central_entrada.pessoas, generate_series(1, 2) n WHERE email = 'corrida@exemplo.com.br';
  INSERT INTO central_entrada.sessoes (pessoa_id, token_hash, como, faceid_em, expira_em)
    SELECT id, central_entrada.sha(repeat(n::text, 64)), 'passkey', now(), now() + interval '1 hour'
      FROM central_entrada.pessoas, generate_series(1, 2) n WHERE email = 'corrida@exemplo.com.br';"
remover() {   # $1: a sessão (1 ou 2), $2: a chave (1 ou 2), $3: a espera dentro da transação
  "${psql[@]}" -At -c "BEGIN;
    SELECT central_entrada.pedido('passkey_remover', repeat('$1', 64), jsonb_build_object('id', (SELECT id FROM central_entrada.passkeys WHERE credencial = 'corrida-$2')::text), '10.0.12.1', 'iPad · Safari')->'resposta';
    SELECT pg_sleep($3); COMMIT;" | head -1
}
remover 1 1 2 > "$pasta/a" &
sleep 0.7
remover 2 2 0 > "$pasta/b"
wait
ativas="$("${psql[@]}" -At -c "SELECT count(*) FROM central_entrada.passkeys k JOIN central_entrada.pessoas p ON p.id = k.pessoa_id WHERE p.email = 'corrida@exemplo.com.br' AND k.removida_em IS NULL")"
if [ "$ativas" != "1" ] || ! grep -q '"ultima": true' "$pasta/b"; then
  echo "A corrida do Remover falhou: ficaram $ativas chaves; o primeiro deu $(cat "$pasta/a"), o segundo $(cat "$pasta/b")." >&2; exit 1
fi
echo "ok: a corrida de dois \"Remover\" deixa 1 chave (o segundo recebe \"a última não sai\")."
# A corrida 2: "Remover" a chave nova (de outro aparelho) contra "Tirar as chaves antigas" (da sessão da recuperação). O
# "Remover" pega a trava e tira a nova; o "Tirar as chaves antigas" não pode ter conferido a chave nova antes da trava,
# senão tira a antiga depois e a conta fica com 0 chaves. Com a trava antes da conferência, ele vê que a nova saiu e pede o Face ID.
"${psql[@]}" -c "
  INSERT INTO central_entrada.pessoas (email, papel) VALUES ('corrida2@exemplo.com.br', 'administrador');
  INSERT INTO central_entrada.passkeys (pessoa_id, credencial, chave_publica, algoritmo, criada_em)
    SELECT id, 'c2-antiga', 'chave', -7, now() - interval '1 hour' FROM central_entrada.pessoas WHERE email = 'corrida2@exemplo.com.br';
  INSERT INTO central_entrada.passkeys (pessoa_id, credencial, chave_publica, algoritmo)
    SELECT id, 'c2-nova', 'chave', -7 FROM central_entrada.pessoas WHERE email = 'corrida2@exemplo.com.br';
  INSERT INTO central_entrada.sessoes (pessoa_id, token_hash, como, faceid_em, criada_em, expira_em)
    SELECT id, central_entrada.sha(repeat('3', 64)), 'passkey', now(), now() - interval '30 minutes', now() + interval '1 hour' FROM central_entrada.pessoas WHERE email = 'corrida2@exemplo.com.br';
  INSERT INTO central_entrada.sessoes (pessoa_id, token_hash, como, faceid_em, criada_em, expira_em)
    SELECT id, central_entrada.sha(repeat('4', 64)), 'recuperacao', now(), now() - interval '5 minutes', now() + interval '1 hour' FROM central_entrada.pessoas WHERE email = 'corrida2@exemplo.com.br';"
"${psql[@]}" -At -c "BEGIN;
  SELECT central_entrada.pedido('passkey_remover', repeat('3', 64), jsonb_build_object('id', (SELECT id FROM central_entrada.passkeys WHERE credencial = 'c2-nova')::text), '10.0.12.1', 'iPad · Safari')->'resposta';
  SELECT pg_sleep(2); COMMIT;" | head -1 > "$pasta/c" &
sleep 0.7
"${psql[@]}" -At -c "SELECT central_entrada.pedido('chaves_antigas_remover', repeat('4', 64), '{}', '10.0.12.2', 'iPhone · Safari')->'resposta';" | head -1 > "$pasta/d"
wait
ativas="$("${psql[@]}" -At -c "SELECT count(*) FROM central_entrada.passkeys k JOIN central_entrada.pessoas p ON p.id = k.pessoa_id WHERE p.email = 'corrida2@exemplo.com.br' AND k.removida_em IS NULL")"
if [ "$ativas" != "1" ] || ! grep -q '"pedir_faceid": true' "$pasta/d"; then
  echo "A corrida do Remover contra o Tirar as chaves antigas falhou: ficaram $ativas chaves; o Remover deu $(cat "$pasta/c"), o outro $(cat "$pasta/d")." >&2; exit 1
fi
echo "ok: a corrida do \"Remover\" a chave nova contra \"Tirar as chaves antigas\" deixa 1 chave."
# A atualização: num banco novo, o SQL da main e depois o novo (duas vezes), e o mesmo teste.
psql=(psql -h "$pasta" -U teste -d postgres -v ON_ERROR_STOP=1 -q)
"${psql[@]}" -c "CREATE DATABASE kit_atualizar;"
psql=(psql -h "$pasta" -U teste -d kit_atualizar -v ON_ERROR_STOP=1 -q)
"${psql[@]}" -1 -f "$anterior"
"${psql[@]}" -1 -f "$kit/sql/NNN_central_entrada.sql"
"${psql[@]}" -1 -f "$kit/sql/NNN_central_entrada.sql"
"${psql[@]}" -f "$aqui/teste.sql" >/dev/null
echo "A atualização (o SQL da main e depois o novo) também passou."
