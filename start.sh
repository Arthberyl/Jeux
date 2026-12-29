#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(/usr/bin/time -p realpath "$(dirname "${BASH_SOURCE[0]}")")"
cd "$PROJECT_DIR"

run_timed() {
  /usr/bin/time -p "$@"
}

package_json="$PROJECT_DIR/package.json"
if [[ -f "$package_json" ]]; then
  has_installable_deps="$(run_timed node -e "const p=require(process.argv[1]); console.log(Object.keys({...p.dependencies,...p.devDependencies,...p.optionalDependencies}).length > 0 || require('node:fs').existsSync(process.argv[2]) ? 'yes' : 'no')" "$package_json" "$PROJECT_DIR/package-lock.json")"
  if [[ "$has_installable_deps" == yes ]]; then
    run_timed npm install --no-audit --no-fund
  fi

  has_build="$(run_timed node -e "const p=require(process.argv[1]); console.log(p.scripts?.build ? 'yes' : 'no')" "$package_json")"
  if [[ "$has_build" == yes ]]; then
    run_timed npm run build
  fi
else
  has_build=no
fi

STATIC_DIR="$PROJECT_DIR"
if [[ "$has_build" == yes && -f "$PROJECT_DIR/dist/index.html" ]]; then
  STATIC_DIR="$PROJECT_DIR/dist"
fi
[[ -f "$STATIC_DIR/index.html" ]] || { echo "No static index.html found in $STATIC_DIR" >&2; exit 1; }

metadata_dir="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"
run_timed mkdir -p "$metadata_dir"
run_timed node -e 'const fs=require("node:fs"); const [project,directory,file]=process.argv.slice(1); fs.writeFileSync(file, JSON.stringify({project,directory}, null, 2)+"\n")' "$PROJECT_DIR" "$STATIC_DIR" "$metadata_dir/deployment-output.json"

export PROJECT_STATIC_DIR="$STATIC_DIR"
export PORT="${PORT:-3000}"
run_timed node "$PROJECT_DIR/server.mjs"
