#!/bin/bash
################################################################################
# Script Name : server_health_monitor.sh
# Description : Checks Linux server CPU, memory, disk usage, and top processes,
#               and prints a warning if disk or memory usage crosses thresholds.
# Usage       : ./server_health_monitor.sh [LOG_FILE]
################################################################################

set -euo pipefail

DISK_THRESHOLD=80
MEM_THRESHOLD=80
LOG_FILE="${1:-}"

log() {
    local msg="$1"
    if [[ -n "$LOG_FILE" ]]; then
        echo "$msg" | tee -a "$LOG_FILE"
    else
        echo "$msg"
    fi
}

print_header() {
    log "============================================================"
    log " Linux Server Health Report - $(date '+%Y-%m-%d %H:%M:%S')"
    log " Hostname : $(hostname)"
    log "============================================================"
}

check_cpu() {
    local cores load_avg
    cores=$(nproc)
    load_avg=$(uptime | awk -F'load average:' '{print $2}' | xargs)
    log ""
    log "[CPU]"
    log "  CPU Cores    : $cores"
    log "  Load Average : $load_avg (1m, 5m, 15m)"
}

check_memory() {
    local total_mb used_mb free_mb mem_pct
    read -r total_mb used_mb free_mb <<< "$(free -m | awk '/^Mem:/ {print $2, $3, $4}')"
    mem_pct=$(( used_mb * 100 / total_mb ))

    log ""
    log "[MEMORY]"
    log "  Total : ${total_mb} MB | Used : ${used_mb} MB (${mem_pct}%) | Free : ${free_mb} MB"

    if (( mem_pct >= MEM_THRESHOLD )); then
        log "  [WARNING] Memory usage (${mem_pct}%) is at or above ${MEM_THRESHOLD}%!"
    else
        log "  [OK] Memory usage is within healthy limits."
    fi
}

check_disk() {
    local root_pct
    root_pct=$(df -P / | awk 'NR==2 {gsub("%", "", $5); print $5}')

    log ""
    log "[DISK]"
    df -h / | awk 'NR==1 || NR==2 {print "  " $0}' | while IFS= read -r line; do
        log "$line"
    done

    if (( root_pct >= DISK_THRESHOLD )); then
        log "  [WARNING] Root (/) disk usage (${root_pct}%) is at or above ${DISK_THRESHOLD}%!"
    else
        log "  [OK] Disk usage is within healthy limits."
    fi
}

check_top_processes() {
    log ""
    log "[TOP 5 MEMORY-CONSUMING PROCESSES]"
    ps -eo pid,comm,%cpu,%mem --sort=-%mem | head -n 6 | while IFS= read -r line; do
        log "  $line"
    done
}

main() {
    print_header
    check_cpu
    check_memory
    check_disk
    check_top_processes
    log ""
    log "Health check completed."
}

main
