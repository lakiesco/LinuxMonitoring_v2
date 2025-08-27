#!/usr/bin/env bash

DIR="$(dirname "$(readlink -f "$0")")"

. "$DIR/check_args.sh"             || { echo "Ошибка: $DIR/check_args.sh не найден"; exit 1; }
. "$DIR/check_available_space.sh" || { echo "Ошибка: $DIR/check_available_space.sh не найден"; exit 1; }
. "$DIR/generate.sh"               || { echo "Ошибка: $DIR/generate.sh не найден"; exit 1; }

case "$PWD" in
  *"/bin"/*|*"/sbin"/*|*"/bin"|*"/sbin")
    echo "Ошибка: не из bin/sbin." >&2; exit 1;;
esac

start_ts=$(date +%s)
start_human=$(date '+%F %T')

check_args "$@"

letters_dirs="$1"
date_tag=$(date +%d%m%y)

# Вычисляем run_dir
if [[ ${#letters_dirs} -eq 2 ]]; then
  # для двух букв ищем первый незанятый вариант z на позициях 2..5
  first=${letters_dirs:0:1}
  second=${letters_dirs:1:1}
  for pos in 2 3 4 5; do
    core=""
    for ((i=1;i<=5;i++)); do
      if (( i==pos )); then core+="$second"; else core+="$first"; fi
    done
    candidate="${core}_${date_tag}"
    [[ ! -d "$PWD/$candidate" ]] && { run_dir="$candidate"; break; }
  done
  # если все уже есть — возвращаемся к первому варианту
  [[ -z "$run_dir" ]] && run_dir="${first}${second}${first}${first}${first}_${date_tag}"
else
  # дополняем первой буквой до 5 знаков
  core="$letters_dirs"
  pad=${letters_dirs:0:1}
  while (( ${#core} < 5 )); do
    core+="$pad"
  done
  run_dir="${core}_${date_tag}"
fi

base="$PWD/$run_dir"

# Проверка места
check_available_space

# Убеждаемся, что папка создана
mkdir -p "$base"

# Генерируем
generate "$base" "$1" "$2" "$3"

# Находим последний лог и дописываем туда время
logf=$(ls -1t creation*.log 2>/dev/null | head -n1)
if [[ -z "$logf" ]]; then
  echo "Ошибка: не найден файл creation*.log" >&2
  exit 1
fi

end_ts=$(date +%s)
end_human=$(date '+%F %T')
elapsed=$(( end_ts - start_ts ))
h=$(( elapsed/3600 )); m=$((( elapsed%3600 )/60 )); s=$(( elapsed%60 ))
elapsed_fmt=$(printf "%02d:%02d:%02d" $h $m $s)

{
  echo
  echo "=== Время выполнения ==="
  echo "Начало   : $start_human"
  echo "Окончание: $end_human"
  echo "Итого    : $elapsed_fmt"
} >> "$logf"

echo
echo "Начало   : $start_human"
echo "Окончание: $end_human"
echo "Итого    : $elapsed_fmt"
