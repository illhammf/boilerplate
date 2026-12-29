#!/usr/bin/env bash
# Menghapus repo GitHub milikmu yang namanya diawali teks tertentu. PERMANEN.
# Pemakaian: ./delete-repo.sh awalan        contoh: ./delete-repo.sh test-
# Butuh token classic dengan scope 'repo' dan 'delete_repo'.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOKEN_FILE="$SCRIPT_DIR/.github-token"
PREFIX="${1:-}"

if [ $# -ne 1 ] || [ "${#PREFIX}" -lt 3 ]; then
  echo "❌ Pemakaian: $0 awalan-nama-repo   (minimal 3 huruf, contoh: $0 test-)" >&2
  exit 1
fi
command -v jq >/dev/null 2>&1 || { echo "❌ jq belum terpasang: apt install jq -y" >&2; exit 1; }
[ -s "$TOKEN_FILE" ] || { echo "❌ $TOKEN_FILE tidak ditemukan atau kosong." >&2; exit 1; }
TOKEN=$(tr -d '[:space:]' <"$TOKEN_FILE")

# Token lewat -K, bukan argumen, supaya tidak terbaca di 'ps'
api() {
  curl -sS --max-time 30 -K <(printf 'header = "Authorization: Bearer %s"\n' "$TOKEN") \
    -H "Accept: application/vnd.github+json" "$@"
}

echo "🔍 Mencari repo milikmu yang diawali '$PREFIX'..."
REPOS="" PAGE=1
while :; do
  JSON=$(api --fail "https://api.github.com/user/repos?affiliation=owner&per_page=100&page=$PAGE") || {
    echo "❌ GitHub tidak bisa dibaca. Cek koneksi dan token." >&2
    exit 1
  }
  # startswith membandingkan teks apa adanya, bukan pola
  FOUND=$(printf '%s' "$JSON" | jq -r --arg p "$PREFIX" '.[] | select(.name | startswith($p)) | .full_name')
  if [ -n "$FOUND" ]; then REPOS="$REPOS$FOUND"$'\n'; fi
  if [ "$(printf '%s' "$JSON" | jq length)" -lt 100 ]; then break; fi
  PAGE=$((PAGE + 1))
done

if [ -z "$REPOS" ]; then
  echo "ℹ️  Tidak ada repo dengan awalan '$PREFIX'."
  exit 0
fi

echo ""
echo "⚠️  Repo berikut akan dihapus PERMANEN, termasuk issue dan riwayatnya:"
printf '%s' "$REPOS" | sed 's/^/   🗑️  /'
echo ""
read -r -p "Ketik DELETE untuk menghapus semuanya: " CONFIRM
if [ "$CONFIRM" != "DELETE" ]; then
  echo "Dibatalkan. Tidak ada yang dihapus."
  exit 1
fi

FAILED=0
while IFS= read -r REPO; do
  [ -n "$REPO" ] || continue
  STATUS=$(api -o /dev/null -w '%{http_code}' -X DELETE "https://api.github.com/repos/$REPO" </dev/null) || STATUS="000"
  case "$STATUS" in
  204) echo "✅ $REPO dihapus" ;;
  403) echo "❌ $REPO gagal: token tidak punya scope delete_repo"; FAILED=1 ;;
  *) echo "❌ $REPO gagal: status $STATUS"; FAILED=1 ;;
  esac
done <<<"$REPOS"
exit "$FAILED"
