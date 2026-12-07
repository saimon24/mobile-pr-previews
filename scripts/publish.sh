#!/usr/bin/env bash
# Publishes the current code to a deployment: scripts/publish.sh pr-12 "PR 12"
set -euo pipefail
cd "$(dirname "$0")/.."
# Patch refuses the same code twice, but a new build needs its open PRs published again. A new number makes it new.
export EXPO_PUBLIC_PREVIEW_STAMP="$(date -u +%Y%m%d%H%M%S)"
npx expo prebuild --platform ios --no-install --clean
VERSION="$(npx expo config --json | node -p 'JSON.parse(require("fs").readFileSync(0)).version')"
if [[ "$1" != Production ]]; then
  # Patch checks native code per deployment, and a new one has nothing to compare with. So it gets the fingerprint of
  # the app on the phone: a PR that changes native code is refused.
  FINGERPRINT="$(scripts/patch.sh binary list --deployment Production --format json | V="$VERSION" node -p 'JSON.parse(require("fs").readFileSync(0)).binary_versions.find((b) => b.binary_version === process.env.V)?.fingerprint ?? ""')"
  [[ -n "$FINGERPRINT" ]] || { echo "No app build recorded for version $VERSION. Run scripts/after-new-build.sh first." >&2; exit 1; }
  scripts/patch.sh binary register --deployment "$1" --platform ios --target-binary-version "$VERSION" \
    --fingerprint "$FINGERPRINT" --force --yes --non-interactive >/dev/null
fi
scripts/patch.sh release-react --deployment "$1" --platform ios --target-binary-version "$VERSION" \
  --release-notes "$2" --yes --non-interactive
