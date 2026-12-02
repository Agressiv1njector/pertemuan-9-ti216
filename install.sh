#!/usr/bin/env bash
# Paksa bash bila script dijalankan lewat `sh install.sh`
if [ -z "${BASH_VERSION:-}" ]; then exec bash "$0" "$@"; fi
# =====================================================================
# install.sh -- Paket Tugas Pertemuan 9 (php2shell + react2shell)
# Jalankan di dalam VM Ubuntu:   bash install.sh
#
# Perintah:
#   ./install.sh                 -> install dependency + jalankan LAB 1 & 2
#   ./install.sh --lab-1         -> hanya LAB 1 (php2shell, port 8090)
#   ./install.sh --lab-2         -> hanya LAB 2 (react2shell, port 3005)
#   ./install.sh --all           -> LAB 1 & 2
#   ./install.sh --force         -> RESET: hapus container/volume/image lab,
#                                   rebuild tanpa cache, install ulang dependency
#   ./install.sh --no-test       -> hanya jalankan container, tanpa uji otomatis
#   ./install.sh --down          -> matikan/hapus SEMUA container lab (docker compose down)
#   ./install.sh --help          -> tampilkan bantuan
#
# Gabungan boleh, contoh:  ./install.sh --lab-2 --force
# =====================================================================
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

RUN_LAB1=0
RUN_LAB2=0
FORCE=0
RUN_TEST=1
SHOW_HELP=0
DOWN=0

# ------------------------------------------------------------------ warna
if [ -t 1 ]; then
  C_G=$'\033[32m'; C_Y=$'\033[33m'; C_R=$'\033[31m'; C_B=$'\033[1m'; C_0=$'\033[0m'
else
  C_G=""; C_Y=""; C_R=""; C_B=""; C_0=""
fi
ok()   { echo "  ${C_G}[OK]${C_0}   $*"; }
info() { echo "  ${C_B}[..]${C_0}   $*"; }
warn() { echo "  ${C_Y}[!]${C_0}    $*"; }
err()  { echo "  ${C_R}[FAIL]${C_0} $*" >&2; }
die()  { err "$*"; exit 1; }

# ------------------------------------------------------------------ help
usage() {
  sed -n '/^# ===/,/^# ===/p' "$0" | grep '^#' | sed 's/^# \{0,1\}//'
}

# ------------------------------------------------------------------ arg
for arg in "$@"; do
  case "$arg" in
    --lab-1|-1) RUN_LAB1=1 ;;
    --lab-2|-2) RUN_LAB2=1 ;;
    --all|-a)   RUN_LAB1=1; RUN_LAB2=1 ;;
    --force|-f) FORCE=1 ;;
    --no-test)  RUN_TEST=0 ;;
    --down|-d)  DOWN=1 ;;
    --help|-h)  SHOW_HELP=1 ;;
    *) die "Argumen tidak dikenal: $arg (lihat --help)" ;;
  esac
done
[ "$SHOW_HELP" = 1 ] && { usage; exit 0; }
# default: semua lab
[ "$RUN_LAB1" = 0 ] && [ "$RUN_LAB2" = 0 ] && { RUN_LAB1=1; RUN_LAB2=1; }

# Folder lab: root repo hasil git clone (pertemuan-9-ti216)
if [ -d "$SCRIPT_DIR/php2shell" ]; then
  LAB1="$SCRIPT_DIR/php2shell"; LAB2="$SCRIPT_DIR/react2shell"
else
  die "Folder lab tidak ditemukan di $SCRIPT_DIR (install.sh harus di root pertemuan-9-ti216)"
fi

# Deteksi perintah Compose: plugin `docker compose` dulu, lalu standalone `docker-compose`
detect_compose() {
  if docker compose version >/dev/null 2>&1; then
    COMPOSE=(docker compose); return 0
  fi
  if command -v docker-compose >/dev/null 2>&1 && docker-compose version >/dev/null 2>&1; then
    COMPOSE=(docker-compose); return 0
  fi
  return 1
}
COMPOSE=()

