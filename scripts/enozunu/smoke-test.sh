#!/usr/bin/env bash
set -euo pipefail

flake_ref=${1:-.}
expected=$(python3 scripts/common/release-version.py packages/enozunu/release.json)
package=$(nix build "$flake_ref#enozunu" --no-link --print-out-paths --no-update-lock-file)
test "$("$package/bin/enozunu" --version)" = "enozunu $expected"
"$package/bin/enozunu" --help
