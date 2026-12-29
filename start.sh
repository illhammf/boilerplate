#!/usr/bin/env bash
# =============================================================================
#  Ilham Boilerplate - pembuat proyek Laravel + Filament + Docker
#
#  Pemakaian : ./start.sh nama_proyek
#  Bantuan   : ./start.sh --help
#
#  Hanya ada satu pertanyaan (repo private atau public) dan letaknya di awal.
#  Kalau berhenti di tengah jalan, jalankan perintah yang sama untuk melanjutkan.
#
#  Isi fungsinya ada di lib/, bahan proyeknya di template/.
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
YEAR="$(date +%Y)"
PROJECTS_DIR="${PROJECTS_DIR:-$HOME/perkuliahan}"
READY_TIMEOUT=60 # detik, dihitung setelah kontainer dinyatakan sehat

# Pilihan pengguna
REPO_VISIBILITY="" # private | public | none; kosong = tanya
ASSUME_YES=0
SKIP_DOCKER=0
SKIP_HOSTS=0
OPEN_EDITOR=1

# Status tiap tahap untuk ringkasan akhir: ok | pending | fail | skip | manual
STATUS_HOSTS="skip"
STATUS_DOCKER="skip"
STATUS_COMPOSER="skip"
STATUS_APP="skip"
STATUS_GIT="skip"
STATUS_GITHUB="skip"
STATUS_PUSH="skip"

PROJECT_NAME="" DOMAIN="" ROOT_DIR="" REPO_NAME=""
GITHUB_USER="unknown" GITHUB_REMOTE="" REPO_READY=0

# shellcheck source=lib/ui.sh
. "$SCRIPT_DIR/lib/ui.sh"
# shellcheck source=lib/system.sh
. "$SCRIPT_DIR/lib/system.sh"
# shellcheck source=lib/project.sh
. "$SCRIPT_DIR/lib/project.sh"
# shellcheck source=lib/docker.sh
. "$SCRIPT_DIR/lib/docker.sh"
# shellcheck source=lib/github.sh
. "$SCRIPT_DIR/lib/github.sh"

usage() {
  cat <<TEXT
Pemakaian: ./start.sh nama_proyek [opsi]

  ./start.sh toko_online            buat proyek, ditanya repo private atau public
  ./start.sh toko_online --public   langsung jalan tanpa pertanyaan

Repo GitHub
  --private         buat repo private
  --public          buat repo public
  --tanpa-github    simpan di laptop saja

Lainnya
  -y, --yes         jangan bertanya apa pun (repo private)
  --tanpa-docker    buat file proyeknya saja, jangan nyalakan
  --tanpa-hosts     jangan ubah file hosts WSL dan Windows
  --tanpa-editor    jangan buka VS Code di akhir
  -h, --help        tampilkan bantuan ini

Proyek dibuat di $PROJECTS_DIR (ubah dengan variabel PROJECTS_DIR).
Prosesnya terputus? Jalankan perintah yang sama untuk melanjutkan.
TEXT
}

parse_args() {
  local WORDS=""
  while [ $# -gt 0 ]; do
    case "$1" in
    -h | --help)
      usage
      exit 0
      ;;
    -y | --yes) ASSUME_YES=1 ;;
    --private) REPO_VISIBILITY="private" ;;
    --public) REPO_VISIBILITY="public" ;;
    --tanpa-github) REPO_VISIBILITY="none" ;;
    --tanpa-docker) SKIP_DOCKER=1 ;;
    --tanpa-hosts) SKIP_HOSTS=1 ;;
    --tanpa-editor) OPEN_EDITOR=0 ;;
    -*) die "Opsi '$1' tidak dikenal." "Lihat daftar opsi: ./start.sh --help" ;;
    *) WORDS="$WORDS $1" ;; # "./start.sh Toko Online" tanpa tanda kutip juga boleh
    esac
    shift
  done

  PROJECT_NAME=$(sanitize_name "${WORDS# }")
  if [ -z "$PROJECT_NAME" ]; then
    usage >&2
    echo "" >&2
    die "Nama proyek belum diisi. Contoh: ./start.sh toko_online"
  fi
  if [ "${#PROJECT_NAME}" -gt 50 ]; then
    die "Nama proyek terlalu panjang (${#PROJECT_NAME} huruf). Maksimal 50."
  fi
  DOMAIN="$PROJECT_NAME.test"
  ROOT_DIR="$PROJECTS_DIR/$PROJECT_NAME"
  REPO_NAME="$PROJECT_NAME-$YEAR"
}

