#!/bin/bash

# Конфигурация
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="$SCRIPT_DIR/../02/system_clogging.log" 
CLEAN_LOG="$SCRIPT_DIR/cleanup.log"
BASE_DIRS=("/home" "/tmp" "/var" "/opt" "/usr/local" "/mnt" "/media")

# Глобальные переменные
TOTAL_FOLDERS_DELETED=0
TOTAL_FILES_DELETED=0
declare -a DELETED_OBJECTS
