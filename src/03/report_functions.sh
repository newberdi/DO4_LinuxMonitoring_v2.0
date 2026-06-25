#!/bin/bash
source ./config.sh

print_report() {
    echo "" >> "$CLEAN_LOG"
    echo "=== Итоги ===" >> "$CLEAN_LOG"
    echo "Завершено: $(date '+%Y-%m-%d %H:%M:%S')" >> "$CLEAN_LOG"
    echo "Удалено папок: $TOTAL_FOLDERS_DELETED" >> "$CLEAN_LOG"
    echo "Удалено файлов: $TOTAL_FILES_DELETED" >> "$CLEAN_LOG"
}

print_deleted_objects() {
    echo "" >> "$CLEAN_LOG"
    echo "=== Удаленные объекты: ===" >> "$CLEAN_LOG"
    
    if [ ${#DELETED_OBJECTS[@]} -gt 0 ]; then
        echo "  Папки: $TOTAL_FOLDERS_DELETED" >> "$CLEAN_LOG"
        del_folder_count=0
        for obj in "${DELETED_OBJECTS[@]}"; do
            if [[ "$obj" == "папка:"* ]]; then
                del_folder_count=$((del_folder_count + 1))
                echo "    $del_folder_count. ${obj#папка: }" >> "$CLEAN_LOG"
            fi
        done
        
        echo "" >> "$CLEAN_LOG"
        echo "  Файлы: $TOTAL_FILES_DELETED" >> "$CLEAN_LOG"
        del_file_count=0
        for obj in "${DELETED_OBJECTS[@]}"; do
            if [[ "$obj" == "файл:"* ]]; then
                del_file_count=$((del_file_count + 1))
                echo "    $del_file_count. ${obj#файл: }" >> "$CLEAN_LOG"
            fi
        done
    else
        echo "  (не было удалено ни одного объекта)" >> "$CLEAN_LOG"
    fi
}