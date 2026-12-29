# Pemeriksaan laptop: alat yang wajib ada, port, sertifikat, alias, dan file hosts.
# shellcheck shell=bash

is_wsl() { grep -qi microsoft /proc/version 2>/dev/null; }

check_dependencies() {
  local cmd MISSING=""
  for cmd in git docker mkcert curl sed awk; do
    command -v "$cmd" >/dev/null 2>&1 || MISSING="$MISSING $cmd"
  done
  if [ -n "$MISSING" ]; then
    die "Alat berikut belum terpasang:$MISSING" \
      "Ubuntu/WSL : apt install -y git curl mkcert   (Docker: pasang Docker Desktop)" \
      "Panduan    : https://illhammf.github.io/boilerplate/installation/"
  fi
  if [ "$SKIP_DOCKER" = "1" ]; then return 0; fi
  docker compose version >/dev/null 2>&1 ||
    die "'docker compose' (v2) tidak tersedia." "Perbarui Docker Desktop, atau pasang docker-compose-plugin."
  docker info >/dev/null 2>&1 ||
    die "Docker belum menyala." "Buka Docker Desktop, tunggu sampai siap, lalu ulangi perintah yang sama."
}

# Nama proyek Compose LAIN yang memakai sebuah port (kosong = tidak ada)
_compose_project_on_port() {
  docker ps --filter "publish=$1" --format '{{.Label "com.docker.compose.project"}}' 2>/dev/null |
    grep -v -x -e "$2" -e '' | head -n1 || true
}

_port_is_open() { (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null; }

# Port dicek SEBELUM membuat apa pun, bukan setelah menunggu build selesai
check_ports() {
  local PROJECT="$1" PORT OTHER BUSY_PROJECTS="" BUSY_PORTS=""
  if [ "$SKIP_DOCKER" = "1" ]; then return 0; fi

  # CHECK_PORTS hanya diubah oleh tests/run.sh, supaya tes tidak terganggu proyek yang menyala
  for PORT in ${CHECK_PORTS:-80 443 13306 8025}; do
    OTHER=$(_compose_project_on_port "$PORT" "$PROJECT")
    if [ -n "$OTHER" ]; then
      case " $BUSY_PROJECTS " in *" $OTHER "*) ;; *) BUSY_PROJECTS="$BUSY_PROJECTS $OTHER" ;; esac
    elif [ -z "$(docker ps -q --filter "publish=$PORT" --filter "label=com.docker.compose.project=$PROJECT" 2>/dev/null)" ] &&
      _port_is_open "$PORT"; then
      BUSY_PORTS="$BUSY_PORTS $PORT"
    fi
  done

  if [ -n "$BUSY_PORTS" ]; then
    die "Port$BUSY_PORTS sedang dipakai aplikasi lain, di luar Docker Compose." \
      "Matikan dulu (misalnya XAMPP, Laragon, Apache, atau IIS), lalu ulangi perintah yang sama."
  fi

  for OTHER in $BUSY_PROJECTS; do
    log_warning "Proyek '$OTHER' sedang menyala dan memakai port yang sama."
    echo "   Mematikannya tidak menghapus data. Tetapi proyek yang dibuat sebelum 29 Desember 2026"
    echo "   mengosongkan database saat DINYALAKAN lagi. Kalau datanya penting, jawab n dan cadangkan dulu."
    if is_interactive && ask_yes_no "   Matikan '$OTHER' sekarang?" n; then
      docker compose -p "$OTHER" stop
    else
      die "Dibatalkan. Belum ada yang dibuat." "Matikan sendiri dengan: docker compose -p $OTHER stop"
    fi
  done
}

generate_ssl_certs() {
  local DIR="$ROOT_DIR/nginx/ssl"
  if [ -f "$DIR/$DOMAIN.crt" ] && [ -f "$DIR/$DOMAIN.key" ]; then
    log_success "Sertifikat HTTPS sudah ada."
    return 0
  fi
  if [ ! -f "$(mkcert -CAROOT)/rootCA.pem" ]; then
    log_info "Memasang otoritas sertifikat lokal (mkcert -install)..."
    mkcert -install
  fi
  mkcert -cert-file "$DIR/$DOMAIN.crt" -key-file "$DIR/$DOMAIN.key" "$DOMAIN" localhost 127.0.0.1 >/dev/null 2>&1 ||
    die "mkcert gagal membuat sertifikat untuk $DOMAIN." "Coba jalankan: mkcert -install"
  chmod 600 "$DIR/$DOMAIN.key"
  log_success "Sertifikat HTTPS dibuat untuk $DOMAIN."
}

