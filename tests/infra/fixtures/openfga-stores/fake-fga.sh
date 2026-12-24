#!/usr/bin/env bash
# T082 리허설 응답 재생기. 상태와 호출 기록은 하네스가 만든 디렉터리에만 둔다.
set -euo pipefail
state=${JT_FAKE_STATE:?}
scenario=${JT_FAKE_CASE:-}
captured=${BASH_SOURCE[0]%/*}/captured
[[ -d $state && -d $captured ]]

{
    printf '%s' "${1-}"
    for arg in "${@:2}"; do printf '\t%s' "$arg"; done
    printf '\n'
} >> "$state/argv.log"
{
    while IFS= read -r key; do printf '%s ' "$key"; done < <(compgen -e)
    printf '\n'
} >> "$state/env.log"
# s23에서만 되돌릴 합성 값. 하위 명령에는 인증 값을 넘기지 않는다.
synthetic_echo=${FGA_API_TOKEN-}
unset FGA_API_TOKEN

unexpected() {
    printf 'unexpected fixture invocation\n' >&2
    exit 64
}

# read -d ''는 끝의 LF들까지 보존한다. 캡처는 NUL 없는 CLI 텍스트다.
emit_file() {
    local bytes
    [[ -f $1 ]] || unexpected
    IFS= read -r -d '' bytes < "$1" || :
    if [[ $scenario == s22 ]]; then bytes=${bytes//$'\n'/$'\r\n'}; fi
    printf '%s' "$bytes"
}

replay() {
    local stem=$1 out=${2:-$captured/$1.stdout}
    emit_file "$out"
    emit_file "$captured/$stem.stderr" >&2
    exit "$(< "$captured/$stem.exit")"
}

store_for_id() {
    local store response
    for store in jt-dev jt-prod; do
        response=$(< "$captured/store-create-$store.stdout")
        if [[ $response == *"\"id\":\"$1\""* ]]; then
            printf '%s' "$store"
            return
        fi
    done
    return 1
}

if [[ $# == 1 && $1 == version ]]; then
    case $scenario in
        s33) printf '%s\n' "$$" > "$state/sleep.pid"; exec /usr/bin/sleep 30 ;;
        s33-killed) exit 137 ;;
        s07|s34-plain|s34-patch)
            version=$(< "$captured/version.stdout")
            case $scenario in
                s07) version=${version/0.9.0/0.8.2} ;;
                s34-plain) version=${version/"v\`0.9.0\`"/v0.9.0} ;;
                s34-patch) version=${version/0.9.0/0.9.1} ;;
            esac
            printf '%s\n' "$version"
            exit 0 ;;
    esac
    replay version
fi

case "${1-} ${2-}" in
    'store list')
        [[ $# == 6 && $3 == --name && $5 == --max-pages && $6 == 20 ]] || unexpected
        store=$4
        [[ $store == jt-dev || $store == jt-prod ]] || unexpected
        if [[ $store == jt-dev ]]; then
            case $scenario in
                s06) replay store-list-jt-dev-2 ;;
                s12) replay store-list-wrong-token ;;
                s13) printf '{broken\n'; exit 0 ;;
                s13-schema) printf '{"continuation_token":""}\n'; exit 0 ;;
                s13-nul)
                    row=$(< "$captured/store-list-jt-dev-0.stdout")
                    printf '%ssto\0res%s\n' "${row%stores*}" "${row#*stores}"
                    exit 0 ;;
                s23) printf 'synthetic echoed token: %s\n' "$synthetic_echo" >&2; exit 1 ;;
                s23-success|s23-late)
                    printf -v padding '%0220d' 0
                    padding=${padding//0/x}
                    if [[ $scenario == s23-success ]]; then
                        printf '%s한\t\033%s\n' "$synthetic_echo" "$padding" >&2
                    else
                        printf '%s%s\n' "$padding" "$synthetic_echo" >&2
                    fi
                    replay store-list-jt-dev-0 ;;
                s24)
                    row=$(< "$captured/store-list-jt-dev-1.stdout")
                    printf '%s\n' "${row/\"created_at\"/\"deleted_at\":\"2026-12-08T00:00:00Z\",\"created_at\"}"
                    exit 0 ;;
                s29) replay store-list-jt-prod-1 ;;
                s30)
                    dev=$(< "$captured/store-list-jt-dev-1.stdout")
                    prod=$(< "$captured/store-list-jt-prod-1.stdout")
                    printf '%s,%s\n' "${dev%\]\}}" "${prod#*\[}"
                    exit 0 ;;
                s32)
                    if [[ -e $state/disappeared ]]; then replay store-list-jt-dev-0; fi
                    replay store-list-jt-dev-1 ;;
            esac
        elif [[ $scenario == s06-late ]]; then
            replay store-list-wrong-token
        fi
        if [[ -f $state/$store.store.json ]]; then
            replay "store-list-$store-1" "$state/$store.store.json"
        fi
        replay "store-list-$store-0" ;;

    'store create')
        [[ $# == 4 && $3 == --name && ( $4 == jt-dev || $4 == jt-prod ) ]] || unexpected
        store=$4
        [[ $scenario != s20 && ! -f $state/$store.store.json ]] || unexpected
        emit_file "$captured/store-list-$store-1.stdout" > "$state/$store.store.json"
        if [[ $scenario == s14 && $store == jt-dev ]]; then
            printf '{"store":{"id":"bad-id","name":"jt-dev"}}\n'
            exit 0
        fi
        replay "store-create-$store" ;;

    'model list')
        [[ $# == 4 && $3 == --store-id ]] || unexpected
        store=$(store_for_id "$4") || replay model-list-nostore
        if [[ $store == jt-dev ]]; then
            case $scenario in
                s17-missing) printf '{}\n'; exit 0 ;;
                s17-wrong-type) printf '{"authorization_models":{}}\n'; exit 0 ;;
                s32) replay model-list-nostore ;;
            esac
        fi
        [[ -f $state/$store.store.json ]] || replay model-list-nostore
        if [[ -f $state/$store.model.json ]]; then replay model-list-1; fi
        replay model-list-0 ;;

    'model get')
        [[ $# == 6 && $3 == --store-id && $5 == --format && $6 == json ]] || unexpected
        store=$(store_for_id "$4") || replay model-get-nostore
        [[ -f $state/$store.store.json ]] || replay model-get-nostore
        [[ -f $state/$store.model.json ]] || unexpected
        replay model-get-json "$state/$store.model.json" ;;

    'model write')
        [[ $# == 6 && $3 == --store-id && $5 == --file && -s $6 && $6 == */packages/authz/model.fga ]] || unexpected
        [[ $scenario != s20 ]] || unexpected
        store=$(store_for_id "$4") || replay model-get-nostore
        if [[ $scenario == s32 && $store == jt-dev ]]; then
            : > "$state/disappeared"
            replay model-get-nostore
        fi
        [[ -f $state/$store.store.json ]] || replay model-get-nostore
        if [[ $scenario == s15 ]]; then printf 'synthetic model write failure\n' >&2; exit 1; fi
        if [[ $scenario == s16 && $store == jt-dev ]]; then
            model=$(< "$captured/model-get-json.stdout")
            printf '%s\n' "${model/\"tenant\"/\"different\"}" > "$state/$store.model.json"
        else
            emit_file "$captured/model-get-json.stdout" > "$state/$store.model.json"
        fi
        replay model-write ;;

    'model transform')
        if [[ $# == 4 && $3 == --file && -s $4 && $4 == */packages/authz/model.fga ]]; then
            if [[ $scenario == s18 ]]; then printf 'synthetic invalid model\n' >&2; exit 1; fi
            replay model-transform
        fi
        [[ $# == 6 && $3 == --input-format && $4 == json && $5 == --file && -s $6 ]] || unexpected
        # b1/rt/{tr,get}.dsl = 실물 fga model transform --input-format json --file <해당 JSON>.
        model=$(< "$6")
        model=${model//$'\r'/}
        server=$(< "$captured/model-get-json.stdout")
        if [[ $model == "$(< "$captured/model-transform.stdout")" ]]; then
            emit_file "$captured/tr.dsl"
        elif [[ $model == "$server" ]]; then
            emit_file "$captured/get.dsl"
        elif [[ $model == "${server/\"tenant\"/\"different\"}" ]]; then
            while IFS= read -r line; do printf '%s\n' "${line/type tenant/type different}"; done < "$captured/get.dsl"
        else
            unexpected
        fi ;;

    *) unexpected ;;
esac
