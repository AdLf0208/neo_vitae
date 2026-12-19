#!/usr/bin/env python3
"""Transcribe, check or emit the Ara Vitae's altar tier layouts.

The layouts are Rust constants in `src/runtime.rs` transcribed from the jar's
`data/neovitae/neovitae/altar_tier/<tier>.json`. This tool reads the JSON (from
the mod jar or a directory of extracted files) and either:

  --check     compare every constant in runtime.rs against the JSON and exit 1
              on any difference (the reproducible check the slice records);
  --emit NAME print the Rust constant for one tier, in the file's style.

Usage:
  tools/tier_layout.py --check
  tools/tier_layout.py --check --jar <neovitae.jar> --runtime src/runtime.rs
  tools/tier_layout.py --emit TRANSCENDENT
"""

import argparse
import json
import re
import sys
import zipfile
from pathlib import Path

# The jar's `valid` values, and the Rust constructor each becomes.
VALID = {
    "neovitae:ara_vitae": ("altar", "Altar"),
    "#neovitae:altar/runes": ("rune", "Rune"),
    "#neovitae:altar/t3_capstones": ("capstone", "Capstone"),
    "#neovitae:altar/t4_capstones": ("capstone_t4", "CapstoneT4"),
    "#neovitae:altar/t5_capstones": ("capstone_t5", "CapstoneT5"),
    "#neovitae:altar/t6_capstones": ("capstone_t6", "CapstoneT6"),
    "#neovitae:altar/pillars": ("pillar", "Pillar"),
}

# The constant names, lowest tier first.
TIERS = [
    ("WEAK", "weak"),
    ("APPRENTICE", "apprentice"),
    ("MAGE", "mage"),
    ("MASTER", "master"),
    ("ARCHMAGE", "archmage"),
    ("TRANSCENDENT", "transcendent"),
]

DEFAULT_PORT = Path(__file__).resolve().parent.parent
DEFAULT_JAR = (
    DEFAULT_PORT.parent / "_shared" / "licence-cache" / "neovitae-1.21.1-1.1.51.jar"
)

ENTRY_RE = re.compile(
    r"^(altar|rune|capstone_t4|capstone_t5|capstone_t6|capstone|pillar)"
    r"\(\[(-?\d+), (-?\d+), (-?\d+)\](?:, (true|false))?\),?$"
)


def read_jar(jar, name):
    """One tier JSON from the jar."""
    with zipfile.ZipFile(jar) as archive:
        entry = f"data/neovitae/neovitae/altar_tier/{name}.json"
        return json.loads(archive.read(entry))


def read_dir(directory, name):
    """One tier JSON from a directory of extracted files."""
    return json.loads((Path(directory) / f"{name}.json").read_text())


def json_components(document):
    """The JSON's components as (constructor, offset, upgrade) tuples."""
    out = []
    for component in document["components"]:
        ctor, _ = VALID[component["valid"]]
        out.append(
            (ctor, tuple(component["pos"]), bool(component.get("upgrade", False)))
        )
    return out


def rust_constants(runtime_text):
    """Every `pub const NAME: [Component; N] = [ ... ];` block, parsed."""
    out = {}
    for name, _ in TIERS:
        match = re.search(
            r"pub const %s: \[Component; \d+\] = \[(.*?)\];" % name,
            runtime_text,
            re.S,
        )
        if match is None:
            out[name] = None
            continue
        entries = []
        for line in match.group(1).splitlines():
            line = line.strip()
            found = ENTRY_RE.match(line)
            if found is None:
                continue
            entries.append(
                (
                    found.group(1),
                    (int(found.group(2)), int(found.group(3)), int(found.group(4))),
                    found.group(5) == "true",
                )
            )
        out[name] = entries
    return out


def check(args):
    constants = rust_constants(Path(args.runtime).read_text())
    read = read_jar if args.jar and zipfile.is_zipfile(args.jar) else read_dir
    source = args.jar if read is read_jar else args.data
    bad = 0
    for name, tier in TIERS:
        want = json_components(read(source, tier))
        got = constants[name]
        if got is None:
            print(f"{name}: missing from {args.runtime}")
            bad += 1
            continue
        if sorted(got) == sorted(want):
            print(f"{name}: {len(want)} components, matches {tier}.json")
        else:
            bad += 1
            from collections import Counter

            only_rust = Counter(got) - Counter(want)
            only_json = Counter(want) - Counter(got)
            print(f"{name}: DIFFERS from {tier}.json (rust {len(got)}, json {len(want)})")
            for entry, count in list(only_rust.items())[:10]:
                print(f"  in rust only x{count}: {entry}")
            for entry, count in list(only_json.items())[:10]:
                print(f"  in json only x{count}: {entry}")
    return 1 if bad else 0


def emit(args):
    name = args.emit
    tier = dict(TIERS)[name]
    read = read_jar if args.jar and zipfile.is_zipfile(args.jar) else read_dir
    source = args.jar if read is read_jar else args.data
    document = read(source, tier)
    components = document["components"]
    lines = [f"pub const {name}: [Component; {len(components)}] = ["]
    previous = None
    for component in components:
        ctor, valid = VALID[component["valid"]]
        pos = component["pos"]
        group = (pos[1], ctor, bool(component.get("upgrade", False)), bool(component.get("optional", False)))
        if group != previous:
            y = pos[1]
            place = "at y + %d" % y if y > 0 else ("at y - %d" % -y if y < 0 else "at the altar's y")
            label = valid if component.get("upgrade") else ctor
            if component.get("optional"):
                label = "optional " + label
            lines.append(f"    // {label} {place}.")
            previous = group
        suffix = ""
        if ctor == "rune":
            suffix = ", " + ("true" if component.get("upgrade") else "false")
        lines.append(f"    {ctor}([{pos[0]}, {pos[1]}, {pos[2]}]{suffix}),")
    lines.append("];")
    print("\n".join(lines))
    return 0


def main(argv):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--jar", default=str(DEFAULT_JAR), help="the mod jar")
    parser.add_argument(
        "--data", default=None, help="a directory of extracted <tier>.json (instead of --jar)"
    )
    parser.add_argument(
        "--runtime",
        default=str(DEFAULT_PORT / "src" / "runtime.rs"),
        help="the runtime file holding the constants",
    )
    parser.add_argument("--check", action="store_true", help="compare every constant")
    parser.add_argument("--emit", metavar="NAME", help="print one tier's Rust constant")
    args = parser.parse_args(argv)
    if args.data:
        args.jar = None
    if args.check:
        return check(args)
    if args.emit:
        return emit(args)
    parser.print_help()
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
