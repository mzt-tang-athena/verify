#!/usr/bin/env bash
# Exercise check-media.sh against throwaway git repos.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
checker="$here/check-media.sh"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

assertions=0

fail() {
    printf 'FAIL: %s\n' "$1" >&2
    exit 1
}

run_check() {
    set +e
    out="$("$BASH" "$checker" "$1" 2>"$tmp/stderr")"
    code=$?
    set -e
    err="$(cat "$tmp/stderr")"
}

repo() {
    local dir="$tmp/$1"
    mkdir -p "$dir"
    git init -q "$dir"
    printf '%s\n' "$dir"
}

plant() {
    local dir="$1" path="$2"
    mkdir -p "$dir/$(dirname "$path")"
    printf '\211PNG\r\n\032\n' > "$dir/$path"
}

track() {
    git -C "$1" add -A
}

pass_case() {
    local label="$1" dir="$2"
    run_check "$dir"
    [ "$code" -eq 0 ] || fail "$label: expected exit 0, got $code; stderr: $err"
    case "$out" in
        'media files: ok ('*' tracked files)') ;;
        *) fail "$label: unexpected stdout: $out" ;;
    esac
    assertions=$((assertions + 1))
}

fail_case() {
    local label="$1" dir="$2" want="$3"
    run_check "$dir"
    [ "$code" -eq 1 ] || fail "$label: expected exit 1, got $code; stderr: $err"
    case "$err" in
        *"media file: $want: "*) ;;
        *) fail "$label: stderr does not name $want: $err" ;;
    esac
    assertions=$((assertions + 1))
}

dir="$(repo plain)"
printf 'text\n' > "$dir/README.md"
printf 'text\n' > "$dir/png.txt"
printf 'text\n' > "$dir/shot.pngx"
track "$dir"
pass_case "no media" "$dir"

dir="$(repo root-png)"
plant "$dir" shot.png
track "$dir"
fail_case "PNG at the root" "$dir" "shot.png"

dir="$(repo nested-png)"
plant "$dir" docs/img/shot.png
track "$dir"
fail_case "PNG in a docs folder" "$dir" "docs/img/shot.png"

dir="$(repo upper-ext)"
plant "$dir" docs/SHOT.PNG
track "$dir"
fail_case "upper-case extension" "$dir" "docs/SHOT.PNG"

dir="$(repo spaced)"
plant "$dir" "docs/my shot.png"
track "$dir"
fail_case "path with a space" "$dir" "docs/my shot.png"

for ext in png jpg jpeg gif webp mp4 webm mov db sqlite sqlite3; do
    dir="$(repo "ext-$ext")"
    plant "$dir" "app/data.$ext"
    track "$dir"
    fail_case "$ext outside the fixture folders" "$dir" "app/data.$ext"

    dir="$(repo "ok-root-$ext")"
    plant "$dir" "fixtures/data.$ext"
    track "$dir"
    pass_case "$ext under fixtures/" "$dir"

    dir="$(repo "ok-pkg-$ext")"
    plant "$dir" "packages/verify/test/fixtures/deep/data.$ext"
    track "$dir"
    pass_case "$ext under the package fixtures" "$dir"
done

dir="$(repo nested-fixtures)"
plant "$dir" docs/fixtures/shot.png
track "$dir"
fail_case "fixtures folder that is not at the root" "$dir" "docs/fixtures/shot.png"

dir="$(repo sibling-folder)"
plant "$dir" packages/verify/test/other/clip.mov
track "$dir"
fail_case "package test folder that is not fixtures" "$dir" "packages/verify/test/other/clip.mov"

dir="$(repo lookalike-folder)"
plant "$dir" fixtures-extra/shot.png
track "$dir"
fail_case "folder that only starts with fixtures" "$dir" "fixtures-extra/shot.png"

dir="$(repo untracked)"
printf 'text\n' > "$dir/README.md"
track "$dir"
plant "$dir" shot.png
pass_case "untracked PNG is not in the repo" "$dir"

dir="$(repo mixed)"
plant "$dir" fixtures/good.png
plant "$dir" bad.png
track "$dir"
fail_case "one bad file next to a good one" "$dir" "bad.png"
case "$err" in
    *good.png*) fail "mixed: stderr names the allowed file: $err" ;;
esac

mkdir -p "$tmp/not-git"
run_check "$tmp/not-git"
[ "$code" -eq 2 ] || fail "not a checkout: expected exit 2, got $code; stderr: $err"
assertions=$((assertions + 1))

printf 'check-media: %s assertions passed\n' "$assertions"
