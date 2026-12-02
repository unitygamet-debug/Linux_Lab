#!/bin/bash

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$PROJECT_DIR/backups"
RESTORE_DIR="$PROJECT_DIR/restored"
LOG_FILE="$PROJECT_DIR/logs/backup_restore.log"

mkdir -p "$BACKUP_DIR" "$RESTORE_DIR" "$PROJECT_DIR/logs"

log_activity() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') | $1 | $2" >> "$LOG_FILE"
}

create_backup() {
    echo ""
    echo "========== FILE BACKUP =========="

    read -p "Enter source directory (default: sample_data/StudentFiles): " source_dir

    if [ -z "$source_dir" ]; then
        source_dir="$PROJECT_DIR/sample_data/StudentFiles"
    fi

    if [[ "$source_dir" != /* ]]; then
        source_dir="$PROJECT_DIR/$source_dir"
    fi

    if [ ! -d "$source_dir" ]; then
        echo "ERROR: Source directory does not exist."
        log_activity "BACKUP" "FAILED - Source directory missing"
        return
    fi

    if [ ! -r "$source_dir" ]; then
        echo "ERROR: Source directory is not readable."
        log_activity "BACKUP" "FAILED - Source not readable"
        return
    fi

    folder_name=$(basename "$source_dir")
    timestamp=$(date '+%Y%m%d_%H%M%S')
    archive="$BACKUP_DIR/${folder_name}_${timestamp}.tar.gz"

    tar -czf "$archive" -C "$(dirname "$source_dir")" "$folder_name"

    if [ $? -eq 0 ] && tar -tzf "$archive" >/dev/null 2>&1; then
        echo ""
        echo "BACKUP SUCCESSFUL!"
        echo "Archive: $archive"
        echo "Created: $(date)"
        echo "Integrity: Verified"
        log_activity "BACKUP" "SUCCESS - $archive"
    else
        echo "ERROR: Backup failed."
        log_activity "BACKUP" "FAILED - Archive creation error"
    fi
}

restore_backup() {
    echo ""
    echo "========== FILE RESTORATION =========="

    mapfile -t archives < <(find "$BACKUP_DIR" -maxdepth 1 -type f -name "*.tar.gz")

    if [ ${#archives[@]} -eq 0 ]; then
        echo "No backup archives found."
        return
    fi

    echo "Available backups:"
    for i in "${!archives[@]}"; do
        echo "$((i+1)). $(basename "${archives[$i]}")"
    done

    read -p "Select backup number: " choice

    if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -lt 1 ] || [ "$choice" -gt ${#archives[@]} ]; then
        echo "Invalid selection."
        log_activity "RESTORE" "FAILED - Invalid selection"
        return
    fi

    selected_archive="${archives[$((choice-1))]}"

    if ! tar -tzf "$selected_archive" >/dev/null 2>&1; then
        echo "ERROR: Archive is invalid."
        log_activity "RESTORE" "FAILED - Invalid archive"
        return
    fi

    timestamp=$(date '+%Y%m%d_%H%M%S')
    destination="$RESTORE_DIR/restore_$timestamp"

    mkdir -p "$destination"

    tar -xzf "$selected_archive" -C "$destination"

    if [ $? -eq 0 ]; then
        echo ""
        echo "RESTORATION SUCCESSFUL!"
        echo "Restored to: $destination"
        echo "Restored contents:"
        ls -R "$destination"
        log_activity "RESTORE" "SUCCESS - $selected_archive -> $destination"
    else
        echo "ERROR: Restoration failed."
        log_activity "RESTORE" "FAILED - Extraction error"
    fi
}

while true; do
    echo ""
    echo "======= BACKUP & RESTORE TOOL ======="
    echo "1. Create Backup"
    echo "2. Restore Backup"
    echo "3. View Backup Archives"
    echo "4. Exit"
    read -p "Enter choice: " choice

    case "$choice" in
        1) create_backup ;;
        2) restore_backup ;;
        3)
            echo ""
            echo "Available backup archives:"
            ls -lh "$BACKUP_DIR"
            ;;
        4)
            echo "Exiting Backup & Restore Tool."
            break
            ;;
        *)
            echo "Invalid choice. Please try again."
            ;;
    esac
done
