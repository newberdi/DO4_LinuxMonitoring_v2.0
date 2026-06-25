#!/bin/bash

LOGS_DIR="./logs"

generate_ip() {
   echo $((RANDOM % 256)).$((RANDOM % 256)).$((RANDOM % 256)).$((RANDOM % 256))
}

codes=(
"200" # OK: Запрос успешно выполнен.
"201" # Created: Запрос выполнен успешно, и в результате был создан новый ресурс.
"400" # Bad Request: Сервер не может обработать запрос из-за ошибки клиента (например, неправильный синтаксис, формат или маршрутизация запроса).
"401" # Unauthorized: Клиент должен аутентифицировать себя, чтобы получить запрошенный ответ.
"403" # Forbidden: Клиент не имеет прав доступа к контенту (личность клиента известна серверу).
"404" # Not Found: Сервер не может найти запрошенный ресурс.
"500" # Internal Server Error: Произошла внутренняя ошибка сервера, которая мешает ему обработать запрос.
"501" # Not Implemented: Метод запроса не поддерживается сервером и поэтому он не может быть обработан.
"502" # Bad Gateway: Сервер, который является посредником или шлюзом между клиентом и целевым сервером, получает недействительный ответ от целевого сервера.
"503" # Service Unavailable: Сервер временно недоступен из-за перегрузки или обслуживания. Клиент может повторить запрос позднее.
)

methods=("GET" "POST" "PUT" "PATCH" "DELETE")

agents=("Mozilla/5.0 (X11; Linux x86_64; rv:89.0) Gecko/20100101 Firefox/89.0"
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36"
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36 OPR/77.0.4054.203"
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/14.1.1 Safari/605.1.15"
        "Mozilla/5.0 (Windows NT 10.0; WOW64; Trident/7.0; rv:11.0) like Gecko"
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36 Edg/91.0.864.59"
        "Googlebot/2.1 (+http://www.google.com/bot.html)"
        "curl/7.68.0"
        "Apache-HttpClient/4.5.13 (Java/11.0.11)"
)

urls=(
    "/index.html"
    "/about.html"
    "/contact.html"
    "/products.html"
    "/api/v1/products"
    "/login"
    "/admin"
    "/images/logo.png"
    "/css/style.css"
    "/blog/post/123"
    "/search?q=nginx"
    "/download/file.zip"
)

create_logs_dir() {
    if [[ -d "$LOGS_DIR" ]]; then
        if [[ -n "$(ls -A "$LOGS_DIR" 2>/dev/null)" ]]; then
            rm -f "${LOGS_DIR}"/*.log 2>/dev/null
        fi
    else
        mkdir -p "$LOGS_DIR"
    fi
}

generate_log_for_day() {
    days_ago="$1"
    log_date=$(date -d "$days_ago days ago" "+%Y-%m-%d")
    filename="${LOGS_DIR}/access_${log_date}.log"
    
    entries=$((RANDOM % 901 + 100))
    temp_file=$(mktemp)  # Временный файл для сортировки
        
    for ((i=0; i<entries; i++)); do
        hour=$(printf "%02d" $((RANDOM % 24)))
        minute=$(printf "%02d" $((RANDOM % 60)))
        second=$(printf "%02d" $((RANDOM % 60)))
        
        ip=$(generate_ip)
        response_code=${codes[$((RANDOM % ${#codes[@]}))]}
        method=${methods[$((RANDOM % ${#methods[@]}))]}
        agent=${agents[$((RANDOM % ${#agents[@]}))]}
        url=${urls[$((RANDOM % ${#urls[@]}))]}
        
        # nginx log combined format:
        # $remote_addr - $remote_user [$time_ "$request" $status $body_bytes_sent "$http_referer" "$http_user_agent"

        echo "$ip - [${log_date} ${hour}:${minute}:${second}] \"$method $url HTTP/1.1\" $response_code \"$agent\"" >> "$temp_file"
    done
    
    # Сортируем по времени
    sort -t ' ' -k2,2n -k3,3n -k4,4n "$temp_file" > "$filename"
    
    rm "$temp_file"
}