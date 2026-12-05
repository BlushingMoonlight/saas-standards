# Minutos de Actions dos repositórios privados (os que pagam) desde uma data (ADR 0016, item 10). Soma a duração de
# cada execução (aproximado: o GitHub cobra por job, arredondado para cima). Uso: bash minutos.sh [2026-12-05T00:00:00Z]
d=${1:-$(date -u -d '-24 hours' +%Y-%m-%dT%H:%M:%SZ)}
for r in rxsync-sistema marialuisa-sistema avxautomacao-sistema toada-sistema saas-standards; do
  gh api --paginate "repos/BlushingMoonlight/$r/actions/runs?created=>$d&per_page=100" --jq '.workflow_runs[]|[.name,.run_started_at,.updated_at]|@tsv' 2>/dev/null | python3 -c "
import sys,datetime,collections
c=collections.Counter()
f=lambda s:datetime.datetime.fromisoformat(s.replace('Z','+00:00'))
for l in sys.stdin:
  a,b,e=l.rstrip('\n').split('\t'); c[a]+=(f(e)-f(b)).total_seconds()/60
t=sum(c.values()); top=', '.join(f'{k} {round(v)}' for k,v in c.most_common(2))
print(f'$r: {round(t)} min' + (' ⚠️ passou de 60' if t>60 else '') + (f' ({top})' if t else ''))"
done
