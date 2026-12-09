#!/usr/bin/env python3
"""Carry the tier-6 crop/crux/farmland slice, the insanium material chain and the essence coal and apples of Mystical Agradditions 9.0.5.

Provenance: BlakeBr0/MysticalAgradditions branch 26.1, release 9.0.5 (commit f376538, MIT), and the shared
crop-stage and infused-farmland models of BlakeBr0/MysticalAgriculture branch 26.1, release 9.0.12 (commit
e78eb78, MIT). Asset bytes are copied verbatim (the parent-namespace paths are rewritten into our own); the
data files 26.3 spells differently (item definitions, recipes, loot, tags) are written from the 9.0.5 values.

Run: python3 tools/carry_content.py --src MAA_CHECKOUT --parent-src MA_CHECKOUT [--check]
  --src         checkout of MysticalAgradditions at f376538 (required)
  --parent-src  checkout of MysticalAgriculture at e78eb78 (required)
  --check       compare the files on disk with what the carry would write, exit 1 on a difference (no writes)
With a source missing or at another commit the script refuses with exit 2; it does not fall back.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
SRC_COMMIT = "f376538"
PARENT_COMMIT = "e78eb78"
MOD = "mysticalagradditions"
MAX_AGE = 7

# The six essence tiers and their coal burn ticks (`ModItems`: 2400 doubling); a coal block burns nine coals (`ModBlocks`).
TIERS = ["inferium", "prudentium", "tertium", "imperium", "supremium", "insanium"]
COAL_BURN = {tier: 2400 * 2**index for index, tier in enumerate(TIERS)}

# `EssenceAppleTier`: nutrition and saturation (nutrition * modifier * 2), tier 1 to 6.
APPLE_FOOD = {
    "inferium": (6, 3.6),
    "prudentium": (8, 6.4),
    "tertium": (10, 10.0),
    "imperium": (12, 14.4),
    "supremium": (16, 22.4),
    "insanium": (20, 32.0),
}

# The custom consume-effect kind of `maa-4-rust-apple` (D-MAA4-B).
APPLE_EFFECT_KIND = "mysticalagradditions:essence_apple"

COAL_BLOCKS = [f"{tier}_coal_block" for tier in TIERS]
COALS = [f"{tier}_coal" for tier in TIERS]
APPLES = [f"{tier}_apple" for tier in TIERS]

# `ModCrops`' six tier-6 crops, in registration order.
CROPS = [
    "nether_star",
    "dragon_egg",
    "gaia_spirit",
    "awakened_draconium",
    "neutronium",
    "nitro_crystal",
]

TITLES = {
    "nether_star": "Nether Star",
    "dragon_egg": "Dragon Egg",
    "gaia_spirit": "Gaia Spirit",
    "awakened_draconium": "Awakened Draconium",
    "neutronium": "Neutronium",
    "nitro_crystal": "Nitro Crystal",
}

# Item models the add-on ships in our own namespace, copied verbatim.
OWN_ITEM_MODELS = [
    "insanium_essence",
    "dragon_scale",
    "withering_soul",
    "insanium_ingot",
    "insanium_nugget",
    "insanium_gemstone",
    "nether_star_shard",
    "dragon_egg_chunk",
]

# The three insanium storage blocks and their titles, in upstream creative-tab order.
MATERIAL_BLOCKS = {
    "insanium_block": "Insanium Block",
    "insanium_ingot_block": "Insanium Ingot Block",
    "insanium_gemstone_block": "Insanium Gemstone Block",
}

# The five new items (no block item) and their titles.
MATERIAL_ITEMS = {
    "insanium_ingot": "Insanium Ingot",
    "insanium_nugget": "Insanium Nugget",
    "insanium_gemstone": "Insanium Gemstone",
    "nether_star_shard": "Nether Star Shard",
    "dragon_egg_chunk": "Dragon Egg Chunk",
}

# `ModBlocks`: the three blocks use the four-argument `BaseBlock`, whose `tool` flag is false, so a bare hand drops them.
MATERIAL_BLOCK_DECLS = {
    "insanium_block": {
        "template": "minecraft:stone",
        "properties": {"hardness": 4.0, "explosion_resistance": 6.0, "requires_tool": False},
        "item": True,
    },
    "insanium_ingot_block": {
        "template": "minecraft:iron_block",
        "properties": {"requires_tool": False},
        "item": True,
    },
    "insanium_gemstone_block": {
        "template": "minecraft:iron_block",
        "properties": {"requires_tool": False},
        "item": True,
    },
}

# `ModBlocks`: `BaseBlock(SoundType.STONE, 5.0F, 10.0F)` and the
# `mineable/pickaxe` + `needs_stone_tool` tags.
CRUX_BLOCK = {
    "template": "minecraft:stone",
    "properties": {
        "hardness": 5.0,
        "explosion_resistance": 10.0,
        "sounds": "minecraft:stone",
        "requires_tool": True,
    },
    "item": True,
}

CROP_BLOCK = {
    "template": "minecraft:wheat",
    "item": False,
    "properties": {"hardness": 0.0},
    # MysticalCropBlock.SHAPE: a 4-pixel-high box for every age, no collision.
    "shapes": {"default": [[0.0, 0.0, 0.0, 1.0, 0.25, 1.0]]},
    "collision_shapes": {"default": []},
}

# `TintSourceHandler`: insanium farmland is 0x40005E, as signed ARGB for the item model's constant tint.
INSANIUM_TINT = 0xFF40005E - (1 << 32)

# `ModCreativeModeTabs`' mod tab entries that exist at this slice, in upstream order.
CREATIVE_TAB_ITEMS = [
    *MATERIAL_BLOCKS,
    "insanium_farmland",
    *COAL_BLOCKS,
    *[f"{crop}_crux" for crop in CROPS],
    "insanium_essence",
    "insanium_ingot",
    "insanium_nugget",
    "insanium_gemstone",
    "nether_star_shard",
    "withering_soul",
    "dragon_egg_chunk",
    "dragon_scale",
    *COALS,
    *APPLES,
]

# `InfusedFarmlandBlock extends FarmBlock` with `Properties.ofFullCopy(FARMLAND)`.
FARMLAND_BLOCK = {"template": "minecraft:farmland", "item": True}

ITEM_DECLS = {
    **{
        f"{crop}_seeds": {
            "template": "minecraft:stick",
            "block": f"{MOD}:{crop}_crop",
        }
        for crop in CROPS
    },
    **{f"{crop}_essence": {"template": "minecraft:iron_nugget"} for crop in CROPS},
    "insanium_essence": {"template": "minecraft:iron_nugget"},
    "dragon_scale": {"template": "minecraft:iron_nugget"},
    "withering_soul": {"template": "minecraft:iron_nugget"},
    "insanium_ingot": {"template": "minecraft:iron_ingot"},
    "insanium_nugget": {"template": "minecraft:iron_nugget"},
    "insanium_gemstone": {"template": "minecraft:iron_nugget"},
    "nether_star_shard": {"template": "minecraft:iron_nugget"},
    "dragon_egg_chunk": {"template": "minecraft:iron_nugget"},
}

# The two crux recipes whose materials exist here; the other four are gaps.
CRUX_RECIPES = {
    "nether_star_crux": {
        "pattern": ["ESE", "WDW", "ESE"],
        "key": {
            "E": f"{MOD}:insanium_essence",
            "S": "minecraft:nether_star",
            "W": f"{MOD}:withering_soul",
            "D": "#c:storage_blocks/diamond",
        },
    },
    "dragon_egg_crux": {
        "pattern": ["ECE", "CDC", "ECE"],
        "key": {
            "E": f"{MOD}:insanium_essence",
            "C": f"{MOD}:dragon_scale",
            "D": "#c:storage_blocks/diamond",
        },
    },
}



def _json(value: object) -> bytes:
    return (json.dumps(value, indent=2) + "\n").encode()


def _rewrite_namespace(text: str) -> str:
    """Point a parent-namespace path into our own; the files are byte-equal otherwise."""
    return text.replace("mysticalagriculture:", f"{MOD}:")


def _loot_crop(name: str) -> dict:
    """`MysticalCropBlock.getDrops` for tier 6 (no secondary roll)."""
    block = f"{MOD}:{name}_crop"
    ripe = {
        "type": "minecraft:match_block",
        "blocks": block,
        "state": {"age": str(MAX_AGE)},
    }
    return {
        "type": "minecraft:block",
        "random_sequence": f"{MOD}:blocks/{name}_crop",
        "pools": [
            {
                "rolls": 1,
                "entries": [
                    {
                        "type": "minecraft:alternatives",
                        "children": [
                            {
                                "type": "minecraft:item",
                                "condition": ripe,
                                "name": f"{MOD}:{name}_essence",
                            },
                            {"type": "minecraft:item", "name": f"{MOD}:{name}_seeds"},
                        ],
                    }
                ],
            },
            {
                "rolls": 1,
                "condition": {
                    "type": "minecraft:match_block",
                    "blocks": block,
                    "state": {"age": str(MAX_AGE)},
                },
                "entries": [
                    {"type": "minecraft:item", "name": f"{MOD}:{name}_seeds"}
                ],
            },
        ],
    }


def _loot_crux(name: str) -> dict:
    return {
        "type": "minecraft:block",
        "pools": [
            {
                "rolls": 1,
                "condition": {"type": "minecraft:survives_explosion"},
                "entries": [{"type": "minecraft:item", "name": f"{MOD}:{name}"}],
            }
        ],
    }


def _loot_farmland() -> dict:
    """The 9.0.5 table: silk keeps it, else dirt (explosion decay) + 25% essence."""
    return {
        "type": "minecraft:block",
        "random_sequence": f"{MOD}:blocks/insanium_farmland",
        "pools": [
            {
                "rolls": 1,
                "entries": [
                    {
                        "type": "minecraft:alternatives",
                        "children": [
                            {
                                "type": "minecraft:item",
                                "condition": "minecraft:tool/can_silk_touch",
                                "name": f"{MOD}:insanium_farmland",
                            },
                            {
                                "type": "minecraft:item",
                                "name": "minecraft:dirt",
                                "functions": [{"function": "minecraft:explosion_decay"}],
                            },
                        ],
                    }
                ],
            },
            {
                "rolls": 1,
                "condition": {
                    "type": "minecraft:inverted",
                    "term": "minecraft:tool/can_silk_touch",
                },
                "entries": [
                    {
                        "type": "minecraft:item",
                        "condition": {"type": "minecraft:random_chance", "chance": 0.25},
                        "name": f"{MOD}:insanium_essence",
                    }
                ],
            },
        ],
    }


def _crux_recipe(name: str, spec: dict) -> dict:
    return {
        "type": "minecraft:crafting_shaped",
        "pattern": spec["pattern"],
        "key": spec["key"],
        "result": {"id": f"{MOD}:{name}", "count": 1},
    }


def _tag(values: list[str]) -> bytes:
    return _json({"replace": False, "values": values})


def _fuel(ticks: int) -> dict:
    """`EssenceCoalItem.getBurnTime` is one fixed value for every furnace kind (D-MAA4-C)."""
    return {"minecraft:cooking_fuel": {"burn_time": ticks, "speed_multiplier": 1.0}}


def _coal_decl(tier: str) -> dict:
    return {"template": "minecraft:iron_ingot", "components": _fuel(COAL_BURN[tier])}


def _coal_block_decl(tier: str) -> dict:
    """`BaseBlock(id, STONE, 5.0F, 6.0F)` has no tool flag, so a bare hand drops it (D-MAA4-D)."""
    return {
        "template": "minecraft:stone",
        "properties": {"hardness": 5.0, "explosion_resistance": 6.0, "requires_tool": False},
        "item": True,
        "components": _fuel(COAL_BURN[tier] * 9),
    }


def _apple_decl(tier: str) -> dict:
    """The golden-apple template has no `compostable`; the effects come from the custom consume effect (D-MAA4-B)."""
    nutrition, saturation = APPLE_FOOD[tier]
    return {
        "template": "minecraft:golden_apple",
        "components": {
            "minecraft:food": {"nutrition": nutrition, "saturation": saturation, "can_always_eat": True},
            "minecraft:consumable": {
                "on_consume_effects": [{"type": APPLE_EFFECT_KIND, "tier": TIERS.index(tier) + 1}]
            },
            "minecraft:enchantment_glint_override": True,
        },
    }


def generated() -> dict[str, bytes]:
    """Every file the carry writes beyond the verbatim source bytes."""
    files: dict[str, bytes] = {}
    # 26.3 item definitions (1.21.4 moved `models/item` to `items/`).
    item_models = [
        *[f"{crop}_seeds" for crop in CROPS],
        *[f"{crop}_essence" for crop in CROPS],
        *[f"{crop}_crux" for crop in CROPS],
        "insanium_essence",
        "insanium_farmland",
        "dragon_scale",
        "withering_soul",
        *MATERIAL_BLOCKS,
        *MATERIAL_ITEMS,
    ]
    for item in item_models:
        model = {"type": "minecraft:model", "model": f"{MOD}:item/{item}"}
        if item == "insanium_farmland":
            model["tints"] = [{"type": "minecraft:constant", "value": INSANIUM_TINT}]
        files[f"assets/{MOD}/items/{item}.json"] = _json({"model": model})

    for crop in CROPS:
        files[f"assets/{MOD}/models/item/{crop}_crux.json"] = _json({"parent": f"{MOD}:block/{crop}_crux"})

    for block in MATERIAL_BLOCKS:
        files[f"assets/{MOD}/models/item/{block}.json"] = _json({"parent": f"{MOD}:block/{block}"})

    files[f"assets/{MOD}/models/item/insanium_farmland.json"] = _json({"parent": f"{MOD}:block/infused_farmland"})

    lang = {
        f"itemGroup.{MOD}": "Mystical Agradditions",
        f"block.{MOD}.insanium_farmland": "Insanium Farmland",
        f"item.{MOD}.insanium_essence": "Insanium Essence",
        f"item.{MOD}.dragon_scale": "Dragon Scale",
        f"item.{MOD}.withering_soul": "Withering Soul",
        f"cropTier.{MOD}.6": "6",
    }
    for block, title in MATERIAL_BLOCKS.items():
        lang[f"block.{MOD}.{block}"] = title
    for item, title in MATERIAL_ITEMS.items():
        lang[f"item.{MOD}.{item}"] = title
    for tier in TIERS:
        lang[f"block.{MOD}.{tier}_coal_block"] = f"{tier.title()} Coal Block"
    for tier in TIERS:
        lang[f"item.{MOD}.{tier}_coal"] = f"{tier.title()} Coal"
    for tier in TIERS:
        lang[f"item.{MOD}.{tier}_apple"] = f"{tier.title()} Apple"
    lang["tooltip.cucumber.hold_shift_for_info"] = "Hold \u00a7e\u00a7oSHIFT \u00a7r\u00a77for info"
    lang[f"tooltip.{MOD}.gives_buffs"] = "Gives Buffs:"
    lang[f"tooltip.{MOD}.buff_line"] = " - %s %s (%s)"
    for crop in CROPS:
        title = TITLES[crop]
        lang[f"block.{MOD}.{crop}_crop"] = f"{title} Crop"
        lang[f"block.{MOD}.{crop}_crux"] = f"{title} Crux"
        lang[f"item.{MOD}.{crop}_seeds"] = f"{title} Seeds"
        lang[f"item.{MOD}.{crop}_essence"] = f"{title} Essence"
        lang[f"crop.{MOD}.{crop}"] = title
    files[f"assets/{MOD}/lang/en_us.json"] = _json(lang)

    for crop in CROPS:
        files[f"data/{MOD}/sunrise/block/{crop}_crop.json"] = _json(CROP_BLOCK)
        files[f"data/{MOD}/sunrise/block/{crop}_crux.json"] = _json(CRUX_BLOCK)
        files[f"data/{MOD}/loot_table/blocks/{crop}_crop.json"] = _json(
            _loot_crop(crop)
        )
        files[f"data/{MOD}/loot_table/blocks/{crop}_crux.json"] = _json(
            _loot_crux(f"{crop}_crux")
        )
    files[f"data/{MOD}/sunrise/block/insanium_farmland.json"] = _json(
        FARMLAND_BLOCK
    )
    for block, decl in MATERIAL_BLOCK_DECLS.items():
        files[f"data/{MOD}/sunrise/block/{block}.json"] = _json(decl)
        files[f"data/{MOD}/loot_table/blocks/{block}.json"] = _json(_loot_crux(block))
    files[f"data/{MOD}/loot_table/blocks/insanium_farmland.json"] = _json(
        _loot_farmland()
    )
    for tier in TIERS:
        files[f"data/{MOD}/sunrise/block/{tier}_coal_block.json"] = _json(_coal_block_decl(tier))
        files[f"data/{MOD}/loot_table/blocks/{tier}_coal_block.json"] = _json(_loot_crux(f"{tier}_coal_block"))
        files[f"data/{MOD}/sunrise/item/{tier}_coal.json"] = _json(_coal_decl(tier))
        files[f"data/{MOD}/sunrise/item/{tier}_apple.json"] = _json(_apple_decl(tier))

    for item, decl in ITEM_DECLS.items():
        files[f"data/{MOD}/sunrise/item/{item}.json"] = _json(decl)

    for name, spec in CRUX_RECIPES.items():
        files[f"data/{MOD}/recipe/{name}.json"] = _json(_crux_recipe(name, spec))
    files[f"data/{MOD}/recipe/insanium_farmland.json"] = _json(
        {
            "type": "minecraft:crafting_shapeless",
            "group": "mysticalagriculture:farmland",
            "ingredients": [f"{MOD}:insanium_essence", "minecraft:farmland"],
            "result": {"id": f"{MOD}:insanium_farmland", "count": 1},
        }
    )

    files[f"data/{MOD}/sunrise/creative_tab/creative_tab.json"] = _json(
        {
            "title": f"itemGroup.{MOD}",
            "icon": f"{MOD}:insanium_essence",
            "items": [f"{MOD}:{item}" for item in CREATIVE_TAB_ITEMS],
        }
    )

    cruxes = [f"{MOD}:{crop}_crux" for crop in CROPS]
    blocks = [f"{MOD}:{block}" for block in MATERIAL_BLOCKS]
    coal_blocks = [f"{MOD}:{block}" for block in COAL_BLOCKS]
    files["data/c/tags/item/storage_blocks/diamond.json"] = _tag(
        ["minecraft:diamond_block"]
    )
    # Item and block trees pair up; the parents list only the insanium leaves this slice ships.
    storage = {
        "insanium_essence": "insanium_block",
        "insanium_ingot": "insanium_ingot_block",
        "insanium_gemstone": "insanium_gemstone_block",
        **{f"{tier}_coal": f"{tier}_coal_block" for tier in TIERS},
    }
    for tree in ("item", "block"):
        for leaf, block in storage.items():
            files[f"data/c/tags/{tree}/storage_blocks/{leaf}.json"] = _tag([f"{MOD}:{block}"])
        files[f"data/c/tags/{tree}/storage_blocks.json"] = _tag([f"#c:storage_blocks/{leaf}" for leaf in storage])
    for kind, item in (("ingots", "insanium_ingot"), ("nuggets", "insanium_nugget"), ("gems", "insanium_gemstone")):
        files[f"data/c/tags/item/{kind}/insanium.json"] = _tag([f"{MOD}:{item}"])
        files[f"data/c/tags/item/{kind}.json"] = _tag(["#c:" + kind + "/insanium"])
    files["data/minecraft/tags/block/supports_crops.json"] = _tag(
        [f"{MOD}:insanium_farmland"]
    )
    files["data/minecraft/tags/block/grows_crops.json"] = _tag(
        [f"{MOD}:insanium_farmland"]
    )
    files["data/minecraft/tags/block/mineable/shovel.json"] = _tag(
        [f"{MOD}:insanium_farmland"]
    )
    files["data/minecraft/tags/block/mineable/pickaxe.json"] = _tag([*blocks, *coal_blocks, *cruxes])
    files["data/minecraft/tags/block/needs_stone_tool.json"] = _tag([f"{MOD}:insanium_ingot_block", *cruxes])
    files["data/minecraft/tags/block/needs_iron_tool.json"] = _tag([f"{MOD}:insanium_gemstone_block"])
    return files


def verbatim(addon: Path, parent: Path) -> dict[str, bytes]:
    """Source bytes copied as they are, plus the namespace-rewritten models."""
    files: dict[str, bytes] = {}

    def copy(source: str, target: str | None = None) -> None:
        files[target or source] = (addon / "src/main/resources" / source).read_bytes()

    def copy_optional(source: str) -> None:
        if (addon / "src/main/resources" / source).exists():
            copy(source)

    def rewrite(root: Path, source: str, target: str) -> None:
        text = (root / "src/main/resources" / source).read_text(encoding="utf-8")
        files[target] = _rewrite_namespace(text).encode()

    for crop in CROPS:
        copy(f"assets/{MOD}/textures/block/{crop}_crux.png")
        copy(f"assets/{MOD}/textures/block/flower/{crop}_flower.png")
        copy_optional(f"assets/{MOD}/textures/block/flower/{crop}_flower.png.mcmeta")
        copy(f"assets/{MOD}/textures/item/essence/{crop}_essence.png")
        copy_optional(f"assets/{MOD}/textures/item/essence/{crop}_essence.png.mcmeta")
        copy(f"assets/{MOD}/textures/item/seeds/{crop}_seeds.png")
        copy_optional(f"assets/{MOD}/textures/item/seeds/{crop}_seeds.png.mcmeta")

        # Crux model/blockstate serve the block item as they are.
        copy(f"assets/{MOD}/blockstates/{crop}_crux.json")
        copy(f"assets/{MOD}/models/block/{crop}_crux.json")

        # Crop blockstate, age-7 model, seed and essence item models: the add-on ships them in the parent's namespace.
        for kind in ("blockstates", "models/block", "models/item"):
            names = [f"{crop}_crop"] if kind != "models/item" else [f"{crop}_seeds", f"{crop}_essence"]
            for name in names:
                rewrite(addon, f"assets/mysticalagriculture/{kind}/{name}.json", f"assets/{MOD}/{kind}/{name}.json")

    copy(f"data/{MOD}/recipe/insanium_farmland_till.json")
    for item in OWN_ITEM_MODELS:
        copy(f"assets/{MOD}/models/item/{item}.json")
    for texture in ("insanium_essence", "dragon_scale", "withering_soul", *MATERIAL_ITEMS):
        copy(f"assets/{MOD}/textures/item/{texture}.png")
    for block in MATERIAL_BLOCKS:
        copy(f"assets/{MOD}/blockstates/{block}.json")
        copy(f"assets/{MOD}/models/block/{block}.json")
        copy(f"assets/{MOD}/textures/block/{block}.png")
    for tier in TIERS:
        for kind in ("blockstates", "models/block", "items"):
            copy(f"assets/{MOD}/{kind}/{tier}_coal_block.json")
        copy(f"assets/{MOD}/textures/block/{tier}_coal_block.png")
        for item in (f"{tier}_coal", f"{tier}_apple"):
            copy(f"assets/{MOD}/items/{item}.json")
            copy(f"assets/{MOD}/models/item/{item}.json")
            copy(f"assets/{MOD}/textures/item/{item}.png")
    copy(f"assets/{MOD}/blockstates/insanium_farmland.json", f"assets/{MOD}/blockstates/insanium_farmland.json")
    files[f"assets/{MOD}/blockstates/insanium_farmland.json"] = _rewrite_namespace(
        files[f"assets/{MOD}/blockstates/insanium_farmland.json"].decode()
    ).encode()

    # The parent's shared stage models and textures and the infused-farmland models the blockstates name.
    for age in range(8):
        rewrite(
            parent,
            f"assets/mysticalagriculture/models/block/mystical_resource_crop_{age}.json",
            f"assets/{MOD}/models/block/mystical_resource_crop_{age}.json",
        )
        files[f"assets/{MOD}/textures/block/mystical_resource_crop_{age}.png"] = (
            parent / f"src/main/resources/assets/mysticalagriculture/textures/block/mystical_resource_crop_{age}.png"
        ).read_bytes()
    for model in ("infused_farmland", "infused_farmland_moist"):
        rewrite(
            parent,
            f"assets/mysticalagriculture/models/block/{model}.json",
            f"assets/{MOD}/models/block/{model}.json",
        )
    return files


# Files that differ from 9.0.5 on purpose, with the reason; `--check` prints them and fails on any other drift.
INTENDED = {
    f"data/{MOD}/recipe/nether_star_crux.json": "F2: no crop_enabled condition (O2)",
    f"data/{MOD}/recipe/dragon_egg_crux.json": "F2: no crop_enabled condition (O2)",
    f"data/{MOD}/loot_table/blocks/insanium_*block.json": "26.3 singular loot-condition shape; 9.0.5 uses the 1.21 `conditions` list",
    f"data/{MOD}/sunrise/block/insanium_*block.json": "D-MAA3-C: requires_tool false, as 9.0.5's four-argument BaseBlock",
    f"data/{MOD}/loot_table/blocks/<tier>_coal_block.json": "26.3 singular loot-condition shape (MAA-4)",
    f"data/{MOD}/sunrise/block/<tier>_coal_block.json": "D-MAA4-C/D: constant cooking_fuel, requires_tool false",
    f"data/{MOD}/sunrise/item/<tier>_apple.json": "D-MAA4-B: effects through the custom consume effect, not a static apply_effects",
    f"data/{MOD}/loot_table/blocks/<crop>_crop.json": "9.0.5 has none: the drops are code; fallback for paths loot_drops does not hear (CL1)",
}


def commit_problem(path: Path, expected: str, name: str) -> str | None:
    result = subprocess.run(
        ["git", "-C", str(path), "rev-parse", "--short=7", "HEAD"], capture_output=True, text=True, check=False
    )
    if result.returncode != 0 or result.stdout.strip() != expected:
        return f"{name} {path} is not a git checkout at {expected} (got {result.stdout.strip() or 'none'})"
    return None


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--src", type=Path)
    parser.add_argument("--parent-src", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    if args.src is None or args.parent_src is None:
        print("refusing: --src (MysticalAgradditions f376538) and --parent-src (MysticalAgriculture e78eb78) are required", file=sys.stderr)
        return 2
    for path, commit, name in ((args.src, SRC_COMMIT, "--src"), (args.parent_src, PARENT_COMMIT, "--parent-src")):
        problem = commit_problem(path, commit, name)
        if problem:
            print(f"refusing: {problem}", file=sys.stderr)
            return 2

    wanted = generated()
    wanted.update(verbatim(args.src, args.parent_src))

    changed = 0
    for name, content in sorted(wanted.items()):
        path = ROOT / name
        current = path.read_bytes() if path.exists() else None
        if current == content:
            continue
        changed += 1
        print(("would write " if args.check else "write ") + name)
        if not args.check:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(content)

    if args.check:
        print("differs from 9.0.5 on purpose:")
        for name, reason in INTENDED.items():
            print(f"  {name}: {reason}")
    print(f"{len(wanted)} files, {changed} {'pending' if args.check else 'written'} (addon {SRC_COMMIT}, parent {PARENT_COMMIT})")
    return 1 if args.check and changed else 0


if __name__ == "__main__":
    raise SystemExit(main())
