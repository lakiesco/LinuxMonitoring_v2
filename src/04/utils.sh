#!/usr/bin/env bash
# Общие утилиты: парсинг параметров, генерация случайных значений

# Генерирует случайный целочисленный IP-октет (1–254)
random_octet() {
  shuf -i 1-254 -n1
}

# Генерирует случайный IPv4
random_ip() {
  echo "$(random_octet).$(random_octet).$(random_octet).$(random_octet)"
}

# Генерирует случайный HTTP-статус
random_status() {
  shuf -n1 -e 200 201 400 401 403 404 500 501 502 503
}

# Генерирует случайный HTTP-метод
random_method() {
  local methods=(GET POST PUT PATCH DELETE)
  echo "${methods[RANDOM % ${#methods[@]}]}"
}

# Генерирует случайный URL из списка
random_url() {
  local urls=(/ /index.html /login /home /dashboard /api/users /api/orders /products /contact /about)
  echo "${urls[RANDOM % ${#urls[@]}]}"
}

# Генерирует случайный User-Agent из списка
random_agent() {
  local agents=(
    "Mozilla"
    "Google Chrome"
    "Opera"
    "Safari"
    "Internet Explorer"
    "Microsoft Edge"
    "Crawler and bot"
    "Library and net tool"
  )
  echo "${agents[RANDOM % ${#agents[@]}]}"
}

# Печатает сообщение об ошибке и выход с кодом 1
error_exit() {
  echo "Error: $1" >&2
  exit 1
}
