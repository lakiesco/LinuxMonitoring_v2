#!/usr/bin/env bash
set -euo pipefail

# main.sh — точка входа для очистки из Part 2.

if [[ $# -ne 1 ]]; then
  echo "Использование: $0 {1|2|3}" >&2
  exit 1
fi

METHOD=$1
case "$METHOD" in
  1|2|3) ;;
  *)
    echo "Ошибка: METHOD должен быть 1, 2 или 3." >&2
    exit 1
    ;;
esac

# Вызываем основной скрипт очистки
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
"$SCRIPT_DIR/cleanup.sh" "$METHOD"
