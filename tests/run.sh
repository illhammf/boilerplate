#!/usr/bin/env bash
# Tes untuk start.sh dan lib/. Tidak menyentuh Docker, GitHub, file hosts, atau ~/.zshrc
# yang asli: semua perintah luar diganti tiruan di folder sementara.
# Pemakaian: ./tests/run.sh
set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
PASS=0 FAIL=0

ok() { PASS=$((PASS + 1)); echo "  ✓ $1"; }
bad() { FAIL=$((FAIL + 1)); echo "  ✗ $1"; [ -n "${2:-}" ] && printf '%s\n' "$2" | sed 's/^/      /' | tail -n 15; }
same() { if [ "$2" = "$3" ]; then ok "$1"; else bad "$1" "harapan: [$2] hasil: [$3]"; fi; }
has() { case "$3" in *"$2"*) ok "$1" ;; *) bad "$1" "tidak menemukan '$2' di: $3" ;; esac; }
hasnt() { case "$3" in *"$2"*) bad "$1" "seharusnya tidak ada '$2'" ;; *) ok "$1" ;; esac; }

# --- Perintah tiruan --------------------------------------------------------
mkdir -p "$TMP/bin"
cat >"$TMP/bin/docker" <<'X'
#!/usr/bin/env bash
echo "docker $*" >>"$FAKE_LOG"
case "$*" in
"compose version" | info) exit 0 ;;
"ps --filter publish=59443 "*) [ -n "${FAKE_BUSY:-}" ] && echo "$FAKE_BUSY"; exit 0 ;;
*"--entrypoint composer"*)
  [ -n "${FAKE_COMPOSER_FAIL:-}" ] && exit 1
  mkdir -p src/vendor && touch src/vendor/autoload.php ;;
esac
exit 0
X
cat >"$TMP/bin/curl" <<'X'
#!/usr/bin/env bash
echo "curl $*" >>"$FAKE_LOG"
HDR=""; PREV=""
for a in "$@"; do [ "$PREV" = "-D" ] && HDR="$a"; PREV="$a"; done
[ -n "$HDR" ] && printf 'x-oauth-scopes: %s\r\n' "${FAKE_SCOPES-repo, user}" >"$HDR"
case "$*" in
*api.github.com/user/repos*) printf '{}\n%s' "${FAKE_REPO_STATUS:-201}" ;;
*api.github.com/user*) printf '{"login": "budi"}\n%s' "${FAKE_USER_STATUS:-200}" ;;
*/admin/login*) printf '200' ;;
esac
X
cat >"$TMP/bin/mkcert" <<'X'
#!/usr/bin/env bash
[ "$1" = "-CAROOT" ] && { echo "$FAKE_CA"; exit 0; }
while [ $# -gt 0 ]; do case "$1" in -cert-file | -key-file) echo x >"$2"; shift ;; esac; shift; done
X
cat >"$TMP/bin/git" <<'X'
#!/usr/bin/env bash
case "$1" in
push) echo "git $* | $(env | grep -c '^GIT_CONFIG_VALUE_0=AUTHORIZATION')" >>"$FAKE_LOG"; exit "${FAKE_PUSH_EXIT:-0}" ;;
*) exec "$REAL_GIT" "$@" ;;
esac
X
printf '#!/bin/sh\nexit 1\n' >"$TMP/bin/ssh"
printf '#!/bin/sh\nexit 0\n' >"$TMP/bin/sleep"
chmod +x "$TMP/bin/"*

export CHECK_PORTS=59443
mkdir -p "$TMP/ca"
touch "$TMP/ca/rootCA.pem"
export REAL_GIT="$(command -v git)" FAKE_CA="$TMP/ca" FAKE_LOG="$TMP/log" PATH="$TMP/bin:$PATH"
export GIT_AUTHOR_NAME=Tes GIT_AUTHOR_EMAIL=tes@contoh.test GIT_COMMITTER_NAME=Tes GIT_COMMITTER_EMAIL=tes@contoh.test
export HOME="$TMP/home" PROJECTS_DIR="$TMP/proyek"

# Salinan boilerplate, supaya .github-token yang asli tidak pernah dibaca
BP="$TMP/bp"
fresh() {
  rm -rf "$BP" "$HOME" "$PROJECTS_DIR"
  mkdir -p "$BP" "$HOME"
  cp -R "$REPO/start.sh" "$REPO/lib" "$REPO/shell" "$BP/"
  mkdir -p "$BP/template/src/app"
  for f in db nginx php docker-compose.yml env.template project.gitignore project-readme.md.template; do cp -R "$REPO/template/$f" "$BP/template/"; done
  cp "$REPO/template/src/.env.example" "$REPO/template/src/.gitignore" "$BP/template/src/"
  echo '<?php' >"$BP/template/src/app/Contoh.php"
  echo "ghp_tokentiruan123" >"$BP/.github-token"
  : >"$FAKE_LOG"
}
run() { "$BASH" "$BP/start.sh" --tanpa-hosts --tanpa-editor "$@" </dev/null 2>&1; }

