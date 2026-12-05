# Linux Server Health Monitor

A lightweight, dependency-free Bash script for monitoring Linux server health—checking **CPU cores & load average**, **RAM usage**, **root disk usage**, and the **top 5 memory-consuming processes**, with automatic threshold warnings and optional log-file output.

Built as a practical DevOps / Linux administration project for automated node health diagnostics.

---

## Features
- **CPU Diagnostics:** Displays available CPU cores (`nproc`) and 1m / 5m / 15m load averages (`uptime`).
- **Memory Monitoring:** Calculates used/free RAM (`free -m`) and warns if usage reaches `80%` or higher.
- **Disk Usage Check:** Inspects root filesystem usage (`df -h /`) and warns if usage reaches `80%` or higher.
- **Process Inspection:** Lists the top 5 processes by memory consumption (`ps`).
- **Optional Logging:** Pass a log file path to append timestamped reports (ideal for `cron` jobs).

---

## Prerequisites
- Any Linux distribution (Ubuntu, Amazon Linux, RHEL, Debian, WSL2)
- Standard GNU coreutils (`bash`, `awk`, `free`, `df`, `ps`, `nproc`)

---

## Quick Start

1. **Clone the repository:**
   ```bash
   git clone https://github.com/shibistephenk-1999/linux-server-health-monitor.git
   cd linux-server-health-monitor
   ```

2. **Make the script executable:**
   ```bash
   chmod +x server_health_monitor.sh
   ```

3. **Run the health check:**
   ```bash
   ./server_health_monitor.sh
   ```

4. *(Optional)* **Save output to a log file:**
   ```bash
   ./server_health_monitor.sh health.log
   ```

---

## Automate with Cron (Every 30 Minutes)
To run this automatically on a Linux server, open your crontab (`crontab -e`) and add:
```cron
*/30 * * * * /path/to/server_health_monitor.sh /var/log/server_health.log
```

---

## Example Output
```text
============================================================
 Linux Server Health Report - 2026-12-05 17:00:00
 Hostname : ubuntu-node-01
============================================================

[CPU]
  CPU Cores    : 4
  Load Average : 0.25, 0.18, 0.12 (1m, 5m, 15m)

[MEMORY]
  Total : 7950 MB | Used : 2140 MB (26%) | Free : 4120 MB
  [OK] Memory usage is within healthy limits.

[DISK]
  Filesystem      Size  Used Avail Use% Mounted on
  /dev/sda1        40G   12G   26G  32% /
  [OK] Disk usage is within healthy limits.

[TOP 5 MEMORY-CONSUMING PROCESSES]
    PID COMMAND         %CPU %MEM
   1042 dockerd          0.4  2.1
    812 containerd       0.2  1.4
```
