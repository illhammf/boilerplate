# Build image, pasang dependensi, nyalakan kontainer, dan tunggu sampai web menjawab.
# shellcheck shell=bash

# composer install dijalankan di sini, bukan di dalam kontainer yang sedang menyala:
# progresnya terlihat, bisa diulang, dan vendor/ tidak pernah tertinggal setengah jadi.
install_dependencies() {
  local CACHE="$HOME/.cache/boilerplate/composer" ATTEMPT=1
  if [ "$(state_get composer)" = "ok" ] && [ -f "$ROOT_DIR/src/vendor/autoload.php" ]; then
    log_success "Dependensi Composer sudah lengkap."
    STATUS_COMPOSER="ok"
    return 0
  fi

  # Unduhan disimpan dan dipakai lagi oleh proyek berikutnya
  mkdir -p "$CACHE"
  while [ "$ATTEMPT" -le 3 ]; do
    log_info "composer install (percobaan $ATTEMPT/3)..."
    if docker compose run --rm --no-deps -v "$CACHE:/tmp/composer-cache" \
      -e COMPOSER_CACHE_DIR=/tmp/composer-cache --entrypoint composer \
      php install --no-interaction --prefer-dist --no-progress; then
      state_set composer ok
      STATUS_COMPOSER="ok"
      log_success "Dependensi Composer terpasang."
      return 0
    fi
    ATTEMPT=$((ATTEMPT + 1))
    if [ "$ATTEMPT" -le 3 ]; then
      log_warning "Gagal, biasanya karena internet atau DNS lambat. Diulang 10 detik lagi..."
      sleep 10
    fi
  done
  STATUS_COMPOSER="fail"
  log_warning "composer install gagal 3 kali. Cek koneksi: curl -I https://repo.packagist.org"
  return 1
}

# Langsung ke 127.0.0.1, jadi hasilnya benar walaupun file hosts belum diubah
_http_code() {
  local CODE
  CODE=$(curl -sk --max-time 10 -o /dev/null -w '%{http_code}' \
    --resolve "$DOMAIN:443:127.0.0.1" "https://$DOMAIN$1" 2>/dev/null || true)
  case "$CODE" in [0-9][0-9][0-9]) echo "$CODE" ;; *) echo "000" ;; esac
}

wait_until_ready() {
  local ELAPSED=0 CODE="000"
  while [ "$ELAPSED" -lt "$READY_TIMEOUT" ]; do
    CODE=$(_http_code /admin/login)
    if [ "$CODE" = "200" ]; then
      STATUS_APP="ok"
      log_success "Website sudah menjawab."
      return 0
    fi
    sleep 3
    ELAPSED=$((ELAPSED + 3))
  done
  STATUS_APP="pending"
  log_warning "Website belum menjawab normal (HTTP $CODE). Log PHP terakhir:"
  docker compose logs --tail=30 php || true
}

start_containers() {
  if [ "$SKIP_DOCKER" = "1" ]; then
    log_info "Dilewati karena --tanpa-docker."
    return 0
  fi

  log_info "Membangun image. Proyek pertama butuh beberapa menit, berikutnya jauh lebih cepat."
  if ! docker compose build; then
    STATUS_DOCKER="fail"
    log_warning "Build image gagal. Baca pesan error di atas."
    return 0
  fi

  install_dependencies || return 0

  log_info "Menyalakan kontainer dan menyiapkan database..."
  if ! docker compose up -d; then
    STATUS_DOCKER="fail"
    log_warning "Kontainer gagal menyala. Log PHP terakhir:"
    docker compose logs --tail=30 php || true
    return 0
  fi
  STATUS_DOCKER="ok"
  wait_until_ready
}
