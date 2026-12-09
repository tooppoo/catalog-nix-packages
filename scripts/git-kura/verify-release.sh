#!/usr/bin/env bash
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
version=$(python3 scripts/common/release-version.py packages/git-kura/release.json)
bash scripts/git-kura/update-release.sh "$version" "$tmp/release.json"
diff -u packages/git-kura/release.json "$tmp/release.json"
