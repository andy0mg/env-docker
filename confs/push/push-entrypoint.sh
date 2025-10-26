#!/bin/sh
set -e

if [ -n "${PUSH_SECURITY_KEY_FILE:-}" ] && [ -f "$PUSH_SECURITY_KEY_FILE" ]; then
  if ! secret_value=$(cat "$PUSH_SECURITY_KEY_FILE"); then
    echo "Failed to read PUSH_SECURITY_KEY from $PUSH_SECURITY_KEY_FILE" >&2
    exit 1
  fi
  export PUSH_SECURITY_KEY="$secret_value"
fi

if [ -z "${PUSH_SECURITY_KEY:-}" ]; then
  echo "PUSH_SECURITY_KEY or PUSH_SECURITY_KEY_FILE must be provided" >&2
  exit 1
fi

exec /usr/local/bin/docker-entrypoint.sh "$@"
