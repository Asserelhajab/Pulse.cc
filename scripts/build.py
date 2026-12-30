#!/usr/bin/env python3
"""Build importable Roblox XML assets using only Python's standard library."""
from __future__ import annotations

import argparse
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]


def item(parent: ET.Element, class_name: str, name: str) -> ET.Element:
    result = ET.SubElement(parent, "Item", {"class": class_name, "referent": f"RBX{len(list(parent.iter())):08d}_{name}"})
    props = ET.SubElement(result, "Properties")
    ET.SubElement(props, "string", {"name": "Name"}).text = name
    return result


def prop(node: ET.Element, kind: str, name: str, value: str) -> None:
    ET.SubElement(node.find("Properties"), kind, {"name": name}).text = value


def source(node: ET.Element, path: Path) -> None:
    prop(node, "ProtectedString", "Source", path.read_text(encoding="utf-8"))


def module(parent: ET.Element) -> ET.Element:
    root = item(parent, "ModuleScript", "PHO")
    source(root, ROOT / "src/init.luau")
    for path in sorted((ROOT / "src").glob("*.luau")):
        if path.name != "init.luau":
            source(item(root, "ModuleScript", path.stem), path)
    return root


def document() -> ET.Element:
    return ET.Element("roblox", {"version": "4"})


def write(root: ET.Element, destination: Path) -> None:
    # Assign unique referents after assembling the tree, including sibling modules.
    for index, node in enumerate(root.iter("Item"), start=1):
        node.set("referent", f"RBX{index:08d}")
    destination.parent.mkdir(parents=True, exist_ok=True)
    ET.indent(root, space="  ")
    ET.ElementTree(root).write(destination, encoding="utf-8", xml_declaration=True)
    ET.parse(destination)
    print(destination.relative_to(ROOT))


def vector(node: ET.Element, name: str, x: float, y: float, z: float) -> None:
    value = ET.SubElement(node.find("Properties"), "Vector3", {"name": name})
    for key, coordinate in zip(("X", "Y", "Z"), (x, y, z)):
        ET.SubElement(value, key).text = str(coordinate)


def cframe(node: ET.Element, x: float, y: float, z: float) -> None:
    value = ET.SubElement(node.find("Properties"), "CoordinateFrame", {"name": "CFrame"})
    for key, coordinate in {"X": x, "Y": y, "Z": z, "R00": 1, "R01": 0, "R02": 0,
                            "R10": 0, "R11": 1, "R12": 0, "R20": 0, "R21": 0, "R22": 1}.items():
        ET.SubElement(value, key).text = str(coordinate)


def build() -> None:
    model = document()
    module(model)
    write(model, ROOT / "dist/PHO.rbxmx")

    place = document()
    replicated = item(place, "ReplicatedStorage", "ReplicatedStorage")
    module(replicated)
    starter = item(place, "StarterPlayer", "StarterPlayer")
    scripts = item(starter, "StarterPlayerScripts", "StarterPlayerScripts")
    source(item(scripts, "LocalScript", "PHODemo"), ROOT / "examples/demo.client.luau")
    world = item(place, "Workspace", "Workspace")
    floor = item(world, "Part", "Baseplate")
    prop(floor, "bool", "Anchored", "true")
    vector(floor, "size", 512, 16, 512)
    cframe(floor, 0, -8, 0)
    spawn = item(world, "SpawnLocation", "SpawnLocation")
    prop(spawn, "bool", "Anchored", "true")
    vector(spawn, "size", 12, 1, 12)
    cframe(spawn, 0, 0.5, 0)
    for index in range(7):
        block = item(world, "Part", f"BlurSample{index + 1}")
        prop(block, "bool", "Anchored", "true")
        vector(block, "size", 4, 5 + index, 4)
        cframe(block, (index - 3) * 7, (5 + index) / 2, -18)
    item(place, "Lighting", "Lighting")
    write(place, ROOT / "dist/PHO-demo.rbxlx")


if __name__ == "__main__":
    argparse.ArgumentParser(description=__doc__).parse_args()
    build()