# Folder baru, folder yang belum tuntas (dilanjutkan), atau proyek jadi (ditolak)
check_target_folder() {
  if [ ! -e "$ROOT_DIR" ]; then return 0; fi
  if [ -f "$(state_file)" ]; then
    # Nama repo mengikuti tahun proyek ini pertama kali dibuat
    if [ -n "$(state_get repo_name)" ]; then REPO_NAME=$(state_get repo_name); fi
    log_info "Melanjutkan '$PROJECT_NAME' yang belum tuntas."
    return 0
  fi
  die "Folder $ROOT_DIR sudah ada, jadi tidak disentuh." \
    "Menyalakan proyek itu : cd $ROOT_DIR && docker compose up -d" \
    "Membuat proyek baru   : pakai nama lain"
}

# Kalau skrip berhenti sebelum selesai (error atau Ctrl+C), beri tahu cara melanjutkan
FINISHED=0
on_exit() {
  local CODE=$?
  if [ "$FINISHED" = "0" ] && [ -n "$ROOT_DIR" ] && [ -f "$(state_file)" ]; then
    echo "" >&2
    log_warning "Proses berhenti sebelum selesai. Lanjutkan dengan: ./start.sh $PROJECT_NAME" >&2
  fi
  exit "$CODE"
}

# Semua beres atau sengaja dilewati?
all_done() {
  case " $STATUS_DOCKER $STATUS_COMPOSER $STATUS_APP $STATUS_GIT $STATUS_GITHUB $STATUS_PUSH " in
  *" fail "* | *" pending "*) return 1 ;;
  esac
  [ "$SKIP_DOCKER" = "0" ]
}

