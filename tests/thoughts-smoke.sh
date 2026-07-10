#!/bin/sh

set -eu

project_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
output_dir=$(mktemp -d)
trap 'rm -rf "$output_dir"' EXIT

hugo --source "$project_root" --buildDrafts --destination "$output_dir"

homepage="$output_dir/index.html"
archive="$output_dir/thoughts/index.html"
feed="$output_dir/thoughts/index.xml"
thought=""

for candidate in "$output_dir"/thoughts/*/index.html; do
  if test -f "$candidate"; then
    thought="$candidate"
    break
  fi
done

test -f "$archive"
test -f "$feed"
test -n "$thought"

grep -F 'class="thoughts-panel"' "$homepage" >/dev/null
grep -F 'class="thought__title manual-number"><a href="/thoughts/' "$homepage" >/dev/null
grep -F 'class="thoughts-feed"' "$archive" >/dev/null
grep -F '"@type": "Article"' "$thought" >/dev/null
