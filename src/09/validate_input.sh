#!/usr/bin/env bash
set -euo pipefail

# validate_params OUTPUT_PATH INTERVAL
validate_params() {
  local out="$1"
  local interval="$2"

  # Проверим, что интервал — целое число ≥ 3
  if ! [[ "$interval" =~ ^[0-9]+$ ]]; then
    echo "Ошибка: интервал должен быть целым числом." >&2
    exit 2
  fi
  if (( interval < 3 )); then
    echo "Ошибка: минимальный интервал — 3 секунды." >&2
    exit 2
  fi

  # Проверим, что директория для OUTPUT_PATH существует и доступна на запись
  local dir
  dir="$(dirname "$out")"
  if [[ ! -d "$dir" ]]; then
    echo "Ошибка: директория '$dir' не найдена." >&2
    exit 3
  fi
  if [[ ! -w "$dir" ]]; then
    echo "Ошибка: нет прав на запись в директорию '$dir'." >&2
    exit 3
  fi
}
