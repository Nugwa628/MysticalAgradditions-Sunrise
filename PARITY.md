# Parity audit: Mystical Agradditions

**Parity: 0%** (0 of 92 rows are Same). This is the skeleton, written before any Sunrise audit: every row starts Missing or Untested (or Engine-blocked where the engine audit says so) and nothing is claimed Same. The 23 coverage families of the Horizon port are split here per item group and re-counted as each slice lands.

Same 0 · Differs 0 · Missing 47 · Untested 44 · Engine-blocked 1

Original: Mystical Agradditions 9.0.5 (Minecraft 26.1.2, MIT, [BlakeBr0/MysticalAgradditions](https://github.com/BlakeBr0/MysticalAgradditions)), an add-on of Mystical Agriculture 9.0.12. Port: Sunrise Dev 814d486, `sunrise-mod.toml` 0.1.0-alpha.1. The parity baseline is 9.0.5 and only 9.0.5.

Namespace (D4 = own-namespace): every id is `mysticalagradditions:`, including the tier-6 crops the original registers through Mystical Agriculture's crop registry. The audit records any id that still differs from the original as a Differs row.

Status is one of Same / Differs / Missing / Untested / Engine-blocked. Parity = Same ÷ all rows; Untested counts
against it.

- **Same**: an in-game check (named build, commit, log and line) or, for pure logic, a unit test (named) shows it behaves as the original does. A row that rests only on a screenshot is Same only where a pass criterion was written before the capture and the screenshot meets it. A row whose code changed after the cited run is Untested until a run covers the change.
- **Differs**: a deliberate deviation from the original, with the reason.
- **Engine-blocked**: the pinned engine lacks something the original needs. The row names the engine gap and the workaround.
- **Untested**: code or data exists, but no check has run (or none on the audited code).
- **Missing**: no code exists. A row that cannot be ported (a compatibility with a mod Sunrise does not have) is Missing and says `not portable` with the reason.

## Evidence

- Build: Sunrise Dev `814d486` (the pin in `sunrise-mod.toml`). No in-game suite exists for this port yet; `tools/parity_counts.py --check` keeps the header and the table in step.
- Horizon-era evidence (`docs/horizon/notes.md`, its coverage table of 23 families, and `VALIDATION.md`) ran on the retired Horizon engine against the 8.0.15 jar. It is history, not Sunrise evidence, and no row rests on it.
- Engine rows rest on the engine audit of Sunrise `814d486` (`docs/engine-checks.md` in the coordination repository), whose family numbers the notes quote. The Ender Dragon row rests on its draft `docs/issues/dragon-living-drops.md` (not filed).
- Unit tests: the 14 rules tests in `src/runtime.rs` run with `cargo test`; they cover the growth and drop logic only and do not make a hook row Same.
- Multiplayer rows are checked on a dedicated test server with two clients.
- Run `python3 tools/parity_counts.py` for the figures below.

Coverage family to slice: crops, seeds, essences, cruxes, bone meal (Slices 1 and 2); insanium farmland, insanium essence, the five carried recipes (Slices 1 and 2); the Wither and the Ender Dragon (Slice 3); coal, apples, paxels (Slice 4); ores, fluids, the insanium chain, essence-to-item recipes (Slice 5); config, creative tab, client tint, farmland `fallOn` (Slices 2 and 6); the four mod recipe families and Tinkers' Construct data (Gated families).

## Slice 1: Horizon parity

The families Horizon's coverage table marked tested, as data and assets only. The game logic is not wired (`src/lib.rs` registers no hook), so every row is Untested at best. Namespace: every id here is `mysticalagradditions:` (D4 = own-namespace), as in the Horizon port.

| Area | Feature | Status | Notes |
|---|---|---|---|
| Crops | Nether Star Crop block | Untested | `mysticalagradditions:nether_star_crop` (`data/mysticalagradditions/sunrise/block/nether_star_crop.json`), ages 0-7, vanilla crop random tick; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Crops | Dragon Egg Crop block | Untested | `mysticalagradditions:dragon_egg_crop` (`data/mysticalagradditions/sunrise/block/dragon_egg_crop.json`), ages 0-7, vanilla crop random tick; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Crops | Gaia Spirit Crop block | Untested | `mysticalagradditions:gaia_spirit_crop` (`data/mysticalagradditions/sunrise/block/gaia_spirit_crop.json`), ages 0-7, vanilla crop random tick; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Crops | Awakened Draconium Crop block | Untested | `mysticalagradditions:awakened_draconium_crop` (`data/mysticalagradditions/sunrise/block/awakened_draconium_crop.json`), ages 0-7, vanilla crop random tick; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Crops | Neutronium Crop block | Untested | `mysticalagradditions:neutronium_crop` (`data/mysticalagradditions/sunrise/block/neutronium_crop.json`), ages 0-7, vanilla crop random tick; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Crops | Nitro Crystal Crop block | Untested | `mysticalagradditions:nitro_crystal_crop` (`data/mysticalagradditions/sunrise/block/nitro_crystal_crop.json`), ages 0-7, vanilla crop random tick; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Seeds | Nether Star Seeds | Untested | `mysticalagradditions:nether_star_seeds` with `place_block`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Seeds | Dragon Egg Seeds | Untested | `mysticalagradditions:dragon_egg_seeds` with `place_block`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Seeds | Gaia Spirit Seeds | Untested | `mysticalagradditions:gaia_spirit_seeds` with `place_block`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Seeds | Awakened Draconium Seeds | Untested | `mysticalagradditions:awakened_draconium_seeds` with `place_block`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Seeds | Neutronium Seeds | Untested | `mysticalagradditions:neutronium_seeds` with `place_block`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Seeds | Nitro Crystal Seeds | Untested | `mysticalagradditions:nitro_crystal_seeds` with `place_block`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Essences | Nether Star Essence | Untested | `mysticalagradditions:nether_star_essence`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Essences | Dragon Egg Essence | Untested | `mysticalagradditions:dragon_egg_essence`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Essences | Gaia Spirit Essence | Untested | `mysticalagradditions:gaia_spirit_essence`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Essences | Awakened Draconium Essence | Untested | `mysticalagradditions:awakened_draconium_essence`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Essences | Neutronium Essence | Untested | `mysticalagradditions:neutronium_essence`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Essences | Nitro Crystal Essence | Untested | `mysticalagradditions:nitro_crystal_essence`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Cruxes | Nether Star Crux block | Untested | `mysticalagradditions:nether_star_crux` on the stone template, hardness 5.0, blast 10.0, needs a stone tool; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Cruxes | Dragon Egg Crux block | Untested | `mysticalagradditions:dragon_egg_crux` on the stone template, hardness 5.0, blast 10.0, needs a stone tool; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Cruxes | Gaia Spirit Crux block | Untested | `mysticalagradditions:gaia_spirit_crux` on the stone template, hardness 5.0, blast 10.0, needs a stone tool; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Cruxes | Awakened Draconium Crux block | Untested | `mysticalagradditions:awakened_draconium_crux` on the stone template, hardness 5.0, blast 10.0, needs a stone tool; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Cruxes | Neutronium Crux block | Untested | `mysticalagradditions:neutronium_crux` on the stone template, hardness 5.0, blast 10.0, needs a stone tool; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Cruxes | Nitro Crystal Crux block | Untested | `mysticalagradditions:nitro_crystal_crux` on the stone template, hardness 5.0, blast 10.0, needs a stone tool; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Cruxes | Nether Star Crux loot table | Untested | `loot_table/blocks/nether_star_crux.json`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Cruxes | Dragon Egg Crux loot table | Untested | `loot_table/blocks/dragon_egg_crux.json`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Cruxes | Gaia Spirit Crux loot table | Untested | `loot_table/blocks/gaia_spirit_crux.json`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Cruxes | Awakened Draconium Crux loot table | Untested | `loot_table/blocks/awakened_draconium_crux.json`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Cruxes | Neutronium Crux loot table | Untested | `loot_table/blocks/neutronium_crux.json`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Cruxes | Nitro Crystal Crux loot table | Untested | `loot_table/blocks/nitro_crystal_crux.json`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Crops | Tier-6 crop loot tables (six) | Untested | `loot_table/blocks/*_crop.json`, the 26.3 singular typed shape; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Farmland | Insanium Farmland block | Untested | `insanium_farmland.json` on the farmland template, in `#minecraft:supports_crops`, `#minecraft:grows_crops` and `#minecraft:mineable/shovel`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Farmland | Insanium Farmland loot table (silk touch gives itself, else dirt and a 25% essence) | Untested | `loot_table/blocks/insanium_farmland.json`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Items | Insanium Essence item | Untested | `insanium_essence.json`; carried from the Horizon 0.2.1 port; no Sunrise check has run. Its own recipe is a Slice 5 row. |
| Recipes | Nether Star Seeds recipe | Untested | `recipe/nether_star_seeds.json`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Recipes | Dragon Egg Seeds recipe | Untested | `recipe/dragon_egg_seeds.json`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Recipes | Nether Star Crux recipe | Untested | `recipe/nether_star_crux.json`; carried from the Horizon 0.2.1 port; no Sunrise check has run. Needs Withering Soul, which has no source yet. |
| Recipes | Dragon Egg Crux recipe | Untested | `recipe/dragon_egg_crux.json`; carried from the Horizon 0.2.1 port; no Sunrise check has run. Needs Dragon Scale, which has no source yet. |
| Recipes | Insanium Farmland recipe | Untested | `recipe/insanium_farmland.json`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Tags | `c:storage_blocks/diamond` and the block tags the crops and farmland join | Untested | `data/c/tags/` and `data/minecraft/tags/block/`; carried from the Horizon 0.2.1 port; no Sunrise check has run. |
| Items | Withering Soul item | Untested | `withering_soul.json`; carried from the Horizon 0.2.1 port; no Sunrise check has run. The drop that makes it is Slice 3. |
| Items | Dragon Scale item | Untested | `dragon_scale.json`; carried from the Horizon 0.2.1 port; no Sunrise check has run. The drop that makes it is Engine-blocked in Slice 3. |
| Assets | Textures, models, block states and the English file load with no missing-texture line | Untested | `assets/mysticalagradditions/`; no game log read. |
| Logic | Six-crop table, tier-6 harvest counts and mob-drop rolls (`runtime.rs`) | Untested | Rules with 14 unit tests in `src/runtime.rs`, unchanged from Horizon and not wired to a hook. |

## Slice 2: Growth and harvest

The hook logic the crops need on Sunrise: the crux gate, the bone-meal refusal, the harvest and the farmland.

| Area | Feature | Status | Notes |
|---|---|---|---|
| Growth | Crux gate: a crop grows only with its own crux two blocks below | Missing | `random_tick` returning `Flow::Cancel` without the crux (engine-checks family 3: available). |
| Growth | Wrong-crux crop stays at its current age | Missing | As above. |
| Growth | `requiresEffectiveFarmland` option (default false) | Missing | Config-driven; needs the Common config. |
| Growth | Bone-meal refusal on tier-6 crops | Missing | `BlockPart::is_valid_bonemeal_target` returning `Some(false)` (engine-checks family 2: available). |
| Drops | Ripe crop gives one essence and one seed, a young crop one seed | Missing | `block_drops` plus `loot_drops` for explosions (engine-checks family 1: available). |
| Drops | Farmland-tier bonus seed chance | Missing | As above; reads the block below the crop. |
| Drops | 10% fertilized essence | Missing | Not carried by Horizon. |
| Farmland | Insanium Farmland never turns to dirt when trampled | Missing | `Hooks::farmland_trample` cancel (engine-checks family 5: available); Horizon's `fall_on` note. |
| Farmland | Insanium Farmland counts as moist | Missing | `BlockPart::is_fertile` (engine-checks family 3). |
| Config | `fertilizableTier6Crops` | Missing | Defaults are baked in as constants today. |

## Slice 3: Mob drops

The two boss drops the tier-6 recipes need.

| Area | Feature | Status | Notes |
|---|---|---|---|
| Drops | Wither drops Withering Soul | Missing | `living_drops`, which fires for the Wither (engine-checks family 4). Horizon measured 9 in 30 on the old engine; no Sunrise run. |
| Drops | Withering Soul respects the `mob_drops` game rule | Missing | Same hook. |
| Drops | Ender Dragon drops Dragon Scale | Engine-blocked | At Sunrise `814d486` the dragon fires `living_death` and `living_death_post` but not `living_drops`, and rolls no `loot_drops` (draft `docs/issues/dragon-living-drops.md` in the coordination repository, not filed; engine-checks family 4). Workaround: spawn the item from `living_death_post` with `LevelRef::spawn_item`. |
| Drops | Dragon Scale drop count and chance | Missing | Rule exists in `runtime::mob_drops`; behind the Engine-blocked row above. |

## Slice 4: Fuel, food and tools

The three item groups Horizon left out, six of each tier-6 crop.

| Area | Feature | Status | Notes |
|---|---|---|---|
| Fuel | Six essence coal items (burn time) | Missing | `minecraft:cooking_fuel` item component (engine-checks family 6: available). Not carried by Horizon. |
| Fuel | Six essence coal blocks (burn time) | Missing | As above. |
| Food | Six essence apples (effects and `essenceAppleDuration`) | Missing | `minecraft:food` and `minecraft:consumable` components (engine-checks family 7: available). |
| Tools | Six essence paxels (mining of the shovel, axe and pickaxe tags) | Missing | `minecraft:tool` rules (engine-checks family 8: available). |
| Tools | Paxel strip, path and till | Missing | A workaround at the pin: item-class behaviour does not follow a template (engine-checks family 8). |
| Tools | Per-stack paxel break speed | Missing | `player_break_speed` or `item_attribute_modifier` (engine-checks family 8). |
| Recipes | Coal, apple and paxel recipes | Missing | Not carried by Horizon. |

## Slice 5: Materials, ores and fluids

The insanium chain, the essence-to-item recipes, worldgen and the molten fluids.

| Area | Feature | Status | Notes |
|---|---|---|---|
| Items | Insanium Ingot | Missing | Needs the parent's `supremium_essence` and the `mysticalagriculture:infusion_crystals` tag. |
| Items | Insanium Gemstone | Missing | As above. |
| Items | Insanium Nugget | Missing | As above. |
| Blocks | Insanium Block | Missing | As above. |
| Recipes | Insanium Essence recipe | Missing | Needs the parent's `supremium_essence` and the infusion-crystal tag. |
| Recipes | Essence-to-item recipes (Nether Star Shard, Dragon Egg Chunk and the other four) | Missing | Use the parent's `*_essence` items by id and custom recipe types (engine-checks family 12: available). |
| Worldgen | Nether and End ore blocks | Missing | Template blocks; engine-checks family 10: available. |
| Worldgen | Configured and placed features and biome modifiers | Missing | Data-only; config gating is a workaround through a custom `LoadCondition`. |
| Fluids | Six molten fluids | Missing | `declare_world_fluid` with `bucket: true` (engine-checks family 9: available). |
| Fluids | Six molten buckets | Missing | As above. |

## Slice 6: Client, config and creative tab

The presentation and settings layer.

| Area | Feature | Status | Notes |
|---|---|---|---|
| Creative | Creative tab, including the entries added to the parent mod's tab | Missing | `data/<ns>/sunrise/creative_tab/*.json` plus `build_creative_mode_tab_contents` (engine-checks family 15: available). |
| Client | Crop flower tint (six crops) | Missing | `register_block_tint_sources` (engine-checks family 14: available). |
| Client | Insanium Farmland tint and the essence item tints | Missing | `register_item_tint_sources`. |
| Config | Common config (worldgen toggles, apple duration, `fertilizableTier6Crops`) | Missing | A `ConfigListener` filling shared state; the defaults are constants today. |
| Data | Every recipe that uses a parent-mod serializer carries `neoforge:mod_loaded` | Missing | An unregistered serializer refuses the whole recipe load (engine-checks family 11, limit 1). |
| Data | Optional dependency on Mystical Agriculture and the load order | Missing | `[dependencies]` with `mod_api::if_installed!` (engine-checks family 16: available). |

## Gated families: other mods

Families that need a mod or data Sunrise may not have. They are counted, so the figure stays honest.

| Area | Feature | Status | Notes |
|---|---|---|---|
| Recipes | Botania seed and crux recipes | Missing | Materials live in a mod not yet ported to Sunrise by this project; needs an optional dependency and `neoforge:mod_loaded` on each file. |
| Recipes | Avaritia seed and crux recipes | Missing | As above. |
| Recipes | Draconic Evolution seed and crux recipes | Missing | As above. |
| Recipes | Powah seed and crux recipes | Missing | As above. |
| Compat | Tinkers' Construct material, casting and melting data | Missing | Not portable: Tinkers' Construct is not available on Sunrise. |

## Multiplayer: a dedicated test server

Behaviour that only shows with a server and two clients.

| Area | Feature | Status | Notes |
|---|---|---|---|
| Server | Crux-gated growth runs on the server only | Missing | Depends on Slice 2. |
| Server | Harvest and Wither drops roll once, on the server | Missing | Depends on Slices 2 and 3. |
| Server | A second client sees the crop age and the farmland | Missing | Depends on Slices 1 and 2. |
| Server | Insanium Farmland survives a second player's jump | Missing | Depends on Slice 2. |
| Server | Common config applies on a dedicated test server | Missing | Depends on Slice 6. |
| Client | Tints draw on a client that joins late | Missing | Depends on Slice 6. |
