#!/usr/bin/env bash
# Merge de um PR com a CI verde: bash merge.sh <repositorio> <numero>. Troca a base para a main se for empilhado,
# espera a CI do último commit e para se algo falhou. Merge com merge commit.
R=repos/BlushingMoonlight/$1; n=$2
[ "$(gh api $R/pulls/$n --jq .base.ref)" != main ] && { gh api -X PATCH $R/pulls/$n -f base=main >/dev/null; sleep 20; }
sha=$(gh api $R/pulls/$n --jq .head.sha)
for i in $(seq 1 40); do r=$(gh api "$R/actions/runs?per_page=30" --jq ".workflow_runs[]|select(.head_sha==\"$sha\")|\"\(.name)|\(.status)|\(.conclusion)\""); t=$(echo "$r"|grep -c .); c=$(echo "$r"|grep -c "|completed|"); [ "$t" -ge 1 ] && [ "$c" = "$t" ] && break; sleep 10; done
echo "$1#$n:"; echo "$r"; echo "$r"|grep -q "failure\|cancelled" && { echo STOP; exit 1; }; [ "$t" -ge 1 ] || { echo "STOP no CI"; exit 1; }
gh api -X PUT $R/pulls/$n/merge -f merge_method=merge -f sha=$sha --jq '"merged \(.sha[0:7])"'
