## Part 8. Готовый дашборд

**== Задание ==**

##### Установи готовый дашборд *Node Exporter Quickstart and Dashboard* с официального сайта **Grafana Labs**.

![Grafana Labs](images/image_01.png)

![Node Exporter Quickstart and Dashboard](images/image_02.png)

![Node Exporter Quickstart start](images/image_03.png)

##### Проведи те же тесты, что и в Части 7.

![Node Exporter Quickstart stress](images/image_04.png)


##### Запусти ещё одну виртуальную машину, находящуюся в одной сети с текущей.

Настраиваем внутреннюю сеть для двух виртуальных машин

![VM_adapter](images/image_05.png)

Назначаем машинам ip адреса
![VM_ips](images/image_06.png)

Проверяем сеть
![VM_ping](images/image_07.png)


##### Запусти тест нагрузки сети с помощью утилиты **iperf3**.

Устанавливаем iperf3
![VM_iperf3](images/image_08.png)

Назначаем одну машину сервером и запускаем тесты
![VM_iperf3_cs](images/image_09.png)


##### Посмотри на нагрузку сетевого интерфейса

![VM_iperf3_dash](images/image_10.png)