# ------------------------------------------------------------------ --down
if [ "$DOWN" = 1 ]; then
  echo "================================================================"
  echo " ${C_B}MATIKAN SEMUA LAB${C_0}"
  echo "================================================================"
  SUDO_D=(); [[ $EUID -ne 0 ]] && SUDO_D=(sudo)
  DC=()
  if ! docker info >/dev/null 2>&1; then
    DC=("${SUDO_D[@]}")
    warn "hak docker belum aktif -> memakai 'sudo' sementara"
  fi
  if ! detect_compose; then
    warn "Docker Compose belum terpasang - jalankan 'bash install.sh --all' dulu untuk install otomatis"
    exit 1
  fi
  for dir in "$LAB1" "$LAB2"; do
    name="$(basename "$dir")"
    info "Mematikan $name ($dir) ..."
    if (cd "$dir" && "${DC[@]}" "${COMPOSE[@]}" down -v --remove-orphans >/dev/null 2>&1); then
      ok "$name mati"
    else
      warn "$name gagal dimatikan (mungkin memang sudah mati)"
    fi
  done
  echo
  info "Container tersisa (jika ada):"
  "${DC[@]}" docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' 2>/dev/null | sed 's/^/    /' || true
  ok "Selesai — semua container lab dimatikan."
  exit 0
fi

# ------------------------------------------------------------------ sudo
if [[ $EUID -eq 0 ]]; then SUDO=(); else SUDO=(sudo); fi
USER_NAME="${SUDO_USER:-$USER}"

echo "================================================================"
echo " ${C_B}INSTALL TUGAS PERTEMUAN 9${C_0}"
echo " Lab1: php2shell (:8090)  |  Lab 2: react2shell (:3005)"
echo " Mode: lab1=$RUN_LAB1 lab2=$RUN_LAB2 force=$FORCE test=$RUN_TEST"
echo "================================================================"

# ------------------------------------------------------- 0. cek instalasi lama
echo
info "0/6  Cek instalasi yang sudah ada..."
NEED_BASE=0
for c in curl git python3 base64 timeout ps zip nc grep sed; do
  command -v "$c" >/dev/null 2>&1 || NEED_BASE=1
done
python3 -c 'import requests, urllib3, importlib.util, readline' 2>/dev/null || NEED_BASE=1
HAVE_DOCKER=0; command -v docker >/dev/null 2>&1 && HAVE_DOCKER=1
HAVE_COMPOSE=0; detect_compose && HAVE_COMPOSE=1
[ "$NEED_BASE" = 0 ] && ok "dependency sistem sudah ada -> dilewati" || info "dependency sistem belum lengkap"
[ "$HAVE_DOCKER" = 1 ] && ok "Docker sudah ada -> dilewati" || info "Docker belum ada"
[ "$HAVE_COMPOSE" = 1 ] && ok "Compose sudah ada (${COMPOSE[*]}) -> dilewati" || info "Compose belum ada"
[ "$FORCE" = 1 ] && warn "--force: instalasi ulang dipaksa"

# ------------------------------------------------------- 1. dependency
if [ "$NEED_BASE" = 0 ] && [ "$FORCE" = 0 ]; then
  ok "1/6  Dependency sistem OK (tidak install ulang)"
else
  echo
  info "1/6  Install dependency sistem (butuh internet)..."
  "${SUDO[@]}" apt-get update || die "apt update gagal - cek koneksi internet VM"
  DEBIAN_FRONTEND=noninteractive "${SUDO[@]}" apt-get install -y \
    ca-certificates curl git wget python3 python3-pip python3-requests python3-urllib3 \
    apt-transport-https gnupg \
    coreutils procps grep sed findutils zip unzip netcat-openbsd \
    || die "install paket dasar gagal"

  # Pastikan modul Python yang dipakai kedua tool tersedia (apt dulu, pip sebagai fallback)
  if ! python3 -c 'import requests, urllib3' 2>/dev/null; then
    warn "modul requests/urllib3 belum ada -> pip install ..."
    "${SUDO[@]}" python3 -m pip install --break-system-packages requests urllib3 \
      || python3 -m pip install --user --break-system-packages requests urllib3 \
      || die "gagal install requests/urllib3 lewat pip"
  fi
  ok "1/6  Dependency sistem terpasang (requests: $(python3 -c 'import requests;print(requests.__version__)'))"
fi

info "2/6  Docker Engine..."
if [ "$HAVE_DOCKER" = 1 ] && [ "$FORCE" = 0 ]; then
  ok "2/6  Docker sudah terpasang -> dilewati"
elif ! command -v docker >/dev/null 2>&1; then
  if ! "${SUDO[@]}" apt-get install -y docker.io; then
    warn "apt docker.io gagal -> memakai installer resmi get.docker.com"
    curl -fsSL https://get.docker.com | "${SUDO[@]}" sh || die "install Docker gagal"
  fi
  ok "Docker terpasang: $(docker --version)"
