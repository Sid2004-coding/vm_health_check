#!/bin/bash

# Default threshold
THRESHOLD=60

# Function to check CPU usage
check_cpu() {
    CPU_USAGE=$(top -bn1 | grep "%Cpu(s)" | sed "s/.*, \([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1}')
    if (( $(echo "$CPU_USAGE > $THRESHOLD" |bc -l) )); then
        echo "CPU usage is above threshold: $CPU_USAGE%"
    else
        echo "CPU usage is within limit: $CPU_USAGE%"
    fi
}

# Function to check memory usage
check_memory() {
    MEM_USAGE=$(free | grep Mem | awk '{print $3/$2 * 100.0}')
    if (( $(echo "$MEM_USAGE > $THRESHOLD" |bc -l) )); then
        echo "Memory usage is above threshold: $MEM_USAGE%"
    else
        echo "Memory usage is within limit: $MEM_USAGE%"
    fi
}

# Function to check disk usage
check_disk() {
    DISK_USAGE=$(df / | grep / | awk '{ print $5 }' | sed 's/%//g')
    if [ "$DISK_USAGE" -gt "$THRESHOLD" ]; then
        echo "Disk usage is above threshold: $DISK_USAGE%"
    else
        echo "Disk usage is within limit: $DISK_USAGE%"
    fi
}

# Main script
case "$1" in
    explain)
        echo "This script checks CPU, memory, and disk usage against a predefined threshold.";
        echo "Usage: ./vm_health_check.sh [explain]";
        exit 0;
        ;; 
    *)
        check_cpu;
        check_memory;
        check_disk;
        exit 0;
        ;; 
esac
