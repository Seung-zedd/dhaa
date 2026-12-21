#!/usr/bin/env bash
# 공개 npm 패키지 설치 전 검사 (Bash, pnpm 11, Node.js, curl, tar)
# pkg-check <name> [version|tag] [--no-optional] [--keep] [--override name@old=new]...
# 종료 코드 0: 알려진 취약점 없음, 1: 보안 권고 발견, 2: 검사 실패
# --keep은 임시 폴더에 검사한 lockfile, 설정, 보고서와 원본 tarball을 보존한다.
set -euo pipefail
umask 077

fail() { printf '검사 실패: %s\n' "$*" >&2; exit 2; }
trap 'fail "단계 확인 필요 (line $LINENO)"' ERR

pkg=${1:-}
name_re='^(@[a-zA-Z0-9][a-zA-Z0-9._-]*/)?[a-zA-Z0-9][a-zA-Z0-9._-]*$'
version_re='^[0-9]+\.[0-9]+\.[0-9]+([-+][a-zA-Z0-9.+-]+)?$'
[[ $pkg =~ $name_re ]] || fail '사용법: pkg-check <name> [version|tag] [--no-optional] [--keep] [--override name@old=new]...'
shift
ver=latest
if [[ $# -gt 0 && $1 != --* ]]; then
  ver=$1
  shift
fi
[[ $ver =~ $version_re || $ver =~ ^[a-zA-Z][a-zA-Z0-9._-]*$ ]] || fail '정확한 버전 또는 배포 태그를 지정하세요.'

keep=0
flags=()
overrides=()
while (( $# )); do
  case "$1" in
    --keep) keep=1 ;;
    --no-optional) flags=(--no-optional) ;;
    --override)
      rule=${2:-}
      selector=${rule%=*}
      dep=${selector%@*}
      [[ $rule == *@*=* && $dep =~ $name_re && $dep != "$pkg" &&
         ${selector##*@} =~ $version_re && ${rule#*=} =~ $version_re ]] ||
        fail '전이 의존성의 정확한 버전만 지정하세요. 예: --override semver@7.8.5=7.8.6'
      overrides+=("$rule")
      shift ;;
    *) fail "알 수 없는 옵션: $1" ;;
  esac
  shift
done

start_dir=$PWD
work=$(mktemp -d /tmp/pkg-check-XXXXXXXX)
cleanup() {
  if (( keep )); then
    echo "검사 폴더 보존: $work"
  else
    cd "$start_dir" || return 2
    rm -rf -- "$work"
  fi
}
trap cleanup EXIT
cd "$work"
# 별도 workspace 경계로 상위 lockfile을 차단한다. --ignore-workspace는
# 이 폴더의 overrides까지 무시하므로 로컬 설정 파일을 사용한다.
printf 'packages: []\nignoreScripts: true\n' > pnpm-workspace.yaml
if (( ${#overrides[@]} )); then
  echo 'overrides:' >> pnpm-workspace.yaml
  for rule in "${overrides[@]}"; do
    printf "  '%s': '%s'\n" "${rule%=*}" "${rule#*=}" >> pnpm-workspace.yaml
    echo "버전 재지정: $rule"
  done
fi
printf '{"name":"pkg-check-local","private":true}\n' > package.json
echo "검사 대상: $pkg@$ver (운영 의존성, ${flags[*]:-optional 포함})"
pnpm view "$pkg@$ver" --json > metadata.json
node - "$pkg" "$ver" <<'NODE'
const fs = require('node:fs')
const m = require('./metadata.json')
const [name, requested] = process.argv.slice(2)
if (m.name !== name || !/^\d+\.\d+\.\d+([-+][\w.+-]+)?$/.test(m.version) ||
    (/^\d/.test(requested) && requested !== m.version)) throw Error('패키지 이름/버전 불일치')
const url = new URL(m.dist.tarball)
if (url.origin !== 'https://registry.npmjs.org' || url.username || url.password ||
    !/^sha512-[A-Za-z0-9+/]{86}==$/.test(m.dist.integrity)) throw Error('레지스트리 또는 SHA-512 정보 확인 필요')
console.log('고정 버전:', m.version, '배포일:', JSON.stringify(m.time?.[m.version]))
console.log('관리자:', JSON.stringify(m.maintainers), '저장소:', JSON.stringify(m.repository))
console.log('최근 버전:', JSON.stringify(m.versions?.slice(-10)))
fs.writeFileSync('url.txt', url.href)
fs.writeFileSync('package.json', JSON.stringify({private:true, dependencies:{[name]:m.version}}, null, 2))
NODE

curl -q -fsS --proto '=https' --max-time 120 -o package.tgz "$(cat url.txt)"
node <<'NODE'
const expected = require('./metadata.json').dist.integrity
const hash = require('node:crypto').createHash('sha512')
hash.update(require('node:fs').readFileSync('package.tgz'))
if ('sha512-' + hash.digest('base64') !== expected) throw Error('tarball 무결성 불일치')
console.log('SHA-512 일치:', expected)
NODE

# 임의 경로와 링크를 디스크에 풀지 않고 manifest만 표준 출력으로 읽는다.
tar -tzf package.tgz > files.txt
echo "압축 파일 항목 수: $(wc -l < files.txt) (--keep으로 files.txt 보존)"
tar -xOzf package.tgz package/package.json > manifest.json
node <<'NODE'
const p = require('./manifest.json')
const m = require('./metadata.json')
if (p.name !== m.name || p.version !== m.version) throw Error('tarball 이름/버전 불일치')
for (const key of ['scripts','dependencies','optionalDependencies','devDependencies'])
  console.log(key, JSON.stringify(p[key] || {}))
for (const key of ['preinstall','install','postinstall','prepare','prepublish','prepublishOnly'])
  if (p.scripts?.[key]) console.warn('수동 검토:', key, JSON.stringify(p.scripts[key]))
const deps = {...p.dependencies, ...p.optionalDependencies, ...p.devDependencies}
for (const name of ['chalk','debug','ansi-styles','strip-ansi','colors','braces'])
  if (Object.hasOwn(deps,name)) console.warn('이름 기반 참고 항목:', name, JSON.stringify(deps[name]))
NODE

pnpm install --lockfile-only --ignore-scripts "${flags[@]}"
[[ -s pnpm-lock.yaml ]] || fail '로컬 lockfile 없음'
node <<'NODE'
const m = require('./metadata.json')
const lock = require('node:fs').readFileSync('pnpm-lock.yaml','utf8').replace(/\r/g,'')
const importers = lock.match(/^importers:\n([\s\S]*?)^packages:$/m)?.[1]
if (!importers || importers.match(/^  \S.*$/gm)?.join() !== '  .:') throw Error('독립 lockfile 확인 실패')
const lines = lock.split('\n')
const key = m.name + '@' + m.version
const i = lines.findIndex(line => line === '  '+key+':' || line === "  '"+key+"':")
if (i < 0 || !lines[i+1]?.includes('integrity: '+m.dist.integrity)) throw Error('lockfile과 tarball 무결성 정보 불일치')
NODE

status=0
pnpm audit --prod "${flags[@]}" --json > audit.json || status=$?
result=0
node - "$status" <<'NODE' || result=$?
const a = require('./audit.json')
const counts = a.metadata?.vulnerabilities
const levels = ['critical','high','moderate','low','info']
if (a.error || !counts || !Number.isInteger(a.metadata.totalDependencies) || a.metadata.totalDependencies < 1 ||
    !levels.every(k => Number.isInteger(counts[k]) && counts[k] >= 0)) throw Error('audit 요약 확인 실패')
console.log('검사 의존성:', a.metadata.totalDependencies, 'optional:', a.metadata.optionalDependencies, '보안 권고:', counts)
const entries = Object.values(a.advisories ?? {})
if (entries.length !== levels.reduce((n,k) => n + counts[k],0)) throw Error('audit 건수 불일치')
for (const v of entries.sort((x,y) => levels.indexOf(x.severity)-levels.indexOf(y.severity)))
  console.log(JSON.stringify([v.severity,v.module_name,v.github_advisory_id,v.patched_versions]))
const status = Number(process.argv[2])
if (status !== 0 && !(status === 1 && entries.length)) throw Error('audit exit '+status)
// Node 자체 오류(1)와 권고 발견(10)을 구분한다.
if (entries.length) process.exitCode = 10
NODE
if (( result == 10 )); then
  echo '보안 권고 발견. 적용 경로와 패치 버전을 검토하세요.' >&2
  exit 1
fi
(( result == 0 )) || fail 'pnpm audit 오류 또는 불완전한 보고서'
echo '검사 범위 내 알려진 취약점 0건. 패키지 코드의 안전성을 보증하지 않습니다.'
