# Espera a publicação do Merge acabar antes do próximo Merge (ADR 0016): o GitHub guarda só uma execução na fila do
# grupo "publicar" e cancela as outras, e uma publicação cancelada não publica o que o push dela mudou.
# Uso: bash esperar_publicar.sh repos/BlushingMoonlight/<repo> <sha do merge>
R=$1; m=$2
for i in $(seq 1 90); do
  p=$(gh api "$R/actions/runs?head_sha=$m&per_page=20" --jq '[.workflow_runs[]|select(.name|test("Publicar"))]|max_by(.created_at)|"\(.status)|\(.conclusion)"' 2>/dev/null)
  [ "$i" -ge 6 ] && [ -z "$p" -o "$p" = "null|null" ] && { echo "publicar: nenhuma"; exit 0; }
  case "$p" in completed\|success) echo "publicar: ok"; exit 0;; completed*) echo "publicar: $p STOP"; exit 1;; esac
  sleep 10
done; echo "publicar: demorou STOP"; exit 1
