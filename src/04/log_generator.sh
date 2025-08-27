#!/usr/bin/env bash
# Функции для генерации логов nginx в Combined формате

# Описание HTTP-кодов:
# 200 OK                   — запрос успешно выполнен
# 201 Created              — ресурс успешно создан
# 400 Bad Request          — неверный синтаксис запроса
# 401 Unauthorized         — требуется аутентификация
# 403 Forbidden            — отказ в доступе
# 404 Not Found            — ресурс не найден
# 500 Internal Server Error— внутренняя ошибка сервера
# 501 Not Implemented      — метод не реализован
# 502 Bad Gateway          — плохой шлюз
# 503 Service Unavailable  — сервис недоступен

# generate_logs <days> <output_dir>
generate_logs() {
  local days=$1
  local outdir=$2

  local base_date
  base_date=$(date +%Y-%m-%d)

  for (( offset=0; offset<days; offset++ )); do
    # День для лога
    local day
    day=$(date -d "$base_date - $offset days" +%Y-%m-%d)
    local logfile="$outdir/access_log_${day}.log"

    # Число записей
    local n
    n=$(shuf -i 100-1000 -n1)

    # Временные границы суток
    local start_ts end_ts duration
    start_ts=$(date -d "$day 00:00:00" +%s)
    end_ts=$(date -d "$day 23:59:59" +%s)
    duration=$(( end_ts - start_ts ))

    # Получаем n случайных смещений и сортируем
    mapfile -t offsets < <(shuf -i 0-"$duration" -n "$n" | sort -n)

    : > "$logfile"

    for sec in "${offsets[@]}"; do
      local ts time_local ip status method url bytes referer agent
      ts=$(( start_ts + sec ))
      time_local=$(date -d "@$ts" +"%d/%b/%Y:%H:%M:%S %z")
      ip=$(random_ip)
      status=$(random_status)
      method=$(random_method)
      url=$(random_url)
      # Размер тела ответа
      bytes=$(shuf -i 200-5000 -n1)
      referer="-"
      agent=$(random_agent)

      echo "$ip - - [$time_local] \"$method $url HTTP/1.1\" $status $bytes \"$referer\" \"$agent\"" \
        >> "$logfile"
    done

    echo "Generated $n entries → $logfile"
  done
}
