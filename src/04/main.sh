#!/bin/bash

source ./log_config.sh

main() {
    # Проверка аргументов
    if [[ $# -ne 0 ]]; then
        echo "Скрипт не требует параметров"
        exit 1
    fi
    
    create_logs_dir
    
    start_day=$((RANDOM % 361))
    
    for ((day=start_day; day<start_day+5; day++)); do
        if ! generate_log_for_day "$day"; then
            echo "Ошибка при генерации логов за день $day" >&2
        fi
    done
    
    echo "Готово! Логи сохранены в папку: $LOGS_DIR"
}

main "$@"