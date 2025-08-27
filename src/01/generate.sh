#!/usr/bin/env bash

# Временная метка в формате DDMMYY
TIMESTAMP=$(date +"%d%m%y")
# Имя файла лога
LOG_FILE="file_generator.log"

generate() {
    local root="$1"
    local folder_count="$2"
    local letters="$3"
    local files_count="$4"
    local pattern="$5"
    local size="$6"

    local len=${#letters}
    # инициализируем счётчики повторов для каждой буквы
    local -a counts
    for (( i=0; i<len; i++ )); do
        counts[i]=2
    done
    local idx=0

    # создаём строго folder_count папок
    for folder_index in $(seq 1 "$folder_count"); do
        # формируем базовое имя папки
        local base_name=""
        for (( i=0; i<len; i++ )); do
            local ch="${letters:i:1}"
            for (( j=0; j<counts[i]; j++ )); do
                base_name+="$ch"
            done
        done
        # дополняем до минимум 4 символов
        while (( ${#base_name} < 4 )); do
            base_name+="${letters:0:1}"
        done

        local folder_name="${base_name}_${TIMESTAMP}"
        local dirpath="${root}/${folder_name}"

        # проверка свободного места и создание папки
        if ! check_available_space; then
            echo "Остановлено: недостаточно свободного места (< ${MIN_AVAILABLE_SPACE_GB}ГБ)." >&2
            exit 1
        fi
        mkdir -p "$dirpath"
        echo "$(date '+%F %T') | DIR CREATED: $dirpath" >> "$LOG_FILE"

        # готовим имя файла и расширение
        local name_part="${pattern%.*}"
        local ext="${pattern##*.}"
        # дополняем до минимум 4 символов
        while (( ${#name_part} < 4 )); do
            name_part+="${pattern:0:1}"
        done

        # создаём указанное количество файлов
        for (( f=1; f<=files_count; f++ )); do
            local filename="${name_part}_${TIMESTAMP}.${ext}"
            local filepath="${dirpath}/${filename}"
            # сначала пытаемся через fallocate, иначе через dd
            fallocate -l "$size" "$filepath" 2>/dev/null \
                || dd if=/dev/zero of="$filepath" bs=1K count=${size%kb} status=none
            echo "$(date '+%F %T') | FILE CREATED: $filepath | SIZE: $size" >> "$LOG_FILE"
            # расширяем name_part для следующего файла
            name_part+="${name_part: -1}"
        done

        # обновляем счётчики для следующей папки
        (( counts[idx]++ ))
        idx=$(( (idx+1) % len ))
    done
}
