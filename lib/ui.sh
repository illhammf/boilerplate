# Tampilan terminal: warna, pesan, judul tahap, dan badge status.
# shellcheck shell=bash

if [ -t 1 ]; then
  C_RESET=$'\e[0m' C_BOLD=$'\e[1m' C_DIM=$'\e[2m'
  C_RED=$'\e[31m' C_GREEN=$'\e[32m' C_YELLOW=$'\e[33m'
  C_MAGENTA=$'\e[35m' C_CYAN=$'\e[36m'
else
  C_RESET="" C_BOLD="" C_DIM="" C_RED="" C_GREEN="" C_YELLOW="" C_MAGENTA="" C_CYAN=""
fi

log_info() { echo "${C_CYAN}ℹ️  $1${C_RESET}"; }
log_success() { echo "${C_GREEN}✅ $1${C_RESET}"; }
log_warning() { echo "${C_YELLOW}⚠️  $1${C_RESET}"; }

# die "Masalahnya" "Cara memperbaikinya" ["baris lain" ...]
die() {
  echo "${C_RED}❌ $1${C_RESET}" >&2
  shift
  while [ $# -gt 0 ]; do
    echo "   $1" >&2
    shift
  done
  exit 1
}

STAGE_NOW=0
STAGE_TOTAL=6
# Judul tahap: stage "🐳" "Menyalakan aplikasi"
stage() {
  STAGE_NOW=$((STAGE_NOW + 1))
  echo ""
  echo "${C_BOLD}${C_MAGENTA}[$STAGE_NOW/$STAGE_TOTAL] $1 $2${C_RESET}"
}

# Bertanya hanya masuk akal kalau ada orang di depan terminal
is_interactive() { [ -t 0 ] && [ "${ASSUME_YES:-0}" != "1" ]; }

# ask_yes_no "Pertanyaan" y|n   -> 0 kalau ya. Tanpa terminal, memakai jawaban bawaan.
ask_yes_no() {
  local DEFAULT="$2" HINT="y/N" ANSWER=""
  [ "$DEFAULT" = "y" ] && HINT="Y/n"
  if is_interactive; then
    read -r -p "$1 ($HINT): " ANSWER || true
  fi
  case "${ANSWER:-$DEFAULT}" in
  [Yy]*) return 0 ;;
  *) return 1 ;;
  esac
}

_line() { echo "${C_DIM}──────────────────────────────────────────────────────────────${C_RESET}"; }
_section() {
  echo ""
  echo "${C_BOLD}${C_MAGENTA}$1  $2${C_RESET}"
  _line
}
_row() { printf '   %-16s %s\n' "$1" "$2"; }
_cmd() { printf '   %s%-18s%s %s\n' "$C_CYAN" "$1" "$C_RESET" "${C_DIM}$2${C_RESET}"; }

_badge() {
  case "$1" in
  ok) printf '%s' "${C_GREEN}✅ Berhasil${C_RESET}" ;;
  pending) printf '%s' "${C_YELLOW}⏳ Masih berproses${C_RESET}" ;;
  fail) printf '%s' "${C_RED}❌ Gagal${C_RESET}" ;;
  manual) printf '%s' "${C_YELLOW}✍️  Perlu manual${C_RESET}" ;;
  *) printf '%s' "${C_DIM}➖ Dilewati${C_RESET}" ;;
  esac
}
