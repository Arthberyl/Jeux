#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(/usr/bin/time -p realpath "$(dirname "${BASH_SOURCE[0]}")")"
run_timed() {
  /usr/bin/time -p "$@"
}

: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to an output directory}"
case "$CAPTURE_URL" in
  http://*|https://*) ;;
  *) echo 'CAPTURE_URL must be an http:// or https:// URL.' >&2; exit 1 ;;
esac

capture_dir="$(run_timed realpath -m "$CAPTURE_DIR")"
case "$capture_dir/" in
  "$PROJECT_DIR/"*) echo 'CAPTURE_DIR must be outside the project source directory.' >&2; exit 1 ;;
esac

export CAPTURE_DIR="$capture_dir"
export CAPTURE_STRICT=1
export CAPTURE_START_SELECTOR="${CAPTURE_START_SELECTOR:-#begin}"
run_timed node "${RUNTIME_DIR:?}/scripts/default-capture.mjs"
