#!/usr/bin/env bash
# Merge de um PR do marialuisa-sistema: bash merge_maria.sh <numero>. Se as três conferências (Verificar, Conferir n8n e SQL,
# Testar o banco) não rodaram no último commit, dispara as três e espera; exige as três verdes.
R=repos/BlushingMoonlight/marialuisa-sistema; n=$1
[ "$(gh api $R/pulls/$n --jq .base.ref)" != main ] && { gh api -X PATCH $R/pulls/$n -f base=main >/dev/null; sleep 5; }
sha=$(gh api $R/pulls/$n --jq .head.sha); b=$(gh api $R/pulls/$n --jq .head.ref)
r=$(gh api "$R/actions/runs?per_page=60" --jq ".workflow_runs[]|select(.head_sha==\"$sha\" and (.name|test(\"Verificar|Conferir|Testar\")))|\"\(.name)|\(.conclusion)\"" | sort -u)
if [ $(echo "$r" | grep -c success) -lt 3 ]; then for w in verificar.yml conferir-n8n.yml testar-banco.yml; do gh api -X POST $R/actions/workflows/$w/dispatches -f ref=$b; done; for i in $(seq 1 24); do sleep 10; r=$(gh api "$R/actions/runs?per_page=60" --jq ".workflow_runs[]|select(.head_sha==\"$sha\" and (.name|test(\"Verificar|Conferir|Testar\")) and .status==\"completed\")|\"\(.name)|\(.conclusion)\"" | sort -u); [ $(echo "$r" | grep -c "|") -ge 3 ] && break; done; fi
echo "#$n: $(echo $r | tr '\n' ' ')"; echo "$r" | grep -q "failure" && { echo STOP; exit 1; }; [ $(echo "$r" | grep -c success) -ge 3 ] || { echo "STOP sem CI"; exit 1; }
gh api -X PUT $R/pulls/$n/merge -f merge_method=merge -f sha=$sha --jq '"merged \(.sha[0:7])"'
