#!/usr/bin/env python3
"""Print the version from the committed git-kura release metadata."""

import json
from pathlib import Path

path = Path(__file__).resolve().parents[1] / "packages/git-kura/release.json"
print(json.loads(path.read_text(encoding="utf-8"))["version"])
