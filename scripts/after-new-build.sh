#!/usr/bin/env bash
# Run once after every new app version. "Leave preview" needs a Production release that was on and is now off:
# only then does the server send phones back to the built-in version.
set -euo pipefail
cd "$(dirname "$0")/.."
scripts/publish.sh Production "Base"
LABEL="$(scripts/patch.sh release list --deployment Production --format json | node -p 'JSON.parse(require("fs").readFileSync(0)).releases[0].release.release_label')"
scripts/patch.sh release disable --deployment Production --label "$LABEL" --yes
