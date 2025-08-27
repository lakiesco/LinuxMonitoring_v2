#!/usr/bin/env bash
set -euo pipefail

# Определим директорию скрипта
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"

# Параметры по умолчанию
OUTPUT="/usr/share/nginx/html/metrics.html"
INTERVAL=3

# Загрузка функций
# validate_input.sh должен определить функцию validate_params
# collect_metrics.sh — функцию collect_metrics
source "$SCRIPT_DIR/validate_input.sh"
source "$SCRIPT_DIR/collect_metrics.sh"

# Парсинг аргументов
usage() {
  cat <<EOF >&2
Использование: $0 [-o OUTPUT_PATH] [-i INTERVAL_SECONDS]
  -o  Путь до выходного файла метрик (по умолчанию $OUTPUT)
  -i  Интервал обновления, сек (минимум 3, по умолчанию $INTERVAL)
EOF
  exit 1
}

while getopts "o:i:" opt; do
  case "$opt" in
    o) OUTPUT="$OPTARG" ;;
    i) INTERVAL="$OPTARG" ;;
    *) usage ;;
  esac
done

# Проверка параметров
validate_params "$OUTPUT" "$INTERVAL"

# Основной цикл
while true; do
  collect_metrics "$OUTPUT"
  sleep "$INTERVAL"
done
