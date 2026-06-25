#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$SCRIPT_DIR/../04/logs"

v_html() {
    goaccess "$LOG_DIR"/*.log \
      --log-format='%h - [%d %t] "%r" %s "%u"' \
      --date-format=%Y-%m-%d \
      --time-format=%H:%M:%S \
      -o "$SCRIPT_DIR/report.html"
}

v_terminal() {
    goaccess "$LOG_DIR"/*.log \
      --log-format='%h - [%d %t] "%r" %s "%u"' \
      --date-format=%Y-%m-%d \
      --time-format=%H:%M:%S \
      -c
}

if ! command -v goaccess &> /dev/null; then
    echo "Установка goaccess"
    sudo apt-get update && sudo apt-get install -y goaccess
fi

if [ ! -d "$LOG_DIR" ]; then
    echo "Ошибка: Логи не найдены в $LOG_DIR"
    exit 1
fi

if ! ls "$LOG_DIR"/*.log >/dev/null 2>&1; then
    echo "Ошибка: Не найдены файлы .log в директории: $LOG_DIR"
    exit 1
fi

echo "Выберите формат:"
echo "1) HTML отчет"
echo "2) Терминал"
echo "3) Оба"

read -p "Выбор [1/2/3]: " choice

case $choice in
    1)
        v_html
        ;;
    2)
        v_terminal
        ;;
    3)
        v_html
        v_terminal
        ;;
    *)
        echo "Неверный выбор"
        exit 1
        ;;
esac