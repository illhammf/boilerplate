# Perintah singkat untuk proyek Ilham Boilerplate. Dimuat dari ~/.zshrc.
# Semua perintah dijalankan dari dalam folder proyek (boleh dari subfoldernya).

unalias dcu dcd dca dci dcm dcf dcr dcp dcl dct dcinfo dcbackup dcrestore dcaudit dchelp 2>/dev/null || true

# Folder proyek: folder terdekat ke atas yang berisi docker-compose.yml dan .env
_bp_root() {
  local D="$PWD"
  while [ "$D" != "/" ]; do
    if [ -f "$D/docker-compose.yml" ] && grep -q '^COMPOSE_PROJECT_NAME=' "$D/.env" 2>/dev/null; then
      echo "$D"
      return 0
    fi
    D=$(dirname "$D")
  done
  echo "❌ Kamu tidak sedang di folder proyek. Masuk dulu, contoh: cd ~/perkuliahan/nama-proyek" >&2
  return 1
}

_bp_env() { sed -n "s/^$2=//p" "$1/.env" | head -n1 | tr -d '\r"'; }

# Jalankan docker compose milik proyek ini, dari folder mana pun di dalamnya
_bp_compose() {
  local ROOT
  ROOT=$(_bp_root) || return 1
  docker compose --project-directory "$ROOT" "$@"
}

# Kontainer PHP proyek INI. Sengaja tidak menebak kontainer proyek lain, supaya
# dci atau dcr tidak pernah salah sasaran.
_bp_php() {
  local ROOT C
  ROOT=$(_bp_root) || return 1
  C="$(_bp_env "$ROOT" COMPOSE_PROJECT_NAME)_php"
  if [ -z "$(docker ps -q --filter "name=^${C}$")" ]; then
    echo "❌ Proyek ini belum menyala. Jalankan: dcu" >&2
    return 1
  fi
  echo "$C"
}

# docker exec yang tetap bekerja tanpa terminal (misalnya di dalam skrip)
_bp_exec() {
  local C
  C=$(_bp_php) || return 1
  if [ -t 0 ] && [ -t 1 ]; then docker exec -it "$C" "$@"; else docker exec -i "$C" "$@"; fi
}

_bp_need() { [ -n "$2" ] || { echo "❌ Contoh pemakaian: $1" >&2; return 1; }; }

# Nama model: huruf besar di awal, hanya huruf dan angka
_bp_model() {
  _bp_need "$1" "$2" || return 1
  printf '%s' "$2" | grep -qE '^[A-Z][A-Za-z0-9]*$' && return 0
  echo "❌ Nama model diawali huruf besar dan hanya berisi huruf atau angka. $1" >&2
  return 1
}

# --- Menyalakan dan melihat -------------------------------------------------

# Proyek yang dibuat sebelum 29 Desember 2026 mengosongkan database setiap PHP menyala
_bp_wipes_on_start() { grep -q '^php artisan project:init' "$1/php/docker-entrypoint.sh" 2>/dev/null; }

dcu() {
  local ROOT ANS
  ROOT=$(_bp_root) || return 1
  if _bp_wipes_on_start "$ROOT"; then
    echo "🚨 Proyek lama ini MENGOSONGKAN database setiap kali dinyalakan."
    echo "   Cara memperbaikinya: https://github.com/illhammf/boilerplate/blob/main/CHANGELOG.md#proyek-yang-sudah-telanjur-dibuat"
    printf "Tetap nyalakan dan kosongkan databasenya? (y/n): "
    read -r ANS
    [[ "$ANS" =~ ^[Yy]$ ]] || { echo "Dibatalkan. Data tidak berubah."; return 0; }
  fi
  _bp_compose up -d "$@" && return 0
  echo "👉 Pesannya 'port is already allocated'? Proyek lain masih menyala. Jalankan dcd di folder proyek itu." >&2
  return 1
}
dcd() { _bp_compose down "$@"; }
dcl() { _bp_compose logs -f --tail=100 "${@:-php}"; }

dcinfo() {
  local ROOT N MAIL DBPASS
  ROOT=$(_bp_root) || return 1
  N=$(_bp_env "$ROOT" COMPOSE_PROJECT_NAME)
  MAIL=$(_bp_env "$ROOT" MAILPIT_PORT)
  DBPASS=$(_bp_env "$ROOT" DB_PASSWORD)
  echo ""
  echo "🌐 Website      https://$N.test"
  echo "🔑 Admin        https://$N.test/admin"
  if [ -n "$DBPASS" ]; then
    cat <<INFO
   Email        $(_bp_env "$ROOT" ADMIN_EMAIL)
   Password     $(_bp_env "$ROOT" ADMIN_PASSWORD)   (password awal; tidak berubah kalau kamu menggantinya di panel)
📬 Email masuk  http://localhost:${MAIL:-8025}
🗄️  Database     127.0.0.1:$(_bp_env "$ROOT" DB_PORT_HOST)  (Navicat atau DBeaver)
   Nama         $N
   User         $(_bp_env "$ROOT" DB_USERNAME)
   Password     $DBPASS
INFO
  else
    # Proyek lama menyimpan akunnya di dalam kode, bukan di .env
    echo "   Akun         lihat src/database/seeders/UserSeeder.php"
    echo "🗄️  Database     127.0.0.1:13306, nama $N, password di docker-compose.yml"
  fi
  if _bp_wipes_on_start "$ROOT"; then echo "🚨 Proyek lama ini mengosongkan database setiap dinyalakan. Lihat CHANGELOG.md di boilerplate."; fi
  echo ""
  _bp_compose ps --format 'table {{.Service}}\t{{.Status}}'
}

