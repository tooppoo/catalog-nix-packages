#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "usage: test-published-flake.sh SMOKE_TEST_SCRIPT" >&2
  exit 1
fi

revision=$(git rev-parse HEAD)
bash "$1" "github:tooppoo/catalog-nix-packages/$revision"
