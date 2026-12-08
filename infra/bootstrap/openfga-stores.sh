#!/usr/bin/env bash
# infra/bootstrap/openfga-stores.sh — jt-dev · jt-prod store와 권한 모델 확인 · 초기화 (T082)
#
# 실행: 운영자 워크스테이션 Git Bash에서 openfga-stores.sh status 또는 apply.
# 노드 실행 관례의 예외다(.claude/rules/infra.md:31–33). S0 · S1 · W′2가 연 루프백 port-forward를 통해서만 서버에 닿는다.
# 입력: FGA_API_URL · FGA_API_TOKEN · 실행 파일 절대 경로 JT_FGA_BIN · JT_JQ_BIN.
# JT_FGA_CALL_TIMEOUT_S는 호출별 제한 시간(초)이다. 기본 60, 허용 범위 1–300.
# status는 두 이름과 최신 모델을 읽고 PLAN을 낸다. apply는 두 계획을 모두 확인한 뒤 쓰고 되읽는다.
# 이미 끝난 쓰기는 INFO changed에 남긴다. 실패 뒤에는 status로 현재 상태를 다시 확인한다.
# 출력: stdout의 ASCII 진단 · STORE · MODEL · PLAN · 변경 수, 마지막 줄 RESULT: OK|FAIL.
# 종료 코드: 성공 0 · 실패 1 · 사용법 2.
# Vault 접근, kubectl 실행, port-forward 생성, store 삭제, 튜플 쓰기, 모델 여러 판 정리, --api-token 인자 사용은 하지 않는다.

# xtrace가 이미 켜졌어도 첫 토큰 참조보다 먼저 끈다. allexport나 상속한 동명 변수도 해제한다.
{
    traced=0
    case ":$SHELLOPTS:" in *:xtrace:*) traced=1 ;; esac
    [[ $- != *x* ]] || traced=1
    set +x +a
} 2>/dev/null
set -euo pipefail
exec 2>/dev/null
unset -v tok
tok=${FGA_API_TOKEN-}
unset -v FGA_API_TOKEN
export LC_ALL=C
umask 077
# 잘못된 짧은 입력이 고정된 RESULT 문구까지 마스킹하는 것을 막는다.
[[ $tok =~ ^[A-Za-z0-9_-]{43}$ && $tok != PLACEHOLDER-* ]] || tok=''

mode=usage
case ${1-} in status|apply) mode=$1 ;; esac
changes=0
work=''

# 원문 자격이 섞였는지는 잘라내기 전 검사한다. 이 함수의 인자는 모두 bash 안에 머문다.
emit() {
    local line=$1
    if [[ -n $tok && $line == *"$tok"* ]]; then
        line=${line//"$tok"/[redacted]}
        printf '%s\n' "${line//[^[:print:]]/?}" 'FAIL output: credential redacted'
        exit 1
    fi
    printf '%s\n' "${line//[^[:print:]]/?}"
}

fail() {
    emit "FAIL $1: $2"
    exit "${3:-1}"
}

finish() {
    local rc=$1 result=OK summary='stores checked'
    trap - EXIT
    if [[ -n $work ]]; then
        /usr/bin/rm -f -- "$work/reply" "$work/value" "$work/reference.dsl" "$work/current.dsl" || rc=1
        /usr/bin/rmdir -- "$work" || rc=1
    fi
    if (( rc != 0 )); then result=FAIL; summary='see diagnostics'; fi
    emit "changes this run: $changes"
    emit "RESULT: $result $mode -- $summary"
    unset -v tok
    exit "$rc"
}
trap 'finish $?' EXIT
trap 'fail signal interrupted' HUP INT TERM

(( traced == 0 )) || fail environment 'xtrace enabled'
[[ $mode != usage && $# == 1 ]] || fail usage 'expected status or apply' 2
(( BASH_VERSINFO[0] >= 4 )) || fail bash 'version 4 or newer required'

# NUL로 끊어 빈 값, 여러 줄 값, 셸 식별자가 아닌 환경 이름도 검사한다. 값은 출력하지 않는다.
env_complete=0
while IFS= builtin read -r -d '' entry; do
    if [[ -z $entry ]]; then env_complete=1; break; fi
    key=${entry%%=*}
    case ${key^^} in
        FGA_API_URL) [[ $key == FGA_API_URL ]] || fail environment 'ambiguous FGA setting' ;;
        VAULT_*|KUBECONFIG|BASH_ENV|ENV|BASH_FUNC_*|FGA_*) fail environment 'unexpected environment setting' ;;
    esac
done < <(/usr/bin/env -0 && printf '\0')
unset -v entry key
(( env_complete )) || fail environment 'cannot inspect environment'

[[ ${FGA_API_URL-} =~ ^http://127\.0\.0\.1:[0-9]{1,5}$ ]] || fail input 'invalid loopback URL'
[[ -n $tok ]] || fail input 'invalid credential'
limit=${JT_FGA_CALL_TIMEOUT_S-60}
[[ $limit =~ ^[1-9][0-9]{0,2}$ ]] || fail input 'invalid call timeout'
(( limit <= 300 )) || fail input 'invalid call timeout'
fga=${JT_FGA_BIN-}
jq=${JT_JQ_BIN-}
for bin in "$fga" "$jq"; do
    [[ $bin =~ ^(/|[A-Za-z]:/) && -f $bin && -x $bin ]] || fail tools 'absolute executable path required'
done
[[ -x /usr/bin/timeout ]] || fail tools 'timeout unavailable'

# CLI v0.9.0 README 「Config File Locations」. Windows 네이티브 도구와 Git Bash의 홈을 함께 본다.
case $OSTYPE in
    msys*|cygwin*) config_home=${APPDATA-} ;;
    darwin*) config_home=${HOME:+$HOME/Library/Application Support} ;;
    *) config_home=${XDG_CONFIG_HOME:-${HOME:+$HOME/.config}} ;;
