#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL.}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to the evidence output directory.}"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the worker runtime.}"
CAPTURE_RUNNER="$RUNTIME_DIR/scripts/default-capture.mjs"
[[ -f "$CAPTURE_RUNNER" ]] || { echo "Missing capture runner: $CAPTURE_RUNNER" >&2; exit 1; }
/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
# The runner opens CAPTURE_URL as-is, waits for rendered content, writes desktop/mobile PNGs,
# and closes the browser in its finally block. Strict mode makes page errors a rendering failure.
CAPTURE_STRICT=1 /usr/bin/time -p node "$CAPTURE_RUNNER"
[[ -s "$CAPTURE_DIR/final-desktop.png" && -s "$CAPTURE_DIR/final-mobile.png" ]] || { echo "Capture runner did not produce both required screenshots." >&2; exit 1; }
