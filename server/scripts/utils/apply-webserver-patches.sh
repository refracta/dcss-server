#!/usr/bin/env bash
# Site-local unified diffs use paths relative to the installed WebTiles directory.
set -eu
export LC_ALL=C
shopt -s nullglob
for file in "$1"/*.patch; do
    [[ -f "$file" ]] || continue
    if patch --batch --fuzz=0 --forward --dry-run -p0 -d "$2" < "$file" >/dev/null; then
        patch --batch --fuzz=0 --forward --no-backup-if-mismatch -p0 -d "$2" < "$file"
    elif patch --force --fuzz=0 --reverse --dry-run -p0 -d "$2" < "$file" >/dev/null; then
        echo "WebTiles patch already applied: ${file##*/}"
    else
        echo "WebTiles patch does not apply cleanly: $file" >&2
        exit 1
    fi
done