# Memasang satu baris 'source' di ~/.zshrc. Isi perintahnya ada di shell/aliases.zsh,
# jadi memperbarui boilerplate (git pull) otomatis memperbarui perintahnya juga.
install_aliases() {
  local ZSHRC="$HOME/.zshrc" ALIAS_FILE="$SCRIPT_DIR/shell/aliases.zsh" TMP
  touch "$ZSHRC"
  TMP=$(mktemp)
  {
    # Buang blok lama, baik dari start.sh versi sebelumnya maupun dari start_mac.sh
    sed -e '/^# === ALIAS & FUNCTIONS UNTUK PROYEK BOILERPLATE ===$/d' \
      -e '/^# === BOILERPLATE START ===$/,/^# === BOILERPLATE END ===$/d' \
      -e '/^# === START ===$/,/^# === END ===$/d' "$ZSHRC" |
      awk '{ l[NR] = $0 } END { n = NR; while (n > 0 && l[n] == "") n--; for (i = 1; i <= n; i++) print l[i] }'
    echo ""
    echo "# === BOILERPLATE START ==="
    echo "[ -f \"$ALIAS_FILE\" ] && source \"$ALIAS_FILE\""
    echo "# === BOILERPLATE END ==="
  } >"$TMP"

  if cmp -s "$TMP" "$ZSHRC"; then
    log_success "Perintah singkat (dcu, dca, dcp, ...) sudah terpasang."
  else
    cp "$ZSHRC" "$ZSHRC.bak"
    # cat, bukan mv, supaya izin file dan symlink ~/.zshrc tidak berubah
    cat "$TMP" >"$ZSHRC"
    log_success "Perintah singkat dipasang ke ~/.zshrc (cadangan: ~/.zshrc.bak)."
  fi
  rm -f "$TMP"
}

# Baris persis "127.0.0.1 <domain>", bukan potongan nama domain lain
_hosts_has_entry() {
  local D_RE="${2//./\\.}"
  grep -qE "^[[:space:]]*127\.0\.0\.1[[:space:]]+(.*[[:space:]])?${D_RE}([[:space:]]|$)" "$1" 2>/dev/null
}

# Skrip PowerShell yang menambahkan domain ke hosts Windows
_windows_hosts_script() {
  sed "s|{{DOMAIN}}|$1|g" <<'PS'
$f = "$env:SystemRoot\System32\drivers\etc\hosts"
$t = [IO.File]::ReadAllText($f)
if ($t -notmatch '(?m)^\s*127\.0\.0\.1\s+{{DOMAIN}}\s*$') {
  $awal = ''
  if ($t -and -not $t.EndsWith("`n")) { $awal = "`r`n" }
  [IO.File]::AppendAllText($f, $awal + "127.0.0.1 {{DOMAIN}}`r`n")
}
PS
}

update_hosts() {
  local WIN_ROOT="" WIN_HOSTS ENCODED d
  if [ "$SKIP_HOSTS" = "1" ]; then return 0; fi

  if ! _hosts_has_entry /etc/hosts "$DOMAIN"; then
    if [ "$(id -u)" -eq 0 ]; then
      echo "127.0.0.1 $DOMAIN" >>/etc/hosts
    else
      echo "127.0.0.1 $DOMAIN" | sudo tee -a /etc/hosts >/dev/null
    fi
  fi

  STATUS_HOSTS="ok"
  # Di luar WSL (macOS atau Linux biasa) cukup sampai di sini
  if ! is_wsl; then
    log_success "$DOMAIN terdaftar di /etc/hosts."
    return 0
  fi

  for d in /mnt/c /c; do
    if [ -d "$d/Windows/System32" ]; then
      WIN_ROOT="$d"
      break
    fi
  done
  WIN_HOSTS="$WIN_ROOT/Windows/System32/drivers/etc/hosts"

  if [ -n "$WIN_ROOT" ] && _hosts_has_entry "$WIN_HOSTS" "$DOMAIN"; then
    log_success "$DOMAIN sudah terdaftar di Windows."
    return 0
  fi
  if [ -z "$WIN_ROOT" ] || ! command -v powershell.exe >/dev/null 2>&1; then
    log_warning "PowerShell Windows tidak terjangkau. Tambahkan '127.0.0.1 $DOMAIN' ke hosts Windows secara manual."
    STATUS_HOSTS="manual"
    return 0
  fi

  log_warning "Jendela izin Administrator akan muncul di Windows. Pilih Yes. Cek taskbar kalau tidak terlihat."
  # Skrip dikirim langsung sebagai argumen, tidak lewat file sementara. File di folder
  # Temp bisa diganti program lain tepat sebelum dijalankan sebagai Administrator.
  ENCODED=$(_windows_hosts_script "$DOMAIN" | iconv -t UTF-16LE | base64 | tr -d '\n')
  powershell.exe -NoProfile -Command "Start-Process powershell.exe -Verb RunAs -Wait -WindowStyle Hidden -ArgumentList '-NoProfile','-EncodedCommand','$ENCODED'" \
    >/dev/null 2>&1 </dev/null || true

  if _hosts_has_entry "$WIN_HOSTS" "$DOMAIN"; then
    log_success "$DOMAIN terdaftar di Windows."
  else
    log_warning "Hosts Windows belum berubah. Tambahkan '127.0.0.1 $DOMAIN' secara manual."
    STATUS_HOSTS="manual"
  fi
}
