#!/usr/bin/env bash
set -euo pipefail

revision=$(git rev-parse HEAD)
bash scripts/smoke-git-kura.sh "github:tooppoo/catalog-nix-packages/$revision"
