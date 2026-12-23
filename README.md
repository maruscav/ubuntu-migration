# ubuntu-migration

# Backup step
cd /tmp
wget -O backup.sh https://github.com/maruscav/ubuntu-migration/backup.sh
bash backup.sh /run/media/$USER/BACKUP

# Restore step
cd /tmp
wget -O restore.sh https://github.com/maruscav/ubuntu-migration/restore.sh
ls -d /run/media/$USER/BACKUP/* /media/$USER/BACKUP/*
bash restore.sh /run/media/$USER/BACKUP/ubuntu-migration-2026-12-23