esac
for dir in "${HOME-}" "${USERPROFILE-}" "$config_home" "${config_home:+$config_home/fga}"; do
    [[ -n $dir ]] || continue
    dir=${dir//\\//}
    for file in "$dir/.fga.yaml" "$dir/.fga.yml"; do
        [[ ! -e $file && ! -L $file ]] || fail config 'fga configuration file present'
    done
done

script=$(/usr/bin/readlink -f -- "${BASH_SOURCE[0]}") || fail model 'cannot locate script'
root=$(/usr/bin/readlink -f -- "${script%/*}/../..") || fail model 'cannot locate repository'
model=$(/usr/bin/readlink -f -- "$root/packages/authz/model.fga") || fail model 'cannot locate model'
[[ $model == "$root/packages/authz/model.fga" && -f $model && -r $model ]] || fail model 'invalid model path'
work=$(/usr/bin/mktemp -d) || fail workspace 'temporary directory unavailable'

timed_fga() {
    FGA_API_TOKEN="$tok" /usr/bin/timeout -k 5 "$limit" "$fga" "$@"
}

# read -d ''는 끝의 LF까지 보존한다. 중간 NUL은 bash 명령 치환에서 사라지기 전에 거부한다.
save_stdout() {
    local body
    if IFS= read -r -d '' body; then
        while IFS= read -r -d '' body; do :; done
        return 1
    fi
    body=${body//$'\r'/}
    if [[ $body == *"$tok"* ]]; then
        printf 'credential in stdout: %s' "$tok" >&3
    else
        printf '%s' "$body" > "$1"
    fi
}

# stderr의 NUL도 출력 계약의 '?'로 옮긴다. 다른 프로그램에 원문을 넘기지 않는다.
diagnostic_text() {
    local part
    while IFS= read -r -d '' part; do printf '%s?' "$part"; done
    printf '%s' "$part"
}

# fd 3의 stderr는 메모리에만 둔다. CLI와 출력 검사의 종료 코드를 따로 보존해야
# 서버에서 이미 성공한 쓰기를 출력 검사 실패 때에도 셀 수 있다.
capture() {
    local dest=$1 topic=$2 change=$3 diag output_rc leak=0 rc=0
    shift 3
    diag=$(
        {
            exec 3>&1
            "$@" 2>&3 | save_stdout "$dest"
            codes=("${PIPESTATUS[@]}")
            printf '\n%d' "${codes[1]}"
            exit "${codes[0]}"
        } | diagnostic_text
    ) || rc=$?
    output_rc=${diag##*$'\n'}
    diag=${diag%$'\n'*}
    diag=${diag%$'\n'}
    if (( rc == 0 )) && [[ -n $change ]]; then
        changes=$((changes + 1))
        emit "INFO changed: $change"
    fi
    if [[ -n $diag ]]; then
        if [[ $diag == *"$tok"* ]]; then
            diag=${diag//"$tok"/[redacted]}
            leak=1
        fi
        emit "INFO $topic: ${diag:0:200}"
    fi
    if (( leak )); then emit 'FAIL output: credential [redacted]'; fi
    if [[ $topic == fga && ( $rc == 124 || $rc == 137 ) ]]; then fail fga-timeout 'call timed out'; fi
    (( rc == 0 )) || fail "$topic" "command failed (exit $rc)"
    [[ $output_rc == 0 ]] || fail "$topic" 'invalid or unreadable command output'
    if (( leak )); then exit 1; fi
}

call_fga() { capture "$work/reply" fga '' timed_fga "$@"; }
capture "$work/value" jq '' "$jq" --version
jq_version=$(<"$work/value")
[[ $jq_version =~ ^jq-[0-9]+\.[0-9]+(\.[0-9]+)?$ ]] || fail tools 'invalid jq version'
call_fga version
IFS= read -r -d '' version < "$work/reply" || :
version=${version%$'\n'}
# 백틱은 v0.9.0 실물 출력의 문자다.
# shellcheck disable=SC2016
version_re='^fga version v`0\.9\.0` \(commit: `[^`[:cntrl:]]+`, date: `[^`[:cntrl:]]+`\)$'
[[ $version =~ $version_re ]] || fail tools 'expected fga v0.9.0'

# jq -s는 JSON 하나만 받았는지 확인한다. -e는 누락, 타입 오류, 해석 실패를 모두 막는다.
query() {
    local filter=$1
    shift
    capture "$work/value" jq '' "$jq" -ers "$@" '
        def ulid: type == "string" and length == 26 and test("^[0-9A-HJKMNP-TV-Z]{26}$");
        select(length == 1) | .[0] | select(type == "object") | '"$filter" < "$work/reply"
    value=$(<"$work/value")
}

canonical_dsl() {
    capture "$1" fga '' timed_fga model transform --input-format json --file "$work/reply"
    [[ -s $1 ]] || fail model 'empty canonical DSL'
}

call_fga model transform --file "$model"
canonical_dsl "$work/reference.dsl"

declare -A ids=() model_ids=() verdict=()
names=(jt-dev jt-prod)
creates=0
writes=0
for name in "${names[@]}"; do
    call_fga store list --name "$name" --max-pages 20
    # $name은 jq의 --arg 바인딩이다.
    # shellcheck disable=SC2016
    query '
        select(.continuation_token == null or .continuation_token == "") |
        .stores | select(type == "array" and all(.[];
            .name == $name and (.id | ulid) and (.deleted_at == null or .deleted_at == ""))) |
        "\(length) \(.[0].id // "")"' --arg name "$name"
    read -r count id <<< "$value"
    if (( count >= 2 )); then fail "store $name" "$count stores with the same name -- resolve by hand"; fi
    ids[$name]=$id
    verdict[$name]=pending
    if (( count == 0 )); then
        emit "INFO store $name: absent"
        creates=$((creates + 1))
    else
        [[ $name == jt-dev || $id != "${ids[jt-dev]}" ]] || fail store 'duplicate store id'
        call_fga model list --store-id "$id"
        query '
            select(has("authorization_models")) | .authorization_models |
            select(. == null or (type == "array" and all(.[]; .id | ulid))) |
            if length == 0 then "absent" else .[0].id end'
        if [[ $value != absent ]]; then
            model_ids[$name]=$value
            call_fga model get --store-id "$id" --format json
            canonical_dsl "$work/current.dsl"
            if /usr/bin/cmp -s -- "$work/reference.dsl" "$work/current.dsl"; then
                verdict[$name]=same
                continue
            elif (( $? != 1 )); then
                fail model 'canonical comparison failed'
            fi
            emit "INFO model $name: different"
        else
            emit "INFO model $name: absent"
        fi
    fi
    writes=$((writes + 1))
done
plan="PLAN create:$creates write:$writes"
if [[ $mode == apply ]]; then emit "$plan"; fi

for name in "${names[@]}"; do
    if [[ $mode == apply && ${verdict[$name]} == pending ]]; then
        if [[ -z ${ids[$name]} ]]; then
            capture "$work/reply" fga "create $name" timed_fga store create --name "$name"
            # shellcheck disable=SC2016
            query '.store | select(.name == $name) | .id | select(ulid)' --arg name "$name"
            [[ $value != "${ids[jt-dev]}" && $value != "${ids[jt-prod]}" ]] || fail store 'duplicate created id'
            ids[$name]=$value
        fi
        capture "$work/reply" fga "write $name" timed_fga model write --store-id "${ids[$name]}" --file "$model"
        query '.authorization_model_id | select(ulid)'
        model_ids[$name]=$value
        call_fga model get --store-id "${ids[$name]}" --format json
        canonical_dsl "$work/current.dsl"
        /usr/bin/cmp -s -- "$work/reference.dsl" "$work/current.dsl" || fail "model $name" 'readback differs'
        verdict[$name]=written
    fi
    if [[ -n ${ids[$name]} ]]; then emit "STORE $name ${ids[$name]}"; fi
    if [[ ${verdict[$name]} != pending ]]; then emit "MODEL $name ${verdict[$name]} ${model_ids[$name]}"; fi
done
if [[ $mode == status ]]; then emit "$plan"; fi
