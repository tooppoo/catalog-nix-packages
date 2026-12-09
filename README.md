# catalog-nix-packages

Nix packages for Philomagi's tools.

## Packages

| Package | Upstream | Distribution |
| --- | --- | --- |
| git-kura | [tooppoo/git-kura](https://github.com/tooppoo/git-kura) | Official release binary; signed checksums |
| enozunu | [tooppoo/enozunu](https://github.com/tooppoo/enozunu) | Official release binary; unsigned checksums |
| cf | [cloudflare/cf](https://github.com/cloudflare/cf) | Re-export of Nixpkgs' Cloudflare CLI |

git-kura and enozunu support x86_64-linux, aarch64-linux, x86_64-darwin,
and aarch64-darwin. cf supports the same systems except Intel macOS (upstream
Nixpkgs package platform restriction). cf tracks the pinned Nixpkgs input;
the current 26.11 pin provides 1.0.0-beta.32, not the upstream stable 1.0.0.
No custom cf build or override is maintained.

The catalog uses Nixpkgs 26.11 for Linux and Apple Silicon. Intel macOS
(`x86_64-darwin`) is a temporary compatibility target using the separate
`nixpkgs-intel-darwin` input (26.05), because Nixpkgs 26.11 removed support.
26.05 receives security updates only until the end of 2026; Intel macOS
support must be reassessed before that date. The older input is not used to
build the other three systems.

## Usage

Enable the Nix command and flakes experimental features if needed.

```sh
nix run github:tooppoo/catalog-nix-packages#git-kura -- --help
nix profile install github:tooppoo/catalog-nix-packages#git-kura
git kura --version
nix run github:tooppoo/catalog-nix-packages#enozunu -- --version
nix run github:tooppoo/catalog-nix-packages#cf -- --version
```

For an existing NixOS or Home Manager flake, add an input:

```nix
inputs.catalog-nix = {
  url = "github:tooppoo/catalog-nix-packages";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

Use the package directly in a module where `inputs` is available:

```nix
home.packages = [
  inputs.catalog-nix.packages.${pkgs.stdenv.hostPlatform.system}.git-kura
  inputs.catalog-nix.packages.${pkgs.stdenv.hostPlatform.system}.enozunu
];
```

Alternatively, apply `inputs.catalog-nix.overlays.default` to your nixpkgs
instance and install `pkgs.git-kura` and `pkgs.enozunu`. Use `pkgs.cf` from
Nixpkgs directly where supported; the catalog also exposes it through its
`packages` output. The overlay does not override `cf`. The overlay uses the consumer's Nixpkgs;
on Intel macOS, use a compatible 26.05 Nixpkgs or the catalog's direct
package output. Use `environment.systemPackages`
instead of `home.packages` for system-wide NixOS installation.

The binary is installed immutably. Repository-local state and tools installed
by `git kura tools install` remain writable and managed by git-kura; the latter
still contacts GitHub at runtime.

## Script layout

- `scripts/common/`: shared catalog helpers (signed-checksum retrieval and
  verification, release version reading, and published-flake test dispatch).
- `scripts/git-kura/`: git-kura-specific release metadata generation, updates,
  integrity checks, and runtime smoke tests.
- `scripts/enozunu/`: enozunu-specific release generation, updates, checksum
  consistency checks, and smoke tests.
- `scripts/cf/`: Cloudflare CLI smoke test.

Run the scripts from the repository root. Add package-specific scripts under
`scripts/<package>/`, not directly under `scripts/`. Share only logic that is
independent of a particular package.

## Maintainer workflow

For enozunu, use **Update enozunu** with the release version. Its upstream
release publishes unsigned checksums, so the updater requires agreement with
GitHub API asset digests. This checks consistency but is not a cryptographic
publisher signature. Nix still verifies every downloaded archive against its
pinned SHA-256. git-kura's Sigstore verification remains mandatory.

For cf, update the Nixpkgs input (or the consumer's followed Nixpkgs input) when
an acceptable upstream package revision becomes available. No separate cf
release-update workflow is needed.

### git-kura

1. Publish the upstream git-kura release.
2. Dispatch the **Update git-kura** workflow on main with the release version.
3. Review the generated PR; confirm the version, signed checksum verification,
   and successful Nix CI on all four native platforms before merging.
   GitHub may suppress or require approval for CI triggered by its default
   workflow token; if needed dispatch **Nix CI** on the update branch manually.
   The repository must allow Actions to create pull requests.
4. Consumers update their flake input or Nix profile when ready.

The updater checks the Sigstore signature of the checksum file against the exact
upstream release workflow and tag before regenerating release.json. Nix verifies
each archive against its pinned SHA-256. The package definition does not change
for routine release updates. CI independently compares committed metadata with
the verified checksum file and tests both local flake evaluation and native
build/runtime behavior through the published GitHub flake reference.

To regenerate locally (requires gh, cosign, Python 3 and GitHub access):

```sh
bash scripts/git-kura/update-release.sh v0.2.0
git diff -- packages/git-kura/release.json
```

Run the local smoke test using `bash scripts/git-kura/smoke-test.sh`.

`flake.lock` pins the catalog's own nixpkgs; update it separately using
`nix flake update nixpkgs`. Update the Intel macOS compatibility input separately
with `nix flake update nixpkgs-intel-darwin`. Consumers can override inputs via
follows; the Intel input must remain on a revision that supports Intel macOS.
