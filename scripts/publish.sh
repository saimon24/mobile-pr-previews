#!/usr/bin/env bash
# Publishes the current code to a deployment: scripts/publish.sh pr-12 "PR 12"
set -euo pipefail
cd "$(dirname "$0")/.."
# Patch refuses the same code twice, but a new build needs its open PRs published again. A new number makes it new.
export EXPO_PUBLIC_PREVIEW_STAMP="$(date -u +%Y%m%d%H%M%S)"
npx expo prebuild --platform ios --no-install --clean
VERSION="$(npx expo config --json | node -p 'JSON.parse(require("fs").readFileSync(0)).version')"
scripts/patch.sh release-react --deployment "$1" --platform ios --target-binary-version "$VERSION" \
  --release-notes "$2" --yes --non-interactive
