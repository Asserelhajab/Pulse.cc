#!/usr/bin/env python3
"""Compile PHO and execute its behavioral tests with the official Luau CLI."""
from __future__ import annotations
import argparse
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--luau", default="luau")
    parser.add_argument("--compiler", default="luau-compile")
    args = parser.parse_args()
    for binary in (args.luau, args.compiler):
        if not shutil.which(binary):
            parser.error(f"Cannot find {binary}. Install Luau or provide its full path.")
    sources = sorted((ROOT / "src").glob("*.luau")) + sorted((ROOT / "examples").glob("*.luau"))
    for path in sources:
        subprocess.run([args.compiler, str(path)], stdout=subprocess.DEVNULL, check=True)
    print(f"Compiled {len(sources)} source/example files.", flush=True)
    pieces = [(ROOT / "tests/roblox-mock.luau").read_text(encoding="utf-8")]
    pieces.append('local moduleNodes = { Name = "PHO" }\nlocal loaders, cache = {}, {}\nlocal require\n')
    pieces.append('require = function(node)\n if cache[node] then return cache[node] end\n assert(loaders[node], "Unknown module")\n local value = loaders[node]()\n cache[node] = value\n return value\nend\n')
    for path in sorted((ROOT / "src").glob("*.luau")):
        if path.stem != "init":
            pieces.append(f'moduleNodes["{path.stem}"] = {{Name = "{path.stem}", Parent = moduleNodes}}\n')
    for path in sorted((ROOT / "src").glob("*.luau")):
        node = 'moduleNodes' if path.stem == "init" else f'moduleNodes["{path.stem}"]'
        pieces.append(f'loaders[{node}] = function()\nlocal script = {node}\n{path.read_text(encoding="utf-8")}\nend\n')
    pieces.append('local PHO = require(moduleNodes)\n')
    pieces.append((ROOT / "tests/behavior.luau").read_text(encoding="utf-8"))
    # Compile each public example's source, then execute it in the same mock environment.
    for path in sorted((ROOT / "examples").glob("*.luau")):
        pieces.append('\ndo\nlocal script = Instance.new("LocalScript")\n')
        pieces.append(path.read_text(encoding="utf-8"))
        pieces.append('\nscript:Destroy()\nend\n')
    pieces.append('assert(Mock.liveConnections() == 0, "Example leaked event connections")\nprint("Examples executed; all event connections released.")\n')
    with tempfile.TemporaryDirectory(prefix="pho-test-") as temp:
        bundle = Path(temp) / "suite.luau"
        bundle.write_text("\n".join(pieces), encoding="utf-8")
        subprocess.run([args.luau, str(bundle)], check=True)


if __name__ == "__main__":
    main()
