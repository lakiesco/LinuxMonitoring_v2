#!/usr/bin/env bash
set -euo pipefail

# Первый замер CPU
read _ cpu_user cpu_nice cpu_system cpu_idle cpu_iowait cpu_irq cpu_softirq cpu_steal _ < /proc/stat
prev_idle=$((cpu_idle + cpu_iowait))
prev_total=$((cpu_user + cpu_nice + cpu_system + cpu_idle + cpu_iowait + cpu_irq + cpu_softirq + cpu_steal))

# collect_metrics OUTPUT_PATH
collect_metrics() {
  local out="$1"

  # Новый замер CPU
  read _ u n s i w irq softirq steal _ < /proc/stat
  local idle=$((i + w))
  local total=$((u + n + s + i + w + irq + softirq + steal))

  # Дельты
  local diff_idle=$((idle - prev_idle))
  local diff_total=$((total - prev_total))
  # Избегаем деления на ноль
  if (( diff_total == 0 )); then
    cpu_usage=0
  else
    cpu_usage=$(awk "BEGIN { printf \"%.2f\", (1 - $diff_idle / $diff_total) * 100 }")
  fi

  prev_idle=$idle
  prev_total=$total

  # Память
  local mem_total_kb
  mem_total_kb=$(awk '/MemTotal:/ {print $2}' /proc/meminfo)
  local mem_avail_kb
  mem_avail_kb=$(awk '/MemAvailable:/ {print $2}' /proc/meminfo)
  local mem_used_kb=$((mem_total_kb - mem_avail_kb))
  local mem_usage
  mem_usage=$(awk "BEGIN { printf \"%.2f\", $mem_used_kb/$mem_total_kb * 100 }")

  # Диск (корень)
  local use_perc
  use_perc=$(df -P / | awk 'END {print $5}' | tr -d '%')

  # Запись в файл в Prometheus-формате
  cat > "$out" <<EOF
# HELP custom_cpu_usage_percent Загруженность CPU в процентах
# TYPE custom_cpu_usage_percent gauge
custom_cpu_usage_percent $cpu_usage

# HELP custom_memory_usage_percent Использование ОЗУ в процентах
# TYPE custom_memory_usage_percent gauge
custom_memory_usage_percent $mem_usage

# HELP custom_disk_usage_percent Использование диска (/) в процентах
# TYPE custom_disk_usage_percent gauge
custom_disk_usage_percent $use_perc
EOF
}
