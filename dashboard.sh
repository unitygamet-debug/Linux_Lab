#!/bin/bash

PROJECT_DIR="$HOME/Linux_Admin_Toolkit"

echo "=============================================="
echo "    LINUX ADMINISTRATION & AUTOMATION TOOLKIT"
echo "=============================================="

while true; do
    echo
    echo "1. Backup & Restoration"
    echo "2. System Monitoring & Log Analysis"
    echo "3. Process, Service & Disk Analysis"
    echo "4. Automated Maintenance & Validation"
    echo "5. View Project Reports"
    echo "6. Exit"
    echo "----------------------------------------------"

    read -r -p "Enter your choice: " choice

    case "$choice" in

        1)
            echo
            echo "Launching Backup & Restoration..."
            bash "$PROJECT_DIR/backup.sh"
            ;;

        2)
            echo
            echo "Launching System Monitoring..."
            bash "$PROJECT_DIR/monitor.sh"

            echo
            echo "Launching Log Analyzer..."
            bash "$PROJECT_DIR/log_analyzer.sh"
            ;;

        3)
            echo
            echo "Launching Process, Service & Disk Analysis..."
            bash "$PROJECT_DIR/process_service_disk.sh"
            ;;

        4)
            echo
            echo "Launching Automated Maintenance..."
            bash "$PROJECT_DIR/maintenance.sh"
            ;;

        5)
            echo
            echo "========== PROJECT REPORTS =========="
            ls -lh "$PROJECT_DIR/reports"
            ;;

        6)
            echo
            echo "Exiting Linux Administration Toolkit."
            break
            ;;

        *)
            echo
            echo "Invalid choice. Please enter 1 to 6."
            ;;
    esac
done
