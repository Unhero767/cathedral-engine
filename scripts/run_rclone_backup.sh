#!/bin/zsh
PATH="/opt/miniconda3/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
LOGFILE="/Users/kennethdallmier/cathedral_engine/logs/rclone_backup.log

echo "[$(date)] Starting scheduled rclone corpus & ledger sync..." >> "$LOGFILE"

rclone sync ~/corpus gdrive:Cathedral_Knowledge_Base/corpus \
  --exclude ".git/**" \
  --exclude ".venv/**" \
  --exclude "node_modules/**" \
  --exclude "__pycache__/**" \
  --exclude ".DS_Store" >> "$LOGFILE" 2>&1

if [ $? -eq 0 ]; then
    echo "[$(date)] [SUCCESS] rclone backup completed cleanly." >> "$LOGFILE"
else
    echo "[$(date)] [ERROR] rclone backup encountered errors." >> "$LOGFILE"
fi
