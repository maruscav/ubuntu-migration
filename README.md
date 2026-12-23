# ubuntu-migration

## Backup (old PC)
Close Firefox and other apps first.

```bash
cd /tmp
wget -O backup.sh https://raw.githubusercontent.com/maruscav/ubuntu-migration/main/backup.sh
bash backup.sh /run/media/$USER/BACKUP
```

## Restore (new PC)
Run right after installing Ubuntu, before opening Firefox.

```bash
cd /tmp
wget -O restore.sh https://raw.githubusercontent.com/maruscav/ubuntu-migration/main/restore.sh
ls -d /run/media/$USER/BACKUP/* /media/$USER/BACKUP/*
# Use the folder shown above
bash restore.sh /run/media/$USER/BACKUP/ubuntu-migration-YYYY-MM-DD
```
