#!/usr/bin/env bash
# Copies the generated Kural Without Borders web edition into ./kural-without-borders/
# Usage: scripts/sync-kwb.sh [source-ref]     (default: origin/kural-without-borders)
# When the content moves to its own repo, change SRC_REPO/SRC_REF below (or pass the ref).
set -euo pipefail
cd "$(dirname "$0")/.."
SRC_REF="${1:-origin/kural-without-borders}"
SRC_PATH="thirukkural-project/web"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

git fetch -q origin kural-without-borders
git archive "$SRC_REF" "$SRC_PATH" | tar -x -C "$TMP"
[ -f "$TMP/$SRC_PATH/index.html" ] || { echo "No index.html in $SRC_REF:$SRC_PATH - aborting" >&2; exit 1; }

rsync -a --delete "$TMP/$SRC_PATH/" kural-without-borders/
# Give readers a way back to the main site (brand label -> link to home)
sed -i.bak 's|<span class="brand">The Thirukkural</span>|<a class="brand" href="/" style="color:inherit;text-decoration:none">\&larr; Kural Koodal</a>|' kural-without-borders/*.html
rm -f kural-without-borders/*.bak
echo "Synced $(ls kural-without-borders | wc -l | tr -d ' ') files from $SRC_REF"
