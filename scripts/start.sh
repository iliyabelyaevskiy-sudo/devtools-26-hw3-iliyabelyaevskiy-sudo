#!/usr/bin/env bash
set -eu
if [[ $# != 0 ]]; then
    printf 'Usage: bash start.sh\n' >&2
    exit 2
fi
root=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
if [[ ! -x "$root/.venv/bin/python" ]]; then
    printf 'Нет .venv: создайте окружение и установите requirements.txt.\n' >&2
    exit 1
fi
exec "$root/.venv/bin/python" "$root/app/server.py"
