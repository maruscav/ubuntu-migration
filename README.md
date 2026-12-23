# ubuntu-migration

# Backup step
cd /tmp
wget -O backup.sh https://raw.githubusercontent.com/YOUR_USERNAME/ubuntu-migration/main/backup.sh
bash backup.sh /run/media/$USER/BACKUP

# Restore step
cd /tmp
wget -O restore.sh https://raw.githubusercontent.com/YOUR_USERNAME/ubuntu-migration/main/restore.sh
ls -d /run/media/$USER/BACKUP/* /media/$USER/BACKUP/*
bash restore.sh /run/media/$USER/BACKUP/ubuntu-migration-2026-12-23
