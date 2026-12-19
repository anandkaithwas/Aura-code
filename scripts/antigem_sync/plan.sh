#!/usr/bin/env bash
# Looks for an AntiGem version that Aura-Code has not published yet and fetches it as refs/antigem/version.
# AntiGem's version.json is read where its app reads it. Stable and beta versions count, alphas don't.
# Writes needed=true|false, version, channel and commit to $GITHUB_OUTPUT.
# Needs GITHUB_REPOSITORY and GH_TOKEN (only to read this repository's releases).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
ANTIGEM=https://github.com/antigem/antigem.git
OUT=${GITHUB_OUTPUT:-/dev/stdout}
nothing() { echo "$1" | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"; echo "needed=false" >> "$OUT"; exit 0; }

# depth 1: only to read the file
git fetch -q --no-tags --depth=1 "$ANTIGEM" +refs/heads/main:refs/antigem/main
read -r VERSION CODE CHANNEL < <(git show refs/antigem/main:version.json | python3 -c '
import json, re, sys
data = json.load(sys.stdin)
found = [(b["version_code"], b["version_name"], c) for c, b in (("stable", data), ("beta", data.get("beta")))
         if isinstance(b, dict) and type(b.get("version_code")) is int]
code, name, channel = max(found)
# the name goes into commands and file names
if not re.fullmatch(r"\d+\.\d+\.\d+(-beta\.\d+)?", name):
    sys.exit("Unexpected version name in version.json: %r" % name)
print(name, code, channel)')
OURS=$(python3 scripts/release_version.py code)
[ "$CODE" -ge "$OURS" ] || nothing "Aura-Code ($OURS) is newer than AntiGem v$VERSION ($CODE)"

ASSET="Aura-Code-v$VERSION-debug.apk"
if gh api "repos/$GITHUB_REPOSITORY/releases?per_page=100" --jq '.[] | select(.draft | not) | .assets[].name' | grep -qxF "$ASSET"; then
    nothing "Aura-Code v$VERSION is already published"
fi
# the tag is made by AntiGem's release: without it the version is announced but not out
git ls-remote --exit-code "$ANTIGEM" "refs/tags/v$VERSION" > /dev/null || nothing "AntiGem v$VERSION is announced but not released yet"
git fetch -q --no-tags "$ANTIGEM" "+refs/tags/v$VERSION:refs/antigem/version"
{
    echo "needed=true"
    echo "version=$VERSION"
    echo "channel=$CHANNEL"
    echo "commit=$(git rev-parse 'refs/antigem/version^{commit}')"
} >> "$OUT"
echo "Preparing Aura-Code v$VERSION" | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
