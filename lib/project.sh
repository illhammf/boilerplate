# Isi folder proyek: nama, salinan template, konfigurasi, README, dan catatan kemajuan.
# shellcheck shell=bash

# "Toko Online_2" -> "toko-online-2"
sanitize_name() {
  printf '%s' "$*" | tr '[:upper:]' '[:lower:]' | tr ' _' '--' |
    sed -e 's/[^a-z0-9-]//g' -e 's/--*/-/g' -e 's/^-//' -e 's/-$//'
}

# --- Catatan kemajuan -------------------------------------------------------
# Selama belum tuntas, folder proyek berisi .setup-state. Menjalankan start.sh dengan
# nama yang sama akan melanjutkan dari tahap yang belum selesai.
state_file() { echo "$ROOT_DIR/.setup-state"; }
state_get() {
  if [ -f "$(state_file)" ]; then
    sed -n "s/^$1=//p" "$(state_file)" | tail -n1
  fi
}
state_set() { echo "$1=$2" >>"$(state_file)"; }

# Password acak: 24 huruf dan angka, aman ditulis di .env tanpa tanda kutip
random_password() {
  local P=""
  while [ "${#P}" -lt 24 ]; do
    P="$P$(head -c 64 /dev/urandom | base64 | LC_ALL=C tr -dc 'A-Za-z0-9')"
  done
  printf '%s' "${P:0:24}"
}

# Mengganti {{NAMA}} di sebuah template. Pemakaian: render <template> <hasil>
render() {
  sed -e "s|{{PROJECT_NAME}}|$PROJECT_NAME|g" \
    -e "s|{{DOMAIN}}|$DOMAIN|g" \
    -e "s|{{REPO_NAME}}|$REPO_NAME|g" \
    -e "s|{{REPO_URL}}|https://github.com/$GITHUB_USER/$REPO_NAME|g" \
    -e "s|{{GITHUB_USER}}|$GITHUB_USER|g" \
    -e "s|{{YEAR}}|$YEAR|g" \
    -e "s|{{GENERATED_AT}}|$(date '+%d-%m-%Y %H:%M')|g" "$1" >"$2"
}

create_project_files() {
  local T="$SCRIPT_DIR/template"
  if [ "$(state_get files)" = "ok" ]; then
    log_success "File proyek sudah lengkap."
    return 0
  fi

  mkdir -p "$ROOT_DIR/db/conf.d" "$ROOT_DIR/nginx/ssl" "$ROOT_DIR/php" "$ROOT_DIR/src"
  cp -a "$T/src/." "$ROOT_DIR/src/"
  cp "$T/db/my.cnf" "$ROOT_DIR/db/conf.d/my.cnf"
  # MariaDB mengabaikan file konfigurasi yang bisa ditulis semua orang
  chmod 644 "$ROOT_DIR/db/conf.d/my.cnf"
  cp "$T/nginx/Dockerfile" "$ROOT_DIR/nginx/Dockerfile"
  cp "$T/php/Dockerfile" "$T/php/local.ini" "$T/php/www.conf" "$ROOT_DIR/php/"
  cp "$T/php/docker-entrypoint.sh.template" "$ROOT_DIR/php/docker-entrypoint.sh"
  chmod +x "$ROOT_DIR/php/docker-entrypoint.sh"
  cp "$T/docker-compose.yml" "$ROOT_DIR/docker-compose.yml"
  cp "$T/project.gitignore" "$ROOT_DIR/.gitignore"
  render "$T/nginx/default.conf.template" "$ROOT_DIR/nginx/default.conf"
  render "$T/env.template" "$ROOT_DIR/.env.example"

  # .env berisi password. Tidak pernah ditimpa: password database sudah terlanjur
  # tersimpan di db/data begitu kontainer menyala pertama kali.
  if [ ! -f "$ROOT_DIR/.env" ]; then
    (
      umask 077
      sed -e "s|^DB_PASSWORD=.*|DB_PASSWORD=$(random_password)|" \
        -e "s|^DB_ROOT_PASSWORD=.*|DB_ROOT_PASSWORD=$(random_password)|" \
        -e "s|^ADMIN_PASSWORD=.*|ADMIN_PASSWORD=$(random_password)|" \
        "$ROOT_DIR/.env.example" >"$ROOT_DIR/.env"
    )
  fi

  state_set files ok
  log_success "Template disalin. Password database dan admin dibuat acak."
}

env_get() { sed -n "s/^$1=//p" "$ROOT_DIR/.env" | head -n1; }

generate_readme() {
  if [ ! -f "$ROOT_DIR/README.md" ]; then
    render "$SCRIPT_DIR/template/project-readme.md.template" "$ROOT_DIR/README.md"
  fi
}
