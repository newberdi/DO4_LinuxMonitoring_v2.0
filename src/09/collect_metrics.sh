#!/bin/bash

cd "$(dirname "$0")"
METRICS_FILE="metrics"

if ! command -v bc &> /dev/null; then
    sudo apt update && sudo apt install -y bc
fi

# CPU
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}')
echo "# HELP cpu_usage CPU usage percentage" > $METRICS_FILE
echo "# TYPE cpu_usage gauge" >> $METRICS_FILE
echo "cpu_usage $CPU_USAGE" >> $METRICS_FILE

# RAM
MEM_TOTAL=$(free -b | grep Mem | awk '{print $2}')
MEM_USED=$(free -b | grep Mem | awk '{print $3}')
MEM_PERCENT=$(echo "scale=2; $MEM_USED * 100 / $MEM_TOTAL" | bc)

echo "" >> $METRICS_FILE
echo "# HELP memory_total Total memory in bytes" >> $METRICS_FILE
echo "# TYPE memory_total gauge" >> $METRICS_FILE
echo "memory_total $MEM_TOTAL" >> $METRICS_FILE

echo "# HELP memory_used Used memory in bytes" >> $METRICS_FILE
echo "# TYPE memory_used gauge" >> $METRICS_FILE
echo "memory_used $MEM_USED" >> $METRICS_FILE

echo "# HELP memory_percent Memory usage percentage" >> $METRICS_FILE
echo "# TYPE memory_percent gauge" >> $METRICS_FILE
echo "memory_percent $MEM_PERCENT" >> $METRICS_FILE

# Диск
DISK_TOTAL=$(df -B1 / | tail -1 | awk '{print $2}')
DISK_USED=$(df -B1 / | tail -1 | awk '{print $3}')
DISK_PERCENT=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')

echo "" >> $METRICS_FILE
echo "# HELP disk_total Total disk space in bytes" >> $METRICS_FILE
echo "# TYPE disk_total gauge" >> $METRICS_FILE
echo "disk_total $DISK_TOTAL" >> $METRICS_FILE

echo "# HELP disk_used Used disk space in bytes" >> $METRICS_FILE
echo "# TYPE disk_used gauge" >> $METRICS_FILE
echo "disk_used $DISK_USED" >> $METRICS_FILE

echo "# HELP disk_percent Disk usage percentage" >> $METRICS_FILE
echo "# TYPE disk_percent gauge" >> $METRICS_FILE
echo "disk_percent $DISK_PERCENT" >> $METRICS_FILE

# Метрики записи/чтения
ROOT_DEVICE=$(df / | tail -1 | awk '{print $1}' | sed 's/\/dev\///')

TOTAL_READ=0
TOTAL_WRITTEN=0
TOTAL_IO_TIME=0

while read -r line; do
    DEVICE=$(echo "$line" | awk '{print $3}')
    
if [[ "$DEVICE" == loop* ]] || [[ "$DEVICE" == ram* ]] || [[ "$DEVICE" == sr* ]] || [[ "$DEVICE" == dm-* ]]; then
        continue
    fi
    SECTORS_READ=$(echo "$line" | awk '{print $6}')
    SECTORS_WRITTEN=$(echo "$line" | awk '{print $10}')
    IO_TIME_MS=$(echo "$line" | awk '{print $13}')
    
    TOTAL_READ=$((TOTAL_READ + SECTORS_READ * 512))
    TOTAL_WRITTEN=$((TOTAL_WRITTEN + SECTORS_WRITTEN * 512))
    TOTAL_IO_TIME=$((TOTAL_IO_TIME + IO_TIME_MS))
done < /proc/diskstats

IO_TIME_SECONDS=$(echo "scale=3; $TOTAL_IO_TIME / 1000" | bc)

echo "" >> $METRICS_FILE
echo "# HELP disk_read_bytes_total Total bytes read from disk" >> $METRICS_FILE
echo "# TYPE disk_read_bytes_total counter" >> $METRICS_FILE
echo "disk_read_bytes_total{device=\"all_physical\"} $TOTAL_READ" >> $METRICS_FILE

echo "# HELP disk_write_bytes_total Total bytes written to disk" >> $METRICS_FILE
echo "# TYPE disk_write_bytes_total counter" >> $METRICS_FILE
echo "disk_write_bytes_total{device=\"all_physical\"} $TOTAL_WRITTEN" >> $METRICS_FILE

echo "# HELP disk_io_time_seconds Total time spent on disk I/O" >> $METRICS_FILE
echo "# TYPE disk_io_time_seconds counter" >> $METRICS_FILE
echo "disk_io_time_seconds{device=\"all_physical\"} $IO_TIME_SECONDS" >> $METRICS_FILE

# Добавляем время последнего обновления
TIMESTAMP=$(date +%s)
echo "" >> $METRICS_FILE
echo "# HELP last_update Unix timestamp of last update" >> $METRICS_FILE
echo "# TYPE last_update gauge" >> $METRICS_FILE
echo "last_update $TIMESTAMP" >> $METRICS_FILE

echo "Metrics updated at $(date)"