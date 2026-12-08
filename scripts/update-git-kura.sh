#!/usr/bin/env bash
set -euo pipefail

version=${1:?usage: update-git-kura.sh VERSION [OUTPUT]}
output=${2:-packages/git-kura/release.json}
tag=v${version#v}
if [[ ! "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Expected a stable release tag: vMAJOR.MINOR.PATCH" >&2
  exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
gh release download "$tag" --repo tooppoo/git-kura \
  --pattern checksums.txt --pattern checksums.txt.sigstore.json --dir "$tmp"
cosign verify-blob \
  --bundle "$tmp/checksums.txt.sigstore.json" \
  --certificate-identity "https://github.com/tooppoo/git-kura/.github/workflows/release.yml@refs/tags/$tag" \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  "$tmp/checksums.txt"
python3 scripts/git-kura-release.py "$tag" "$tmp/checksums.txt" > "$tmp/release.json"
cp "$tmp/release.json" "$output"
