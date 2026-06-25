#!/bin/bash

DIR="$(dirname "$0")"
PORT=9201

chmod +x "$DIR/collect_metrics.sh"
"$DIR/collect_metrics.sh"

sudo mkdir -p /var/www/html
sudo cp "$DIR/metrics" /var/www/html/
sudo chmod 644 /var/www/html/metrics

if ! command -v nginx &> /dev/null; then
    sudo apt update && sudo apt install -y nginx
fi

sudo rm -f /etc/nginx/sites-enabled/custom-metrics 2>/dev/null
sudo rm -f /etc/nginx/sites-enabled/default 2>/dev/null

sudo bash -c "cat > /etc/nginx/sites-available/metrics << 'EOF'
server {
    listen $PORT;
    root /var/www/html;
    
    location = / {
        return 302 /metrics;
    }
    
    location = /metrics {
        try_files /metrics =404;
        default_type text/plain;
        add_header Content-Type text/plain;
    }
}
EOF"

sudo ln -sf /etc/nginx/sites-available/metrics /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl restart nginx

# Настройка Prometheus
if [ -f /etc/prometheus/prometheus.yml ]; then
    if ! grep -q "localhost:$PORT" /etc/prometheus/prometheus.yml; then
        sudo tee -a /etc/prometheus/prometheus.yml > /dev/null << EOF

  - job_name: 'custom_metrics'
    static_configs:
      - targets: ['localhost:$PORT']
EOF
        sudo systemctl restart prometheus 2>/dev/null
    fi
fi

# Новое задание в cron
SCRIPT_DIR="$DIR"
CRON_LINE="* * * * * cd $SCRIPT_DIR && for i in {0..2}; do ./collect_metrics.sh && sudo cp metrics /var/www/html/ && sudo chmod 644 /var/www/html/metrics && sudo chown www-data:www-data /var/www/html/metrics && sleep 5; done"

(crontab -l 2>/dev/null | grep -v "cd $SCRIPT_DIR" | grep -v "collect_metrics.sh"; echo "$CRON_LINE") | crontab -

echo ""
echo "=== Настройка завершена ==="
echo "Метрики: http://localhost:$PORT/metrics"
echo "Остановить: crontab -e"
echo ""

# curl -s http://localhost:$PORT/metrics | head -5