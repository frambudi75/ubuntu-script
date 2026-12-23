#!/usr/bin/env bash
set -euo pipefail

# Installer OpenSSH Server untuk Ubuntu 24.04 LTS

if [[ $EUID -eq 0 ]]; then
  echo "Jangan jalankan script ini sebagai root. Jalankan sebagai user biasa."
  exit 1
fi

echo "=== [1/3] Update & Install OpenSSH Server ==="
sudo apt-get update -y
sudo apt-get install -y openssh-server

echo "=== [2/3] Mengaktifkan Service SSH ==="
sudo systemctl enable --now ssh

echo "=== [3/3] Buka Port 22 di UFW (jika aktif) ==="
if command -v ufw >/dev/null 2>&1 && sudo ufw status | grep -q "Status: active"; then
  sudo ufw allow 22/tcp
fi

echo ""
echo "Selesai! OpenSSH Server sudah aktif."
echo "Cek status: sudo systemctl status ssh"
