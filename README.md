# Tugas Pertemuan 9 — Laboratorium

Berisi dua laboratorium Docker siap jalan untuk tugas **Reproduksi `php2shell` & `react2shell`**.

| Lab | Folder | Port | Tool | Target |
|---|---|---|---|---|
| A | [`php2shell/`](php2shell/) | 8090 | [php2shell](https://github.com/4nuxd/php2shell) | Apache + PHP 8.4.26 (CVE-2026-109619: session upload progress + LFI) |
| B | [`react2shell/`](react2shell/) | 3005 | [React2Shell](https://github.com/xalgord/React2Shell) | Next.js 15.5.6 + React 19.2.0 (rentan, CVE-2025-55182) |

## Quick start

Satu script untuk semuanya (install Docker + build + uji otomatis):

```bash
cd tugas-9
bash install.sh --all          # atau --lab-1 / --lab-2
bash install.sh --force        # reset & install ulang total
```

Manual per lab (butuh `python3-requests` untuk Lab B):

```bash
# Lab A
cd php2shell && docker compose up -d --build && ./test-php2shell.sh

# Lab B
cd ../react2shell && docker compose up -d --build && ./test-react2shell.sh
```

Buka:

- <http://127.0.0.1:8090/> → target PHP (LFI `view.php`, recon `debug.php`)
- <http://127.0.0.1:3005/> → target Next.js

Tool Lab A:

```bash
cd php2shell
python3 tools/php2shell.py exploit -t http://127.0.0.1:8090 -c 'id'
printf 'n\n' | python3 tools/php2shell.py scan --urls http://127.0.0.1:8090
```

Bukti hasil uji ada di `php2shell/evidence/` dan `react2shell/evidence/`.

> ** disclaimer:** Kedua lab sengaja rentan dan hanya boleh dijalankan di host sendiri (`127.0.0.1`) dalam container Docker. Jangan expose ke jaringan publik. Matikan dengan `docker compose down` setelah selesai.

## Paket siap pakai untuk mahasiswa

File **`../tugas-9-paket-mahasiswa.zip`** berisi seluruh folder ini + panduan lengkap mulai dari instalasi VMware/VirtualBox, pembuatan VM Ubuntu, `setup-vm.sh`, lembar jawaban, PDF tugas, dan checksum. Panduan utama: [`PANDUAN-MULAI-DARI-NOL.md`](PANDUAN-MULAI-DARI-NOL.md) / [`.pdf`](PANDUAN-MULAI-DARI-NOL.pdf).

Dokumen tugas lengkap: [`../tugas-pertemuan-9.md`](../tugas-pertemuan-9.md) / [`../tugas-pertemuan-9.pdf`](../tugas-pertemuan-9.pdf)
