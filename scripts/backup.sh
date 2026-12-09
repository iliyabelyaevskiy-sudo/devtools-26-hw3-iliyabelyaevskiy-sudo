#!/usr/bin/env bash
set -eu
fail() { printf '%s\n' "$1" >&2; exit 1; }
[[ $# == 2 ]] || fail 'Usage: bash backup.sh DATA_DIR ARCHIVE'
[[ -d "$1" ]] || fail 'Каталог данных отсутствует.'
[[ ! -e "$2" && ! -L "$2" ]] || fail 'Архив уже существует.'
temporary=
cleanup() { [[ -z "$temporary" ]] || rm -f -- "$temporary"; }
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
temporary=$(mktemp "$(dirname -- "$2")/.backup.XXXXXX") || fail 'Не удалось создать временный архив.'
tar -czf "$temporary" -C "$1" . || fail 'Ошибка чтения данных или записи архива.'
# ln не перезапишет существующий архив, даже если он появился во время tar.
ln -- "$temporary" "$2" || fail 'Не удалось сохранить архив.'
