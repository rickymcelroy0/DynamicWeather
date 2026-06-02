#!/usr/bin/env bash
set -euo pipefail

# Creates or updates a GitHub Release and uploads the DynamicWeather ZIP/TAR assets.
# Requires: git, gh, zip, rsync, tar
# First time only:
#   gh auth login
#
# Usage:
#   GITHUB_OWNER="your-github-name" GITHUB_REPO="DynamicWeather" ./tools/publish_github_release.sh "2.6 beta" 260

VERSION="${1:-2.6 beta}"
BUILD="${2:-260}"
CHANNEL="${CHANNEL:-beta}"
OWNER="${GITHUB_OWNER:?Set GITHUB_OWNER, for example: export GITHUB_OWNER=rickyusername}"
REPO="${GITHUB_REPO:?Set GITHUB_REPO, for example: export GITHUB_REPO=DynamicWeather}"
BRANCH="${GITHUB_BRANCH:-main}"
TAG="v$(echo "$VERSION" | tr '[:upper:] ' '[:lower:]-' | tr -cd 'a-z0-9._-')"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SAFE_VERSION="$(echo "$VERSION" | tr '[:upper:] ' '[:lower:]-' | tr -cd 'a-z0-9._-')"
ZIP_NAME="DynamicWeather-${SAFE_VERSION}.zip"
TAR_NAME="DynamicWeather-${SAFE_VERSION}.tar.gz"
RELEASE_URL="https://github.com/${OWNER}/${REPO}/releases/download/${TAG}/${ZIP_NAME}"
RAW_VERSION_URL="https://raw.githubusercontent.com/${OWNER}/${REPO}/${BRANCH}/version.json"
DATE="$(date +%F)"

command -v gh >/dev/null || { echo "ERROR: GitHub CLI 'gh' is required."; exit 1; }
command -v git >/dev/null || { echo "ERROR: git is required."; exit 1; }

cd "$ROOT"

python3 - <<PY
import json
from pathlib import Path
p = Path('version.json')
data = json.loads(p.read_text()) if p.exists() else {}
data.update({
    'app': 'DynamicWeather',
    'latest_version': '$VERSION',
    'latest_build': int('$BUILD'),
    'channel': '$CHANNEL',
    'release_date': '$DATE',
    'download_url': '$RELEASE_URL',
    'download_file': '$ZIP_NAME',
    'message': 'DynamicWeather $VERSION is available.',
})
data.setdefault('release_notes', [
    'Updated DynamicWeather release package',
    'Published through GitHub Releases',
])
p.write_text(json.dumps(data, indent=2) + '\n')
PY

python3 - <<PY
from pathlib import Path
p = Path('updatemanager.cpp')
s = p.read_text()
old = 'https://raw.githubusercontent.com/rickymcelroy0/-Home-Financial/main/version.json'
new = '$RAW_VERSION_URL'
if old in s:
    s = s.replace(old, new)
else:
    import re
    s = re.sub(r'https://raw\.githubusercontent\.com/[^"\\]+/version\.json', new, s)
p.write_text(s)
PY

./tools/package_release.sh "$VERSION" "$BUILD"

git add version.json updatemanager.cpp tools/package_release.sh tools/publish_github_release.sh tools/download_latest_release.sh .github/workflows/release.yml README_GITHUB_RELEASES.md 2>/dev/null || true
git commit -m "Prepare DynamicWeather $VERSION release" || true
git push origin "$BRANCH"

if gh release view "$TAG" --repo "$OWNER/$REPO" >/dev/null 2>&1; then
  gh release upload "$TAG" "dist/$ZIP_NAME" "dist/$TAR_NAME" --repo "$OWNER/$REPO" --clobber
else
  gh release create "$TAG" "dist/$ZIP_NAME" "dist/$TAR_NAME" \
    --repo "$OWNER/$REPO" \
    --title "DynamicWeather $VERSION" \
    --notes-file README_BETA_2_6.txt
fi

echo "Release published: https://github.com/${OWNER}/${REPO}/releases/tag/${TAG}"
echo "Update feed:       ${RAW_VERSION_URL}"
echo "Download URL:      ${RELEASE_URL}"
