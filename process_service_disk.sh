#!/bin/bash

echo "=============================================="
echo "   PROCESS, SERVICE & DISK ANALYSIS TOOL"
echo "=============================================="

show_menu() {
    echo
    echo "1. View Running Processes"
    echo "2. Check System Services"
    echo "3. Analyze Disk Usage"
    echo "4. Exit"
    echo "----------------------------------------------"
}

while true; do
    show_menu
    read -r -p "Enter your choice: " choice

    case "$choice" in
        1)
            echo
            echo "========== TOP RUNNING PROCESSES =========="
            ps aux --sort=-%cpu | head -n 10
            ;;
        2)
            echo
            echo "========== SYSTEM SERVICES =========="
            if command -v systemctl >/dev/null 2>&1; then
                systemctl list-units --type=service --state=running --no-pager | head -n 15
            else
                echo "systemctl is unavailable."
                service --status-all 2>&1 | head -n 15
            fi
            ;;
        3)
            echo
            echo "========== DISK USAGE ANALYSIS =========="
            echo "Filesystem storage:"
            df -h /
            echo
            echo "Largest folders in your home directory:"
            du -sh "$HOME"/* 2>/dev/null | sort -hr | head -n 10
            ;;
        4)
            echo
            echo "Exiting Process, Service & Disk Analysis Tool."
            break
            ;;
        *)
            echo
            echo "Invalid choice. Please enter 1, 2, 3, or 4."
            ;;
    esac
done
