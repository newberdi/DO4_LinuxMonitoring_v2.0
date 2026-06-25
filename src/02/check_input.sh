#!/bin/bash

check_input() {
    if [ $# -ne 3 ]; then
        echo "Введите 3 параметра. Пример: $0 az az.az 3Mb"
        return 1
    fi

    folder_letters="$1"
    file_param="$2"
    file_size="$3"

    if [[ ! "$folder_letters" =~ ^[a-zA-Z]{1,7}$ ]]; then
        echo "Параметр 1 состоит только из букв, максимум 7 для названий папок"
        return 1
    fi

    if [[ ! "$file_param" =~ ^[a-zA-Z]{1,7}\.[a-zA-Z]{1,3}$ ]]; then
        echo "Параметр 2 состоит только из букв, максимум 7 для названий файлов и максимум 3 для расширений"
        return 1
    fi

    file_size_mb=$(echo "$file_size" | sed 's/[Mm][Bb]*$//')
    if [[ ! "$file_size_mb" =~ ^[0-9]+$ ]] || [ "$file_size_mb" -lt 1 ] || [ "$file_size_mb" -gt 100 ]; then
        echo "Параметр 3 должен быть числом от 1 до 100 (в Мегабайтах, можно с суффиксом 'Mb')"
        return 1
    fi

    IFS='.' read -ra file_parts <<< "$file_param"
    file_name_letters="${file_parts[0]}"
    file_ext_letters="${file_parts[1]}"

    export folder_letters
    export file_name_letters
    export file_ext_letters
    export file_size_mb

    return 0
}

count_unique_chars() {
    chars="$1"
    declare -A unique_map
    for (( i = 0; i < ${#chars}; i++ )); do
        char="${chars:$i:1}"
        unique_map["$char"]=1
    done
    echo ${#unique_map[@]}
}

calculate_min_start_index() {
    N=$1
    if [ $N -le 5 ]; then
        echo $N
    else
        echo $((N * (N - 4)))
    fi
}

init_parameters() {
    file_unique_count=$(count_unique_chars "$file_name_letters")
    folder_unique_count=$(count_unique_chars "$folder_letters")
    FILE_START_INDEX=$(calculate_min_start_index $file_unique_count)
    export FILE_START_INDEX
}

contains_bin() {
    path="$1"
    if [[ "$path" =~ /bin/ ]] || [[ "$path" =~ /sbin/ ]] || 
       [[ "$path" =~ /bin$ ]] || [[ "$path" =~ /sbin$ ]] ||
       [[ "$path" =~ /usr/bin ]] || [[ "$path" =~ /usr/sbin ]] ||
       [[ "$path" =~ /usr/local/bin ]] || [[ "$path" =~ /usr/local/sbin ]]; then
        return 0
    else
        return 1
    fi
}

# Ищет подходящие для засорения директории
find_base_dirs() {
    local dirs=()
    local candidates=("/home" "/tmp" "/var" "/opt" "/usr/local" "/mnt" "/media")
    
    for dir in "${candidates[@]}"; do
        if [ -d "$dir" ] && [ -w "$dir" ] && ! contains_bin "$dir"; then
            dirs+=("$dir")
        fi
    done
    
    echo "${dirs[@]}"
}