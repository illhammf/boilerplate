# GitHub: pilihan private/public, verifikasi token, membuat repo, commit awal, dan push.
# shellcheck shell=bash

GITHUB_TOKEN=""
GH_API_IP="" # IP cadangan kalau DNS WSL macet, hasil DNS-over-HTTPS

# Mengisi REPO_VISIBILITY = private | public | none.
# Urutan: opsi di baris perintah, pilihan dari percobaan sebelumnya, lalu bertanya.
choose_visibility() {
  local ANSWER=""
  if [ -z "$REPO_VISIBILITY" ]; then REPO_VISIBILITY=$(state_get visibility); fi
  if [ -n "$REPO_VISIBILITY" ]; then return 0; fi

  if [ "$ASSUME_YES" = "1" ]; then
    REPO_VISIBILITY="private"
  elif ! is_interactive; then
    log_warning "Tidak ada terminal untuk bertanya, jadi repo GitHub tidak dibuat. Pakai --private atau --public."
    REPO_VISIBILITY="none"
  else
    echo ""
    echo "${C_BOLD}Repo GitHub untuk '$PROJECT_NAME' mau dibuat seperti apa?${C_RESET}"
    echo "   1) Private  hanya kamu dan orang yang kamu undang (bawaan)"
    echo "   2) Public   bisa dilihat semua orang"
    echo "   3) Tidak usah, simpan di laptop saja"
    while [ -z "$REPO_VISIBILITY" ]; do
      read -r -p "Pilih 1, 2, atau 3 (Enter = 1): " ANSWER || ANSWER=3
      case "$ANSWER" in
      "" | 1 | [Pp]rivate) REPO_VISIBILITY="private" ;;
      2 | [Pp]ublic) REPO_VISIBILITY="public" ;;
      3 | [Tt]idak | [Nn]) REPO_VISIBILITY="none" ;;
      *) echo "   Ketik 1, 2, atau 3." ;;
      esac
    done
  fi
}

# Tanya IP ke Cloudflare lewat HTTPS. Tetap jalan walaupun DNS WSL macet.
_doh_resolve() {
  curl -s --max-time 10 -H 'accept: application/dns-json' \
    "https://1.1.1.1/dns-query?name=$1&type=A" 2>/dev/null |
    grep -o '"data":"[0-9.]*"' | head -n1 | cut -d'"' -f4 || true
}

# _github_api METHOD URL [JSON]  -> GH_STATUS, GH_BODY, GH_SCOPES
# Token diberikan lewat -K (file konfigurasi), bukan argumen, supaya tidak terbaca di 'ps'.
_github_api() {
  local METHOD="$1" URL="$2" DATA="${3:-}" HDR ERR OUT ATTEMPT=1
  HDR=$(mktemp)
  ERR=$(mktemp)
  GH_STATUS="000" GH_BODY="" GH_SCOPES=""

  while [ "$ATTEMPT" -le 3 ]; do
    set -- -sS --connect-timeout 10 --max-time 30 -X "$METHOD" -D "$HDR" -w '\n%{http_code}' \
      -H "Accept: application/vnd.github+json" -H "X-GitHub-Api-Version: 2022-11-28"
    if [ -n "$DATA" ]; then set -- "$@" -d "$DATA"; fi
    if [ -n "$GH_API_IP" ]; then set -- "$@" --resolve "api.github.com:443:$GH_API_IP"; fi

    OUT=$(curl -K <(printf 'header = "Authorization: Bearer %s"\n' "$GITHUB_TOKEN") "$@" "$URL" 2>"$ERR") || true
    GH_STATUS=$(printf '%s' "$OUT" | tail -n1)
    case "$GH_STATUS" in [1-9][0-9][0-9]) ;; *) GH_STATUS="000" ;; esac
    GH_BODY=$(printf '%s' "$OUT" | sed '$d')
    if [ "$GH_STATUS" != "000" ]; then break; fi

    log_warning "Percobaan $ATTEMPT/3: GitHub tidak terjangkau. $(cat "$ERR")"
    if [ -z "$GH_API_IP" ] && grep -qi 'resolv' "$ERR"; then
      GH_API_IP=$(_doh_resolve api.github.com)
      if [ -n "$GH_API_IP" ]; then log_info "DNS macet. Memakai DNS cadangan (1.1.1.1)."; fi
    fi
    ATTEMPT=$((ATTEMPT + 1))
    if [ "$ATTEMPT" -le 3 ]; then sleep 3; fi
  done

  GH_SCOPES=$(grep -i '^x-oauth-scopes:' "$HDR" | head -n1 | cut -d: -f2- | tr -d '\r ' || true)
  rm -f "$HDR" "$ERR"
}

