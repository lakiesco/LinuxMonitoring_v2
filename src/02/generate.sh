#!/usr/bin/env bash
#
# generate.sh — генерирует вложенные папки и файлы с логированием в Part 2
# Лог-файлы: creation.log, creation_2.log, etc.

generate(){
    local base="$1"
    local letters_dirs="$2"
    local letters_file_full="$3"
    local size_mb="${4%Mb}"

    local letters_name="${letters_file_full%%.*}"
    local letters_ext="${letters_file_full##*.}"

    # 1) Создаём базовую папку
    if ! mkdir -p "$base" 2>/dev/null; then
        echo "Ошибка: не могу создать каталог '$base'." >&2
        exit 1
    fi

    # 2) Определяем имя лог-файла в текущей директории
    local log_dir="$(pwd)"
    local logf
    if [[ ! -e "$log_dir/creation.log" ]]; then
        logf="$log_dir/creation.log"
    else
        local max=1
        for f in "$log_dir"/creation_*.log; do
            [[ -e "$f" ]] || continue
            local num="${f##*_}"; num="${num%.log}"
            if [[ "$num" =~ ^[0-9]+$ ]] && (( num > max )); then
                max=$num
            fi
        done
        local next=$((max + 1))
        logf="$log_dir/creation_${next}.log"
    fi
    : > "$logf"

    local date_tag
    date_tag=$(date +%d%m%y)

    # 3) Генерируем файлы в самой базовой папке
    echo -e "$base	$(date +%F_%T)	<DIR>" >> "$logf"
    # случайное число файлов от 1 до 10
    local count_base=$(( RANDOM % 10 + 1 ))
    for ((i=1; i<=count_base; i++)); do
        # имя файла: letters_name повторяется i+1 раз
        local core=""
        for ((k=0; k<=i; k++)); do core+="$letters_name"; done
        local fname="${core}_${date_tag}.${letters_ext}"
        local fpath="$base/$fname"
        dd if=/dev/zero of="$fpath" bs=1M count="$size_mb" &>/dev/null
        echo -e "$fpath	$(date +%F_%T)	${size_mb}MB" >> "$logf"
    done

    # 4) Рекурсивная генерация вложений
    local depth=100
    create_level(){
        local prefix="$1"
        local level="$2"
        check_available_space
        if (( level > depth )); then
            return
        fi

        # имя папки минимум 5 букв + _DDMMYY
        local name_dir="$letters_dirs"
        while (( ${#name_dir} < 5 )); do name_dir+="${letters_dirs:0:1}"; done
        name_dir="${name_dir}_${date_tag}"
        local dirpath="$prefix/$name_dir"
        mkdir -p "$dirpath"
        echo -e "$dirpath	$(date +%F_%T)	<DIR>" >> "$logf"

        # создаём файлы внутри
        local count=$(( RANDOM % 10 + 1 ))
        for ((i=1; i<=count; i++)); do
            local core=""
            for ((k=0; k<=i; k++)); do core+="$letters_name"; done
            local fname="${core}_${date_tag}.${letters_ext}"
            local fpath="$dirpath/$fname"
            dd if=/dev/zero of="$fpath" bs=1M count="$size_mb" &>/dev/null
            echo -e "$fpath	$(date +%F_%T)	${size_mb}MB" >> "$logf"
        done

        create_level "$dirpath" $((level+1))
    }

    create_level "$base" 1

    echo "Лог записан в $logf"
}