summary() {
  local REPO_TEXT="tidak dibuat"
  if [ -n "$GITHUB_REMOTE" ]; then REPO_TEXT="${GITHUB_REMOTE%.git} ($REPO_VISIBILITY)"; fi

  echo ""
  if all_done; then
    echo "${C_BOLD}${C_GREEN}🎉 Aishh Gantengg, project '$PROJECT_NAME' sudah jadi! 😎${C_RESET}"
  elif [ "$SKIP_DOCKER" = "1" ]; then
    echo "${C_BOLD}${C_GREEN}📁 File project '$PROJECT_NAME' sudah siap, tinggal dinyalakan.${C_RESET}"
  else
    echo "${C_BOLD}${C_YELLOW}🚧 Project '$PROJECT_NAME' sudah dibuat, tapi ada tahap yang belum beres.${C_RESET}"
  fi

  _section "🌐" "Akses"
  _row "Website" "${C_BOLD}https://$DOMAIN${C_RESET}"
  _row "Admin panel" "${C_BOLD}https://$DOMAIN/admin${C_RESET}"
  _row "Email admin" "$(env_get ADMIN_EMAIL)"
  _row "Password admin" "$(env_get ADMIN_PASSWORD)"
  _row "Kotak email" "http://localhost:8025"
  _row "Folder" "$ROOT_DIR"
  _row "Repo" "$REPO_TEXT"
  echo "   ${C_DIM}Lupa? Ketik dcinfo di folder proyek. Password database juga ada di sana.${C_RESET}"

  _section "🩺" "Status"
  _row "Hosts" "$(_badge "$STATUS_HOSTS")"
  _row "Docker" "$(_badge "$STATUS_DOCKER")"
  _row "Composer" "$(_badge "$STATUS_COMPOSER")"
  _row "Website" "$(_badge "$STATUS_APP")"
  _row "Commit" "$(_badge "$STATUS_GIT")"
  _row "Repo GitHub" "$(_badge "$STATUS_GITHUB")"
  _row "Push" "$(_badge "$STATUS_PUSH")"

  _section "💡" "Langkah berikutnya"
  if all_done; then
    echo "   Buka https://$DOMAIN, panduannya ada di halaman depan."
    echo "   Fitur pertama: dcm Produk, isi migration, dca migrate, lalu dcf Produk"
  else
    echo "   Ulangi perintah ini. Tahap yang sudah selesai tidak diulang:"
    echo "   ${C_BOLD}cd $SCRIPT_DIR && ./start.sh $PROJECT_NAME${C_RESET}"
  fi
  if [ "$STATUS_HOSTS" = "manual" ]; then
    echo "   ⚠️  Tambahkan '127.0.0.1 $DOMAIN' ke C:\\Windows\\System32\\drivers\\etc\\hosts"
  fi

  _section "🛠️" "Perintah andalan"
  _cmd "dcu / dcd" "nyalakan / matikan proyek"
  _cmd "dcinfo" "alamat, akun admin, dan password database"
  _cmd "dca <perintah>" "php artisan di dalam kontainer"
  _cmd "dcm / dcf Model" "buat model / buat halaman admin"
  _cmd "dcp \"pesan\"" "commit lalu push"
  _cmd "dchelp" "semua perintah"

  local QUOTES=(
    "🔥 Keep Coding!" "🚀 Push Your Limits!" "💡 Learn Something New Today!"
    "🎯 Consistency Beats Talent!" "⚡ Small Progress Every Day!"
    "🏆 One Commit Closer To Success!" "☕ Drink Coffee, Write Code, Repeat!"
    "🐛 No Bug Is Permanent!" "📚 Belajar Hari Ini, Jago Besok!"
    "👨‍💻 Build Something Awesome!" "🌙 Late Night Coding Session Activated!"
    "🚢 Ship It!" "🤩 Si Ganteng!!!"
  )
  echo ""
  echo "   ${C_BOLD}${C_YELLOW}${QUOTES[$((RANDOM % ${#QUOTES[@]}))]}${C_RESET}"
  echo ""
}

main() {
  parse_args "$@"
  check_target_folder

  echo "${C_BOLD}🚀 $PROJECT_NAME${C_RESET}  ${C_DIM}https://$DOMAIN  $ROOT_DIR${C_RESET}"

  stage "🔍" "Memeriksa laptop"
  check_dependencies
  check_ports "$PROJECT_NAME"
  choose_visibility
  verify_github_token
  log_success "Siap. Mulai dari sini tidak ada pertanyaan lagi."

  # Folder proyek baru dibuat setelah semua pemeriksaan lolos
  trap on_exit EXIT
  mkdir -p "$ROOT_DIR"
  if [ -z "$(state_get repo_name)" ]; then state_set repo_name "$REPO_NAME"; fi
  state_set visibility "$REPO_VISIBILITY"

  stage "📁" "Membuat file proyek"
  create_project_files
  generate_ssl_certs
  install_aliases

  stage "🌐" "Mendaftarkan $DOMAIN"
  if [ "$SKIP_HOSTS" = "1" ]; then log_info "Dilewati karena --tanpa-hosts."; fi
  update_hosts

  cd "$ROOT_DIR"
  stage "🐳" "Menyalakan aplikasi"
  start_containers

  stage "🐙" "Menyimpan ke Git dan GitHub"
  create_github_repo
  generate_readme
  commit_and_push

  stage "🏁" "Selesai"
  FINISHED=1
  if all_done; then rm -f "$(state_file)"; fi
  if [ "$OPEN_EDITOR" = "1" ] && command -v code >/dev/null 2>&1; then
    code "$ROOT_DIR" >/dev/null 2>&1 || log_warning "VS Code gagal dibuka. Buka manual: code $ROOT_DIR"
  fi
  summary

  # Muat ulang Zsh supaya perintah singkat langsung bisa dipakai
  if [ -t 0 ] && [ -t 1 ] && command -v zsh >/dev/null 2>&1; then exec zsh; fi
}

main "$@"
