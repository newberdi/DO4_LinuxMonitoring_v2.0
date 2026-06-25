#!/bin/bash

LOG_DIR="../04/logs"

checks() {
    if [ $# != 1 ]; then
        echo "Использование: $0 <номер_опции>" >&2
        echo "  1 - Все записи, отсортированные по коду ответа" >&2
        echo "  2 - Все уникальные IP" >&2
        echo "  3 - Запросы с ошибками (4хх, 5хх)" >&2
        echo "  4 - Уникальные IP среди ошибочных запросов" >&2
        exit 1
    fi

    if [[ ! "$1" =~ ^[1-4]$ ]]; then
        echo "Ошибка: введите цифру от 1 до 4" >&2
        exit 1
    fi
    
    if [ ! -d "$LOG_DIR" ]; then
        echo "Ошибка: директория с логами не найдена: $LOG_DIR" >&2
        exit 1
    fi
    
    if [ -z "$(ls "$LOG_DIR"/access_*.log 2>/dev/null)" ]; then
        echo "Ошибка: файлы логов не найдены в $LOG_DIR" >&2
        exit 1
    fi
}

get_all_sorted_by_code() {
    awk '{printf "%04d %s\n", $8, $0}' "$LOG_DIR"/access_*.log | \
    sort -n | \
    sed 's/^[0-9]* //'
}

get_unique_ips() {
    awk '{print $1}' "$LOG_DIR"/access_*.log | \
    sort -u
}

get_error_requests() {
    awk '$8 >= 400 && $8 < 600' "$LOG_DIR"/access_*.log
}

get_unique_error_ips() {
    awk '$8 >= 400 && $8 < 600 {print $1}' "$LOG_DIR"/access_*.log | \
    sort -u
}