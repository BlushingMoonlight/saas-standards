#!/usr/bin/env bash
# Merge de um PR do marialuisa-sistema: bash merge_maria.sh <numero>. Exige o Verificar verde (dispara se não rodou) e a
# última execução verde de cada conferência que rodou no último commit (Conferir n8n e SQL, Testar o banco). ADR 0016:
# não dispara de novo o que já rodou nem o que o `paths` não ativou (PR só de docs roda só o Verificar).
R=repos/BlushingMoonlight/marialuisa-sistema; n=$1
[ "$(gh api $R/pulls/$n --jq .base.ref)" != main ] && { gh api -X PATCH $R/pulls/$n -f base=main >/dev/null; sleep 5; }
sha=$(gh api $R/pulls/$n --jq .head.sha); b=$(gh api $R/pulls/$n --jq .head.ref)
ler(){ gh api "$R/actions/runs?head_sha=$sha&per_page=50" --jq '[.workflow_runs[]|select(.name|test("Verificar|Conferir|Testar"))]|group_by(.name)|map(max_by(.created_at))|.[]|"\(.name)|\(.status)|\(.conclusion)"'; }
r=$(ler); echo "$r" | grep -q "^Verificar" || gh api -X POST $R/actions/workflows/verificar.yml/dispatches -f ref=$b
for i in $(seq 1 60); do r=$(ler); t=$(echo "$r"|grep -c .); c=$(echo "$r"|grep -c "|completed|"); echo "$r" | grep -q "^Verificar" && [ "$c" = "$t" ] && break; sleep 10; done
echo "#$n: $(echo $r | tr '\n' ' ')"; echo "$r" | grep -q "|failure\||cancelled\||timed_out" && { echo STOP; exit 1; }
echo "$r" | grep -q "^Verificar|completed|success" || { echo "STOP sem o Verificar"; exit 1; }
m=$(gh api -X PUT $R/pulls/$n/merge -f merge_method=squash -f sha=$sha --jq .sha) || exit 1; echo "merged ${m:0:7}"
bash "$(dirname "$0")/esperar_publicar.sh" $R $m
