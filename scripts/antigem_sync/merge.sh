#!/usr/bin/env bash
# Merges a version of AntiGem into this checkout as one commit, keeping the Aura-Code name, icon and changes.
#
# Usage: merge.sh <AntiGem commit> <version>            (the commit must be fetched already, with its history)
#        merge.sh --finish <AntiGem commit> <version>   after conflicts were resolved by hand
#
# .github/antigem-base holds the AntiGem commit that was merged last: the merge is made against it, and the result is a
# plain commit without AntiGem's history. GitHub refuses a workflow's push of history that edits .github/workflows.
# Exits with 1 and changes no branch when the two sides really conflict.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
FINISH=""
if [ "$1" = "--finish" ]; then FINISH=1; shift; fi
THEIRS=$(git rev-parse --verify "$1^{commit}")
VERSION=$2
BASE=$(cat .github/antigem-base)

finish() {
    # the texts AntiGem added in places Aura-Code never touched
    python3 "$1" tree
    echo "$THEIRS" > .github/antigem-base
    python3 "$1" check
    git add -u
    git commit -qm "Update to AntiGem v$VERSION" -m "AntiGem-Commit: $THEIRS"
    echo "Merged AntiGem v$VERSION"
}

if [ -n "$FINISH" ]; then
    if git grep -lE "^(<<<<<<< Aura-Code|>>>>>>> AntiGem)" -- . ":!scripts/antigem_sync"; then echo "These files still have conflicts"; exit 1; fi
    git add -u
    finish scripts/antigem_sync/rebrand.py
    exit 0
fi

if git merge-base --is-ancestor "$THEIRS" "$BASE"; then
    echo "AntiGem v$VERSION is already part of Aura-Code"
    exit 0
fi
[ -z "$(git status --porcelain --untracked-files=no)" ] || { echo "The checkout has uncommitted changes"; exit 1; }

# a copy: the merge may replace the script while git is calling it
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
cp scripts/antigem_sync/rebrand.py "$TMP/rebrand.py"
git config merge.rebrand.name "Aura-Code names on AntiGem's texts"
git config merge.rebrand.driver "python3 '$TMP/rebrand.py' merge %O %A %B %P"
ATTR=$(git rev-parse --git-path info/attributes)
mkdir -p "$(dirname "$ATTR")"
printf '%s\n' '*.kt merge=rebrand' '*.go merge=rebrand' '*.sh merge=rebrand' '*.kts merge=rebrand' 'en.json merge=rebrand' 'strings.xml merge=rebrand' 'AndroidManifest.xml merge=rebrand' > "$ATTR"

# The difference between the two AntiGem versions as one commit, applied here with a three-way merge. It also works when
# the new version comes from another branch (2.0.9 was the last one on "standalone", 3.0 is made on "main").
STEP=$(git -c user.name=AntiGem -c user.email=sync@localhost commit-tree "$THEIRS^{tree}" -p "$BASE" -m step)
git cherry-pick --no-commit "$STEP" > /dev/null 2>&1 || true
git update-index -q --refresh || true

# Aura-Code's own: its artwork and its workflows always win
OWN=(.github/workflows .github/antigem-base app/src/main/res/mipmap-anydpi-v26 app/src/main/res/mipmap-mdpi
    app/src/main/res/mipmap-hdpi app/src/main/res/mipmap-xhdpi app/src/main/res/mipmap-xxhdpi app/src/main/res/mipmap-xxxhdpi
    app/src/main/res/drawable/ic_launcher_foreground.xml app/src/main/res/drawable/ic_launcher_background.xml
    app/src/main/res/drawable/ic_notif_antigem.xml app/src/main/res/drawable/splash_prism_animated.xml
    app/src/main/res/drawable/splash_wordmark.xml app/src/main/res/drawable/splash_background.xml
    app/src/main/res/interpolator app/src/main/res/values/splash_colors.xml)
for p in "${OWN[@]}"; do
    git rm -rqf --cached --ignore-unmatch -- "$p"
    rm -rf -- "$p"
    if git cat-file -e "HEAD:$p" 2> /dev/null; then git checkout -q HEAD -- "$p"; fi
done

CONFLICTS=$(git diff --name-only --diff-filter=U)
if [ -n "$CONFLICTS" ]; then
    echo "AntiGem v$VERSION changes the same places as Aura-Code. To be merged by hand:"
    echo "$CONFLICTS"
    exit 1
fi

finish "$TMP/rebrand.py"
