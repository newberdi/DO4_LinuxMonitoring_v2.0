#!/bin/bash

run_part2() {
    cd ../02
    bash main.sh az az.az 30Mb
}

run_stress() {
    if ! command -v stress >/dev/null 2>&1; then
      echo "Установка утилиты stress"
      sudo apt install stress
      exit 1
    fi
    stress -c 2 -i 1 -m 1 --vm-bytes 32M -t 10s
}

cleanup() {
    echo ""
    echo "Удаление файлов..."
    cd ../03 || { echo "Ошибка: не удалось перейти в директорию ../03"; exit 1; }
    bash main.sh 1
    cd - > /dev/null || exit 1
}

main() {
    echo "Выберите вариант:"
    echo "1. Запустить скрипт из Часть 2"
    echo "2. stress"
    echo "3. Удалить файлы из Часть 2"
    
    read -p "Я выбираю: " choice
    
    case $choice in
        1)
            run_part2
            ;;
        2)
            run_stress
            ;;
        3)
            cleanup
            ;;
        *)
            echo "Неверный выбор. Завершение."
            exit 1
            ;;
    esac
    
    echo ""
    echo "Операция завершена"
}

main