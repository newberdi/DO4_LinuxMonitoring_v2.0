#!/bin/bash

sudo apt update

if ! dpkg -l | grep -q prometheus; then
    echo "Установка Prometheus"
    sudo apt install -y prometheus prometheus-node-exporter
else
    echo ""
    echo "Prometheus уже установлен"
fi

if ! command -v grafana-server &> /dev/null || ! dpkg -l | grep -q grafana; then
    echo "Установка Grafana"
    
    if [ ! -f /etc/apt/sources.list.d/grafana.list ]; then
        sudo apt install -y software-properties-common wget apt-transport-https
        wget -q -O - https://packages.grafana.com/gpg.key | sudo gpg --dearmor -o /usr/share/keyrings/grafana-archive-keyring.gpg
        echo "deb [signed-by=/usr/share/keyrings/grafana-archive-keyring.gpg] https://packages.grafana.com/oss/deb stable main" | sudo tee /etc/apt/sources.list.d/grafana.list
        sudo apt update
    fi
    
    sudo apt install -y grafana
    
    sudo systemctl daemon-reload
    sudo systemctl enable grafana-server
    sudo systemctl start grafana-server
else
    echo "Grafana уже установлена"
fi

echo ""
echo "Cтатус служб:"
sudo systemctl is-active --quiet prometheus && echo "Prometheus: запущен" || echo "Prometheus: не запущен"
sudo systemctl is-active --quiet grafana-server && echo "Grafana: запущена" || echo "Grafana: не запущена"

ip_address=$(hostname -I | awk '{print $1}')
echo ""
echo "Доступ к Grafana: http://${ip_address}:3000"
echo "Доступ к Prometheus: http://${ip_address}:9090"