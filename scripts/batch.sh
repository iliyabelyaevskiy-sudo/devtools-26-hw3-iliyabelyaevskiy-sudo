#!/usr/bin/env bash
set -uo pipefail
fail() { printf '%s\n' "$1" >&2; exit 2; }
[[ $# == 3 ]] || fail 'Usage: bash batch.sh INPUT_DIR REPORT_DIR LOG_DIR'
root=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd) || exit 2
[[ -x "$root/.venv/bin/python" ]] || fail 'Нет .venv проекта.'
[[ -d "$1" && -r "$1" && -x "$1" ]] || fail 'Входной каталог отсутствует или недоступен.'
shopt -s nullglob
files=()
for file in "$1"/*.csv; do
    [[ -f "$file" && ! -L "$file" ]] && files+=("$file")
done
[[ ${#files[@]} != 0 ]] || fail 'Нет подходящих CSV.'
mkdir -p -- "$2" "$3" || fail 'Не удалось создать каталоги результатов.'
[[ -w "$2" && -x "$2" && -w "$3" && -x "$3" ]] || fail 'Каталоги результатов недоступны для записи.'
processed=0 failed=0
for file in "${files[@]}"; do
    name=${file##*/}
    name=${name%.csv}
    report="$2/$name.json"
    log="$3/$name.log"
    if "$root/.venv/bin/python" "$root/app/analyzer.py" "$file" --output "$report" 2> "$log"; then
        processed=$((processed + 1))
    else
        rm -f -- "$report"
        failed=$((failed + 1))
    fi
done
printf 'processed=%s failed=%s\n' "$processed" "$failed"
[[ $failed == 0 ]]
