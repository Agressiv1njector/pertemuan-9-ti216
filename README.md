# Tugas Pertemuan 9 — Laboratorium

Reproduksi `php2shell` & `react2shell` dalam container Docker.

## Download (git clone — TANPA unzip)

```bash
cd ~
git clone https://github.com/Agressiv1njector/pertemuan-9-ti216.git
cd pertemuan-9-ti216
```

Struktur folder (sesuai GitHub):

```
pertemuan-9-ti216/
├── README.md
├── BACA-DULU.txt
├── PANDUAN.md
├── install.sh
├── php2shell/     -> Lab A (port 8090)
└── react2shell/   -> Lab B (port 3005)
```

| Lab | Folder | Port | Tool | Target |
|---|---|---|---|---|
| A | [`php2shell/`](php2shell/) | 8090 | [php2shell](https://github.com/4nuxd/php2shell) | Apache + PHP 8.4.26 (CVE-2026-109619) |
| B | [`react2shell/`](react2shell/) | 3005 | [React2Shell](https://github.com/xalgord/React2Shell) | Next.js 15.5.6 + React 19.2.0 (CVE-2025-55182) |

## Quick start

Satu script untuk semuanya (install Docker + build + uji otomatis):

```bash
cd ~/pertemuan-9-ti216
bash install.sh --all          # atau --lab-1 / --lab-2
bash install.sh --force        # reset & install ulang total
bash install.sh --down         # matikan semua container lab
```

Manual per lab (butuh `python3-requests`):

```bash
# Lab A
cd ~/pertemuan-9-ti216/php2shell && docker compose up -d --build && ./test-php2shell.sh

# Lab B
cd ~/pertemuan-9-ti216/react2shell && docker compose up -d --build && ./test-react2shell.sh
```

Buka:

- <http://127.0.0.1:8090/> → target PHP (LFI `view.php`, recon `debug.php`)
- <http://127.0.0.1:3005/> → target Next.js

Akses dari VM lain/host: ganti `127.0.0.1` dengan IP VM (mis. `192.168.175.175`).

## Praktikum tool

Lab A (dari folder `php2shell/tools`):

```bash
cd ~/pertemuan-9-ti216/php2shell/tools
python3 php2shell.py cve109619 -t http://127.0.0.1:8090/ -c 'id'
python3 php2shell.py exploit -t http://127.0.0.1:8090/ -c 'whoami'
printf 'n\n' | python3 php2shell.py scan --urls http://127.0.0.1:8090
```

Lab B (dari folder `react2shell/tools`):

```bash
cd ~/pertemuan-9-ti216/react2shell/tools
python3 react2shell.py -u http://127.0.0.1:3005/
```

Bukti hasil uji ada di `php2shell/evidence/` dan `react2shell/evidence/`.

> **Disclaimer:** Kedua lab sengaja rentan dan hanya untuk pembelajaran di VM sendiri. Jangan expose ke jaringan publik. Matikan dengan `bash install.sh --down` setelah selesai.

Panduan lengkap: [`PANDUAN.md`](PANDUAN.md). Lembar jawaban: [`LEMBAR-JAWABAN.md`](LEMBAR-JAWABAN.md).
