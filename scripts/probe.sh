#!/usr/bin/env bash
set -eu
if [[ $# != 1 ]]; then
    printf 'Usage: bash probe.sh URL\n' >&2
    exit 2
fi
if ! status=$(curl --disable --silent --show-error --max-time 3 --retry 0 \
    --output /dev/null --write-out '%{http_code}' -- "$1"); then
    printf 'Не удалось получить полный HTTP-ответ.\n' >&2
    exit 1
fi
if [[ "$status" != 200 ]]; then
    printf 'Ожидался HTTP 200, получен %s.\n' "$status" >&2
    exit 1
fi
