#!/bin/bash

# Default threshold
THRESHOLD=60

# Function to get metrics
get_metrics() {
    CPU_USAGE=$(top -bn1 | grep "%Cpu(s)" | sed "s/.*, \([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1}')
    MEM_USAGE=$(free | grep Mem | awk '{print $3/$2 * 100.0}')
    DISK_USAGE=$(df / | grep / | awk '{ print $5 }' | sed 's/%//g')
}

# Function to determine health
check_health() {
    get_metrics
    
    # Check if ANY parameter exceeds the threshold
    if (( $(echo "$CPU_USAGE > $THRESHOLD" | bc -l) )) || \
       (( $(echo "$MEM_USAGE > $THRESHOLD" | bc -l) )) || \
       [ "$DISK_USAGE" -gt "$THRESHOLD" ]; then
        HEALTH="Not Healthy"
    else
        HEALTH="Healthy"
    fi
}

# Main Logic
check_health

if [ "$1" == "explain" ]; then
    echo "VM Health Status: $HEALTH"
    echo "Reasoning:"
    echo "- CPU Usage: $CPU_USAGE% (Threshold: $THRESHOLD%)"
    echo "- Memory Usage: $MEM_USAGE% (Threshold: $THRESHOLD%)"
    echo "- Disk Usage: $DISK_USAGE% (Threshold: $THRESHOLD%)"
else
    echo "VM Health Status: $HEALTH"
fi