#!/bin/bash
# =============================================================================
#  Pintu masuk untuk macOS.
#
#  Memasang alat yang belum ada (Homebrew, Docker Desktop, mkcert), lalu
#  menjalankan start.sh yang sama persis dengan versi WSL. Semua opsi diteruskan:
#
#    ./start_mac.sh nama_proyek
#    ./start_mac.sh nama_proyek --public
#
#  Ditulis untuk bash 3.2, versi bawaan macOS.
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$(uname -s)" != "Darwin" ]; then
  echo "❌ Skrip ini khusus macOS. Di WSL atau Linux, jalankan: ./start.sh $*" >&2
  exit 1
fi

# Bantuan tidak perlu memasang apa pun
for ARG in "$@"; do
  case "$ARG" in -h | --help) exec "$SCRIPT_DIR/start.sh" --help ;; esac
done
if [ $# -eq 0 ]; then exec "$SCRIPT_DIR/start.sh"; fi

has() { command -v "$1" >/dev/null 2>&1; }

# Setiap pemasangan ditanyakan dulu. Tanpa terminal, tidak ada yang dipasang diam-diam.
confirm() {
  local ANSWER=""
  [ -t 0 ] || return 1
  read -r -p "$1 (y/n): " ANSWER
  case "$ANSWER" in [Yy]*) return 0 ;; *) return 1 ;; esac
}

# Homebrew di Mac Apple Silicon tidak otomatis masuk PATH
load_brew() {
  local BREW
  for BREW in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [ -x "$BREW" ]; then
      eval "$("$BREW" shellenv)"
      return 0
    fi
  done
  return 0
}

echo "🍎 Memeriksa alat di Mac ini..."
has brew || load_brew

if ! has brew; then
  if ! confirm "🍺 Homebrew belum ada. Pasang dari situs resminya (brew.sh)?"; then
    echo "❌ Homebrew dibutuhkan untuk memasang alat lain. Panduan: https://brew.sh" >&2
    exit 1
  fi
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  load_brew
fi

if ! has git; then brew install git; fi
if ! has mkcert; then
  if confirm "🔐 mkcert belum ada (untuk HTTPS lokal). Pasang?"; then brew install mkcert; fi
fi
if ! has docker; then
  if confirm "🐳 Docker Desktop belum ada. Pasang?"; then
    brew install --cask docker
    echo "ℹ️  Buka Docker Desktop satu kali dan setujui persyaratannya."
  fi
fi

# Docker Desktop perlu waktu untuk siap setelah dibuka
if has docker && ! docker info >/dev/null 2>&1; then
  echo "⏳ Menyalakan Docker Desktop..."
  open -a Docker || true
  WAITED=0
  until docker info >/dev/null 2>&1; do
    if [ "$WAITED" -ge 120 ]; then
      echo "❌ Docker belum siap setelah 2 menit. Buka Docker Desktop, lalu ulangi perintah ini." >&2
      exit 1
    fi
    sleep 3
    WAITED=$((WAITED + 3))
  done
fi

exec "$SCRIPT_DIR/start.sh" "$@"
