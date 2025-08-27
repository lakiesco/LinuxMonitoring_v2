#!/usr/bin/env bash
set -euo pipefail

# Подключаем модули
source "$(dirname "$0")/check_args.sh"
source "$(dirname "$0")/check_space.sh"
source "$(dirname "$0")/generate.sh"

# Проверяем и разбираем аргументы
check_args_count "$@"
TARGET_PATH="$1"
FOLDER_COUNT="$2"
FOLDER_CHARS="$3"
FILES_PER_FOLDER="$4"
FILE_PATTERN="$5"
FILE_SIZE="$6"

validate_path          "$TARGET_PATH"
validate_folder_count  "$FOLDER_COUNT"
validate_folder_chars  "$FOLDER_CHARS"
validate_files_count   "$FILES_PER_FOLDER"
validate_file_pattern  "$FILE_PATTERN"
validate_file_size     "$FILE_SIZE"

# Финальная проверка свободного места
if ! check_available_space; then
    echo "Остановлено: недостаточно свободного места." >&2
    exit 1
fi

# Запускаем генерацию
generate "$TARGET_PATH" "$FOLDER_COUNT" "$FOLDER_CHARS" "$FILES_PER_FOLDER" "$FILE_PATTERN" "$FILE_SIZE"
