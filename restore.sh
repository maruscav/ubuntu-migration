#!/usr/bin/env bash
# Run on the NEW computer:  bash restore.sh /media/vlad/YOUR_USB/ubuntu-migration-DATE
# Do it right after installing Ubuntu, before opening Firefox.
set -euo pipefail
src="${1:?Usage: bash restore.sh /path/to/backup-folder}"

sudo apt update
: > ~/apt-skipped.txt
pkgs=()
while read -r p; do
  # Skip kernel, driver and boot packages tied to the old hardware
  case "$p" in linux-*|nvidia-*|*-microcode|grub*|shim*) continue ;; esac
  if apt-cache policy "$p" | grep -q 'Candidate: [^(]'; then
    pkgs+=("$p")
  else
    echo "$p" >> ~/apt-skipped.txt
  fi
done < "$src/apt-manual.txt"
sudo apt install "${pkgs[@]}"

tar -xzpf "$src/home.tar.gz" -C "$HOME"

echo "Done. Check ~/apt-skipped.txt, then log out and back in."
