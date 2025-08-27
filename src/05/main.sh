#!/usr/bin/env bash
set -euo pipefail

# Функция вывода ошибки и выхода
error_exit() {
  echo "Error: $1" >&2
  exit 1
}

# Подключаем функции парсинга логов
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/parser.sh"

# Показать справку
usage() {
  cat <<EOF >&2
Usage: $0 <option>

Где <option>:
  1  — вывести все записи, отсортированные по коду ответа
  2  — вывести все уникальные IP
  3  — вывести все запросы с ошибками (код 4xx или 5xx)
  4  — вывести все уникальные IP из ошибочных запросов
EOF
  exit 1
}

# Проверяем, что передан ровно один параметр
(( $# == 1 )) || usage

opt=$1
[[ "$opt" =~ ^[1-4]$ ]] || error_exit "Параметр должен быть числом от 1 до 4"

case "$opt" in
  1) parse_by_status ;;
  2) unique_ips ;;
  3) error_requests ;;
  4) unique_error_ips ;;
esac