else
  ok "Docker sudah ada: $(docker --version)"
fi

info "3/6  Docker Compose (adaptive)..."
if [ "$HAVE_COMPOSE" = 1 ] && [ "$FORCE" = 0 ]; then
  ok "3/6  Compose sudah tersedia (${COMPOSE[*]}) -> dilewati"
elif ! detect_compose; then
  info "     coba: apt install docker-compose-plugin ..."
  "${SUDO[@]}" apt-get install -y docker-compose-plugin docker-buildx-plugin || true
fi
if ! detect_compose; then
  info "     plugin gagal -> coba: apt install docker-compose ..."
  "${SUDO[@]}" apt-get install -y docker-compose || true
fi
if ! detect_compose; then
  info "     apt gagal -> unduh binary standalone docker-compose ..."
  VER=$(curl -fsSL https://api.github.com/repos/docker/compose/releases/latest 2>/dev/null \
        | grep -m1 '"tag_name"' | sed 's/.*"v\([^"]*\)".*/\1/' || true)
  if [ -n "${VER:-}" ]; then
    curl -fL "https://github.com/docker/compose/releases/download/v${VER}/docker-compose-$(uname -s)-$(uname -m)" \
      -o /tmp/opencode-docker-compose \
      && "${SUDO[@]}" install -m 755 /tmp/opencode-docker-compose /usr/local/bin/docker-compose \
      && rm -f /tmp/opencode-docker-compose || true
  fi
fi
if detect_compose; then
  ok "Compose siap: ${COMPOSE[*]}  ($(${COMPOSE[@]} version --short 2>/dev/null || echo OK))"
else
  die "Docker Compose tidak tersedia. Coba manual: ${SUDO[*]} apt install docker-compose-plugin"
fi

info "4/6  Aktifkan service docker + grup user..."
"${SUDO[@]}" systemctl enable --now docker >/dev/null 2>&1 || true
if id -nG "$USER_NAME" | grep -qw docker; then
  ok "$USER_NAME sudah dalam grup docker"
else
  "${SUDO[@]}" usermod -aG docker "$USER_NAME"
  warn "$USER_NAME ditambahkan ke grup docker -> relogin diperlukan agar 'docker info' jalan"
fi

# Docker CLI tanpa grup docker (belum relogin) -> pakai sudo sementara
DC_PREFIX=()
if ! docker info >/dev/null 2>&1; then
  if [[ $EUID -ne 0 ]]; then
    DC_PREFIX=(sudo)
    warn "hak docker belum aktif di shell ini -> memakai 'sudo docker' sementara (relogin untuk permanen)"
  else
    die "docker daemon tidak jalan - cek: sudo systemctl status docker"
  fi
fi

compose() { (cd "$1" && "${DC_PREFIX[@]}" "${COMPOSE[@]}" "${@:2}"); }

info "5/6  Verifikasi environment..."
"${DC_PREFIX[@]}" docker info --format '    Docker daemon: {{.ServerVersion}}' >/dev/null 2>&1 && ok "Docker daemon aktif" || die "Docker daemon tidak bisa diakses"
python3 -c "import requests, urllib3, importlib.util, readline" 2>/dev/null && ok "python requests + urllib3 + importlib.util + readline siap" || die "modul python belum ada - jalankan: ${SUDO[*]} apt install python3-requests python3-urllib3"

# Cek kedua tool Python benar-benar bisa dijalankan (bukan cuma modul import)
for tool in "$LAB1/tools/php2shell.py" "$LAB2/tools/react2shell.py"; do
  if python3 "$tool" --help >/dev/null 2>&1; then
    ok "tool OK: $tool"
  else
    warn "tool gagal dijalankan: $tool -> coba install dependency"
    "${SUDO[@]}" python3 -m pip install --break-system-packages requests urllib3 >/dev/null 2>&1 || true
    python3 "$tool" --help >/dev/null 2>&1 || die "tool tetap gagal: $tool (lihat error di atas dengan: python3 $tool --help)"
    ok "tool OK setelah install dependency: $tool"
  fi
done

[ -f "$LAB1/docker-compose.yml" ] || die "docker-compose.php2shell tidak ditemukan di $LAB1"
[ -f "$LAB2/docker-compose.yml" ] || die "docker-compose react2shell tidak ditemukan di $LAB2"
ok "struktur paket valid"

