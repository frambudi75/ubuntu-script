#!/usr/bin/env bash
set -euo pipefail

# Installer Google Chrome Stable untuk Ubuntu 24.04 LTS (amd64)

if [[ $EUID -eq 0 ]]; then
  echo "Jangan jalankan script ini sebagai root. Jalankan sebagai user biasa."
  exit 1
fi

if command -v google-chrome >/dev/null 2>&1; then
  echo "Google Chrome sudah terpasang: $(google-chrome --version)"
  exit 0
fi

TMP_DEB="$(mktemp /tmp/google-chrome-XXXXXX.deb)"
cleanup() {
  rm -f "$TMP_DEB"
}
trap cleanup EXIT

echo "=== Mengunduh Google Chrome Stable ==="
wget -O "$TMP_DEB" "https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb"

echo "=== Menginstall Google Chrome ==="
sudo apt-get update -y
sudo apt-get install -y "$TMP_DEB"

echo "Selesai! Terpasang: $(google-chrome --version)"
