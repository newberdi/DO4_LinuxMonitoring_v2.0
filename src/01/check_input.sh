#!/bin/bash

if [ "$#" -ne "6" ]; then 
    echo "Введите 6 параметров. Пример: $0 /opt/test 4 az 5 az.az 3kb"
    exit 1
fi

dir=$1
folders_num=$2
folders_names=$3
files_num=$4
files_names=$5
file_size=$6

if [[ "${dir:0:1}" != "/" ]]; then
    echo "Параметр 1 должен быть абсолютным путём. Пример: /home/project/src/01"
    exit 1
fi

if [[ "$folders_num" =~ [^0-9]+ ]] || [ "$folders_num" -lt 1 ]; then
    echo "Параметр 2 - количество вложенных папок. Введите положительное число"
    exit 1
fi 

if [[ ! "$folders_names" =~ ^[a-zA-Z]{1,7}$ ]]; then
    echo "Параметр 3 состоит только из букв, максимум 7 для названий папок"
    exit 1
fi

if [[ "$files_num" =~ [^0-9]+ ]] || [ "$files_num" -lt 1 ]; then
    echo "Параметр 4 - количество файлов. Введите положительное число"
    exit 1
fi 

if [[ ! "$files_names" =~ ^[a-zA-Z]{1,7}\.[a-zA-Z]{1,3}$ ]] ; then
    echo "Параметр 5 состоит только из букв, максимум 7 для названий файлов и максимум 3 для расширений"
    exit 1
fi

file_size=${file_size%kb}
if [[ "$file_size" =~ [^0-9]+ ]] || [ "$file_size" -lt 1 ] || [ "$file_size" -gt 100 ]; then
    echo "Ошибка: Параметр 6 должен быть числом от 1 до 100 (можно с суффиксом 'kb')"
    exit 1
fi