_github_give_up() {
  log_warning "$1"
  log_warning "Proyek tetap dibuat di laptop. Repo bisa dibuat nanti dengan mengulang perintah yang sama."
  STATUS_GITHUB="fail"
  REPO_READY=0
  return 0
}

# Token diperiksa di awal, jadi masalahnya ketahuan sebelum menunggu build
verify_github_token() {
  local TOKEN_FILE="$SCRIPT_DIR/.github-token" USER_FILE="$SCRIPT_DIR/.github-user" ASKED=0 LOGIN
  REPO_READY=0
  if [ -f "$USER_FILE" ]; then GITHUB_USER=$(tr -d '[:space:]' <"$USER_FILE"); fi
  if [ -z "$GITHUB_USER" ]; then GITHUB_USER="unknown"; fi
  if [ "$REPO_VISIBILITY" = "none" ]; then return 0; fi

  if [ -f "$TOKEN_FILE" ]; then
    chmod 600 "$TOKEN_FILE"
    GITHUB_TOKEN=$(tr -d '[:space:]' <"$TOKEN_FILE")
  fi

  while :; do
    if [ -z "$GITHUB_TOKEN" ]; then
      ASKED=$((ASKED + 1))
      if ! is_interactive || [ "$ASKED" -gt 3 ]; then
        _github_give_up "Token GitHub belum ada atau tidak valid."
        return 0
      fi
      read -r -s -p "🔑 Tempel token GitHub (classic, scope 'repo'). Ketikan tidak terlihat: " GITHUB_TOKEN || true
      echo ""
      GITHUB_TOKEN=$(printf '%s' "$GITHUB_TOKEN" | tr -d '[:space:]')
    fi
    case "$GITHUB_TOKEN" in
    "" | *[!A-Za-z0-9_]*)
      log_warning "Token kosong atau berisi karakter yang tidak dikenal."
      GITHUB_TOKEN=""
      continue
      ;;
    esac

    _github_api GET "https://api.github.com/user"
    case "$GH_STATUS" in
    200) break ;;
    401)
      log_warning "Token ditolak GitHub (401): salah, kedaluwarsa, atau sudah dihapus."
      GITHUB_TOKEN=""
      ;;
    000)
      if ! ask_yes_no "🔁 GitHub tidak terjangkau. Coba lagi?" n; then
        _github_give_up "Tidak ada koneksi ke GitHub. Ini bukan masalah token."
        return 0
      fi
      ;;
    *)
      _github_give_up "GitHub menjawab dengan status $GH_STATUS."
      return 0
      ;;
    esac
  done

  # Token classic wajib punya scope 'repo'
  case "$GITHUB_TOKEN" in
  ghp_*)
    case ",$GH_SCOPES," in
    *,repo,*) ;;
    *)
      _github_give_up "Token tidak punya scope 'repo'. Buat ulang tokennya, lalu isi: nano $TOKEN_FILE"
      return 0
      ;;
    esac
    ;;
  esac

  LOGIN=$(printf '%s' "$GH_BODY" | grep -m1 -o '"login": *"[^"]*"' | sed 's/.*"\([^"]*\)"$/\1/' || true)
  if [ -n "$LOGIN" ]; then GITHUB_USER="$LOGIN"; fi
  (
    umask 077
    printf '%s\n' "$GITHUB_TOKEN" >"$TOKEN_FILE"
    printf '%s\n' "$GITHUB_USER" >"$USER_FILE"
  )
  REPO_READY=1
  log_success "Token GitHub valid. Login sebagai $GITHUB_USER."
}

