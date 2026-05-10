# OpenCart Vagrant Environment

Automated environment for local OpenCart development based on **Ubuntu 24.04**. Supports **libvirt (with NFS)** and **VirtualBox**. The root project directory is mounted at `/home/vagrant/project` and synchronized with the host. After installation, the website files will be located in the `public/` directory.

## Quick Start
### 1. Environment file
Copy the environment file and specify your own data for OpenCart, the database, and (optionally) backups:
```bash
cp .env.example .env
```

### 2. Environment Deployment
To start the deployment, run:
```bash
vagrant up
```
After deployment, the OpenCart installer will be available at `http://192.168.33.10`

## Automated Backup Configuration
### 1. Variables Check
Verify that the `REMOTE_HOST`, `REMOTE_USER`, and `REMOTE_DIR` variables in the environment file are filled with your data.

### 2. Server Access via Keys
Create the `ssh_keys` directory:
```bash
mkdir -p ssh_keys
```
Backups are sent via SCP to the remote server. Generate a key pair if you do not have one:
```bash
ssh-keygen -t rsa -b 4096 -f ssh_keys/backup_key -N ""
```
The private SSH key must be in the `ssh_keys/backup_key` file, and the public key must be in the `~/.ssh/authorized_keys` file on the remote server.

### 3. Automated Backup Activation
Log into the Vagrant VM via SSH by running:
```bash
vagrant ssh
```
Execute the `setup_backup.sh` script with superuser privileges:
```bash
sudo bash /home/vagrant/project/setup_backup.sh
```
After this, a DB dump will be created, `public/` files will be archived, and sent to the server every day at 03:00 AM via cron (with 7-day rotation).

### 4. Manual Backup
To run the backup script manually from the host, execute: 
```bash
vagrant ssh -c "/home/vagrant/project/backup_opencart.sh"
```
Or, if you are already inside the Vagrant VM:
```bash
/home/vagrant/project/backup_opencart.sh
```