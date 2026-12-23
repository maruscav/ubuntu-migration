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
bash restore.sh
```
