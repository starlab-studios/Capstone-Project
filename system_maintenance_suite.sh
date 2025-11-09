#!/bin/bash
# ==============================================
# System Maintenance Suite - Single Bash Script
# ==============================================

LOGFILE="/var/log/maintenance.log"
BACKUP_DIR="/backup/$(date +%F)"
mkdir -p "$BACKUP_DIR"

# ---------- Function: Backup ----------
backup_system() {
    echo "[$(date)] Starting backup..." | tee -a "$LOGFILE"
    rsync -av --progress /home /etc "$BACKUP_DIR" >> "$LOGFILE" 2>&1
    echo "[$(date)] Backup completed. Files saved in $BACKUP_DIR" | tee -a "$LOGFILE"
}

# ---------- Function: Update & Clean ----------
update_system() {
    echo "[$(date)] Updating system..." | tee -a "$LOGFILE"
    sudo apt update && sudo apt upgrade -y >> "$LOGFILE" 2>&1
    echo "[$(date)] Cleaning up system..." | tee -a "$LOGFILE"
    sudo apt autoremove -y && sudo apt autoclean >> "$LOGFILE" 2>&1
    echo "[$(date)] System updated and cleaned successfully!" | tee -a "$LOGFILE"
}

# ---------- Function: Log Monitor ----------
monitor_logs() {
    echo "[$(date)] Checking logs for issues..." | tee -a "$LOGFILE"
    LOG_FILE="/var/log/syslog"
    KEYWORDS="error|failed|warning"

    grep -iE "$KEYWORDS" "$LOG_FILE" > /tmp/log_alerts.txt
    if [ -s /tmp/log_alerts.txt ]; then
        echo "⚠️  Issues found! Check /tmp/log_alerts.txt" | tee -a "$LOGFILE"
    else
        echo "✅ No critical issues found." | tee -a "$LOGFILE"
    fi
}

# ---------- Menu ----------
while true; do
    clear
    echo "======================================"
    echo "   🔧 Linux System Maintenance Suite  "
    echo "======================================"
    echo "1. Backup System"
    echo "2. Update & Clean System"
    echo "3. Monitor Logs"
    echo "4. Exit"
    echo "======================================"
    read -p "Enter your choice [1-4]: " choice

    case $choice in
        1) backup_system ;;
        2) update_system ;;
        3) monitor_logs ;;
        4) echo "Exiting... Goodbye!" | tee -a "$LOGFILE"; exit ;;
        *) echo "Invalid option. Try again!" ;;
    esac

    read -p "Press Enter to continue..."
done
