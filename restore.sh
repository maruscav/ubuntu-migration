#!/usr/bin/env bash
# Run on the NEW computer:  bash restore.sh
# Do it right after installing Ubuntu, with Firefox and other apps closed.
set -euo pipefail

src="${1:-}"
if [ -z "$src" ]; then
  shopt -s nullglob
  found=(/run/media/$USER/BACKUP/ubuntu-migration-* /media/$USER/BACKUP/ubuntu-migration-*)
  shopt -u nullglob
  [ ${#found[@]} -gt 0 ] || { echo "No backup found. Open the BACKUP drive in Files first."; exit 1; }
  src="${found[-1]}"
fi
echo "Restoring from: $src"
failed=()

echo "== APT packages =="
sudo apt update
echo "iperf3 iperf3/start_daemon boolean false" | sudo debconf-set-selections
pkgs=()
while read -r p; do
  # Skip packages tied to the old hardware
  case "$p" in linux-*|nvidia-*|*-microcode|grub*|shim*) continue ;; esac
  if [ -n "$(apt-cache madison "$p")" ]; then pkgs+=("$p"); fi
done < "$src/apt-manual.txt"
sudo apt install "${pkgs[@]}" curl cifs-utils starship

echo "== Apps from their makers =="
tmp="$(mktemp -d)"; chmod 755 "$tmp"
get_deb() {  # name, command, url
  command -v "$2" >/dev/null && return 0
  { [ -n "$3" ] && curl -fL -o "$tmp/$1.deb" "$3" && sudo apt install -y "$tmp/$1.deb"; } || failed+=("$1")
}
get_deb code code "https://code.visualstudio.com/sha/download?build=stable&os=linux-deb-x64"
get_deb discord discord "https://discord.com/api/download?platform=linux&format=deb"
obsidian_url="$(curl -fs https://api.github.com/repos/obsidianmd/obsidian-releases/releases/latest \
  | grep -o 'https://[^"]*_amd64\.deb' | head -n1 || true)"
get_deb obsidian obsidian "$obsidian_url"
command -v tailscale >/dev/null || { curl -fsSL https://tailscale.com/install.sh | sh; } || failed+=(tailscale)

echo "== Snaps =="
for s in $(awk 'NR>1 {print $1}' "$src/snap-list.txt"); do
  snap list "$s" >/dev/null 2>&1 || sudo snap install "$s" || failed+=("snap:$s")
done

echo "== Home folder and settings =="
tar -xzpf "$src/home.tar.gz" -C "$HOME" --exclude=./.config/dconf/user
[ -f "$src/gnome-settings.ini" ] && dconf load / < "$src/gnome-settings.ini"
fc-cache -f

echo "== Network shares =="
if [ -s "$src/fstab-shares.txt" ]; then
  while read -r -u 3 line; do
    read -r _ mnt _ <<< "$line"
    for c in $(grep -o 'credentials=[^, ]*' <<< "$line" | cut -d= -f2); do
      sudo install -D -m 600 "$src/creds$c" "$c"
    done
    sudo mkdir -p "$mnt"
    awk -v m="$mnt" '$1 !~ /^#/ && $2 == m {f=1} END {exit !f}' /etc/fstab \
      || echo "$line" | sudo tee -a /etc/fstab >/dev/null
  done 3< "$src/fstab-shares.txt"
  sudo systemctl daemon-reload
  sudo systemctl restart remote-fs.target || failed+=(network-shares)
fi

if command -v tailscale >/dev/null; then
  echo "== Tailscale: open the link to sign in =="
  sudo tailscale up || failed+=(tailscale-login)
fi

# Report what is still missing
for p in $(cat "$src/apt-manual.txt"); do
  case "$p" in linux-*|nvidia-*|*-microcode|grub*|shim*) continue ;; esac
  dpkg -s "${p%%:*}" >/dev/null 2>&1 || echo "$p"
done > ~/apt-skipped.txt
echo "Failed steps: ${failed[*]:-none}"
echo "Missing packages: see ~/apt-skipped.txt. Now restart the computer."
