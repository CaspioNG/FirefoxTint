#!/bin/bash
# Local only. Use the v1.2.0 build timezone for reproducible ZIP timestamps.
set -euo pipefail
cd "$(dirname "$0")/.."
export TZ=Asia/Bangkok
fail() { echo "$*" >&2; exit 1; }
case "${1:-}" in
  prepare) [[ $# == 2 && ${2:-} =~ [^[:space:]] ]] || fail 'Provide a brief changelog.' ;;
  check)   [[ $# == 1 ]] || fail 'check takes no arguments.' ;;
  *) fail "Usage: $0 prepare 'Short changelog' | check" ;;
esac

status=$(git status --porcelain)
[[ -z "$status" ]] || fail 'Prepare and check from a clean checkout.'
rev=$(git rev-parse HEAD)
out="dist/macos/$rev"
zip="$out/FirefoxTint.zip"
files=(chrome/userChrome.css chrome/userContent.css docs/setup.md user.js)
for file in "${files[@]}"; do
  [[ $(git ls-tree "$rev" -- "$file") == "100644 blob "* ]] || fail "Missing or unsafe file: $file"
done

if [[ $1 == prepare ]]; then
  mkdir -p dist/macos
  mkdir "$out" || fail "Cannot create $out. Use check for an existing build."
  git archive --format=zip --prefix=FirefoxTint/ -o "$zip" "$rev" -- "${files[@]}"
  printf '%s\n' "$2" > "$out/CHANGELOG.md"
  (cd "$out" && shasum -a 256 FirefoxTint.zip > SHA256SUMS)
fi

[[ -s "$out/CHANGELOG.md" && -s "$out/SHA256SUMS" ]] || fail "Missing release records in $out."
unzip -tq "$zip"
[[ $(unzip -z "$zip" | tail -1) == "$rev" ]] || fail 'ZIP commit mismatch.'
expected=$(printf 'FirefoxTint/%s\n' '' chrome/ docs/ "${files[@]}" | LC_ALL=C sort)
actual=$(unzip -Z1 "$zip" | LC_ALL=C sort)
[[ "$actual" == "$expected" ]] || fail 'Unexpected ZIP contents.'
for file in "${files[@]}"; do
  blob=$(unzip -p "$zip" "FirefoxTint/$file" | git hash-object --stdin)
  [[ "$blob" == "$(git rev-parse "$rev:$file")" ]] || fail "File mismatch: $file"
done
(cd "$out" && shasum -a 256 FirefoxTint.zip | cmp - SHA256SUMS)
printf 'Commit %s\nZIP %s/%s\n' "$rev" "$PWD" "$zip"
cat "$out/SHA256SUMS" "$out/CHANGELOG.md"
