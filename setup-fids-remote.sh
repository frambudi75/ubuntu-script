#!/usr/bin/env bash
set -euo pipefail

# Setup Remote FIDS (x11vnc mirror layar :0 + SSH + Anti-Sleep) untuk Ubuntu 24.04 LTS

if [[ $EUID -eq 0 ]]; then
  echo "Jangan jalankan script ini sebagai root. Jalankan sebagai user biasa."
  exit 1
fi

echo "=== [1/4] Install x11vnc & OpenSSH Server ==="
sudo apt-get update -y
sudo apt-get install -y x11vnc openssh-server
sudo systemctl enable --now ssh

echo "=== [2/4] Konfigurasi Password x11vnc (default: bagong) ==="
mkdir -p "$HOME/.vnc"
if [[ ! -f "$HOME/.vnc/x11vnc.pass" ]]; then
  x11vnc -storepasswd "bagong" "$HOME/.vnc/x11vnc.pass"
  chmod 600 "$HOME/.vnc/x11vnc.pass"
fi

echo "=== [3/4] Membuat Systemd User Service x11vnc (Mirror Display :0, Port 5900) ==="
mkdir -p "$HOME/.config/systemd/user"
cat <<EOF > "$HOME/.config/systemd/user/x11vnc.service"
[Unit]
Description=x11vnc Mirror Display :0 untuk FIDS
After=graphical-session.target

[Service]
Environment=DISPLAY=:0
ExecStart=/usr/bin/x11vnc -display :0 -rfbport 5900 -rfbauth %h/.vnc/x11vnc.pass -forever -loop -noxdamage -repeat -shared
Restart=always
RestartSec=3

[Install]
WantedBy=default.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now x11vnc.service

echo "=== [4/5] Matikan Screen Sleep, Auto-Lock & Notif Update ==="
gsettings set org.gnome.desktop.session idle-delay 0 || true
gsettings set org.gnome.desktop.screensaver lock-enabled false || true
gsettings set com.ubuntu.update-notifier no-show-notifications true || true
if [[ -f /etc/apt/apt.conf.d/20auto-upgrades ]]; then
  sudo sed -i 's/APT::Periodic::Update-Package-Lists "1";/APT::Periodic::Update-Package-Lists "0";/' /etc/apt/apt.conf.d/20auto-upgrades
fi

echo "=== [5/5] Paksa Xorg (Matikan Wayland) & Buka Port UFW ==="
GDM_CONF="/etc/gdm3/custom.conf"
if [[ -f "$GDM_CONF" ]]; then
  sudo sed -i -E "s/^#?\s*WaylandEnable\s*=.*/WaylandEnable=false/" "$GDM_CONF"
fi
if command -v ufw >/dev/null 2>&1 && sudo ufw status | grep -q "Status: active"; then
  sudo ufw allow 22/tcp
  sudo ufw allow 5900/tcp
  sudo ufw allow 5901/tcp
fi

echo ""
echo "Selesai!"
echo "- x11vnc aktif di port 5900 (mirror layar :0, password: bagong)"
echo "- SSH aktif di port 22"
echo "- Cek status x11vnc: systemctl --user status x11vnc.service"