create_github_repo() {
  local PRIVATE="true"
  if [ "$REPO_VISIBILITY" = "none" ] || [ "$REPO_READY" != "1" ]; then return 0; fi

  GITHUB_REMOTE="https://github.com/$GITHUB_USER/$REPO_NAME.git"
  if [ "$(state_get repo)" = "ok" ]; then
    STATUS_GITHUB="ok"
    log_success "Repo $GITHUB_USER/$REPO_NAME sudah dibuat sebelumnya."
    return 0
  fi

  if [ "$REPO_VISIBILITY" = "public" ]; then PRIVATE="false"; fi
  _github_api POST "https://api.github.com/user/repos" "{\"name\":\"$REPO_NAME\",\"private\":$PRIVATE}"
  case "$GH_STATUS" in
  201)
    state_set repo ok
    STATUS_GITHUB="ok"
    log_success "Repo $REPO_VISIBILITY dibuat: github.com/$GITHUB_USER/$REPO_NAME"
    ;;
  422)
    # Bukan repo buatan kita di proses ini. Jangan push ke sana: isinya dan visibilitasnya tidak diketahui.
    GITHUB_REMOTE=""
    _github_give_up "Repo '$REPO_NAME' sudah ada di akunmu. Hapus atau ganti namanya di GitHub dulu."
    ;;
  *)
    GITHUB_REMOTE=""
    _github_give_up "GitHub menolak membuat repo (status $GH_STATUS)."
    ;;
  esac
}

# File rahasia tidak boleh ikut commit, walaupun .gitignore terubah
_unstage_secrets() {
  local SECRETS
  SECRETS=$(git diff --cached --name-only | grep -E '(^|/)(\.env|\.github-token|\.github-user|\.setup-state|auth\.json)$|\.(key|pem)$' || true)
  if [ -n "$SECRETS" ]; then
    printf '%s\n' "$SECRETS" | while IFS= read -r f; do git rm -q --cached -- "$f"; done
    log_warning "File rahasia tidak diikutkan ke commit: $(printf '%s' "$SECRETS" | tr '\n' ' ')"
  fi
}

_git_push() {
  # Token hanya hidup di environment perintah ini. Tidak tersimpan di .git/config dan tidak
  # terlihat di 'ps'. GIT_TERMINAL_PROMPT=0 supaya git gagal, bukan diam menunggu password.
  local AUTH GH_IP
  AUTH=$(printf '%s:%s' "$GITHUB_USER" "$GITHUB_TOKEN" | base64 | tr -d '\n')
  export GIT_TERMINAL_PROMPT=0
  if GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0="http.https://github.com/.extraheader" \
    GIT_CONFIG_VALUE_0="AUTHORIZATION: basic $AUTH" git push -q -u origin main; then
    return 0
  fi
  GH_IP=$(_doh_resolve github.com)
  if [ -z "$GH_IP" ]; then return 1; fi
  log_info "Diulang memakai DNS cadangan..."
  GIT_CONFIG_COUNT=2 GIT_CONFIG_KEY_0="http.https://github.com/.extraheader" \
    GIT_CONFIG_VALUE_0="AUTHORIZATION: basic $AUTH" \
    GIT_CONFIG_KEY_1="http.curloptResolve" GIT_CONFIG_VALUE_1="github.com:443:$GH_IP" git push -q -u origin main
}

commit_and_push() {
  if [ ! -d .git ]; then
    git init -q
    git symbolic-ref HEAD refs/heads/main
  fi
  if ! git rev-parse -q --verify HEAD >/dev/null; then
    git add .
    _unstage_secrets
    if ! git commit -q -m "🎉 Initial commit"; then
      STATUS_GIT="fail"
      log_warning "Commit gagal. Isi identitas Git dulu, lalu ulangi perintah yang sama:"
      echo "   git config --global user.name \"Nama Kamu\""
      echo "   git config --global user.email \"email@contoh.com\""
      return 0
    fi
    log_success "Commit pertama dibuat."
  fi
  STATUS_GIT="ok"
  if [ -z "$GITHUB_REMOTE" ]; then return 0; fi

  git remote add origin "$GITHUB_REMOTE" 2>/dev/null || git remote set-url origin "$GITHUB_REMOTE"
  if _git_push; then
    STATUS_PUSH="ok"
    log_success "Proyek sudah di GitHub."
  else
    STATUS_PUSH="fail"
    log_warning "Push gagal. Ulangi perintah yang sama untuk mencoba lagi."
    return 0
  fi

  # Kalau kunci SSH sudah terpasang di GitHub, pakai SSH supaya dcp tidak meminta password
  if ssh -o BatchMode=yes -o ConnectTimeout=8 -T git@github.com 2>&1 </dev/null | grep -q "successfully authenticated"; then
    git remote set-url origin "git@github.com:$GITHUB_USER/$REPO_NAME.git"
    log_success "Remote memakai SSH, jadi dcp tidak akan meminta password."
  fi
}
