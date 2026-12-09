#!/usr/bin/env python3
"""Generate the tier-6 seed infusion recipes of Mystical Agradditions (MAA-3, docs/slices/maa-3.md 2.4)."""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
MOD = "mysticalagradditions"
MA = "mysticalagriculture"
RECIPE_DIR = f"data/{MOD}/recipe"
SUFFIX = "_seeds_infusion"
INFUSION_TYPE = f"{MA}:infusion"

CRAFTING_SEEDS = {
    "resource": f"{MA}:prosperity_seed_base",
    "mob": f"{MA}:soulium_seed_base",
}

# The four mod-gated crops (GT-1..GT-4) are held back by D-MAA3-E.
CROPS: list[dict[str, str]] = [
    {
        "name": "nether_star",
        "essence": f"{MOD}:nether_star_essence",
        "material": "minecraft:nether_star",
        "type": "resource",
    },
    {
        "name": "dragon_egg",
        "essence": f"{MOD}:dragon_egg_essence",
        "material": f"{MOD}:dragon_scale",
        "type": "resource",
    },
]

_NAME = re.compile(r"^[a-z0-9_]+$")
_INGREDIENT = re.compile(r"^#?[a-z0-9_.-]+:[a-z0-9_./-]+$")


def _validate(crop: dict[str, str]) -> None:
    missing = {"name", "essence", "material", "type"} - crop.keys()
    if missing:
        raise ValueError(f"crop {crop.get('name', '?')!r} lacks {sorted(missing)}")
    if not _NAME.match(crop["name"]):
        raise ValueError(f"crop name {crop['name']!r} must be a bare lower-case name")
    if crop["type"] not in CRAFTING_SEEDS:
        raise ValueError(f"crop {crop['name']!r} has unknown type {crop['type']!r}")
    if not _INGREDIENT.match(crop["material"]):
        raise ValueError(f"crop {crop['name']!r} material {crop['material']!r} is not an id or #tag")
    if not _INGREDIENT.match(crop["essence"]) or crop["essence"].startswith("#"):
        raise ValueError(f"crop {crop['name']!r} essence {crop['essence']!r} is not an item id")


def emit(crops: list[dict[str, str]]) -> dict[str, dict]:
    """The recipe file for every crop, keyed by its path under the package root."""
    files: dict[str, dict] = {}
    for crop in crops:
        _validate(crop)
        path = f"{RECIPE_DIR}/{crop['name']}{SUFFIX}.json"
        if path in files:
            raise ValueError(f"crop {crop['name']!r} is listed twice")
        files[path] = {
            "type": INFUSION_TYPE,
            "input": CRAFTING_SEEDS[crop["type"]],
            "ingredients": [crop["material"], crop["essence"]] * 4,
            "result": {"id": f"{MOD}:{crop['name']}_seeds"},
        }
    return files


def _json(value: object) -> bytes:
    return (json.dumps(value, indent=2) + "\n").encode()


def _on_disk() -> list[str]:
    return sorted(
        path.relative_to(ROOT).as_posix() for path in (ROOT / RECIPE_DIR).glob(f"*{SUFFIX}.json")
    )


def check() -> int:
    wanted = emit(CROPS)
    pending = 0
    for path, recipe in sorted(wanted.items()):
        file = ROOT / path
        if not file.is_file():
            pending += 1
            print("missing " + path)
        elif file.read_bytes() != _json(recipe):
            pending += 1
            print("differs " + path)
    for path in _on_disk():
        if path not in wanted:
            pending += 1
            print("unexpected " + path)
    print(f"{len(wanted)} seed infusion recipes, {pending} pending")
    return 1 if pending else 0


def write() -> int:
    wanted = emit(CROPS)
    for path in _on_disk():
        if path not in wanted:
            (ROOT / path).unlink()
            print("remove " + path)
    for path, recipe in sorted(wanted.items()):
        file = ROOT / path
        if file.is_file() and file.read_bytes() == _json(recipe):
            continue
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_bytes(_json(recipe))
        print("write " + path)
    print(f"{len(wanted)} seed infusion recipes")
    return 0


NETHER_STAR_FIXTURE = {
    f"{RECIPE_DIR}/nether_star{SUFFIX}.json": {
        "type": "mysticalagriculture:infusion",
        "input": "mysticalagriculture:prosperity_seed_base",
        "ingredients": [
            "minecraft:nether_star", "mysticalagradditions:nether_star_essence",
            "minecraft:nether_star", "mysticalagradditions:nether_star_essence",
            "minecraft:nether_star", "mysticalagradditions:nether_star_essence",
            "minecraft:nether_star", "mysticalagradditions:nether_star_essence",
        ],
        "result": {"id": "mysticalagradditions:nether_star_seeds"},
    }
}


def _refused(crops: list[dict[str, str]]) -> bool:
    try:
        emit(crops)
    except ValueError:
        return True
    return False


def self_test() -> int:
    nether_star = CROPS[0]
    failures: list[str] = []

    def expect(label: str, ok: bool) -> None:
        print(("  ok   " if ok else "  FAIL ") + label)
        if not ok:
            failures.append(label)

    got = emit([nether_star])
    expect("nether_star matches the fixture", got == NETHER_STAR_FIXTURE)
    recipe = got[f"{RECIPE_DIR}/nether_star{SUFFIX}.json"]
    expect(
        "eight ingredients alternate material and essence",
        recipe["ingredients"] == ["minecraft:nether_star", f"{MOD}:nether_star_essence"] * 4,
    )
    expect("the empty list emits nothing", emit([]) == {})
    expect("CROPS lists exactly nether_star and dragon_egg", [c["name"] for c in CROPS] == ["nether_star", "dragon_egg"])
    expect("dragon_egg uses dragon_scale and its own essence", emit([CROPS[1]])[f"{RECIPE_DIR}/dragon_egg{SUFFIX}.json"]["ingredients"][:2] == [f"{MOD}:dragon_scale", f"{MOD}:dragon_egg_essence"])
    expect("a tag material is kept as written", emit([{**nether_star, "name": "wood", "material": "#minecraft:logs"}])[f"{RECIPE_DIR}/wood{SUFFIX}.json"]["ingredients"][0] == "#minecraft:logs")
    expect("a mob crop takes the soulium seed base", emit([{**nether_star, "type": "mob"}])[f"{RECIPE_DIR}/nether_star{SUFFIX}.json"]["input"] == f"{MA}:soulium_seed_base")
    for label, bad in (
        ("an unknown type", {**nether_star, "type": "plant"}),
        ("a namespaced name", {**nether_star, "name": f"{MOD}:nether_star"}),
        ("a missing essence", {k: v for k, v in nether_star.items() if k != "essence"}),
        ("a tag as the essence", {**nether_star, "essence": "#c:essences"}),
        ("a bare material", {**nether_star, "material": "nether_star"}),
    ):
        expect(f"{label} is refused", _refused([bad]))
    expect("a duplicate name is refused", _refused([nether_star, nether_star]))
    print(f"seed_recipes self-test: {len(failures)} failure(s)")
    return 1 if failures else 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--self-test", action="store_true", help="check the shape against the nether_star fixture and the refusals")
    mode.add_argument("--check", action="store_true", help="compare the files on disk with CROPS; exit 1 when any is pending")
    mode.add_argument("--write", action="store_true", help="write the files for CROPS and remove unexpected ones")
    args = parser.parse_args()
    if args.self_test:
        return self_test()
    return check() if args.check else write()


if __name__ == "__main__":
    sys.exit(main())
