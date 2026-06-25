#!/bin/bash

source ./config.sh
source ./clean_functions.sh
source ./report_functions.sh

show_help() {
    echo "Варианты команды:"
    echo "  1. По лог файлу: $0 1"
    echo "  2. По дате и времени: $0 2 или $0 2 2024-12-18 10:00 2024-12-18 23:59"  
    echo "  3. По маске: $0 3"
    exit 1
}

[ $# -lt 1 ] && show_help

method="$1"
>"$CLEAN_LOG"

case "$method" in
    1)
        clean_by_log
        ;;
    2)
        if [ $# -eq 5 ]; then
            # Формат: дата1 время1 дата2 время2
            start_datetime="$2 $3"
            end_datetime="$4 $5"
            clean_by_datetime "$start_datetime" "$end_datetime"
        elif [ $# -eq 1 ]; then
            # Интерактивный ввод
            clean_by_datetime "" ""
        else
            echo "Введите $0 2 ГГГГ-ММ-ДД ЧЧ:ММ ГГГГ-ММ-ДД ЧЧ:ММ"
            echo "или $0 2 (для интерактивного ввода)"
            exit 1
        fi
        ;;
    3)
        clean_by_mask
        ;;
    *)
        echo "Неверный метод. Используйте 1, 2 или 3"
        show_help
        ;;
esac

clean_empty_test_folders

print_report

print_deleted_objects

echo "Результаты записаны в $CLEAN_LOG"
echo -e "\033[0;31mУдалено: $TOTAL_FOLDERS_DELETED папок, $TOTAL_FILES_DELETED файлов\033[0m"
