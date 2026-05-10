#!/bin/bash
set -e

# IMPORT ENV FILE
if [ ! -f "/home/vagrant/project/.env" ]; then
    echo "Critical error: .env file not found. Copy .env.example to .env and configure it."
    exit 1
fi
source /home/vagrant/project/.env

# CONSTANTS
BASE_DIR="/home/vagrant/project"
SOURCE_DIR="${BASE_DIR}/public"
BACKUP_DIR="${BASE_DIR}/backup"

# ROTATION SETUP
RETENTION_DAYS=7
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
DB_DUMP_FILE="db_opencart_${TIMESTAMP}.sql"
BACKUP_FILE="opencart_full_${TIMESTAMP}.tar.gz"

if [ ! -d "${SOURCE_DIR}" ]; then
    echo "Error: Directory ${SOURCE_DIR} not found."
    exit 1
fi

mkdir -p "${BACKUP_DIR}"

# DATABASE DUMP
if ! mysqldump --no-tablespaces -u"${DB_USER}" -p"${DB_PASS}" "${DB_NAME}" > "${BACKUP_DIR}/${DB_DUMP_FILE}"; then
    echo "Error: Database dump failed. Check credentials or MySQL status."
    exit 1
fi

# ARCHIVE FILES AND DB
if ! tar -czf "${BACKUP_DIR}/${BACKUP_FILE}" -C "${BASE_DIR}" public -C "${BACKUP_DIR}" "${DB_DUMP_FILE}"; then
    echo "Error: Archiving failed."
    rm -f "${BACKUP_DIR}/${DB_DUMP_FILE}"
    exit 1
fi

# REMOVE TEMPORARY DB DUMP
rm -f "${BACKUP_DIR}/${DB_DUMP_FILE}"
echo "Local archive created (files + DB): ${BACKUP_DIR}/${BACKUP_FILE}"

# SSH TRANSFER
if scp -q -o StrictHostKeyChecking=accept-new "${BACKUP_DIR}/${BACKUP_FILE}" "${REMOTE_USER}@${REMOTE_HOST}:${REMOTE_DIR}/"; then
    echo "Archive transferred successfully."
else
    echo "Error: SSH transfer failed. Check key configuration and network."
fi

# ROTATION
find "${BACKUP_DIR}" -type f -name "opencart_full_*.tar.gz" -mtime +${RETENTION_DAYS} -delete
echo "Rotation completed."
