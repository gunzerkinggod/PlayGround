#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
[[ "$PORT" =~ ^[0-9]+$ ]] && (( PORT > 0 && PORT < 65536 )) || { echo "PORT must be between 1 and 65535." >&2; exit 1; }
[[ -f "$PROJECT_DIR/public/index.html" ]] || { echo "Missing public/index.html." >&2; exit 1; }

# This project has no package manifest or third-party build dependencies; the static build is a clean copy.
BUILD_DIR="$PROJECT_DIR/dist"
/usr/bin/time -p mkdir -p "$BUILD_DIR"
/usr/bin/time -p cp -a "$PROJECT_DIR/public/." "$BUILD_DIR/"
[[ -f "$BUILD_DIR/index.html" ]] || { echo "Static build did not produce dist/index.html." >&2; exit 1; }

# Keep deployment metadata in the worker directory, never in the app source tree.
METADATA_DIR="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"
/usr/bin/time -p mkdir -p "$METADATA_DIR"
PROJECT_DIR="$PROJECT_DIR" BUILD_DIR="$BUILD_DIR" /usr/bin/time -p node -e 'const fs=require("node:fs"); const path=require("node:path"); const project=path.resolve(process.env.PROJECT_DIR); const directory=path.resolve(process.env.BUILD_DIR); fs.writeFileSync(path.join(process.env.OPENCODE_WEB_DIR || "/home/runner/work/_temp/omgithub-web", "deployment-output.json"), JSON.stringify({project,directory}));'

export PORT
exec /usr/bin/time -p python3 -m http.server "$PORT" --bind 0.0.0.0 --directory "$BUILD_DIR"
