#!/usr/bin/env bash
# Merge de um PR com a CI verde: bash merge.sh <repositorio> <numero>. Troca a base para a main se for empilhado,
# espera a última execução de cada workflow do último commit e para se alguma falhou. Merge com merge commit.
# ADR 0016: olha só a última execução de cada workflow (um "cancelled" velho não para o Merge) e não exige o que o
# `paths` não ativou; exige ao menos uma execução (a conferência leve roda em todo PR).
R=repos/BlushingMoonlight/$1; n=$2
[ "$(gh api $R/pulls/$n --jq .base.ref)" != main ] && { gh api -X PATCH $R/pulls/$n -f base=main >/dev/null; sleep 20; }
sha=$(gh api $R/pulls/$n --jq .head.sha)
for i in $(seq 1 60); do r=$(gh api "$R/actions/runs?head_sha=$sha&per_page=50" --jq '[.workflow_runs[]|select(.conclusion != "skipped")]|group_by(.name)|map(max_by(.created_at))|.[]|"\(.name)|\(.status)|\(.conclusion)"'); t=$(echo "$r"|grep -c .); c=$(echo "$r"|grep -c "|completed|"); [ "$t" -ge 1 ] && [ "$c" = "$t" ] && break; sleep 10; done
echo "$1#$n:"; echo "$r"; echo "$r"|grep -q "|failure\||cancelled\||timed_out" && { echo STOP; exit 1; }; [ "$t" -ge 1 ] || { echo "STOP no CI"; exit 1; }; echo "$r"|grep -q "|completed|success" || { echo "STOP sem nenhuma CI verde (pulada ou cancelada não vale)"; exit 1; }
m=$(gh api -X PUT $R/pulls/$n/merge -f merge_method=squash -f sha=$sha --jq .sha) || exit 1; echo "merged ${m:0:7}"
bash "$(dirname "$0")/esperar_publicar.sh" $R $m
