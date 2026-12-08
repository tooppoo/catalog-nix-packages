#!/usr/bin/env python3
"""Generate the Nix release metadata from a verified upstream checksum file."""

import json
from pathlib import Path
import re
import sys

SYSTEMS = {
    "aarch64-darwin": "Darwin_arm64",
    "aarch64-linux": "Linux_arm64",
    "x86_64-darwin": "Darwin_x86_64",
    "x86_64-linux": "Linux_x86_64",
}


def generate(tag: str, checksums: str) -> dict:
    if not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+", tag):
        raise ValueError("expected a stable release tag: vMAJOR.MINOR.PATCH")
    entries = {}
    for line in checksums.splitlines():
        parts = line.split()
        if len(parts) != 2 or not re.fullmatch(r"[0-9a-fA-F]{64}", parts[0]):
            raise ValueError("invalid checksum entry")
        digest, name = parts
        if name in entries:
            raise ValueError(f"duplicate checksum entry: {name}")
        entries[name] = digest.lower()
    assets = {}
    for system, suffix in SYSTEMS.items():
        name = f"git-kura_{tag}_{suffix}.tar.gz"
        if name not in entries:
            raise ValueError(f"missing required release asset: {name}")
        assets[system] = {
            "url": f"https://github.com/tooppoo/git-kura/releases/download/{tag}/{name}",
            "sha256": entries[name],
        }
    return {"version": tag[1:], "assets": assets}


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("usage: git-kura-release.py TAG VERIFIED_CHECKSUM_FILE")
    try:
        result = generate(sys.argv[1], Path(sys.argv[2]).read_text(encoding="utf-8"))
    except (OSError, ValueError) as exc:
        sys.exit(str(exc))
    print(json.dumps(result, indent=2))
