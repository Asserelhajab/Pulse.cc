#!/usr/bin/env python3
"""Check relative documentation links and generated Roblox source consistency."""
from __future__ import annotations

from pathlib import Path
import re
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]


def main() -> None:
    links = 0
    markdown = sorted(ROOT.glob("*.md")) + sorted((ROOT / "docs").glob("*.md"))
    for path in markdown:
        text = path.read_text(encoding="utf-8")
        for match in re.finditer(r"\]\(([^)]+)\)", text):
            target = match.group(1).split("#", 1)[0]
            if not target or "://" in target or target.startswith("mailto:"):
                continue
            assert (path.parent / target).exists(), f"Broken link in {path.name}: {target}"
            links += 1
    for filename in ("PHO.rbxmx", "PHO-demo.rbxlx"):
        root = ET.parse(ROOT / "dist" / filename).getroot()
        referents = [node.get("referent") for node in root.iter("Item")]
        assert len(referents) == len(set(referents)), f"Duplicate XML referent in {filename}"
        modules = [node for node in root.iter("Item") if node.get("class") == "ModuleScript"]
        assert len(modules) == len(list((ROOT / "src").glob("*.luau")))
        for node in modules:
            props = node.find("Properties")
            name = props.find("string[@name='Name']").text
            expected = ROOT / "src" / ("init.luau" if name == "PHO" else name + ".luau")
            actual = props.find("ProtectedString[@name='Source']").text
            assert actual == expected.read_text(encoding="utf-8"), f"Stale {name} in {filename}"
        if filename.endswith("rbxlx"):
            demo = root.find(".//Item[@class='LocalScript']/Properties/ProtectedString[@name='Source']")
            assert demo.text == (ROOT / "examples/demo.client.luau").read_text(encoding="utf-8")
    print(f"Checked {links} relative links across {len(markdown)} Markdown files; both distributions match source.")


if __name__ == "__main__":
    main()
