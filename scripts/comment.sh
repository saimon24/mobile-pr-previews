#!/usr/bin/env bash
# Writes the preview comment of a pull request, or updates it. The QR picture is kept on the branch preview-qr.
set -euo pipefail
MARK="<!-- pr-preview -->"
REPO="$GITHUB_REPOSITORY"

if [[ "$1" == ready ]]; then
  png="$(mktemp -d)/qr.png"
  npx -y qrcode@1.5.4 -o "$png" -w 360 "$2" >/dev/null
  if ! gh api "repos/$REPO/git/ref/heads/preview-qr" >/dev/null 2>&1; then
    gh api "repos/$REPO/git/refs" -f ref=refs/heads/preview-qr -f sha="$(gh api "repos/$REPO/git/ref/heads/main" -q .object.sha)" >/dev/null
  fi
  path="qr/pr-$PR.png"
  sha="$(gh api "repos/$REPO/contents/$path?ref=preview-qr" -q .sha 2>/dev/null || true)"
  [[ "$sha" =~ ^[0-9a-f]{40}$ ]] || sha=""
  commit="$(gh api -X PUT "repos/$REPO/contents/$path" -f branch=preview-qr -f message="QR for PR $PR [skip ci]" \
    -f content="$(base64 < "$png" | tr -d '\n')" ${sha:+-f sha="$sha"} -q .commit.sha)"
  body="$MARK
### Try this on your phone
Scan with the iPhone camera. It opens in the **PR Previews** app.

![QR code](https://github.com/$REPO/raw/$commit/$path)

Back to the normal app: tap **Leave preview**."
else
  body="$MARK
### No preview for this version
The last publish failed, so the QR code is gone until the next one works. If the log says the native fingerprint differs, this PR changes native code and needs a new app build. [See the log]($2)"
fi
id="$(gh api "repos/$REPO/issues/$PR/comments" --paginate -q ".[] | select(.body | startswith(\"$MARK\")) | .id" | head -1)"
if [[ -n "$id" ]]; then gh api -X PATCH "repos/$REPO/issues/comments/$id" -f body="$body" >/dev/null
else gh api "repos/$REPO/issues/$PR/comments" -f body="$body" >/dev/null; fi