# --- Laravel ----------------------------------------------------------------
dca() { _bp_exec php artisan "$@"; }
dct() { _bp_exec php artisan test "$@"; }

# Mengosongkan database, lalu mengisi ulang dari seeder. Ada konfirmasi.
dci() {
  local ROOT ANS
  ROOT=$(_bp_root) || return 1
  # project:init di proyek lama tidak bertanya, jadi ditanyakan di sini
  if ! grep -q 'confirm(' "$ROOT/src/app/Console/Commands/ProjectInitialize.php" 2>/dev/null; then
    printf "⚠️  Semua data di database akan DIHAPUS. Lanjutkan? (y/n): "
    read -r ANS
    [[ "$ANS" =~ ^[Yy]$ ]] || { echo "Dibatalkan. Data tidak berubah."; return 0; }
  fi
  _bp_exec php artisan project:init "$@"
}

dcm() {
  _bp_model "dcm Produk" "$1" || return 1
  dca make:model "$1" -msc || return 1
  cat <<INFO

✅ Model, migration, seeder, dan controller '$1' dibuat.
👉 Berikutnya:
   1. Isi kolom di src/database/migrations/..._create_..._table.php
   2. Daftarkan kolomnya di \$fillable, file src/app/Models/$1.php
   3. dca migrate
   4. dcf $1
INFO
}

dcf() {
  _bp_model "dcf Produk" "$1" || return 1
  dca make:filament-resource "$1" --generate || return 1
  echo "👉 Atur hak aksesnya dengan: dca project:update"
}

dcr() {
  _bp_model "dcr Produk" "$1" || return 1
  local C ROOT N="$1" TABLE ANS F
  C=$(_bp_php) || return 1
  ROOT=$(_bp_root) || return 1
  if [ "$N" = "User" ]; then
    echo "❌ User dipakai untuk login, jadi tidak bisa dihapus dengan dcr." >&2
    return 1
  fi

  TABLE=$(docker exec "$C" php -r "require 'vendor/autoload.php'; echo Illuminate\Support\Str::snake(Illuminate\Support\Str::pluralStudly('$N'));" 2>/dev/null)
  [ -n "$TABLE" ] || { echo "❌ Gagal menghitung nama tabel untuk '$N'." >&2; return 1; }

  echo "⚠️  File yang akan dihapus dari src/:"
  F=$(cd "$ROOT/src" && find . -type f \( \
    -path "./app/Models/$N.php" -o -path "./app/Http/Controllers/${N}Controller.php" -o \
    -path "./database/seeders/${N}Seeder.php" -o -path "./app/Policies/${N}Policy.php" -o \
    -path "./database/migrations/*_create_${TABLE}_table.php" -o \
    -path "./app/Filament/Admin/Resources/${N}Resource.php" -o \
    -path "./app/Filament/Admin/Resources/${N}Resource/*" \) -not -path "./vendor/*" 2>/dev/null)
  if [ -z "$F" ]; then
    echo "   (tidak ada)"
    return 0
  fi
  printf '%s\n' "$F" | sed 's|^\./|   |'
  echo "   Tabelnya sudah dimigrasi? Jawab n, lalu jalankan dca migrate:rollback dulu."
  printf "Lanjutkan? (y/n): "
  read -r ANS
  [[ "$ANS" =~ ^[Yy]$ ]] || { echo "Dibatalkan."; return 0; }

  (cd "$ROOT/src" && printf '%s\n' "$F" | while IFS= read -r f; do rm -f -- "$f"; done
    [ -d "app/Filament/Admin/Resources/${N}Resource" ] &&
      find "app/Filament/Admin/Resources/${N}Resource" -depth -type d -empty -delete)
  echo "🗑  File untuk '$N' dihapus. Hapus juga ${N}Seeder dari DatabaseSeeder.php kalau pernah didaftarkan."
}

