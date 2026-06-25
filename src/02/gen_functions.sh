#!/bin/bash

# Генерирует имя на основе индекса и ассоциативных массивов
generate_name() {
    index=$1
    chars_in_name=$2
    
    declare -A unique_map
    unique_chars=""
    for (( i = 0; i < ${#chars_in_name}; i++ )); do
        char="${chars_in_name:$i:1}"
        if [ -z "${unique_map[$char]}" ]; then
            unique_map["$char"]=1
            unique_chars="${unique_chars}${char}"
        fi
    done
    
    base_length=5
    extra=$((index / ${#unique_chars}))
    target_length=$((base_length + extra))
    
    char_position=$((index % ${#unique_chars}))
    
    name=""
    for ((i = 0; i < ${#unique_chars}; i++)); do
        current_char="${unique_chars:$i:1}"
        if [ $i -eq $char_position ]; then
            repeat_count=$((target_length - ${#unique_chars} + 1))
        else
            repeat_count=1
        fi
        
        for ((j = 0; j < repeat_count; j++)); do
            name="${name}${current_char}"
        done
    done
    
    echo "$name"
}

generate_filename() {
    index=$1
    name_part=$(generate_name "$index" "$file_name_letters")
    current_date=$(date +%d%m%y)
    echo "${name_part}_${current_date}.${file_ext_letters}"
}

generate_foldername() {
    index=$1
    name_part=$(generate_name "$index" "$folder_letters")
    current_date=$(date +%d%m%y)
    echo "${name_part}_${current_date}"
}

get_free_space_mb() {
    df -BM / | awk 'NR==2 {print $4}' | sed 's/M//'
}

create_folder_with_files() {
    base_dir="$1"
    folder_index="$2"
    start_file_index="$3"
 
    folder_name=$(generate_foldername $folder_index)
    full_folder_path="${base_dir}/${folder_name}"
    
    mkdir -p "$full_folder_path" 2>/dev/null
    if [ $? -ne 0 ]; then
        return 1
    fi
    
    folder_creation_date=$(date +"%d:%m:%y")
    echo "PATH: $full_folder_path, DATE: $folder_creation_date, NAME: $folder_name" >> "$log_file"
    
    local num_files=$((RANDOM % 10 + 1))
    local files_created=0
    local size_created=0
    
    for ((file_idx=0; file_idx<num_files; file_idx++)); do
        # Проверяем свободное место
        if [ $(get_free_space_mb) -le 1024 ]; then
            break
        fi
        
        local file_index=$((start_file_index + file_idx))
        local filename=$(generate_filename $file_index)
        local full_file_path="${full_folder_path}/${filename}"
        
        # Задает файлу размер
        dd if=/dev/zero of="$full_file_path" bs=1M count=$file_size_mb 2>/dev/null
        
        if [ $? -eq 0 ]; then
            # Логируем создание файла
            file_creation_date=$(date +"%d:%m:%y")
            echo "PATH: $full_file_path, DATE: $file_creation_date, NAME: $filename, SIZE: ${file_size_mb}MB" >> "$log_file"
            
            files_created=$((files_created + 1))
            size_created=$((size_created + file_size_mb))
        fi
    done
    
    # Возвращаем количество созданных файлов и занятый размер
    echo "$files_created $size_created"
}