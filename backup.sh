#!/usr/bin/env bash
# Run on the OLD computer:  bash backup.sh /media/vlad/YOUR_USB
# Close Firefox and other apps first.
set -euo pipefail
dest="${1:?Usage: bash backup.sh /path/to/external/drive}"
out="$dest/ubuntu-migration-$(date +%F)"
mkdir -p "$out"

apt-mark showmanual > "$out/apt-manual.txt"
snap list > "$out/snap-list.txt"
command -v flatpak >/dev/null && flatpak list --app > "$out/flatpak-list.txt"

# What you typed to install things (only as far back as the logs go)
zgrep -h '^Commandline:' /var/log/apt/history.log* > "$out/apt-history.txt" || true
# Software installed outside apt/snap
ls -A /opt /usr/local/bin ~/.local/bin > "$out/manual-installs.txt" 2>/dev/null || true
# Third-party repositories and scheduled jobs
cp -r /etc/apt/sources.list.d "$out/apt-sources"
crontab -l > "$out/crontab.txt" 2>/dev/null || true

# Whole home folder, including dotfiles, SSH keys and the Firefox profile
tar -czpf "$out/home.tar.gz" -C "$HOME" \
  --exclude=./.cache --exclude=./.local/share/Trash \
  --exclude=./.config/monitors.xml .

tar -tzf "$out/home.tar.gz" >/dev/null && echo "Backup OK: $out"
