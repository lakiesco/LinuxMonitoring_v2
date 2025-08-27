#!/usr/bin/env bash

# Минимальный свободный объём (ГБ)
MIN_AVAILABLE_SPACE_GB=1

check_available_space() {
    local avail_gb=$(df --output=avail -BG / | tail -n1 | tr -dc '0-9')
    if (( avail_gb < MIN_AVAILABLE_SPACE_GB )); then
        return 1
    else
        return 0
    fi
}
