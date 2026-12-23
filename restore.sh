#!/usr/bin/env bash
# Run on the NEW computer:  bash restore.sh /media/vlad/YOUR_USB/ubuntu-migration-DATE
# Do it right after installing Ubuntu, before opening Firefox.
set -euo pipefail
src="${1:-}"
if [ -z "$src" ]; then
  shopt -s nullglob
  found=(/run/media/$USER/BACKUP/ubuntu-migration-* /media/$USER/BACKUP/ubuntu-migration-*)
  shopt -u nullglob
  [ ${#found[@]} -gt 0 ] || { echo "No backup found. Open the BACKUP drive in Files first."; exit 1; }
  src="${found[-1]}"   # newest date
fi
echo "Restoring from: $src"

sudo apt update
: > ~/apt-skipped.txt
pkgs=()
while read -r p; do
  # Skip kernel, driver and boot packages tied to the old hardware
  case "$p" in linux-*|nvidia-*|*-microcode|grub*|shim*) continue ;; esac
  if [ -n "$(apt-cache madison "$p")" ]; then
    pkgs+=("$p")
  else
    echo "$p" >> ~/apt-skipped.txt
  fi
done < "$src/apt-manual.txt"
sudo apt install "${pkgs[@]}"

tar -xzpf "$src/home.tar.gz" -C "$HOME"
[ -f "$src/gnome-settings.ini" ] && dconf load / < "$src/gnome-settings.ini"

echo "Done. Check ~/apt-skipped.txt, then log out and back in."
