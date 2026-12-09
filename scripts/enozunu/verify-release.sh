#!/usr/bin/env bash
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
version=$(python3 scripts/common/release-version.py packages/enozunu/release.json)
bash scripts/enozunu/update-release.sh "$version" "$tmp/release.json"
diff -u packages/enozunu/release.json "$tmp/release.json"
