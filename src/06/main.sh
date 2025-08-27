#!/usr/bin/env bash
set -euo pipefail

LOG_DIR="${LOG_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../04/logs" && pwd)}"
shopt -s nullglob
logs=( "$LOG_DIR"/*.log )
(( ${#logs[@]} > 0 )) || { echo "Error: нет логов в $LOG_DIR" >&2; exit 1; }

if ! command -v goaccess &>/dev/null; then
  sudo apt update && sudo apt install -y goaccess
fi

# 1) Запускаем GoAccess в фоне
goaccess \
  --log-format=COMBINED \
  --real-time-html \
  --addr=127.0.0.1 \
  --port=7890 \
  --ws-url=localhost \
  -o report.html \
  "${logs[@]}" &

# 2) Запускаем простой HTTP-сервер
echo
echo "Запуск HTTP-сервера на порту 8000..."
echo "Откройте в браузере: http://http://192.168.1.134:8000/report.html"
python3 -m http.server 8000
