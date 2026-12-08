#!/usr/bin/env bash
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
version=$(python3 scripts/git-kura-version.py)
bash scripts/update-git-kura.sh "$version" "$tmp/release.json"
diff -u packages/git-kura/release.json "$tmp/release.json"
