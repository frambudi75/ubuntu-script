#!/usr/bin/env bash
set -euo pipefail

# Setup Auto-Login & Chrome Kiosk FIDS untuk Ubuntu 24.04 LTS
# Berdasarkan Panduan Konfigurasi Auto-Login & Kiosk Chrome FIDS

if [[ $EUID -eq 0 ]]; then
  echo "Jangan jalankan script ini sebagai root. Jalankan sebagai user biasa."
  exit 1
fi

read -rp "Masukkan URL FIDS [https://10.13.2.239/fids/display]: " FIDS_URL
FIDS_URL="${FIDS_URL:-https://10.13.2.239/fids/display}"

echo "Pilih browser:"
echo "1) Google Chrome (/usr/bin/google-chrome)"
echo "2) Chromium Snap (/snap/bin/chromium)"
read -rp "Pilihan [1]: " BROWSER_CHOICE
BROWSER_CHOICE="${BROWSER_CHOICE:-1}"

if [[ "$BROWSER_CHOICE" == "2" ]]; then
  BROWSER_BIN="/snap/bin/chromium"
else
  BROWSER_BIN="/usr/bin/google-chrome"
fi

if [[ ! -x "$BROWSER_BIN" ]]; then
  echo "Peringatan: $BROWSER_BIN belum ditemukan atau belum executable."
  echo "Pastikan browser sudah terinstall sebelum service dijalankan."
fi

echo "=== [1/2] Membuat Systemd User Service fids-chrome.service ==="
mkdir -p "$HOME/.config/systemd/user"
cat <<EOF > "$HOME/.config/systemd/user/fids-chrome.service"
[Unit]
Description=Chrome Kiosk Mode untuk FIDS
After=graphical-session.target

[Service]
Environment=DISPLAY=:0
ExecStart=${BROWSER_BIN} \\
  --kiosk \\
  --noerrdialogs \\
  --disable-infobars \\
  --no-first-run \\
  --disable-session-crashed-bubble \\
  --disable-restore-session-state \\
  ${FIDS_URL}
Restart=always
RestartSec=3

[Install]
WantedBy=default.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now fids-chrome.service

echo "=== [2/2] Konfigurasi Auto-Login GDM3 (Opsional) ==="
read -rp "Aktifkan Auto-Login GDM3 untuk user '$USER'? (y/N): " ENABLE_AUTOLOGIN
if [[ "${ENABLE_AUTOLOGIN,,}" == "y" ]]; then
  GDM_CONF="/etc/gdm3/custom.conf"
  if [[ -f "$GDM_CONF" ]]; then
    sudo cp "$GDM_CONF" "${GDM_CONF}.bak.$(date +%Y%m%d%H%M%S)"
    sudo sed -i -E "s/^#?\s*AutomaticLoginEnable\s*=.*/AutomaticLoginEnable = true/" "$GDM_CONF"
    sudo sed -i -E "s/^#?\s*AutomaticLogin\s*=.*/AutomaticLogin = ${USER}/" "$GDM_CONF"
    echo "Auto-Login GDM3 diaktifkan untuk user '${USER}'."
  else
    echo "File $GDM_CONF tidak ditemukan. Aktifkan manual via Settings -> System -> Users."
  fi
fi

echo ""
echo "Selesai! Service fids-chrome.service sudah aktif."
echo "Cek status: systemctl --user status fids-chrome.service"
