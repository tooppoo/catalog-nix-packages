#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 4 ]]; then
  echo "usage: fetch-verified-checksums.sh REPOSITORY TAG RELEASE_WORKFLOW OUTPUT_DIR" >&2
  exit 1
fi
repo=$1
tag=$2
workflow=$3
destination=$4

# Callers supply a trusted upstream repository and workflow path.
# Do not consume the downloaded checksum file unless this script succeeds.
gh release download "$tag" --repo "$repo" \
  --pattern checksums.txt --pattern checksums.txt.sigstore.json --dir "$destination"
cosign verify-blob \
  --bundle "$destination/checksums.txt.sigstore.json" \
  --certificate-identity "https://github.com/$repo/$workflow@refs/tags/$tag" \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  "$destination/checksums.txt"
