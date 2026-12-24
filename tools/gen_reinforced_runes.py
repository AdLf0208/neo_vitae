#!/usr/bin/env python3
"""Carry the reinforced (`rune_2_*`) twins of the altar's carried runes.

Every twin exists in the 1.1.51 jar with its own blockstate, block/item model,
two textures and a loot table; the altar already names them in `ALTAR_RUNES`
and its stat functions already apply their data-map values, but no block was
registered for them. This script writes the carried files from the jar, so the
carry is reproducible:

    python3 tools/gen_reinforced_runes.py           # write
    python3 tools/gen_reinforced_runes.py --check   # exit 1 if the tree differs

The jar path defaults to the campaign's licence cache; pass --jar to override.
The shared files (lang, pickaxe tag, creative tab) are edited by hand: they
merge many families and a rewritten JSON would churn every other entry.
"""
from __future__ import annotations

import argparse
import json
import sys
import zipfile
from pathlib import Path

PORT = Path(__file__).resolve().parents[1]
DEFAULT_JAR = PORT.parent / "_shared/licence-cache/neovitae-1.21.1-1.1.51.jar"

# The jar's twin block id -> nothing else: the id carries its family.
TWINS = [
    "rune_2_capacity",
    "rune_2_capacity_augmented",
    "rune_2_speed",
    "rune_2_sacrifice_self",
    "rune_2_sacrifice",
    "rune_2_efficiency",
    "rune_2_acceleration",
    "rune_2_dislocation",
    "rune_2_charging",
    "rune_2_orb",
]

# Byte-identical jar entries, at their package paths.
JAR_FILES = [
    "assets/neovitae/blockstates/{t}.json",
    "assets/neovitae/models/block/{t}.json",
    "assets/neovitae/models/item/{t}.json",
    "assets/neovitae/textures/block/{t}.png",
    "assets/neovitae/textures/block/{t}_e.png",
]


def item_definition(twin: str) -> str:
    """The 26.3 item-model definition (the jar is 1.21.1-shaped)."""
    return json.dumps(
        {"model": {"model": f"neovitae:item/{twin}", "type": "minecraft:model"}},
        indent=2,
    ) + "\n"


def block_registration() -> str:
    """The `horizon/block` template every altar rune shares."""
    return json.dumps(
        {
            "template": "minecraft:stone_bricks",
            "properties": {
                "hardness": 2.0,
                "explosion_resistance": 5.0,
                "occludes": True,
                "requires_tool": True,
                "sounds": "minecraft:stone",
            },
        },
        indent=2,
    ) + "\n"


def loot_table(twin: str) -> str:
    """The jar's table in 26.3's singular-condition shape."""
    return json.dumps(
        {
            "type": "minecraft:block",
            "pools": [
                {
                    "condition": {"type": "minecraft:survives_explosion"},
                    "entries": [{"type": "minecraft:item", "name": f"neovitae:{twin}"}],
                    "rolls": 1,
                }
            ],
            "random_sequence": f"neovitae:blocks/{twin}",
        },
        indent=2,
    ) + "\n"


def generated(jar: zipfile.ZipFile, twin: str) -> dict[str, bytes]:
    """Every file this script owns for one twin, keyed by package-relative path."""
    out: dict[str, bytes] = {}
    for pattern in JAR_FILES:
        entry = pattern.format(t=twin)
        out[entry] = jar.read(entry)
    out[f"assets/neovitae/items/{twin}.json"] = item_definition(twin).encode()
    out[f"data/neovitae/horizon/block/{twin}.json"] = block_registration().encode()
    out[f"data/neovitae/loot_table/blocks/{twin}.json"] = loot_table(twin).encode()
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jar", type=Path, default=DEFAULT_JAR)
    parser.add_argument("--check", action="store_true", help="verify, write nothing")
    args = parser.parse_args()
    if not args.jar.is_file():
        print(f"missing jar: {args.jar}", file=sys.stderr)
        return 2
    stale: list[str] = []
    written = 0
    with zipfile.ZipFile(args.jar) as jar:
        for twin in TWINS:
            for rel, data in generated(jar, twin).items():
                path = PORT / rel
                if args.check:
                    if not path.is_file() or path.read_bytes() != data:
                        stale.append(rel)
                else:
                    path.parent.mkdir(parents=True, exist_ok=True)
                    path.write_bytes(data)
                    written += 1
    if args.check:
        if stale:
            print("stale or missing:\n  " + "\n  ".join(stale), file=sys.stderr)
            return 1
        print(f"ok: {len(TWINS)} twins match the jar")
        return 0
    print(f"wrote {written} files for {len(TWINS)} twins")
    return 0


if __name__ == "__main__":
    sys.exit(main())
