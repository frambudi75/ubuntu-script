#!/usr/bin/env bash
set -euo pipefail

# Installer Tema macOS (WhiteSur + Plank) untuk Lubuntu (LXQt)

if [[ $EUID -eq 0 ]]; then
  echo "Jangan jalankan script ini sebagai root. Jalankan sebagai user biasa."
  exit 1
fi

TMP_DIR="$(mktemp -d /tmp/lubuntu-macos-XXXXXX)"
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

echo "=== [1/5] Install Plank, Git & Font Inter ==="
sudo apt-get update -y
sudo apt-get install -y plank git fonts-inter

echo "=== [2/5] Install WhiteSur GTK & Plank Theme ==="
git clone https://github.com/vinceliuice/WhiteSur-gtk-theme.git --depth=1 "$TMP_DIR/WhiteSur-gtk-theme"
"$TMP_DIR/WhiteSur-gtk-theme/install.sh" -l

echo "=== [3/5] Install WhiteSur Icon Theme ==="
git clone https://github.com/vinceliuice/WhiteSur-icon-theme.git --depth=1 "$TMP_DIR/WhiteSur-icon-theme"
"$TMP_DIR/WhiteSur-icon-theme/install.sh"

echo "=== [4/5] Install WhiteSur Wallpapers ==="
git clone https://github.com/vinceliuice/WhiteSur-wallpapers.git --depth=1 "$TMP_DIR/WhiteSur-wallpapers"
"$TMP_DIR/WhiteSur-wallpapers/install-wallpapers.sh"

echo "=== [5/5] Aktifkan Autostart Plank Dock ==="
mkdir -p "$HOME/.config/autostart"
cat <<'EOF' > "$HOME/.config/autostart/plank.desktop"
[Desktop Entry]
Type=Application
Name=Plank
Exec=plank
X-GNOME-Autostart-enabled=true
EOF

echo ""
echo "Selesai! Tema macOS untuk Lubuntu sudah terpasang."
echo "Langkah terakhir di desktop Lubuntu:"
echo "1. Buka Preferences -> LXQt Settings -> Appearance: pilih GTK Theme 'WhiteSur-Light' & Icons 'WhiteSur'."
echo "2. Klik kanan panel bawaan -> Configure Panel -> ubah Position ke 'Top' (dan hapus widget Task Manager)."
echo "3. Jalankan 'plank &' lalu 'plank --preferences' -> pilih Theme 'WhiteSur-light'."
echo "4. Klik kanan desktop -> Desktop Preferences untuk memilih wallpaper macOS."
