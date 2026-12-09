#!/usr/bin/env python3
"""Print the version from a package's release metadata."""

import json
from pathlib import Path
import sys


def main() -> None:
    if len(sys.argv) != 2:
        sys.exit("usage: release-version.py RELEASE_JSON")
    version = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))["version"]
    if not isinstance(version, str) or not version:
        sys.exit("invalid release version")
    print(version)


if __name__ == "__main__":
    main()
