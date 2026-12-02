#!/bin/bash

echo ""
echo "======================================"
echo "       LINUX SYSTEM MONITOR"
echo "======================================"

# CPU utilization using /proc/stat
read cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat
idle1=$((idle + iowait))
total1=$((user + nice + system + idle + iowait + irq + softirq + steal))

sleep 1

read cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat
idle2=$((idle + iowait))
total2=$((user + nice + system + idle + iowait + irq + softirq + steal))

total_diff=$((total2 - total1))
idle_diff=$((idle2 - idle1))

if [ "$total_diff" -gt 0 ]; then
    cpu_usage=$(( (100 * (total_diff - idle_diff)) / total_diff ))
else
    cpu_usage=0
fi

# Memory information
total_memory=$(free -m | awk '/Mem:/ {print $2}')
used_memory=$(free -m | awk '/Mem:/ {print $3}')
available_memory=$(free -m | awk '/Mem:/ {print $7}')

if [ "$total_memory" -gt 0 ]; then
    memory_percent=$((used_memory * 100 / total_memory))
else
    memory_percent=0
fi

# Disk information
disk_info=$(df -h / | awk 'NR==2 {print $2, $3, $4, $5}')
read total_disk used_disk free_disk disk_percent <<< "$disk_info"
disk_percent=${disk_percent%\%}

# System information
hostname_name=$(hostname)
kernel_info=$(uname -r)
uptime_info=$(uptime -p)

echo "Hostname          : $hostname_name"
echo "Linux Kernel     : $kernel_info"
echo "Uptime           : $uptime_info"
echo "--------------------------------------"
echo "CPU Usage         : ${cpu_usage}%"
echo "Memory Total     : ${total_memory} MB"
echo "Memory Used      : ${used_memory} MB"
echo "Memory Available : ${available_memory} MB"
echo "Memory Usage     : ${memory_percent}%"
echo "Disk Total       : $total_disk"
echo "Disk Used        : $used_disk"
echo "Disk Available   : $free_disk"
echo "Disk Usage       : ${disk_percent}%"
echo "--------------------------------------"

# Warning checks
status="NORMAL"

if [ "$cpu_usage" -ge 80 ]; then
    echo "WARNING: High CPU usage!"
    status="WARNING"
fi

if [ "$memory_percent" -ge 80 ]; then
    echo "WARNING: High memory usage!"
    status="WARNING"
fi

if [ "$disk_percent" -ge 80 ]; then
    echo "WARNING: High disk usage!"
    status="WARNING"
fi

echo "Overall Status   : $status"
echo "======================================"
