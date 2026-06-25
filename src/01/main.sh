#!/bin/bash

source check_input.sh
source gen_functions.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
log_file="$SCRIPT_DIR/creation.log"

mkdir -p "$dir" 2>/dev/null
if ! [[ -d "$dir" ]]; then
    echo "Не удалось создать директорию '$dir'"
    exit 1
fi

start_time=$(date +%s)
start_date=$(date '+%Y-%m-%d %H:%M:%S')


echo "=== Лог создания папок и файлов ===" > "$log_file"
echo "Начало: $(date '+%Y-%m-%d %H:%M:%S')" >> "$log_file"
echo "Исходные параметры:" >> "$log_file"
echo "Путь: $dir" >> "$log_file"
echo "Папок: $folders_num, Буквы для папок: $folders_names, Файлов: $files_num, Буквы для файлов: $files_names, Размер: ${file_size}kb" >> "$log_file"
echo "" >> "$log_file"
echo "Создано:" >> "$log_file"
echo "===============" >> "$log_file"

# чтобы не было повторений имен
file_counter=0

for ((i = 0; i < folders_num; i++)); do
    create_folders "$i" "$file_counter"
    file_counter=$((file_counter + files_num))
done

end_time=$(date +%s)
end_date=$(date '+%Y-%m-%d %H:%M:%S')
start_time=$(date +%s)
total_time=$((end_time - start_time))
hours=$((total_time / 3600))
minutes=$(( (total_time % 3600) / 60 ))
seconds=$((total_time % 60))

echo "" >> "$log_file"
echo "=== Итог ===" >> "$log_file"
echo "Конец: $end_date" >> "$log_file"
echo "Общее время работы скрипта: ${hours}h ${minutes}m ${seconds}s" >> "$log_file"
echo "Папок создано: $folders_num" >> "$log_file"
echo "Файлов создано: $((folders_num * files_num))" >> "$log_file"
echo "Места занято: $((folders_num * files_num * file_size))kb" >> "$log_file"

echo -e "Готово. Лог: \033[0;33m$log_file\033[0m"