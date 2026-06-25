#!/bin/bash

IFS='.' read -ra file_parts <<< "$files_names"
file_name_letters="${file_parts[0]}"
file_ext_letters="${file_parts[1]}"

# Считает буквы для уникальных сочетаний
count_unique_chars() {
    chars="$1"
    # Использует ассоциативный массив для отслеживания уникальных символов
    declare -A unique_map
    for (( i = 0; i < ${#chars}; i++ )); do
        char="${chars:$i:1}"
        unique_map["$char"]=1
    done
    echo ${#unique_map[@]}
}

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
    
    unique_count=${#unique_chars}
    
    min_length=$((4 > unique_count + 1 ? 4 : unique_count + 1))
    
    extra=$((index / unique_count))
    target_length=$((min_length + extra))
    
    char_position=$((index % unique_count))
    
    name=""
    for ((i = 0; i < unique_count; i++)); do
        current_char="${unique_chars:$i:1}"
        if [ $i -eq $char_position ]; then
            repeat_count=$((target_length - unique_count + 1))
        else
            repeat_count=1
        fi
        
        for ((j = 0; j < repeat_count; j++)); do
            name="${name}${current_char}"
        done
    done
    
    echo "$name"
}

function create_folders { 
    folder_index=$1 
    start_file_index=$2
    
    new_folder=$(generate_name $folder_index $folders_names)
    new_folder+="_"$(date +"%d%m%y")
    mkdir -p $dir/$new_folder
    echo "DIR: $dir/$new_folder | NAME: $new_folder | DATE: $(date '+%Y-%m-%d %H:%M')"  >> "$log_file"
    
    for (( k = 0; k < $files_num; k++ )); do
        if [ $(check_memory) -eq 1 ]; then
            echo "Закончилось свободное место на диске" >> "$log_file"
            echo "Закончилось свободное место на диске"
            exit 1
        fi
        
        file_index=$((start_file_index + k))
        new_file=$(generate_name $file_index $file_name_letters)"_"$(date +"%d%m%y").$file_ext_letters
        
        dd if=/dev/zero of="$dir/$new_folder/$new_file" bs=1K count=$file_size 2>/dev/null
        
        echo "FILE: $dir/$new_folder/$new_file | NAME: $new_file | DATE: $(date '+%Y-%m-%d %H:%M') | SIZE: ${file_size}kb" >> "$log_file"
    done
}

function check_memory() {
    avail_kb=$(df -Pk "$dir" 2>/dev/null | awk 'NR==2 {print $4}')
    error="0"
    
    if [ -n "$avail_kb" ] && [ "$avail_kb" -lt "1048576" ]; then
        error="1"
    fi
    
    echo "$error"
}