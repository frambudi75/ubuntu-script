#!/usr/bin/env bash
set -euo pipefail

# Installer TightVNC Server untuk Ubuntu 24.04 LTS
# Jalankan sebagai user biasa (bukan root); sudo akan diminta saat dibutuhkan.

if [[ $EUID -eq 0 ]]; then
  echo "Jangan jalankan script ini sebagai root. Jalankan sebagai user biasa (nanti akan diminta sudo)."
  exit 1
fi

echo "=== [1/4] Update & Install TightVNC Server ==="
sudo apt-get update -y
sudo apt-get install -y tightvncserver

echo "=== [2/4] Konfigurasi Password VNC ==="
mkdir -p "$HOME/.vnc"
if [[ ! -f "$HOME/.vnc/passwd" ]]; then
  printf "bagong\n" | vncpasswd -f > "$HOME/.vnc/passwd"
  chmod 600 "$HOME/.vnc/passwd"
  echo "Password VNC default diset (file: $HOME/.vnc/passwd)."
else
  echo "Password VNC sudah ada di $HOME/.vnc/passwd, melewati langkah ini."
fi

echo "=== [3/4] Membuat ~/.vnc/xstartup ==="
mkdir -p "$HOME/.vnc"
if [[ ! -f "$HOME/.vnc/xstartup" ]]; then
  cat <<'EOF' > "$HOME/.vnc/xstartup"
#!/bin/sh
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
[ -x /etc/vnc/xstartup ] && exec /etc/vnc/xstartup
[ -r "$HOME/.Xresources" ] && xrdb "$HOME/.Xresources"
xsetroot -solid grey
EOF
  chmod +x "$HOME/.vnc/xstartup"
fi

echo "=== [4/4] Membuat Systemd Service untuk TightVNC (:1 / port 5901) ==="
SERVICE_FILE="/etc/systemd/system/tightvnc@.service"
sudo tee "$SERVICE_FILE" > /dev/null <<EOF
[Unit]
Description=TightVNC Server untuk %i
After=syslog.target network.target

[Service]
Type=forking
User=%i
Group=%i
WorkingDirectory=/home/%i
PIDFile=/home/%i/.vnc/%H:1.pid
ExecStartPre=-/usr/bin/vncserver -kill :1 > /dev/null 2>&1
ExecStart=/usr/bin/vncserver :1 -geometry 1920x1080 -depth 24
ExecStop=/usr/bin/vncserver -kill :1

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now "tightvnc@${USER}.service"

echo ""
echo "Selesai! TightVNC Server aktif di display :1 (port 5901)."
echo "Cek status: sudo systemctl status tightvnc@${USER}.service"