# --- Nama proyek ------------------------------------------------------------
echo "Nama proyek"
ROOT_DIR="$TMP" . "$REPO/lib/project.sh"
same "huruf besar dan garis bawah" "desa-bojong" "$(sanitize_name 'Desa_Bojong')"
same "spasi tanpa tanda kutip" "toko-online-2" "$(sanitize_name Toko Online 2)"
same "tanda hubung berlebih dirapikan" "toko" "$(sanitize_name '--Toko!!--')"
same "nama berisi simbol saja menjadi kosong" "" "$(sanitize_name '@@@')"
same "upaya keluar folder dibuang" "etc-passwd" "$(sanitize_name '../../etc passwd')"

echo "Password acak"
A=$(random_password) B=$(random_password)
same "24 karakter" 24 "${#A}"
same "hanya huruf dan angka" "" "$(printf '%s' "$A" | tr -d 'A-Za-z0-9')"
if [ "$A" != "$B" ]; then ok "selalu berbeda"; else bad "selalu berbeda"; fi

# --- Alur lengkap -----------------------------------------------------------
echo "Membuat proyek (private)"
fresh
OUT=$(run --private Toko_Online)
P="$PROJECTS_DIR/toko-online"
has "ringkasan menyatakan jadi" "sudah jadi" "$OUT"
has "repo dibuat private" '"private":true' "$(cat "$FAKE_LOG")"
has "push memakai token lewat environment" "git push -q -u origin main | 1" "$(cat "$FAKE_LOG")"
hasnt "token tidak muncul di argumen perintah apa pun" "ghp_tokentiruan123" "$(cat "$FAKE_LOG")"
hasnt "token tidak tersimpan di proyek" "tokentiruan" "$(cat "$P/.git/config")$(grep -rl tokentiruan "$P" 2>/dev/null)"
same ".env hanya bisa dibaca pemilik" "600" "$(stat -c %a "$P/.env" 2>/dev/null || stat -f %Lp "$P/.env")"
PASSWORD=$(sed -n 's/^DB_PASSWORD=//p' "$P/.env")
same "password database acak" 24 "${#PASSWORD}"
same "password di .env.example kosong" "DB_PASSWORD=" "$(grep '^DB_PASSWORD=' "$P/.env.example")"
COMMITTED=$("$REAL_GIT" -C "$P" ls-files)
hasnt ".env tidak ikut commit" "
.env
" "
$COMMITTED
"
hasnt "kunci sertifikat tidak ikut commit" "nginx/ssl" "$COMMITTED"
has "src/.env.example ikut commit" "src/.env.example" "$COMMITTED"
hasnt "semua placeholder terisi" "{{" "$(cat "$P/README.md" "$P/nginx/default.conf" "$P/.env")"
if [ ! -f "$P/.setup-state" ]; then ok "catatan kemajuan dibersihkan"; else bad "catatan kemajuan dibersihkan"; fi
OUT=$(run --private toko-online)
has "proyek jadi tidak ditimpa" "sudah ada, jadi tidak disentuh" "$OUT"

echo "Pilihan repo"
fresh; run --public satu >/dev/null
has "--public membuat repo public" '"private":false' "$(cat "$FAKE_LOG")"
fresh; run --tanpa-github dua >/dev/null
hasnt "--tanpa-github tidak menghubungi GitHub" "api.github.com" "$(cat "$FAKE_LOG")"
fresh; run -y tiga >/dev/null
has "--yes memilih private" '"private":true' "$(cat "$FAKE_LOG")"
fresh; run empat >/dev/null
hasnt "tanpa terminal dan tanpa opsi, repo tidak dibuat diam-diam" "user/repos" "$(cat "$FAKE_LOG")"

echo "Melanjutkan proyek yang gagal"
fresh
OUT=$(FAKE_COMPOSER_FAIL=1 run --public lanjut)
P="$PROJECTS_DIR/lanjut"
has "memberi tahu cara melanjutkan" "./start.sh lanjut" "$OUT"
BEFORE=$(cat "$P/.env")
echo "// kerjaanku" >>"$P/src/app/Contoh.php"
OUT=$(run lanjut)
has "dilanjutkan sampai jadi" "sudah jadi" "$OUT"
same "password tidak berganti saat dilanjutkan" "$BEFORE" "$(cat "$P/.env")"
has "perubahan kode tidak ditimpa" "kerjaanku" "$(cat "$P/src/app/Contoh.php")"
same "repo hanya dibuat sekali" 1 "$(grep -c 'user/repos' "$FAKE_LOG")"

