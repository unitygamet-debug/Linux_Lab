#!/bin/bash

PROJECT_DIR="$HOME/Linux_Admin_Toolkit"
LOG_FILE="$PROJECT_DIR/logs/maintenance.log"
TEMP_DIR="$PROJECT_DIR/sample_data/temp_test"

mkdir -p "$TEMP_DIR"

log_action() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

echo "=============================================="
echo "   AUTOMATED MAINTENANCE & VALIDATION TOOL"
echo "=============================================="

while true; do
    echo
    echo "1. Clean Test Temporary Files"
    echo "2. Validate Project Scripts"
    echo "3. Check Backup Integrity"
    echo "4. Validate Project Structure"
    echo "5. View Maintenance Log"
    echo "6. Exit"
    echo "----------------------------------------------"

    read -r -p "Enter your choice: " choice

    case "$choice" in
        1)
            echo "Cleaning test temporary files..."
            mkdir -p "$TEMP_DIR"
            touch "$TEMP_DIR/test1.tmp" "$TEMP_DIR/test2.tmp"
            find "$TEMP_DIR" -type f -name "*.tmp" -delete
            log_action "Test temporary files cleaned successfully."
            echo "Temporary test files cleaned."
            ;;
        2)
            echo "Validating project scripts..."
            scripts=("backup.sh" "monitor.sh" "log_analyzer.sh" "process_service_disk.sh")

            for script in "${scripts[@]}"; do
                if [ -f "$PROJECT_DIR/$script" ]; then
                    if bash -n "$PROJECT_DIR/$script"; then
                        echo "PASS: $script"
                        log_action "Syntax validation passed: $script"
                    else
                        echo "FAIL: $script"
                        log_action "Syntax validation failed: $script"
                    fi
                else
                    echo "MISSING: $script"
                    log_action "Script missing: $script"
                fi
            done
            ;;
        3)
            echo "Checking backup integrity..."
            found=0

            for archive in "$PROJECT_DIR"/backups/*.tar.gz; do
                if [ -f "$archive" ]; then
                    found=1
                    if tar -tzf "$archive" >/dev/null 2>&1; then
                        echo "PASS: $(basename "$archive")"
                        log_action "Backup integrity verified: $(basename "$archive")"
                    else
                        echo "FAIL: $(basename "$archive")"
                        log_action "Backup integrity check failed: $(basename "$archive")"
                    fi
                fi
            done

            if [ "$found" -eq 0 ]; then
                echo "No backup archives found."
                log_action "No backup archives available for integrity checking."
            fi
            ;;
        4)
            echo "Checking project structure..."
            folders=("sample_data" "backups" "restored" "reports" "logs")

            for folder in "${folders[@]}"; do
                if [ -d "$PROJECT_DIR/$folder" ]; then
                    echo "PASS: $folder folder exists"
                    log_action "Folder validation passed: $folder"
                else
                    echo "FAIL: $folder folder missing"
                    log_action "Folder validation failed: $folder"
                fi
            done
            ;;
        5)
            echo "========== MAINTENANCE LOG =========="
            if [ -f "$LOG_FILE" ]; then
                cat "$LOG_FILE"
            else
                echo "No maintenance log available yet."
            fi
            ;;
        6)
            echo "Exiting Maintenance Tool."
            log_action "Maintenance tool exited."
            break
            ;;
        *)
            echo "Invalid choice. Please enter a number from 1 to 6."
            ;;
    esac
done
