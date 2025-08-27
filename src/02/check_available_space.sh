#!/usr/bin/env bash

check_available_space(){
    # Доступное место на / в КБ
    local avail_kb
    avail_kb=$(df --output=avail / | tail -n1)
    local avail_mb=$(( avail_kb / 1024 ))

    if (( avail_mb <= 1024 )); then
        echo "Ошибка: на / осталось ≤1 GB свободного места. Прерываю." >&2
        exit 1
    fi
}
