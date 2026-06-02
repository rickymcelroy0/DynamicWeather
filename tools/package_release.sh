#!/usr/bin/env bash
set -euo pipefail

# Packages DynamicWeather source for GitHub Releases without installing it.
# Usage:
#   ./tools/package_release.sh [version] [build]
# Example:
#   ./tools/package_release.sh "2.6 beta" 260

APP_NAME="DynamicWeather"
VERSION="${1:-2.6 beta}"
BUILD="${2:-260}"
SAFE_VERSION="$(echo "$VERSION" | tr '[:upper:] ' '[:lower:]-' | tr -cd 'a-z0-9._-')"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="$ROOT/dist"
STAGE="$OUT_DIR/${APP_NAME}-${SAFE_VERSION}"
ZIP="$OUT_DIR/${APP_NAME}-${SAFE_VERSION}.zip"
TAR="$OUT_DIR/${APP_NAME}-${SAFE_VERSION}.tar.gz"

mkdir -p "$OUT_DIR"
rm -rf "$STAGE" "$ZIP" "$TAR"
mkdir -p "$STAGE"

rsync -a "$ROOT"/ "$STAGE"/ \
  --exclude '.git' \
  --exclude '.github' \
  --exclude 'build' \
  --exclude 'dist' \
  --exclude '*.zip' \
  --exclude '*.tar.gz'

chmod +x "$STAGE/install.sh" 2>/dev/null || true
chmod +x "$STAGE/tools/"*.sh 2>/dev/null || true

(
  cd "$OUT_DIR"
  zip -qr "$(basename "$ZIP")" "$(basename "$STAGE")"
  tar -czf "$(basename "$TAR")" "$(basename "$STAGE")"
)

echo "Created: $ZIP"
echo "Created: $TAR"