fresh; FAKE_PUSH_EXIT=1 run --private dorong >/dev/null
OUT=$(run dorong)
has "push yang gagal bisa diulang" "sudah jadi" "$OUT"

echo "Kesalahan yang ditangani"
fresh; OUT=$(FAKE_BUSY=proyek-lain run --private baru)
has "port bentrok diberi tahu" "proyek-lain" "$OUT"
if [ ! -e "$PROJECTS_DIR/baru" ]; then ok "belum ada folder yang dibuat"; else bad "belum ada folder yang dibuat"; fi
hasnt "proyek lain tidak dimatikan tanpa izin" "proyek-lain stop" "$(cat "$FAKE_LOG")"
fresh; OUT=$(FAKE_USER_STATUS=401 run --private tolak)
has "token ditolak dijelaskan" "401" "$OUT"
if [ -f "$PROJECTS_DIR/tolak/.git/HEAD" ]; then ok "proyek lokal tetap jadi"; else bad "proyek lokal tetap jadi" "$OUT"; fi
fresh; OUT=$(FAKE_SCOPES="public_repo, user" run --private cakupan)
has "scope public_repo saja tidak cukup" "scope 'repo'" "$OUT"
fresh; OUT=$(FAKE_REPO_STATUS=422 run --private kembar)
hasnt "repo lama dengan nama sama tidak ditimpa" "git push" "$(cat "$FAKE_LOG")"
OUT=$(run --tidak-ada x)
has "opsi asing ditolak" "tidak dikenal" "$OUT"
OUT=$(run --help)
has "--help menampilkan bantuan" "Pemakaian" "$OUT"

echo "Alias di ~/.zshrc"
fresh
printf 'export A=1\n# === ALIAS & FUNCTIONS UNTUK PROYEK BOILERPLATE ===\n# === BOILERPLATE START ===\nlama() { :; }\n# === BOILERPLATE END ===\nexport B=2\n' >"$HOME/.zshrc"
run --tanpa-github --tanpa-docker z1 >/dev/null
run --tanpa-github --tanpa-docker z2 >/dev/null
Z=$(cat "$HOME/.zshrc")
hasnt "blok lama diganti" "lama()" "$Z"
has "isi lain dipertahankan" "export B=2" "$Z"
same "tidak dobel setelah dua kali" 1 "$(grep -c 'BOILERPLATE START' "$HOME/.zshrc")"

# --- Penjaga data di perintah singkat ----------------------------------------
echo "Perintah singkat"
if command -v zsh >/dev/null 2>&1; then
  L="$TMP/lama"
  mkdir -p "$L/php" "$L/src/app/Console/Commands"
  echo "COMPOSE_PROJECT_NAME=lama" >"$L/.env"
  touch "$L/docker-compose.yml"
  echo "php artisan project:init || true" >"$L/php/docker-entrypoint.sh"
  # Menjalankan satu perintah singkat di folder $1, dengan jawaban $2
  short() { : >"$FAKE_LOG"; (cd "$1" && printf '%s\n' "$2" | PATH="$TMP/bin:$PATH" zsh -fc "source '$REPO/shell/aliases.zsh'; $3" 2>&1); }

  has "dcu memperingatkan proyek lama yang mengosongkan database" "MENGOSONGKAN" "$(short "$L" n dcu)"
  hasnt "dcu dijawab n: tidak ada yang dinyalakan" " up -d" "$(cat "$FAKE_LOG")"
  short "$L" n dci >/dev/null
  hasnt "dci dijawab n: database tidak dikosongkan" "project:init" "$(cat "$FAKE_LOG")"
  sed -i.bak 's/^php artisan project:init/# &/' "$L/php/docker-entrypoint.sh"
  hasnt "dcu tidak bertanya lagi setelah diperbaiki" "MENGOSONGKAN" "$(short "$L" "" dcu)"
  has "dcu menyalakan proyek yang sudah diperbaiki" " up -d" "$(cat "$FAKE_LOG")"
  has "di luar folder proyek, perintah berhenti dengan pesan" "tidak sedang di folder proyek" "$(short "$TMP" "" dcd)"
  has "nama model yang salah ditolak" "huruf besar" "$(short "$L" "" 'dcm "produk; rm"')"
else
  echo "  - dilewati: zsh belum terpasang"
fi

echo ""
echo "Lulus: $PASS   Gagal: $FAIL"
[ "$FAIL" -eq 0 ]
