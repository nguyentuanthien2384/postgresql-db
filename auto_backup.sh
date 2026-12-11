#!/bin/bash
set -e

BACKUP_DIR="/var/backups/postgres"
CONTAINER_NAME="postgres_db"
DB_USER="postgres"
DB_NAME="ecommerce_db"
DATE=$(date +%Y%m%d_%H%M%S)
FILE_PATH="${BACKUP_DIR}/${DB_NAME}_${DATE}.dump"

mkdir -p "$BACKUP_DIR"

# Backup
docker exec "$CONTAINER_NAME" pg_dump -U "$DB_USER" -d "$DB_NAME" -Fc > "$FILE_PATH"

# Check dung lượng
if [ -s "$FILE_PATH" ]; then
    echo "[$DATE] Backup thanh cong: $FILE_PATH"
else
    echo "[$DATE] LOI: File backup bi rong!" >&2
    exit 1
fi

# Xóa bản backup cũ
find "$BACKUP_DIR" -type f -name "*.dump" -mtime +7 -delete