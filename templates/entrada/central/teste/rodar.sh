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
"$bin/initdb" -D "$pasta/dados" -U teste -A trust >/dev/null
"$bin/pg_ctl" -D "$pasta/dados" -o "-k $pasta -c listen_addresses=''" -l "$pasta/log" start >/dev/null
psql=(psql -h "$pasta" -U teste -d postgres -v ON_ERROR_STOP=1 -q)
"${psql[@]}" -c "CREATE DATABASE kit_teste;"
psql=(psql -h "$pasta" -U teste -d kit_teste -v ON_ERROR_STOP=1 -q)
"${psql[@]}" -1 -f "$kit/sql/NNN_central_entrada.sql"
"${psql[@]}" -1 -f "$kit/sql/NNN_central_entrada.sql"   # pode rodar de novo
"${psql[@]}" -f "$aqui/teste.sql"
