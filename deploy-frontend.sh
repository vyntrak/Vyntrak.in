#!/usr/bin/env bash
set -Eeuo pipefail

# ---------- Config (override via env vars if needed) ----------
HOST="${HOST:-13.127.191.62}"
USER_NAME="${USER_NAME:-ubuntu}"
KEY_PATH="${KEY_PATH:-/Users/shivanshuamitabh/Code/AwsKey/LightsailDefaultKey-ap-south-1.pem}"
REMOTE_BASE="${REMOTE_BASE:-/var/www/vyntrak-frontend}"
KEEP_RELEASES="${KEEP_RELEASES:-5}"
RUN_NPM_CI="${RUN_NPM_CI:-true}"

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RELEASE="$(date +%Y%m%d%H%M%S)"
REMOTE_RELEASE="${REMOTE_BASE}/releases/${RELEASE}"
SSH_OPTS=(-i "$KEY_PATH" -o StrictHostKeyChecking=accept-new)

log() {
  printf "\n[%s] %s\n" "$(date '+%Y-%m-%d %H:%M:%S')" "$*"
}

fail() {
  printf "\n[ERROR] %s\n" "$*" >&2
  exit 1
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || fail "Missing required command: $1"
}

log "Validating environment"
require_cmd npm
require_cmd rsync
require_cmd ssh

[ -f "$KEY_PATH" ] || fail "SSH key not found: $KEY_PATH"
chmod 400 "$KEY_PATH"

[ -f "${PROJECT_ROOT}/package.json" ] || fail "package.json missing at project root"
[ -d "${PROJECT_ROOT}/vendor" ] || fail "vendor directory missing"
[ -f "${PROJECT_ROOT}/assets/main.js" ] || fail "assets/main.js missing"

log "Installing deps (RUN_NPM_CI=${RUN_NPM_CI})"
cd "$PROJECT_ROOT"
if [[ "$RUN_NPM_CI" == "true" ]]; then
  npm ci
fi

log "Building frontend"
npm run build

log "Ensuring dist runtime files expected by HTML are present"
mkdir -p dist/vendor dist/assets
rsync -a --delete vendor/ dist/vendor/
cp -f assets/main.js dist/assets/main.js

[ -f "dist/index.html" ] || fail "dist/index.html not found after build"
[ -f "dist/assets/main.js" ] || fail "dist/assets/main.js not found after copy"

log "Preparing remote release folder: ${REMOTE_RELEASE}"
ssh "${SSH_OPTS[@]}" "${USER_NAME}@${HOST}" "mkdir -p '${REMOTE_RELEASE}'"

log "Uploading dist to server"
rsync -avz --delete -e "ssh ${SSH_OPTS[*]}" dist/ "${USER_NAME}@${HOST}:${REMOTE_RELEASE}/"

log "Activating release and reloading Nginx"
ssh "${SSH_OPTS[@]}" "${USER_NAME}@${HOST}" "bash -s" <<EOF
set -Eeuo pipefail
if [[ ! -f "${REMOTE_RELEASE}/index.html" ]]; then
  echo "[ERROR] index.html missing in release: ${REMOTE_RELEASE}" >&2
  exit 1
fi

sudo mkdir -p "${REMOTE_BASE}/releases"
sudo rm -rf "${REMOTE_BASE}/current"
sudo ln -s "${REMOTE_RELEASE}" "${REMOTE_BASE}/current"

sudo chown -R ${USER_NAME}:www-data "${REMOTE_BASE}"
sudo find "${REMOTE_BASE}" -type d -exec chmod 755 {} \;
sudo find "${REMOTE_BASE}" -type f -exec chmod 644 {} \;

sudo nginx -t
sudo systemctl reload nginx

# Keep only latest N releases for easy rollback and disk control.
cd "${REMOTE_BASE}/releases"
ls -1dt * | tail -n +$((KEEP_RELEASES + 1)) | xargs -r sudo rm -rf --
EOF

log "Deployment completed"
log "Active release: ${REMOTE_RELEASE}"
log "Open: http://${HOST}"
