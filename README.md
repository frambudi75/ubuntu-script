# Ubuntu 24.04 Setup Scripts (FIDS & TightVNC)

Kumpulan script `.sh` siap pakai untuk setup workstation **Ubuntu 24.04 LTS** (Chrome Kiosk FIDS, Auto-Login, dan TightVNC Server).

## Daftar Script

1. **`install-tightvnc.sh`**
   - Menginstall `tightvncserver`
   - Mengatur password VNC default (`bagong`) di `~/.vnc/passwd`
   - Membuat `~/.vnc/xstartup` dan mengaktifkan systemd service `tightvnc@<user>.service` pada display `:1` (port `5901`).

2. **`install-chrome.sh`**
   - Mengunduh dan menginstall **Google Chrome Stable** (`.deb`) untuk Ubuntu 24.04 (`amd64`).

3. **`setup-fids-kiosk.sh`**
   - Membuat systemd user service `~/.config/systemd/user/fids-chrome.service` dengan mode `--kiosk` dan auto-restart 3 detik.
   - Default URL FIDS: `https://10.13.2.239/fids/display` (tinggal tekan **Enter** saat ditanya).
   - Mendukung Google Chrome (`/usr/bin/google-chrome`) maupun Chromium Snap (`/snap/bin/chromium`).
   - Opsi mengaktifkan Auto-Login GDM3 (`/etc/gdm3/custom.conf`).

4. **`setup-fids-remote.sh`** *(Direkomendasikan untuk FIDS)*
   - Menginstall `x11vnc` (mirror layar fisik `:0` di port `5900`, password `bagong`) dan `openssh-server`.
   - Mematikan screen sleep (`idle-delay 0`) dan auto-lock screen agar layar FIDS tidak pernah mati/terkunci sendiri.

---

## Cara Pakai di Ubuntu

> **Catatan:** Jangan jalankan script sebagai `root` (`sudo ./script.sh`). Jalankan sebagai user biasa, nanti `sudo` akan diminta otomatis saat dibutuhkan.

### 1. Clone dari GitHub & beri izin eksekusi

```bash
git clone <url-repo-github-kamu>
cd ubuntu-script
chmod +x *.sh
```

### 2. Jalankan script sesuai urutan

```bash
./install-tightvnc.sh
./install-chrome.sh
./setup-fids-kiosk.sh
```

---

## Informasi Penting Setelah Install

- **Koneksi TightVNC:**
  - Alamat: `<IP-Ubuntu>:5901` (display `:1`)
  - Password default: `bagong` (tanpa username)
  - Ganti password VNC kapan saja: jalankan `vncpasswd` di terminal.

- **Cek Status Service:**
  ```bash
  # Status TightVNC
  sudo systemctl status tightvnc@$USER.service

  # Status Chrome Kiosk FIDS
  systemctl --user status fids-chrome.service
  ```
