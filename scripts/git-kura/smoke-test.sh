#!/usr/bin/env bash
set -euo pipefail

flake_ref=${1:-.}
expected=$(python3 scripts/common/release-version.py packages/git-kura/release.json)
nix flake check "$flake_ref" --no-update-lock-file
package=$(nix build "$flake_ref#git-kura" --no-link --print-out-paths --no-update-lock-file)
export PATH="$package/bin:$PATH"
test "$(git-kura --version)" = "$expected"
test "$(git kura --version)" = "$expected"
git-kura --help

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
git init --object-format=sha1 -b main "$tmp/repo"
cd "$tmp/repo"
printf 'smoke test\n' > README.md
git add README.md
git -c user.name=CI -c user.email=ci@example.invalid commit -m initial
git kura open smoke
worktree=$(git kura get smoke)
test -d "$worktree"
(
  cd "$worktree"
  git kura seal claim README.md
  git kura seal test README.md
)
git kura close smoke
git kura tools install pre-commit codex-skill
