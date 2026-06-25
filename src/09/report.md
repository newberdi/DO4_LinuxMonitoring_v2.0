## Part 9. Дополнительно. Свой *node_exporter*


#### В скрипт добавляем пункты:

проверка и настройка nginx

![nginx_config](images/image_01.png)

настройка Prometheus

![Prometheus_config](images/image_02.png)

#### Настраиваем порт в VirtualBox

![VirtualBox_port](images/image_03.png)

Проверяем доступность порта в Prometheus

![target_9201](images/image_04.png)

#### Смотрим как наши кастомные метрики в формате Prometheus передаются на сервис:

![html_9201](images/image_05.png)

#### Теперь можно устраивать стресс-тесты и смотреть результаты:

Графы в Prometheus

![pro_graph](images/image_06.png)

Дашборд Grafana

![Grafana_dash](images/image_07.png)