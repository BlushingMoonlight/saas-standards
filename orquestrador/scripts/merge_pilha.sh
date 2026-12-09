#!/usr/bin/env bash
# Merge de uma pilha de PRs, na ordem, que PARA no primeiro que não entrar (CI vermelha, conflito, tempo).
# Uso: merge_pilha.sh <repo> <n1> <n2> ...   (marialuisa-sistema usa o merge_maria.sh; os outros, o merge.sh)
repo=$1; shift
for n in "$@"; do
  if [ "$repo" = marialuisa-sistema ]; then saida=$(timeout 590 bash "$(dirname "$0")/merge_maria.sh" "$n" 2>&1)
  else saida=$(timeout 590 bash "$(dirname "$0")/merge.sh" "$repo" "$n" 2>&1); fi
  echo "$saida" | tail -3
  echo "$saida" | grep -q '^merged ' || { echo "PAROU no #$n: nada depois dele entra."; exit 1; }
done
