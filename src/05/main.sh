#!/bin/bash

source ./analyze_logs.sh

main() {
    checks "$@"
    
    case "$1" in
        1)
            get_all_sorted_by_code
            ;;
        2)
            get_unique_ips
            ;;
        3)
            get_error_requests
            ;;
        4)
            get_unique_error_ips
            ;;
        *)
            echo "Неизвестная опция: $option" >&2
            exit 1
            ;;
    esac
}

main "$@"