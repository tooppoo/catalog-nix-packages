# Repository instructions

- Do not embed Python source in GitHub Actions workflow YAML (including
  `python -c`, `python3 -c`, and heredocs). Put Python in versioned scripts.
- Keep workflow orchestration thin. Move substantive verification, build,
  and update logic into scripts that can also run locally.
- Keep `scripts/` organized by responsibility: shared, package-independent
  helpers belong in `scripts/common/`; package-specific scripts belong in
  `scripts/<package>/`. Do not place scripts directly under `scripts/`.
  Avoid moving package-specific policies into shared helpers.
- Preserve SHA-256 verification of release archives and Sigstore verification
  of the upstream checksum file; do not bypass a failing integrity check.
- Keep the standard `github:` flake interface working. This catalog uses
  SHA-1 Git objects for compatibility with Nix; archive integrity is
  independently verified with SHA-256.