# ------------------------------------------------------- 2. jalankan lab
run_lab() {
  local name="$1" dir="$2" url="$3" testdir="$4" testname="$5" marker="$6"
  echo
  info "6/6  Menyiapkan $name ..."
  if [ "$FORCE" = 1 ]; then
    info "     --force: bersihkan container/volume/image/network/cache lama"
    (cd "$dir" && "${DC_PREFIX[@]}" "${COMPOSE[@]}" down -v --rmi local --remove-orphans >/dev/null 2>&1) || true
    # container orphan (nama tetap) + image lama + network
    case "$name" in
      *php2shell*)
        "${DC_PREFIX[@]}" docker rm -f tugas9-php2shell >/dev/null 2>&1 || true
        "${DC_PREFIX[@]}" docker rmi -f php2shell-php2shell:latest >/dev/null 2>&1 || true
        "${DC_PREFIX[@]}" docker network rm php2shell_default >/dev/null 2>&1 || true
        ;;
      *react2shell*)
        "${DC_PREFIX[@]}" docker rm -f tugas9-react2shell >/dev/null 2>&1 || true
        "${DC_PREFIX[@]}" docker rmi -f react2shell-nextjs-vuln:latest >/dev/null 2>&1 || true
        "${DC_PREFIX[@]}" docker network rm react2shell_default >/dev/null 2>&1 || true
        # node_modules/.next di bind-mount bisa bentrok dengan image baru
        rm -rf "$dir"/app/node_modules "$dir"/app/.next 2>/dev/null || true
        ;;
    esac
    "${DC_PREFIX[@]}" docker builder prune -f >/dev/null 2>&1 || true
    rm -f "$dir"/.shell_history "$dir"/output_*.txt 2>/dev/null || true
    ok "     cleanup selesai"
  fi
  if [ "$FORCE" = 0 ] && [ -n "$(compose "$dir" ps -q 2>/dev/null)" ]; then
    ok "     $name sudah berjalan -> build dilewati"
  else
    compose "$dir" up -d --build --force-recreate || die "$name gagal dibangun - cek log: cd $dir && ${COMPOSE[*]} logs"
  fi
  compose "$dir" ps | sed 's/^/    /'

  # tunggu siap
  for i in $(seq 1 120); do
    code=$(curl -s -o /dev/null -w '%{http_code}' "$url" 2>/dev/null || echo 000)
    [ "$code" = "200" ] && { ok "$name siap di $url (setelah ${i}s)"; break; }
    [ "$i" -eq 120 ] && die "$name tidak siap dalam 120 detik"
    sleep 1
  done
  sleep 2

  if [ "$RUN_TEST" = 1 ]; then
    info "     Uji otomatis ..."
    (cd "$testdir" && "./$testname") || warn "skrip uji selesai dengan peringatan - periksa evidence"
    if grep -q "$marker" "$testdir/evidence"/*-hasil-uji.txt 2>/dev/null; then
      ok "BUKTI OK -> $marker"
      grep -m1 "$marker" "$testdir/evidence"/*-hasil-uji.txt | sed 's/^/         /'
    else
      warn "marker '$marker' tidak ditemukan - lihat $testdir/evidence/*-hasil-uji.txt"
    fi
  fi
  ok "$name selesai. Buka: $url"
}

[ "$RUN_LAB1" = 1 ] && run_lab "LAB 1 php2shell"  "$LAB1" "http://127.0.0.1:8090/" "$LAB1" "test-php2shell.sh" "RCE CONFIRMED"
[ "$RUN_LAB2" = 1 ] && run_lab "LAB 2 react2shell" "$LAB2" "http://127.0.0.1:3005/"          "$LAB2" "test-react2shell.sh" "uid=0(root)"

# ------------------------------------------------------- 3. ringkasan
echo
echo "================================================================"
echo " ${C_G}SELESAI${C_0} - langkah berikutnya:"
echo "================================================================"
echo " • Bukti uji tersimpan di:"
echo "     $LAB1/evidence/php2shell-hasil-uji.txt"
echo "     $LAB2/evidence/react2shell-hasil-uji.txt"
echo " • Tool php2shell: $LAB1/tools/php2shell.py (exploit / shell / scan)"
echo " • Isi lembar jawaban: cp LEMBAR-JAWABAN.md LEMBAR-JAWABAN-<NIM>.md"
echo " • Matikan lab: bash install.sh --down   (atau cd <lab> && ${COMPOSE[*]} down -v)"
echo " • Reset total:  ./install.sh --force"
echo "================================================================"
