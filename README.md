## D04 - Linux Monitoring v2.0

Real-time system state monitoring and research. The project covers test data generation, log analysis scripting, Prometheus and Grafana monitoring setup, and writing a custom metrics exporter.

### About the Project

This project is a logical continuation of bash scripting studies and a deep dive into practical system monitoring. Scripts for file and log generation and cleanup were created, and a full monitoring stack based on Prometheus and Grafana was deployed to visualize key system metrics.

All operations were performed on a virtual machine running **Ubuntu Server 20.04 LTS**.

### Key Skills

The following technologies and tools were learned and applied during the project:

- **Bash Scripting:** Generating files and folders by mask, working with dates, creating and parsing logs
- **Log Generation:** Creating synthetic logs in nginx combined format
- **Log Analysis:** Using `awk` for filtering and sorting records
- **Monitoring:** Installing and configuring `Prometheus` and `Grafana`
- **Load Testing:** Using the `stress` utility and `iperf3`
- **Web Server:** Configuring `nginx` to serve metrics in Prometheus format
- **Visualization:** Creating and importing dashboards in Grafana, working with GoAccess

### Completed Tasks

The project consists of nine parts, each solving a specific task:

1.  **File Generator:** A script that creates a specified structure of folders and files with disk space control and logging.
2.  **File System Clogging:** A script for creating folders and files in random system locations (excluding bin/sbin) until reaching a 1 GB free space limit.
3.  **File System Cleanup:** A script for deleting created files in three ways: by log file, by creation date and time, and by name mask.
4.  **Log Generator:** A script or C program that generates 5 nginx log files in combined format with random entries for one day each.
5.  **Monitoring:** A script for parsing nginx logs via `awk` with filtering by response codes, unique IPs, and error requests.
6.  **GoAccess:** Using the GoAccess utility for visual log analysis via a web interface.
7.  **Prometheus and Grafana:** Installing and configuring the monitoring stack, creating a dashboard with CPU, memory, and disk metrics, and running load tests.
8.  **Ready-Made Dashboard:** Importing the Node Exporter Quickstart dashboard and testing network load using iperf3.
9.  **Custom node_exporter:** Writing a custom metrics collector in bash or C that serves data via nginx in Prometheus format.
