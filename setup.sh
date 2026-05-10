#!/bin/bash
export DEBIAN_FRONTEND=noninteractive

# IMPORT ENV FILE
if [ ! -f "/home/vagrant/project/.env" ]; then
    echo "Critical error: .env file not found. Copy .env.example to .env and configure it."
    exit 1
fi
source /home/vagrant/project/.env

# CONSTANTS
PROJECT_DIR="/home/vagrant/project"
PUBLIC_DIR="${PROJECT_DIR}/public"
SETUP_DIR="${PROJECT_DIR}/setup"

OPENCART_URL="https://github.com/opencart/opencart/releases/download/${OPENCART_VERSION}/opencart-${OPENCART_VERSION}.zip"

# CHECK REQUIRED PATHS
REQUIRED_PATHS=(
    "${SETUP_DIR}/development.conf"
)

for p in "${REQUIRED_PATHS[@]}"; do
    if [ ! -e "$p" ]; then
        echo "Critical error: Path $p not found."
        exit 1
    fi
done

# UPDATE AND INSTALL PACKAGES
apt-get update -y
apt-get upgrade -y
apt-get install -y apache2 mysql-server php php-mysql libapache2-mod-php \
php-curl php-gd php-intl php-mbstring php-xml php-zip php-dom php-bcmath \
unzip wget

# SET PERMISSIONS
chmod 755 /home/vagrant
usermod -aG www-data vagrant

# NETWORK FIX
cat <<EOF > /etc/netplan/99-vagrant-network.yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    eth0:
      optional: true
    eth1:
      addresses:
        - 192.168.33.10/24
      optional: true
EOF

chmod 600 /etc/netplan/99-vagrant-network.yaml
netplan apply

# CONFIGURE APACHE
sed -i 's/export APACHE_RUN_USER=www-data/export APACHE_RUN_USER=vagrant/' /etc/apache2/envvars
sed -i 's/export APACHE_RUN_GROUP=www-data/export APACHE_RUN_GROUP=vagrant/' /etc/apache2/envvars

cp "${SETUP_DIR}/development.conf" /etc/apache2/sites-available/development.conf
a2ensite -q development.conf
a2dissite -q 000-default.conf
a2enmod rewrite
systemctl restart apache2

# CONFIGURE MYSQL
mysql -e "CREATE DATABASE IF NOT EXISTS ${DB_NAME};"
mysql -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';"
mysql -e "GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'localhost';"
mysql -e "FLUSH PRIVILEGES;"

# OPENCART SETUP
mkdir -p "${PUBLIC_DIR}"

if [ ! -f "${PUBLIC_DIR}/index.php" ]; then
    wget -q "${OPENCART_URL}" -O /tmp/opencart.zip
    unzip -qo /tmp/opencart.zip "opencart-${OPENCART_VERSION}/upload/*" -d /tmp/opencart_dist
    cp -rn /tmp/opencart_dist/opencart-${OPENCART_VERSION}/upload/. "${PUBLIC_DIR}/"

    cp "${PUBLIC_DIR}/config-dist.php" "${PUBLIC_DIR}/config.php"
    cp "${PUBLIC_DIR}/admin/config-dist.php" "${PUBLIC_DIR}/admin/config.php"
fi

# FIX .HTACCESS
HTACCESS_TXT="${PUBLIC_DIR}/.htaccess.txt"
HTACCESS="${PUBLIC_DIR}/.htaccess"
if [ -f "$HTACCESS_TXT" ] && [ ! -f "$HTACCESS" ]; then
    cp "$HTACCESS_TXT" "$HTACCESS"
    sed -i 's/Options +FollowSymlinks/Options +SymLinksIfOwnerMatch/' "$HTACCESS"
fi

# PERMISSIONS FIX
chown -R vagrant:vagrant "${PUBLIC_DIR}" 2>/dev/null || true

echo "Provisioning completed."
