#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: bin/check-placeholders.sh [path ...]

Scan configuration files and fail if placeholder strings such as CHANGE_ remain.
If no paths are provided, the default set of environment files in the repository root is checked.
USAGE
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEFAULT_FILES=(
  "$ROOT_DIR/.env"
  "$ROOT_DIR/.env_sql"
  "$ROOT_DIR/.env_push"
  "$ROOT_DIR/.env_push_sub"
  "$ROOT_DIR/.env_push_pub"
  "$ROOT_DIR/.env_redis"
  "$ROOT_DIR/.env_php"
  "$ROOT_DIR/.env_ssl"
)

FILES=()
if [[ $# -gt 0 ]]; then
  for path in "$@"; do
    if [[ -d "$path" ]]; then
      while IFS= read -r -d '' file; do
        FILES+=("$file")
      done < <(find "$path" -type f -print0)
    else
      FILES+=("$path")
    fi
  done
else
  FILES=("${DEFAULT_FILES[@]}")
fi

STATUS=0
for file in "${FILES[@]}"; do
  if [[ ! -f "$file" ]]; then
    continue
  fi
  if grep -n "CHANGE_" "$file" >/dev/null 2>&1; then
    echo "Placeholder found in $file:" >&2
    grep -n "CHANGE_" "$file" >&2 || true
    STATUS=1
  fi
done

if [[ $STATUS -ne 0 ]]; then
  echo "Placeholders were detected." >&2
else
  echo "No CHANGE_ placeholders found."
fi

exit $STATUS
