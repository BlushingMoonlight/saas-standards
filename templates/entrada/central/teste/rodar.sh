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
# A atualização: num banco novo, o SQL da main e depois o novo (duas vezes), e o mesmo teste.
psql=(psql -h "$pasta" -U teste -d postgres -v ON_ERROR_STOP=1 -q)
"${psql[@]}" -c "CREATE DATABASE kit_atualizar;"
psql=(psql -h "$pasta" -U teste -d kit_atualizar -v ON_ERROR_STOP=1 -q)
"${psql[@]}" -1 -f "$anterior"
"${psql[@]}" -1 -f "$kit/sql/NNN_central_entrada.sql"
"${psql[@]}" -1 -f "$kit/sql/NNN_central_entrada.sql"
"${psql[@]}" -f "$aqui/teste.sql" >/dev/null
echo "A atualização (o SQL da main e depois o novo) também passou."
