#!/usr/bin/env bash
set -euo pipefail

# cleanup.sh — реализует три метода очистки засоряющих файлов/папок и логов
# 1 — по лог-файлу (удаляет структуру и сам лог)
# 2 — по дате/времени создания (включительно по последней минуте)
# 3 — по маске имени папки
# Запуск: cleanup.sh METHOD

if [[ $# -ne 1 ]]; then
  echo "Использование: $0 {1|2|3}" >&2
  exit 1
fi
METHOD=$1

# Запрашиваем каталог, где находятся логи и созданные папки
read -rp "Введите каталог для очистки (где лежат логи и папки): " TARGET_DIR
if [[ ! -d "$TARGET_DIR" ]]; then
  echo "Ошибка: каталог '$TARGET_DIR' не существует." >&2
  exit 1
fi

cleanup_by_log() {
  read -rp "Путь к лог-файлу (creation*.log): " logf
  [[ -f "$logf" ]] || { echo "Ошибка: '$logf' не найден." >&2; exit 1; }

  base=$(awk -F'\t' '$3=="<DIR>" { print $1; exit }' "$logf")
  [[ -n "$base" && -d "$base" ]] || {
    echo "Ошибка: не смогли определить корневую папку из лога." >&2; exit 1;
  }

  echo "Удаляю каталог: $base"
  rm -rf -- "$base"

  echo "Удаляю лог: $logf"
  rm -f -- "$logf"

  echo "Готово."
}

cleanup_by_time() {
  echo "Работаем в каталоге: $TARGET_DIR"
  read -rp "Начало интервала (YYYY-MM-DD HH:MM): " start
  if ! [[ "$start" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}\ [0-9]{2}:[0-9]{2}$ ]]; then
    echo "Ошибка: неверный формат начала." >&2
    exit 1
  fi
  read -rp "Конец интервала   (YYYY-MM-DD HH:MM): " end
  if ! [[ "$end" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}\ [0-9]{2}:[0-9]{2}$ ]]; then
    echo "Ошибка: неверный формат конца." >&2
    exit 1
  fi

  # Рассчитываем время окончания интервала +1 минута для включения всей последней минуты
  end_excl=$(date -d "$end + 1 minute" +"%Y-%m-%d %H:%M")

  echo "Удаляю файлы в '$TARGET_DIR', изменённые с '$start' по '$end' (включительно)..."
  find "$TARGET_DIR" -type f -newermt "$start" ! -newermt "$end_excl" -print -delete

  echo "Удаляю пустые директории в '$TARGET_DIR'..."
  find "$TARGET_DIR" -depth -type d -empty -print -delete

  echo "Готово."
}

cleanup_by_mask() {
  echo "Работаем в каталоге: $TARGET_DIR"
  read -rp "Маска папки (letters_DDMMYY): " mask
  if ! [[ "$mask" =~ ^[a-zA-Z]+_[0-9]{6}$ ]]; then
    echo "Ошибка: маска должна быть вида letters_DDMMYY." >&2
    exit 1
  fi

  found=false
  while IFS= read -r dir; do
    echo "Удаляю '$dir'..."
    rm -rf -- "$dir"
    found=true
  done < <(find "$TARGET_DIR" -maxdepth 1 -type d -name "$mask")

  if ! $found; then
    echo "Ничего не удалено: не найдено '$mask'." >&2
    exit 1
  fi

  echo "Готово."
}

case "$METHOD" in
  1) cleanup_by_log ;;
  2) cleanup_by_time ;;
  3) cleanup_by_mask ;;
  *) echo "Ошибка: METHOD должен быть 1, 2 или 3." >&2; exit 1 ;;
esac
