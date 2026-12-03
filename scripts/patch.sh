#!/usr/bin/env bash
# Runs the Patch CLI against the server and app in previews.json.
set -euo pipefail
cd "$(dirname "$0")/.."
conf() { node -p "require('./previews.json').$1"; }
# Without this the CLI stops when you are in more than one team.
export CODEMAGIC_PATCH_TEAM="$(conf team)"
npx -y @codemagic/patch-cli@0.12.0 "$@" --app "$(conf app)" --server-url "$(conf server)"
