#!/bin/bash
export DEBIAN_FRONTEND=noninteractive
set -e

# IMPORT ENV FILE
if [ ! -f "/home/vagrant/project/.env" ]; then
    echo "Critical error: .env file not found. Copy .env.example to .env and configure it."
    exit 1
fi
source /home/vagrant/project/.env

# CONSTANTS
PROJECT_DIR="/home/vagrant/project"
SSH_DIR="/home/vagrant/.ssh"

echo "=== Backup System Configuration ==="

# CHECK FOR PRIVATE KEY
if [ ! -f "${PROJECT_DIR}/ssh_keys/backup_key" ]; then
    echo "[INFO] Key ${PROJECT_DIR}/ssh_keys/backup_key not found."
    echo "[INFO] Backup not configured (optional skip)."
    exit 0
fi

# CONFIGURE SSH
mkdir -p "$SSH_DIR"
cp "${PROJECT_DIR}/ssh_keys/backup_key" "${SSH_DIR}/id_rsa"
chmod 600 "${SSH_DIR}/id_rsa"
chown -R vagrant:vagrant "$SSH_DIR"
echo "[OK] SSH keys installed."

# CONFIGURE CRON
cat << 'EOF' > /etc/cron.d/opencart_backup
0 3 * * * vagrant /bin/bash /home/vagrant/project/backup_opencart.sh >> /home/vagrant/backup_cron.log 2>&1
EOF
chmod 644 /etc/cron.d/opencart_backup
echo "[OK] Cron job created."