# --- Data dan keamanan ------------------------------------------------------
dcbackup() {
  local ROOT N FILE
  ROOT=$(_bp_root) || return 1
  N=$(_bp_env "$ROOT" COMPOSE_PROJECT_NAME)
  FILE="$ROOT/cadangan/$N-$(date +%Y%m%d-%H%M%S).sql.gz"
  mkdir -p "$ROOT/cadangan"
  # Password dibaca di dalam kontainer, jadi tidak muncul di riwayat atau daftar proses laptop
  if (set -o pipefail; umask 077; docker exec "${N}_db" sh -c 'MYSQL_PWD="${MARIADB_ROOT_PASSWORD:-$MYSQL_ROOT_PASSWORD}" exec mariadb-dump -uroot --single-transaction --routines "${MARIADB_DATABASE:-$MYSQL_DATABASE}"' | gzip >"$FILE"); then
    echo "✅ Database disimpan ke $FILE"
  else
    rm -f "$FILE"
    echo "❌ Cadangan gagal. Pastikan proyek menyala: dcu" >&2
    return 1
  fi
}

dcrestore() {
  _bp_need "dcrestore cadangan/nama-file.sql.gz" "$1" || return 1
  local ROOT N ANS
  ROOT=$(_bp_root) || return 1
  N=$(_bp_env "$ROOT" COMPOSE_PROJECT_NAME)
  [ -f "$1" ] || { echo "❌ File '$1' tidak ditemukan." >&2; return 1; }
  gzip -t "$1" 2>/dev/null || { echo "❌ '$1' bukan cadangan .sql.gz yang utuh." >&2; return 1; }
  printf "⚠️  Isi database '%s' akan DITIMPA dengan %s. Lanjutkan? (y/n): " "$N" "$1"
  read -r ANS
  [[ "$ANS" =~ ^[Yy]$ ]] || { echo "Dibatalkan."; return 0; }
  if gunzip -c "$1" | docker exec -i "${N}_db" sh -c 'MYSQL_PWD="${MARIADB_ROOT_PASSWORD:-$MYSQL_ROOT_PASSWORD}" exec mariadb -uroot "${MARIADB_DATABASE:-$MYSQL_DATABASE}"'; then
    echo "✅ Database dikembalikan."
  else
    echo "❌ Gagal mengembalikan database." >&2
    return 1
  fi
}

# Mencari paket yang punya celah keamanan
dcaudit() {
  # Paket yang tidak lagi dirawat hanya dilaporkan, tidak dianggap celah
  _bp_exec composer audit --locked --abandoned=report || {
    echo "👉 Perbarui dengan: docker compose exec php composer update, lalu jalankan dct" >&2
    return 1
  }
}

# --- GitHub -----------------------------------------------------------------
# Kurung biasa, bukan kurawal: berjalan di subshell, jadi folder terminalmu tidak berpindah
dcp() (
  local BRANCH SECRETS
  [ $# -gt 0 ] || { echo "❌ Contoh pemakaian: dcp \"tambah fitur produk\"" >&2; return 1; }
  cd "$(git rev-parse --show-toplevel)" || return 1
  BRANCH=$(git symbolic-ref --short HEAD) || return 1

  git add . || return 1
  if git diff --cached --quiet; then
    echo "⚠️  Tidak ada perubahan."
    return 0
  fi
  SECRETS=$(git diff --cached --name-only --diff-filter=AM | grep -E '(^|/)(\.env|\.github-token|auth\.json)$|\.(key|pem)$|\.sql(\.gz)?$')
  if [ -n "$SECRETS" ]; then
    echo "❌ Dibatalkan. File ini berisi rahasia atau data, dan tidak boleh ke GitHub:" >&2
    printf '%s\n' "$SECRETS" | sed 's/^/   /' >&2
    echo "   Tambahkan ke .gitignore, lalu jalankan: git reset" >&2
    return 1
  fi

  git commit -m "$*" || { echo "❌ Commit gagal." >&2; return 1; }
  if git ls-remote --exit-code --heads origin "$BRANCH" >/dev/null 2>&1; then
    git pull --rebase origin "$BRANCH" || { echo "❌ Pull gagal. Cek internet atau konflik." >&2; return 1; }
  fi
  git push -u origin "$BRANCH" || { echo "❌ Push gagal. Cek internet atau akses GitHub." >&2; return 1; }
  echo "✅ Push berhasil..., sii Gantengg 👍"
)

dchelp() {
  cat <<'INFO'

Menyalakan      dcu               nyalakan proyek
                dcd               matikan proyek (data tetap ada)
                dcl [service]     ikuti log (bawaan: php)
                dcinfo            alamat, akun admin, password database

Laravel         dca <perintah>    php artisan
                dcm Produk        model, migration, seeder, controller
                dcf Produk        halaman admin dari kolom tabel
                dcr Produk        hapus semua file milik model itu
                dct               jalankan tes
                dci               KOSONGKAN database, isi ulang dari seeder

Data            dcbackup          simpan database ke folder cadangan/
                dcrestore <file>  kembalikan dari cadangan
                dcaudit           cek celah keamanan paket

GitHub          dcp "pesan"       add, commit, pull --rebase, push

INFO
}
