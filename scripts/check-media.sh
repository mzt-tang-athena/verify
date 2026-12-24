#!/usr/bin/env bash
# Fail when a tracked image, video or database file sits outside the fixture folders.
set -euo pipefail

root="${1:-.}"
status=0
checked=0

if ! git -C "$root" rev-parse --git-dir >/dev/null 2>&1; then
    printf 'media files: %s is not a git checkout\n' "$root" >&2
    exit 2
fi

list="$(mktemp)"
trap 'rm -f "$list"' EXIT
git -C "$root" ls-files -z > "$list"

while IFS= read -r -d '' path; do
    checked=$((checked + 1))
    case "$path" in
        fixtures/*|packages/verify/test/fixtures/*) continue ;;
    esac
    lower="$(printf '%s' "$path" | tr '[:upper:]' '[:lower:]')"
    case "$lower" in
        *.png|*.jpg|*.jpeg|*.gif|*.webp|*.mp4|*.webm|*.mov|*.db|*.sqlite|*.sqlite3)
            printf 'media file: %s: outside fixtures/ and packages/verify/test/fixtures/\n' "$path" >&2
            status=1
            ;;
    esac
done < "$list"

if [ "$status" -ne 0 ]; then
    exit 1
fi

printf 'media files: ok (%s tracked files)\n' "$checked"
