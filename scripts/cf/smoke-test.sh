#!/usr/bin/env bash
set -euo pipefail

flake_ref=${1:-.}
package=$(nix build "$flake_ref#cf" --no-link --print-out-paths --no-update-lock-file)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp" XDG_CONFIG_HOME="$tmp/config" CF_SEND_TELEMETRY=false DO_NOT_TRACK=1
"$package/bin/cf" --version
"$package/bin/cf" --help
"$package/bin/cloudflare" --version
