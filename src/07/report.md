## Part 7. **Prometheus** и **Grafana**

**== Задание ==**

##### Установить и настроить **Prometheus** и **Grafana** на виртуальную машину

Установка и запуск **Prometheus**:

```bash
sudo apt update
sudo apt install -y prometheus prometheus-node-exporter
sudo systemctl start prometheus
sudo systemctl status prometheus
```
![status_prometheus](images/image_01.png)

Установка и запуск **Grafana**:

```bash
sudo apt-get install -y apt-transport-https wget
sudo mkdir -p /etc/apt/keyrings/
wget -q -O - https://apt.grafana.com/gpg.key | gpg --dearmor | sudo tee /etc/apt/keyrings/grafana.gpg > /dev/null
echo "deb [signed-by=/etc/apt/keyrings/grafana.gpg] https://apt.grafana.com stable main" | sudo tee -a /etc/apt/sources.list.d/grafana.list
sudo apt-get update
sudo apt-get install grafana

sudo systemctl daemon-reload
sudo systemctl start grafana-server
sudo systemctl enable grafana-server
sudo systemctl status grafana-server
```

![status_grafana](images/image_02.png)

##### Получить доступ к веб интерфейсам **Prometheus** и **Grafana** с локальной машины

Настраиваем порты в virtualBox:

![ports](images/image_03.png)


Проверяем доступ к сервисам:

![prometheus_host](images/image_04.png)


![grafana_host](images/image_05.png)


В Prometheus можно добавить кастомные графы:
```promql
100 - (avg by(instance) (irate(node_cpu_seconds_total{instance="localhost:9100"}[5m])) * 100)
node_memory_MemFree_bytes{instance="localhost:9100"} / (1024 * 1024 * 1024)
node_filesystem_avail_bytes{instance="localhost:9100", mountpoint="/"} / (1024 * 1024 * 1024)
rate(node_disk_reads_completed_total{instance="localhost:9100", device="sda"}[5m])
irate(node_disk_writes_completed_total{instance="localhost:9100"}[5m])
```
![Graph](images/image_06.png)

##### Добавить на дашборд **Grafana** отображение ЦПУ, доступной оперативной памяти, свободное место и кол-во операций ввода/вывода на жестком диске

Добавляем Prometheus как источник данных в Grafana:

![data_source](images/image_07.png)

Создаем новый дашборд на основе графов из Prometheus:

![dashboard_vm1](images/image_08.png)


##### Запустить bash-скрипт из [Части 2](#part-2-засорение-файловой-системы) и утилиту **stress** с командой `stress -c 2 -i 1 -m 1 --vm-bytes 32M -t 10s`

Запускаем скрипт из Part 2:

![disk_load](images/image_09.png)

Устанавливаем утилиту и запускаем команду
```bash
sudo apt-get install stress
stress -c 2 -i 1 -m 1 --vm-bytes 32M -t 10s
```

![stress_orig](images/image_10.png)

![stress_1G](images/image_11.png)


Смотрим результаты после засорения диска и стресс-теста:

![vm1_dash_stress](images/image_12.png)