#!/usr/bin/env python3
"""Validate enozunu's unsigned checksums against GitHub release asset digests."""

import json
from pathlib import Path
import re
import sys

SYSTEMS = {
    "aarch64-darwin": "Darwin_arm64",
    "aarch64-linux": "Linux_aarch64",
    "x86_64-darwin": "Darwin_x86_64",
    "x86_64-linux": "Linux_x86_64",
}


def generate(tag: str, checksums: str, release: dict) -> dict:
    if not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", tag):
        raise ValueError("expected a stable MAJOR.MINOR.PATCH tag")
    if release["tag_name"] != tag or release["draft"] or release["prerelease"]:
        raise ValueError("expected the requested published stable release")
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
        name = f"enozunu_{tag}_{suffix}.tar.gz"
        url = f"https://github.com/tooppoo/enozunu/releases/download/{tag}/{name}"
        matches = [a for a in release["assets"] if a["name"] == name]
        digest = entries.get(name)
        if not digest or len(matches) != 1:
            raise ValueError(f"missing or duplicate required asset: {name}")
        if matches[0]["browser_download_url"] != url or matches[0].get("digest") != f"sha256:{digest}":
            raise ValueError(f"asset URL or digest mismatch: {name}")
        assets[system] = {"url": url, "sha256": digest}
    return {"version": tag, "assets": assets}


if __name__ == "__main__":
    if len(sys.argv) != 4:
        sys.exit("usage: generate-release.py TAG CHECKSUM_FILE RELEASE_API_JSON")
    try:
        result = generate(
            sys.argv[1],
            Path(sys.argv[2]).read_text(encoding="utf-8"),
            json.loads(Path(sys.argv[3]).read_text(encoding="utf-8")),
        )
    except (OSError, ValueError, KeyError, TypeError) as exc:
        sys.exit(str(exc))
    print(json.dumps(result, indent=2))
