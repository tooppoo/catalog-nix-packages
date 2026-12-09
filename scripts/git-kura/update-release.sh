#!/usr/bin/env bash
set -euo pipefail

version=${1:?usage: update-release.sh VERSION [OUTPUT]}
output=${2:-packages/git-kura/release.json}
tag=v${version#v}
if [[ ! "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Expected a stable release tag: vMAJOR.MINOR.PATCH" >&2
  exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
bash scripts/common/fetch-verified-checksums.sh \
  tooppoo/git-kura "$tag" .github/workflows/release.yml "$tmp"
python3 scripts/git-kura/generate-release.py "$tag" "$tmp/checksums.txt" > "$tmp/release.json"
cp "$tmp/release.json" "$output"
