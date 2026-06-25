#!/bin/bash
source ./config.sh

validate_datetime_format() {
    datetime="$1"
    
    if [[ ! "$datetime" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}\ [0-9]{2}:[0-9]{2}$ ]]; then
        return 1
    fi
    return 0
}

safe_remove() {
    path="$1"
    
    [ ! -e "$path" ] && return
    
    object_type="файл"
    [ -d "$path" ] && object_type="папка"
    
    if [ "$object_type" = "папка" ]; then
        rm -rf "$path" 2>/dev/null
    else
        rm -f "$path" 2>/dev/null
    fi
    
    if [ $? -eq 0 ]; then
        if [ "$object_type" = "папка" ]; then
            TOTAL_FOLDERS_DELETED=$((TOTAL_FOLDERS_DELETED + 1))
        else
            TOTAL_FILES_DELETED=$((TOTAL_FILES_DELETED + 1))
        fi
        DELETED_OBJECTS+=("$object_type: $path")
    fi
}

# Метод 1: Очистка по лог файлу
clean_by_log() {
  [ ! -f "$LOG_FILE" ] && { echo "Лог файл '$LOG_FILE' не найден"; exit 1; }
    
    echo "=== Очистка по лог файлу ===" >> "$CLEAN_LOG"
    echo "Запуск: $(date '+%Y-%m-%d %H:%M:%S')" >> "$CLEAN_LOG"
    
    files_to_remove=()
    folders_to_remove=()
    
    while IFS= read -r line; do
        [[ "$line" =~ ^PATH:\ (.+),\ DATE: ]] || continue
        path="${BASH_REMATCH[1]}"
        
        if [[ "$line" =~ SIZE: ]]; then
            files_to_remove+=("$path")
        else
            folders_to_remove+=("$path")
        fi
    done < "$LOG_FILE"
    
    for file in "${files_to_remove[@]}"; do
        safe_remove "$file"
    done
    
    for folder in "${folders_to_remove[@]}"; do
        safe_remove "$folder"
    done
}

# Метод 2: Очистка по дате и времени
clean_by_datetime() {
    start_datetime="$1"
    end_datetime="$2"
    error="Используйте формат: ГГГГ-ММ-ДД ЧЧ:ММ"
    
    if [ -n "$start_datetime" ] && [ -n "$end_datetime" ]; then
        if ! validate_datetime_format "$start_datetime"; then
            echo "Ошибка: Неверный формат начальной даты: '$start_datetime'"
            echo "$error"
            exit 1
        fi
        
        if ! validate_datetime_format "$end_datetime"; then
            echo "Ошибка: Неверный формат конечной даты: '$end_datetime'"
            echo "$error"
            exit 1
        fi
    else
        echo "Введите временной диапазон для очистки:"
        
        while true; do
            read -p "Начальная дата (ГГГГ-ММ-ДД ЧЧ:ММ): " start_datetime
            if validate_datetime_format "$start_datetime"; then
                break
            else
                echo "Ошибка: попробуйте еще раз"
            fi
        done
        
        while true; do
            read -p "Конечная дата (ГГГГ-ММ-ДД ЧЧ:ММ): " end_datetime
            if validate_datetime_format "$end_datetime"; then
                break
            else
                echo "Ошибка: попробуйте еще раз"
            fi
        done
    fi
    
    # Преобразуем в timestamp для проверки порядка
    start_timestamp=$(date -d "$start_datetime" +%s 2>/dev/null)
    end_timestamp=$(date -d "$end_datetime" +%s 2>/dev/null)
    
    if [ -z "$start_timestamp" ] || [ -z "$end_timestamp" ]; then
        echo "Ошибка: Неверная дата. Проверьте введенные значения"
        exit 1
    fi
    
    if [ "$start_timestamp" -gt "$end_timestamp" ]; then
        echo "Ошибка: Начальная дата позже конечной"
        exit 1
    fi
    
    echo "=== Очистка по времени: $start_datetime - $end_datetime ===" >> "$CLEAN_LOG"
    echo "Запуск: $(date '+%Y-%m-%d %H:%M:%S')" >> "$CLEAN_LOG"
    
    for base_dir in "${BASE_DIRS[@]}"; do
        test_folder="$base_dir/test_folders"
        [ ! -d "$test_folder" ] && continue
        
        echo "Поиск в $test_folder..." >> "$CLEAN_LOG"
        
        while IFS= read -r obj; do
            safe_remove "$obj" "создано $start_datetime-$end_datetime"
        done < <(find "$test_folder" \( -type f -o -type d \) \
            -newermt "$start_datetime" ! -newermt "$end_datetime" 2>/dev/null | sort -r)
    done
}

# Метод 3: Очистка по маске
clean_by_mask() {

    read -p "Введите маску (например: az_010124): " mask
    
    [ -z "$mask" ] && { echo "Маска не введена"; exit 1; }
    
    echo "=== Очистка по маске: $mask ===" >> "$CLEAN_LOG"
    echo "Запуск: $(date '+%Y-%m-%d %H:%M:%S')" >> "$CLEAN_LOG"
    
    for base_dir in "${BASE_DIRS[@]}"; do
        test_folder="$base_dir/test_folders"
        [ ! -d "$test_folder" ] && continue
        
        echo "Поиск в $test_folder..." >> "$CLEAN_LOG"
        
        while IFS= read -r file; do
            safe_remove "$file"
        done < <(find "$test_folder" -type f -name "*${mask}*" 2>/dev/null)
        
        while IFS= read -r folder; do
            [ "$folder" = "$test_folder" ] && continue
            safe_remove "$folder"
        done < <(find "$test_folder" -type d -name "*${mask}*" 2>/dev/null | sort -r)
    done
}

clean_empty_test_folders() {
    echo "" >> "$CLEAN_LOG"
    echo "Проверка пустых test_folders..." >> "$CLEAN_LOG"
    
    for base_dir in "${BASE_DIRS[@]}"; do
        test_folder="$base_dir/test_folders"
        
        if [ -d "$test_folder" ] && [ -z "$(ls -A "$test_folder" 2>/dev/null)" ]; then
            echo "  Удаляем пустую: $test_folder" >> "$CLEAN_LOG"
            safe_remove "$test_folder" "пустая родительская папка test_folders"
        fi
    done
}
