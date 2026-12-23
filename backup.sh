#!/usr/bin/env bash
# Run on the OLD computer:  bash backup.sh /run/media/$USER/BACKUP
# Close Firefox and other apps first.
set -euo pipefail
dest="${1:?Usage: bash backup.sh /path/to/external/drive}"
out="$dest/ubuntu-migration-$(date +%F)"
mkdir -p "$out"
sudo -v

apt-mark showmanual > "$out/apt-manual.txt"
snap list > "$out/snap-list.txt"
command -v flatpak >/dev/null && flatpak list --app > "$out/flatpak-list.txt"
dconf dump / > "$out/gnome-settings.ini"

# Reference files
zgrep -h '^Commandline:' /var/log/apt/history.log* > "$out/apt-history.txt" || true
ls -A /opt /usr/local/bin ~/.local/bin > "$out/manual-installs.txt" 2>/dev/null || true
cp -r /etc/apt/sources.list.d "$out/apt-sources"
crontab -l > "$out/crontab.txt" 2>/dev/null || true

# Network shares and their credential files
grep -E '^[^#].*[[:space:]](cifs|nfs4?)[[:space:]]' /etc/fstab > "$out/fstab-shares.txt" || true
for c in $(grep -o 'credentials=[^, ]*' "$out/fstab-shares.txt" | cut -d= -f2 | sort -u); do
  mkdir -p "$out/creds$(dirname "$c")"
  sudo cat "$c" > "$out/creds$c"
done

# Whole home folder
tar -czpf "$out/home.tar.gz" -C "$HOME" \
  --exclude=./.cache --exclude=./.local/share/Trash \
  --exclude=./.config/monitors.xml .

tar -tzf "$out/home.tar.gz" >/dev/null && echo "Backup OK: $out"

echo "Writing data to the drive..."
sync
echo "Unmounting in 5 seconds (Ctrl+C to cancel)..."
sleep 5
case "$(findmnt -n -o TARGET --target "$dest")" in
  /run/media/*|/media/*)
    udisksctl unmount -b "$(findmnt -n -o SOURCE --target "$dest")" && echo "Safe to unplug." ;;
  *) echo "Not a removable drive, left mounted." ;;
esac
