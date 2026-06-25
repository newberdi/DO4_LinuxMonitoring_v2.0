#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/check_input.sh"
source "$SCRIPT_DIR/gen_functions.sh"

main() {
    if ! check_input "$@"; then
        exit 1
    fi
    
    init_parameters
    
    start_time=$(date +%s)
    start_date=$(date '+%Y-%m-%d %H:%M:%S')
    log_file="$SCRIPT_DIR/system_clogging.log"
    
    echo "=== Лог создания папок и файлов ===" > "$log_file"
    echo "Начало: $start_date" >> "$log_file"
    echo "Исходные параметры: Буквы для названий папок: $folder_letters, Буквы для названий файлов: $file_param, Размер: ${file_size_mb}Мб" >> "$log_file"
    echo "" >> "$log_file"
    echo "Создано:" >> "$log_file"
    echo "===============" >> "$log_file"
    
    base_dirs=($(find_base_dirs))
    if [ ${#base_dirs[@]} -eq 0 ]; then
        echo "Ошибка: не найдены подходящие для записи директории" >> "$log_file"
        echo "Ошибка: не найдены подходящие для записи директории"
        exit 1
    fi
    
    echo "Записано в директорию: ${base_dirs[*]}" >> "$log_file"
    
    folder_count=0
    file_global_counter=$FILE_START_INDEX
    total_files=0
    total_size_mb=0
    
    while [ $folder_count -lt 100 ] && [ $(get_free_space_mb) -gt 1024 ]; do

        base_dir_index=$((RANDOM % ${#base_dirs[@]}))
        base_dir="${base_dirs[$base_dir_index]}/test_folders"
        
        result=$(create_folder_with_files "$base_dir" "$folder_count" "$file_global_counter")
        
        if [ $? -eq 0 ]; then
            read files_created size_created <<< "$result"
            
            folder_count=$((folder_count + 1))
            file_global_counter=$((file_global_counter + files_created))
            total_files=$((total_files + files_created))
            total_size_mb=$((total_size_mb + size_created))
        fi
        
        sleep 0.1
    done
    
    # Итоговая статистика
    end_time=$(date +%s)
    end_date=$(date '+%Y-%m-%d %H:%M:%S')
    total_time=$((end_time - start_time))
    
    hours=$((total_time / 3600))
    minutes=$(( (total_time % 3600) / 60 ))
    seconds=$((total_time % 60))
    
    echo "" >> "$log_file"
    echo "=== Итог ===" >> "$log_file"
    echo "Конец: $end_date" >> "$log_file"
    echo "Общее время работы скрипта: ${hours}h ${minutes}m ${seconds}s" >> "$log_file"
    echo "Папок создано: $folder_count" >> "$log_file"
    echo "Файлов создано: $total_files" >> "$log_file"
    echo "Места занято: ${total_size_mb}MB" >> "$log_file"
    echo "Свободно осталось: $(get_free_space_mb)MB" >> "$log_file"
    
    echo -e "Готово. Лог: \033[0;33m$log_file\033[0m"
    echo -e "\033[0;32mСоздано: $folder_count папок, $total_files файлов, занято ${total_size_mb} MB\033[0m"
}

main "$@"