#!/usr/bin/env bash

# Ожидаемое количество аргументов
EXPECTED_ARGS=6
# Максимальная длина списка букв для папок
MAX_DIR_CHARS=7
# Максимальная длина списка букв для имени файла и расширения
MAX_NAME_CHARS=7
MAX_EXT_CHARS=3
# Максимальный размер файла в килобайтах
MAX_FILE_SIZE_KB=100
SIZE_UNIT="kb"

print_usage() {
    cat <<EOF
Использование:
  main.sh <абсолютный_путь> <кол-во_папок> <буквы_для_имен_папок> <файлов_в_каждой_папке> <буквы_для_имени.расширения> <размер_файла${SIZE_UNIT}>

Пример:
  main.sh /opt/test 4 az 5 az.az 3${SIZE_UNIT}
EOF
    exit 1
}

check_args_count() {
    if (( $# != EXPECTED_ARGS )); then
        echo "Ошибка: ожидалось ${EXPECTED_ARGS} аргументов, передано $#." >&2
        print_usage
    fi
}

validate_path() {
    local p="$1"
    if [[ "$p" != /* ]]; then
        echo "Ошибка: путь '$p' должен быть абсолютным." >&2
        print_usage
    fi
}

validate_folder_count() {
    local cnt="$1"
    if ! [[ "$cnt" =~ ^[0-9]+$ ]]; then
        echo "Ошибка: количество папок должно быть целым числом." >&2
        print_usage
    fi
}

validate_folder_chars() {
    local s="$1"
    if ! [[ "$s" =~ ^[a-zA-Z]+$ ]]; then
        echo "Ошибка: символы для папок должны быть буквы A–Z." >&2
        print_usage
    fi
    if (( ${#s} > MAX_DIR_CHARS )); then
        echo "Ошибка: не более ${MAX_DIR_CHARS} символов для папок." >&2
        print_usage
    fi
}

validate_files_count() {
    local cnt="$1"
    if ! [[ "$cnt" =~ ^[0-9]+$ ]]; then
        echo "Ошибка: количество файлов должно быть целым числом." >&2
        print_usage
    fi
}

validate_file_pattern() {
    local pat="$1"
    if ! [[ "$pat" =~ ^([a-zA-Z]{1,${MAX_NAME_CHARS}})\.([a-zA-Z]{1,${MAX_EXT_CHARS}})$ ]]; then
        echo "Ошибка: формат имени файла должен быть name.ext, имя ≤${MAX_NAME_CHARS} букв, расширение ≤${MAX_EXT_CHARS} букв." >&2
        print_usage
    fi
}

validate_file_size() {
    local sz="$1"
    if [[ "$sz" =~ ^([0-9]+)${SIZE_UNIT}$ ]]; then
        local num=${BASH_REMATCH[1]}
        if (( num < 1 || num > MAX_FILE_SIZE_KB )); then
            echo "Ошибка: размер файлов должен быть от 1 до ${MAX_FILE_SIZE_KB}${SIZE_UNIT}." >&2
            print_usage
        fi
    else
        echo "Ошибка: размер файлов должен оканчиваться на '${SIZE_UNIT}', например '3${SIZE_UNIT}'." >&2
        print_usage
    fi
}
