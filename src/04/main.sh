#!/usr/bin/env bash
# Основной сценарий: парсит параметры, проверяет окружение, запускает генерацию логов
set -euo pipefail

# Пути
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Подключаем утилиты
source "$SCRIPT_DIR/utils.sh"
source "$SCRIPT_DIR/log_generator.sh"

# Значения по умолчанию
DAYS=5
OUTDIR="logs"

usage() {
  cat <<EOF
Usage: $0 [-d days] [-o output_dir]

  -d days         Number of days to generate logs for (integer ≥1, default: 5)
  -o output_dir   Directory to place log files (default: ./logs)

EOF
  exit 1
}

# Парсинг опций
while getopts ":d:o:h" opt; do
  case $opt in
    d)
      [[ "$OPTARG" =~ ^[0-9]+$ && "$OPTARG" -ge 1 ]] \
        || error_exit "Invalid days: must be integer ≥1"
      DAYS=$OPTARG
      ;;
    o)
      OUTDIR=$OPTARG
      ;;
    h|*)
      usage
      ;;
  esac
done

# Проверки
if ! command -v date >/dev/null; then
  error_exit "Command 'date' not found"
fi
if ! command -v shuf >/dev/null; then
  error_exit "Command 'shuf' not found (install coreutils)"
fi

# Создаём каталог вывода, если нужно
if [[ -e "$OUTDIR" && ! -d "$OUTDIR" ]]; then
  error_exit "'$OUTDIR' exists and is not a directory"
fi
mkdir -p "$OUTDIR"

# Генерируем логи
generate_logs "$DAYS" "$OUTDIR"
