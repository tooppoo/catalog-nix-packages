#!/usr/bin/env bash
set -euo pipefail

version=${1:?usage: update-release.sh VERSION [OUTPUT]}
output=${2:-packages/enozunu/release.json}
tag=${version#v}
if [[ ! "$tag" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Expected a stable MAJOR.MINOR.PATCH tag" >&2
  exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
# Upstream publishes checksums but no detached Sigstore signature.
# Require agreement with GitHub's official release asset digests.
gh api "repos/tooppoo/enozunu/releases/tags/$tag" > "$tmp/release-api.json"
gh release download "$tag" --repo tooppoo/enozunu --pattern checksums.txt --dir "$tmp"
python3 scripts/enozunu/generate-release.py "$tag" "$tmp/checksums.txt" "$tmp/release-api.json" > "$tmp/release.json"
cp "$tmp/release.json" "$output"
