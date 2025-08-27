#!/usr/bin/env bash
# Функции для разбора логов nginx в Combined формате

# Каталог с логами (по умолчанию ../04/logs относительно этой папки)
LOG_DIR="${LOG_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../../04/logs" && pwd)}"

# Проверка, что в каталоге есть .log файлы
ensure_logs() {
  shopt -s nullglob
  local files=("$LOG_DIR"/*.log)
  (( ${#files[@]} )) || error_exit "Не найдено файлов логов в $LOG_DIR"
}

# 1) Все записи, отсортированные по коду ответа
parse_by_status() {
  ensure_logs
  cat "$LOG_DIR"/*.log | sort -k9,9n
}

# 2) Все уникальные IP
unique_ips() {
  ensure_logs
  awk '{ print $1 }' "$LOG_DIR"/*.log | sort -u
}

# 3) Все запросы с ошибками (4xx или 5xx)
error_requests() {
  ensure_logs
  awk '$9+0 >= 400 && $9+0 < 600' "$LOG_DIR"/*.log
}

# 4) Все уникальные IP из ошибочных запросов
unique_error_ips() {
  ensure_logs
  awk '$9+0 >= 400 && $9+0 < 600 { print $1 }' "$LOG_DIR"/*.log | sort -u
}
