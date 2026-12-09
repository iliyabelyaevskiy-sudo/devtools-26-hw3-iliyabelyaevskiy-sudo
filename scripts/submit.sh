#!/usr/bin/env bash
set -eu
fail() { printf '%s\n' "$1" >&2; exit 1; }
[[ $# == 3 ]] || fail 'Usage: bash submit.sh BASE_URL CSV OUTPUT_JSON'
[[ -f "$2" && -r "$2" ]] || fail 'Входной CSV отсутствует или недоступен.'
[[ ! -d "$3" ]] || fail 'Выходной путь является каталогом.'
temporary=
cleanup() { [[ -z "$temporary" ]] || rm -f -- "$temporary"; }
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
# Соседний временный файл позволяет атомарно заменить результат через rename.
temporary=$(mktemp "$(dirname -- "$3")/.submit.XXXXXX") || fail 'Не удалось создать временный файл.'
if ! status=$(curl --disable --silent --show-error --max-time 10 --retry 0 \
    --form "file=@\"$2\"" --output "$temporary" --write-out '%{http_code}' -- "$1/reports"); then
    fail 'Ошибка передачи HTTP: результат не сохранён.'
fi
[[ "$status" == 201 ]] || fail "Ожидался HTTP 201, получен $status."
mv -f -- "$temporary" "$3" || fail 'Не удалось сохранить результат.'
temporary=
