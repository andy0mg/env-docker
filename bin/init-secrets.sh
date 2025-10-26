#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: bin/init-secrets.sh [--force]

Generate secret files required by docker compose before the first start.
The script creates (or keeps) the following files under ./secrets/:
  - mysql_root_password.secret
  - postgres_password.secret
  - push_security_key.secret

Options:
  -f, --force   Regenerate secrets even if the files already exist.
  -h, --help    Show this help message.
USAGE
}

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SECRETS_DIR="$ROOT_DIR/secrets"
FORCE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    -f|--force)
      FORCE=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

mkdir -p "$SECRETS_DIR"

require_python() {
  if ! command -v python3 >/dev/null 2>&1; then
    echo "python3 is required to generate secrets" >&2
    exit 1
  fi
}

require_python

generate_secret() {
  local length="$1"
  local alphabet="$2"
  python3 - "$length" "$alphabet" <<'PY'
import secrets
import sys

length = int(sys.argv[1])
alphabet = sys.argv[2]
secret = ''.join(secrets.choice(alphabet) for _ in range(length))
print(secret, end='')
PY
}

create_secret_file() {
  local file_name="$1"
  local length="$2"
  local alphabet="$3"
  local file_path="$SECRETS_DIR/$file_name"

  if [[ -f "$file_path" && $FORCE -eq 0 ]]; then
    echo "[skip] $file_name already exists"
    return
  fi

  local secret_value
  secret_value="$(generate_secret "$length" "$alphabet")"
  printf '%s\n' "$secret_value" >"$file_path"
  chmod 600 "$file_path"
  echo "[ok]   Generated $file_name"
}

create_secret_file "mysql_root_password.secret" 16 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789?!@-_+%(){}[]='
create_secret_file "postgres_password.secret" 16 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789?!@-_+%(){}[]='
create_secret_file "push_security_key.secret" 128 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'

echo "Secrets are ready in $SECRETS_DIR"
