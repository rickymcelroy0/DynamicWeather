#!/usr/bin/env bash
set -euo pipefail

# Downloads the latest DynamicWeather GitHub Release asset without installing it.
# Usage:
#   ./tools/download_latest_release.sh OWNER REPO [output-folder]
# Example:
#   ./tools/download_latest_release.sh rickymcelroy0 DynamicWeather ~/Downloads

OWNER="${1:?Usage: $0 OWNER REPO [output-folder]}"
REPO="${2:?Usage: $0 OWNER REPO [output-folder]}"
OUT_DIR="${3:-$PWD}"
mkdir -p "$OUT_DIR"

if command -v gh >/dev/null 2>&1; then
  gh release download --repo "$OWNER/$REPO" --pattern 'DynamicWeather-*.zip' --dir "$OUT_DIR"
else
  API="https://api.github.com/repos/${OWNER}/${REPO}/releases/latest"
  URL="$(python3 - <<PY
import json, urllib.request
api = '$API'
with urllib.request.urlopen(api) as r:
    data = json.load(r)
for asset in data.get('assets', []):
    name = asset.get('name', '')
    if name.startswith('DynamicWeather-') and name.endswith('.zip'):
        print(asset['browser_download_url'])
        break
PY
)"
  test -n "$URL" || { echo "ERROR: No DynamicWeather ZIP asset found on latest release."; exit 1; }
  curl -L "$URL" -o "$OUT_DIR/${URL##*/}"
fi

echo "Downloaded latest DynamicWeather release to: $OUT_DIR"
