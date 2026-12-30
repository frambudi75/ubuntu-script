#!/usr/bin/env bash
set -euo pipefail

# Installer Tema macOS (WhiteSur) untuk Ubuntu GNOME

if [[ $EUID -eq 0 ]]; then
  echo "Jangan jalankan script ini sebagai root. Jalankan sebagai user biasa."
  exit 1
fi

TMP_DIR="$(mktemp -d /tmp/whitesur-XXXXXX)"
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

echo "=== [1/5] Install Dependencies ==="
sudo apt-get update -y
sudo apt-get install -y gnome-tweaks gnome-shell-extension-manager gnome-shell-extensions git python3-pip

echo "=== [2/5] Install WhiteSur GTK & Shell Theme ==="
git clone https://github.com/vinceliuice/WhiteSur-gtk-theme.git --depth=1 "$TMP_DIR/WhiteSur-gtk-theme"
"$TMP_DIR/WhiteSur-gtk-theme/install.sh" -l

echo "=== [3/5] Install WhiteSur Icon Theme ==="
git clone https://github.com/vinceliuice/WhiteSur-icon-theme.git --depth=1 "$TMP_DIR/WhiteSur-icon-theme"
"$TMP_DIR/WhiteSur-icon-theme/install.sh"

echo "=== [4/5] Install WhiteSur Wallpapers ==="
git clone https://github.com/vinceliuice/WhiteSur-wallpapers.git --depth=1 "$TMP_DIR/WhiteSur-wallpapers"
"$TMP_DIR/WhiteSur-wallpapers/install-wallpapers.sh"

echo "=== [5/6] Install Ekstensi GNOME (User Themes & Blur My Shell) ==="
pip install --user --break-system-packages gnome-extensions-cli || pip install --user gnome-extensions-cli || true
~/.local/bin/gext install user-theme@gnome-shell-extensions.gcampax.github.com || true
~/.local/bin/gext install blur-my-shell@aunetx || true
gnome-extensions enable user-theme@gnome-shell-extensions.gcampax.github.com || true
gnome-extensions enable blur-my-shell@aunetx || true

echo "=== [6/6] Terapkan Pengaturan Dasar GNOME ==="
gsettings set org.gnome.desktop.interface gtk-theme "WhiteSur-Light" || true
gsettings set org.gnome.desktop.interface icon-theme "WhiteSur" || true
gsettings set org.gnome.shell.extensions.user-theme name "WhiteSur-Light" || true
gsettings set org.gnome.desktop.wm.preferences button-layout "close,minimize,maximize:" || true
gsettings set org.gnome.shell.extensions.dash-to-dock dock-position "BOTTOM" || true
gsettings set org.gnome.shell.extensions.dash-to-dock extend-height false || true

echo ""
echo "Selesai! Tema macOS (WhiteSur) sudah terpasang."
echo "Langkah opsional:"
echo "1. Buka Extension Manager -> aktifkan 'User Themes', lalu di Tweaks -> Appearance -> Shell pilih 'WhiteSur-Light'."
echo "2. Klik kanan desktop -> Change Background untuk memilih wallpaper macOS."
