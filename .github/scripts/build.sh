#!/usr/bin/env bash
# build.sh <staging|prod>   Run from the repo root. Makes build/ and site.zip.
# shortcut: only checks names, symlinks and sizes. It does not scan file contents. Reviewers still read the diff.
set -euo pipefail
TARGET="${1:?usage: build.sh staging|prod}"
case "$TARGET" in staging|prod) ;; *) echo "bad target: $TARGET"; exit 2 ;; esac
SHA="${GITHUB_SHA:-$(git rev-parse HEAD)}"
MAX_FILE=5242880    # 5 MB per file
MAX_ZIP=26214400    # 25 MB for the whole zip

test -s index.html || { echo "FAIL: index.html is missing or empty"; exit 1; }

# 1. No symlinks anywhere we publish (a link could pull in a file from outside the folder)
LINKS=$(find index.html assets participants -type l)
if [ -n "$LINKS" ]; then echo "FAIL: symlinks are not allowed:"; echo "$LINKS"; exit 1; fi

# 2. No big files
BIG=$(find index.html assets participants -type f -size +"$MAX_FILE"c)
if [ -n "$BIG" ]; then echo "FAIL: file bigger than 5 MB:"; echo "$BIG"; exit 1; fi

# 3. Participant folders: safe names, each has index.html. Names go into JSON, so the pattern is strict.
NAMES=""
for d in participants/*/; do
  [ -d "$d" ] || continue
  n=$(basename "$d")
  [ "$n" = "_template" ] && continue
  if ! [[ "$n" =~ ^[A-Za-z0-9][A-Za-z0-9-]{0,38}$ ]]; then echo "FAIL: bad folder name: $n"; exit 1; fi
  if [ ! -s "$d/index.html" ]; then echo "FAIL: participants/$n has no index.html"; exit 1; fi
  NAMES="$NAMES\"$n\","
done
NAMES="${NAMES%,}"

# 4. Build folder: the files we publish + generated files
rm -rf build site.zip
mkdir build
cp -R index.html assets participants build/
rm -rf build/participants/_template
echo "$SHA" > build/release.txt
printf '{"environment":"%s","sha":"%s","participants":[%s]}\n' "$TARGET" "$SHA" "$NAMES" > build/site-info.json

# 5. Zip. -y stores links as links (there are none), -X drops extra file attributes.
(cd build && zip -qryX ../site.zip .)
SIZE=$(wc -c < site.zip | tr -d ' ')
if [ "$SIZE" -gt "$MAX_ZIP" ]; then echo "FAIL: site.zip is $SIZE bytes (limit $MAX_ZIP)"; exit 1; fi
echo "OK: site.zip $SIZE bytes, target $TARGET, folders: ${NAMES:-none}"
unzip -l site.zip | tail -n 3
