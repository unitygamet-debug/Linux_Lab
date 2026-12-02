#!/bin/bash

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPORT_DIR="$PROJECT_DIR/reports"

mkdir -p "$REPORT_DIR"

echo ""
echo "===================================="
echo "        LOG FILE ANALYZER"
echo "===================================="

read -p "Enter log file path (Enter for sample log): " log_file

if [ -z "$log_file" ]; then
    log_file="$PROJECT_DIR/sample_data/sample_log.txt"
elif [[ "$log_file" != /* ]]; then
    log_file="$PROJECT_DIR/$log_file"
fi

if [ ! -f "$log_file" ]; then
    echo "ERROR: Log file does not exist."
    exit 1
fi

if [ ! -r "$log_file" ]; then
    echo "ERROR: Log file is not readable."
    exit 1
fi

error_count=$(grep -i -c "error" "$log_file" || true)
warning_count=$(grep -i -c "warning" "$log_file" || true)

timestamp=$(date '+%Y%m%d_%H%M%S')
report_file="$REPORT_DIR/log_report_$timestamp.txt"

echo ""
echo "========== LOG SUMMARY =========="
echo "Log file     : $log_file"
echo "Errors       : $error_count"
echo "Warnings     : $warning_count"

echo ""
echo "========== ERROR ENTRIES =========="
grep -i "error" "$log_file" || echo "No error entries found."

echo ""
echo "========== WARNING ENTRIES =========="
grep -i "warning" "$log_file" || echo "No warning entries found."

{
    echo "===================================="
    echo "         LOG ANALYSIS REPORT"
    echo "===================================="
    echo "Date       : $(date)"
    echo "Log file   : $log_file"
    echo "Errors     : $error_count"
    echo "Warnings   : $warning_count"
    echo ""
    echo "ERROR ENTRIES:"
    grep -i "error" "$log_file" || echo "No error entries found."
    echo ""
    echo "WARNING ENTRIES:"
    grep -i "warning" "$log_file" || echo "No warning entries found."
} > "$report_file"

echo ""
echo "Report saved successfully:"
echo "$report_file"
echo "===================================="
