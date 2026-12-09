# Parity audit: Mystical Agradditions

**Parity: 43%** (46 of 106 rows are Same). The MAA-1 rows rest on the in-game run of `2ec08a4` (see Evidence); the MAA-2 rows are Untested until `maa-2-run` (`CF3` is Engine-blocked); every other row is still Missing (or Engine-blocked where the engine audit says so). The 23 coverage families of the Horizon port are split here per item group and re-counted as each slice lands. Every table row has an id in its first cell (`MAA-1` and `MAA-2` rows use the ids of `docs/slices/maa-1.md` and `docs/slices/maa-2.md`; the others are `S<slice>-<n>`, `GT-<n>` and `MP-<n>`).

Same 46 · Differs 4 · Missing 34 · Untested 19 · Engine-blocked 3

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

- Build: Sunrise Dev `814d486` (the pin in `sunrise-mod.toml`); `tools/parity_counts.py --check` keeps the header and the table in step.
- MAA-1 in game: `tests/ingame-maa-1.sh`, offscreen singleplayer, commit `2ec08a4` with `mysticalagriculture@4e9cb8c`: exit 0, every checked MAA-1 ROW line `ok` (L1 and D3 `no check`), `RESULT pass=95 fail=0 skip=0`. The log is `tests/results/ingame-maa-1-2ec08a4.log`; each MAA-1 row cites its ROW line and the check lines behind it. The fail-capable modes on the same commit each exit 1 at their injected check (logs not kept): `SELFTEST=1` (G1) `INJECT SELFTEST=1 armed=1 failed=1`; `NEGATIVE=1` (H1) `INJECT NEGATIVE=1 armed=1 failed=1`; `DROPS_SELFTEST=1` (W2) `INJECT DROPS_SELFTEST=1 armed=1 failed=1`; each `RESULT pass=94 fail=1 skip=0`.
- Horizon-era evidence (`docs/horizon/notes.md`, its coverage table of 23 families, and `VALIDATION.md`) ran on the retired Horizon engine against the 8.0.15 jar. It is history, not Sunrise evidence, and no row rests on it.
- Engine rows rest on the engine audit of Sunrise `814d486` (`docs/engine-checks.md` in the coordination repository), whose family numbers the notes quote. The Ender Dragon row rests on its draft `docs/issues/dragon-living-drops.md` (not filed).
- MAA-2: no run yet. Every MAA-2 row is Untested until `tests/ingame-maa-2.sh` and `cargo test` evidence exist (`docs/slices/maa-2.md` §7); the rows that use a Mystical Agriculture mechanism (R6, G3, G4, H2's item) also wait for MA's own `ma-2-run` log. The `src/runtime.rs` SHA-256 changes with D-MAA2-A (the `mob_drops` edit) and is recorded here by that lane.
- Unit tests: the 14 rules tests in `src/runtime.rs` run with `cargo test`; they cover the growth and drop logic only and make only the pure-logic row L1 Same, never a hook row.
- Multiplayer rows are checked on a dedicated test server with two clients.
- Run `python3 tools/parity_counts.py` for the figures below.

Coverage family to slice: crops, seeds, essences, cruxes, bone meal, insanium farmland, insanium essence, the five carried recipes, the Wither and the Ender Dragon (MAA-1); coal, apples, paxels (Slice 4); ores, fluids, the insanium chain, essence-to-item recipes (Slice 5); farmland behaviour, creative tab, farmland tint, Common config, the 10% fertilized essence, the fertilizers and the till recipe (MAA-2); the remaining config keys, the crop and essence tints (Slices 2 and 6); the four mod recipe families and Tinkers' Construct data (Gated families).

## MAA-1: Horizon 0.2.1 parity

The families Horizon 0.2.1 tested in game, as one slice: the six tier-6 crops, seeds, essences and cruxes, the crux growth gate, the bone-meal refusal, the harvest, the Insanium Farmland and essence, the five carried recipes and the Wither drop. Namespace: every id here is `mysticalagradditions:` (D4 = own-namespace). The slice spec is `docs/slices/maa-1.md` in the coordination repository; the first cell of each row is its id, which `tests/ingame-maa-1.sh` checks against.

| ID | Area | Feature | Status | Notes |
|---|---|---|---|---|
| C1 | Crops | Nether Star Crop block | Same | `mysticalagradditions:nether_star_crop` (`data/mysticalagradditions/sunrise/block/nether_star_crop.json`), ages 0-7, vanilla crop random tick. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW C1 ok` (line 116). Binds and reads back at `age=0` (line 4). |
| C2 | Crops | Dragon Egg Crop block | Same | `mysticalagradditions:dragon_egg_crop` (`data/mysticalagradditions/sunrise/block/dragon_egg_crop.json`), ages 0-7, vanilla crop random tick. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW C2 ok` (line 117). Binds and reads back at `age=0` (line 6). |
| C3 | Crops | Gaia Spirit Crop block | Same | `mysticalagradditions:gaia_spirit_crop` (`data/mysticalagradditions/sunrise/block/gaia_spirit_crop.json`), ages 0-7, vanilla crop random tick. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW C3 ok` (line 118). Binds and reads back at `age=0` (line 8). |
| C4 | Crops | Awakened Draconium Crop block | Same | `mysticalagradditions:awakened_draconium_crop` (`data/mysticalagradditions/sunrise/block/awakened_draconium_crop.json`), ages 0-7, vanilla crop random tick. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW C4 ok` (line 119). Binds and reads back at `age=0` (line 10); ripens to 7 over its crux from seed (lines 47-49). |
| C5 | Crops | Neutronium Crop block | Same | `mysticalagradditions:neutronium_crop` (`data/mysticalagradditions/sunrise/block/neutronium_crop.json`), ages 0-7, vanilla crop random tick. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW C5 ok` (line 120). Binds and reads back at `age=0` (line 12). |
| C6 | Crops | Nitro Crystal Crop block | Same | `mysticalagradditions:nitro_crystal_crop` (`data/mysticalagradditions/sunrise/block/nitro_crystal_crop.json`), ages 0-7, vanilla crop random tick. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW C6 ok` (line 121). Binds and reads back at `age=0` (line 14). |
| S1 | Seeds | Nether Star Seeds | Same | `mysticalagradditions:nether_star_seeds` with `place_block`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW S1 ok` (line 122). Plants `nether_star_crop` at `age=0` on insanium farmland (line 27); a stick plants nothing (line 33). |
| S2 | Seeds | Dragon Egg Seeds | Same | `mysticalagradditions:dragon_egg_seeds` with `place_block`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW S2 ok` (line 123). Plants `dragon_egg_crop` at `age=0` on plain farmland (line 28). |
| S3 | Seeds | Gaia Spirit Seeds | Same | `mysticalagradditions:gaia_spirit_seeds` with `place_block`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW S3 ok` (line 124). Plants `gaia_spirit_crop` at `age=0` on plain farmland (line 29). |
| S4 | Seeds | Awakened Draconium Seeds | Same | `mysticalagradditions:awakened_draconium_seeds` with `place_block`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW S4 ok` (line 125). Plants `awakened_draconium_crop` at `age=0` on plain farmland (line 30); again over its crux for the full line (line 46). |
| S5 | Seeds | Neutronium Seeds | Same | `mysticalagradditions:neutronium_seeds` with `place_block`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW S5 ok` (line 126). Plants `neutronium_crop` at `age=0` on plain farmland (line 31). |
| S6 | Seeds | Nitro Crystal Seeds | Same | `mysticalagradditions:nitro_crystal_seeds` with `place_block`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW S6 ok` (line 127). Plants `nitro_crystal_crop` at `age=0` on plain farmland (line 32). |
| E1 | Essences | Nether Star Essence | Same | `mysticalagradditions:nether_star_essence`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW E1 ok` (line 128). `give` holds 1 (line 17); a ripe crop broken by hand drops 1 essence + 1 seeds (line 57). |
| E2 | Essences | Dragon Egg Essence | Same | `mysticalagradditions:dragon_egg_essence`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW E2 ok` (line 129). `give` holds 1 (line 18); a ripe crop broken by hand drops 1 essence + 1 seeds (line 60). |
| E3 | Essences | Gaia Spirit Essence | Same | `mysticalagradditions:gaia_spirit_essence`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW E3 ok` (line 130). `give` holds 1 (line 19); a ripe crop broken by hand drops 1 essence + 1 seeds (line 63). |
| E4 | Essences | Awakened Draconium Essence | Same | `mysticalagradditions:awakened_draconium_essence`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW E4 ok` (line 131). `give` holds 1 (line 20); a ripe crop broken by hand drops 1 essence + 1 seeds (line 66). |
| E5 | Essences | Neutronium Essence | Same | `mysticalagradditions:neutronium_essence`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW E5 ok` (line 132). `give` holds 1 (line 21); a ripe crop broken by hand drops 1 essence + 1 seeds (line 69). |
| E6 | Essences | Nitro Crystal Essence | Same | `mysticalagradditions:nitro_crystal_essence`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW E6 ok` (line 133). `give` holds 1 (line 22); a ripe crop broken by hand drops 1 essence + 1 seeds (line 72). |
| X1 | Cruxes | Nether Star Crux block | Same | `mysticalagradditions:nether_star_crux` on the stone template, hardness 5.0, blast 10.0, needs a stone tool. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW X1 ok` (line 134). Binds (line 5); the crop over its own crux grows under random ticks (line 37); a wooden pickaxe drops nothing (`needs_stone_tool`, line 84). |
| X2 | Cruxes | Dragon Egg Crux block | Same | `mysticalagradditions:dragon_egg_crux` on the stone template, hardness 5.0, blast 10.0, needs a stone tool. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW X2 ok` (line 135). Binds (line 7); the crop over its own crux grows under random ticks (line 38). |
| X3 | Cruxes | Gaia Spirit Crux block | Same | `mysticalagradditions:gaia_spirit_crux` on the stone template, hardness 5.0, blast 10.0, needs a stone tool. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW X3 ok` (line 136). Binds (line 9); the crop over its own crux grows under random ticks (line 39). |
| X4 | Cruxes | Awakened Draconium Crux block | Same | `mysticalagradditions:awakened_draconium_crux` on the stone template, hardness 5.0, blast 10.0, needs a stone tool. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW X4 ok` (line 137). Binds (line 11); the crop over its own crux grows under random ticks (line 40). |
| X5 | Cruxes | Neutronium Crux block | Same | `mysticalagradditions:neutronium_crux` on the stone template, hardness 5.0, blast 10.0, needs a stone tool. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW X5 ok` (line 138). Binds (line 13); the crop over its own crux grows under random ticks (line 41). |
| X6 | Cruxes | Nitro Crystal Crux block | Same | `mysticalagradditions:nitro_crystal_crux` on the stone template, hardness 5.0, blast 10.0, needs a stone tool. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW X6 ok` (line 139). Binds (line 15); the crop over its own crux grows under random ticks (line 42). |
| XL1 | Cruxes | Nether Star Crux loot table | Same | `loot_table/blocks/nether_star_crux.json`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW XL1 ok` (line 140). An iron pickaxe drops 1 `nether_star_crux` (line 78). |
| XL2 | Cruxes | Dragon Egg Crux loot table | Same | `loot_table/blocks/dragon_egg_crux.json`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW XL2 ok` (line 141). An iron pickaxe drops 1 `dragon_egg_crux` (line 79). |
| XL3 | Cruxes | Gaia Spirit Crux loot table | Same | `loot_table/blocks/gaia_spirit_crux.json`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW XL3 ok` (line 142). An iron pickaxe drops 1 `gaia_spirit_crux` (line 80). |
| XL4 | Cruxes | Awakened Draconium Crux loot table | Same | `loot_table/blocks/awakened_draconium_crux.json`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW XL4 ok` (line 143). An iron pickaxe drops 1 `awakened_draconium_crux` (line 81). |
| XL5 | Cruxes | Neutronium Crux loot table | Same | `loot_table/blocks/neutronium_crux.json`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW XL5 ok` (line 144). An iron pickaxe drops 1 `neutronium_crux` (line 82). |
| XL6 | Cruxes | Nitro Crystal Crux loot table | Same | `loot_table/blocks/nitro_crystal_crux.json`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW XL6 ok` (line 145). An iron pickaxe drops 1 `nitro_crystal_crux` (line 83). |
| CL1 | Crops | Tier-6 crop loot tables (six) | Same | `loot_table/blocks/*_crop.json`, the 26.3 singular typed shape. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW CL1 ok` (line 146). `setblock … destroy` on a ripe `nether_star_crop`, the table path the hook does not hear, drops 1 essence + 1 seeds (line 76). |
| F1 | Farmland | Insanium Farmland block | Same | `insanium_farmland.json` on the farmland template, in `#minecraft:supports_crops`, `#minecraft:grows_crops` and `#minecraft:mineable/shovel`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW F1 ok` (line 147). Binds (line 16); `nether_star_seeds` plant on it, so it supports crops (line 27). |
| F2 | Farmland | Insanium Farmland loot table (silk touch gives itself, else dirt and a 25% essence) | Same | `loot_table/blocks/insanium_farmland.json`, the dirt entry with `minecraft:explosion_decay` as in 9.0.5. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW F2 ok` (line 148). Silk touch: 1 farmland, 0 dirt (line 86); 40 plain shovel breaks each drop dirt and no farmland (lines 87-88). |
| I1 | Items | Insanium Essence item | Same | `insanium_essence.json`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW I1 ok` (line 149). `give` holds 1 (line 23); 12 essence from 40 plain farmland breaks, in [1, 20] at 25% (lines 87, 89). Its own recipe is a Slice 5 row. |
| R1 | Recipes | Nether Star Seeds recipe | Differs | `recipe/nether_star_seeds.json`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW R1 ok` (line 150). 4 nether star + 4 essence + 1 wheat seeds craft 1 `nether_star_seeds`; a stick for the seeds crafts nothing (lines 91-92). Differs from 9.0.5 (F1, decision O1): 9.0.5 makes the seeds on Mystical Agriculture's Infusion Altar (`seeds_infusion`); its crafting variant `seeds_vanilla` is off by default and has the shape `MEM/ECE/MEM` with the insanium essence and the crop's crafting seed. The carried Horizon recipe is `MEM/ESE/MEM` with the crop's own essence and `minecraft:wheat_seeds`, circular in survival. Replaced by the infusion recipe when Mystical Agriculture's altar slice lands. |
| R2 | Recipes | Dragon Egg Seeds recipe | Differs | `recipe/dragon_egg_seeds.json`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW R2 ok` (line 151). 4 dragon scale + 4 essence + 1 wheat seeds craft 1 `dragon_egg_seeds`; a stick for the seeds crafts nothing (lines 93-94). Differs from 9.0.5 (F1, decision O1): 9.0.5 makes the seeds on Mystical Agriculture's Infusion Altar (`seeds_infusion`); its crafting variant `seeds_vanilla` is off by default and has the shape `MEM/ECE/MEM` with the insanium essence and the crop's crafting seed. The carried Horizon recipe is `MEM/ESE/MEM` with the crop's own essence and `minecraft:wheat_seeds`, circular in survival. Replaced by the infusion recipe when Mystical Agriculture's altar slice lands. |
| R3 | Recipes | Nether Star Crux recipe | Differs | `recipe/nether_star_crux.json`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW R3 ok` (line 152). 4 insanium essence + 2 nether star + 2 withering soul + diamond block craft 1 `nether_star_crux`; dirt for the diamond block crafts nothing (lines 95-96). Differs from 9.0.5 (F2, decision O2): 9.0.5 gates the recipe with `neoforge:conditions` `mysticalagriculture:crop_enabled`; the carried file has no condition, because Mystical Agriculture does not register that id yet and an unknown condition refuses the whole recipe load (engine-checks §11). At the default config every crop is enabled, so it loads as in 9.0.5. The `group` is dropped to match 9.0.5. Add the condition when Mystical Agriculture registers it. |
| R4 | Recipes | Dragon Egg Crux recipe | Differs | `recipe/dragon_egg_crux.json`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW R4 ok` (line 153). 4 insanium essence + 4 dragon scale + diamond block craft 1 `dragon_egg_crux`; dirt for the diamond block crafts nothing (lines 97-98). Dragon Scale has no survival source while D2 is Engine-blocked. Differs from 9.0.5 (F2, decision O2): 9.0.5 gates the recipe with `neoforge:conditions` `mysticalagriculture:crop_enabled`; the carried file has no condition, because Mystical Agriculture does not register that id yet and an unknown condition refuses the whole recipe load (engine-checks §11). At the default config every crop is enabled, so it loads as in 9.0.5. The `group` is dropped to match 9.0.5. Add the condition when Mystical Agriculture registers it. |
| R5 | Recipes | Insanium Farmland recipe | Same | `recipe/insanium_farmland.json`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW R5 ok` (line 154). Insanium essence + farmland craft 1 `insanium_farmland` (shapeless); dirt for the farmland crafts nothing (lines 99-100). |
| T1 | Tags | `c:storage_blocks/diamond` and the block tags the crops and farmland join | Same | `data/c/tags/` and `data/minecraft/tags/block/`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW T1 ok` (line 155). R3 and R4 take `minecraft:diamond_block` through `#c:storage_blocks/diamond` (line 101, from lines 95 and 97); seeds plant on insanium farmland through `#minecraft:supports_crops` (line 27). |
| W1 | Items | Withering Soul item | Same | `withering_soul.json`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW W1 ok` (line 156). `give` holds 1 (line 24); the Wither drops it (W2, line 107). |
| D1 | Items | Dragon Scale item | Same | `dragon_scale.json`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW D1 ok` (line 157). `give` holds 1 (line 25). The drop that makes it is row D2, Engine-blocked. |
| AS1 | Assets | Textures, models, block states and the English file load with no missing-texture line | Same | `assets/mysticalagradditions/`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW AS1 ok` (line 158). No game-log line names `mysticalagradditions:` with a missing-model, missing-texture or unknown-resource warning; the pattern is printed and self-checked (lines 113-114). |
| L1 | Logic | Six-crop table, tier-6 harvest counts and mob-drop rolls (`runtime.rs`) | Same | Pure logic, on the 14 unit tests in `src/runtime.rs` (`runtime::tests`: `the_six_crops_are_the_jars_tier_six_set`, `a_ripe_tier_six_crop_drops_one_essence_and_one_seed`, `growth_needs_the_matching_crux_two_blocks_below`, `a_wither_leaves_one_soul_under_the_configured_chance` and ten more), all passing under `cargo test` in `tools/gate.sh` on `2ec08a4`. `ROW L1 no check` (line 159) is expected: it has no in-game check. |
| G1 | Growth | Crux gate: a crop grows only with its own crux two blocks below | Same | `random_tick` returning `Flow::Cancel` without the crux (engine-checks family 3). In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW G1 ok` (line 160). Random tick speed 0 holds every cell for 300 ticks (line 35) and the planted crop for 100 (line 47); with stone two below, `nether_star_crop` stays at 0 while the six crux cells grow (lines 36-43). `SELFTEST=1` flips line 43 and fails. |
| G2 | Growth | Wrong-crux crop stays at its current age | Same | `random_tick` returning `Flow::Cancel` without the crux (engine-checks family 3). In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW G2 ok` (line 161). `nether_star_crop[age=3]` over `dragon_egg_crux` stays at 3 under random ticks (line 44). |
| B1 | Growth | Bone-meal refusal on tier-6 crops | Same | `BlockPart::is_valid_bonemeal_target` returning `Some(false)` (engine-checks family 2). In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW B1 ok` (line 162). With its crux: the age stays 0 and one bone meal is spent (line 52); without a crux: the age stays 0 and none is spent (line 53); wheat control grows (line 54); a ripe crop is not a target (line 55). |
| H1 | Drops | Ripe crop gives one essence and one seed, a young crop one seed | Same | `Hooks::loot_drops` replacing the rolled list with `runtime::harvest(age)` (engine-checks family 1). In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW H1 ok` (line 163). Ripe: 1 essence + 1 seeds by hand for all six (lines 57-72) and after the full seed-to-ripe line (line 50); young (`age=0`): no essence and 1 seeds for all six (lines 58-74); wheat control (line 75). `NEGATIVE=1` flips line 58 and fails. |
| W2 | Drops | Wither drops Withering Soul | Same | `living_drops`, which fires for the Wither (engine-checks family 4). In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW W2 ok` (line 164). 30 killed withers all died (line 105) and left 10 withering souls, in [2, 20] for binomial(30, 0.35) (lines 106-107); a zombie killed the same way leaves none (line 108). `DROPS_SELFTEST=1` flips line 107 and fails. |
| W3 | Drops | Withering Soul respects the `mob_drops` game rule | Same | `living_drops`, which fires for the Wither (engine-checks family 4). In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW W3 ok` (line 165). With `mob_drops false`, 5 killed withers all died and left no withering soul (lines 103-104). |
| D2 | Drops | Ender Dragon drops Dragon Scale | Engine-blocked | At Sunrise `814d486` the dragon fires `living_death` and `living_death_post` but not `living_drops`, and rolls no `loot_drops` (draft `docs/issues/dragon-living-drops.md` in the coordination repository, not filed; engine-checks family 4). D8 = `wait-engine`: no workaround is built. `ROW D2 ok` (line 166) in `tests/results/ingame-maa-1-2ec08a4.log` is a smoke check only (`/kill` removes the dragon immediately without a killing blow, leaving 0 `dragon_scale`, lines 110–111); the Engine-blocked status rests on the `814d486` source audit, and `maa-dragon-impl` will switch the check to lethal `damage` (`minecraft:generic_kill`) once `e-dragon` clears. |
| D3 | Drops | Dragon Scale drop count and chance | Engine-blocked | The rule exists in `runtime::mob_drops` (8 scales, unit test `an_ender_dragon_leaves_eight_scales_whatever_the_roll`) and the glue's dragon branch is built, but it is unreachable at the pin behind D2. `ROW D3 no check` (line 167) in `tests/results/ingame-maa-1-2ec08a4.log`. |

## MAA-2: Farmland behaviour, creative tab, tint, config and the 10% fertilized essence

The farmland behaviour of 9.0.5's `InfusedFarmlandBlock(ModCropTiers.SIX)`, its tier tint, the add-on's creative tab and its entries in the parent's tab, the Common config file with the three options whose behaviour exists, the 10% fertilized essence on a ripe tier-6 crop, the fertilizers on tier-6 crops and the `insanium_farmland_till` recipe. The slice spec is `docs/slices/maa-2.md` in the coordination repository. Every row is Untested until `maa-2-run`; `CF3` is Engine-blocked. The options owned by Mystical Agriculture (`fertilizedEssenceChance`, `requiresEffectiveFarmland`) use its defaults as constants (D-MAA2-B), so S2-1 stays Missing.

| ID | Area | Feature | Status | Notes |
|---|---|---|---|---|
| F3 | Farmland | Insanium Farmland is never trampled; fall damage still applies (`farmland_trample` cancel) | Untested | Was S2-4. `Hooks::farmland_trample` cancels for `insanium_farmland`; `fallOn` only skips the trample. Mystical Agriculture's listener does not cover this block. |
| F4 | Farmland | Dry-out and wetting: near water or rain, moisture 7; otherwise -1 per random tick, stopping at 0, never to dirt | Untested | Was half of S2-5. `BlockPart::random_tick` always cancels the template's own tick; pure `farm_rules::farmland_tick`. |
| F5 | Farmland | Counts as moist soil: `#minecraft:grows_crops`, `supports_crops`; moisture 7 is readable and a crop on it grows | Untested | Was half of S2-5. The tags are carried; no `is_fertile` Part is needed. |
| F6 | Farmland | A solid block above turns it to dirt (template behaviour, no base block) | Untested | New. Template behaviour, no code. |
| F7 | Farmland | Item tooltip "Tier: 6" in dark purple | Untested | New. `ItemPart::tooltip` with MA's `tooltip.mysticalagriculture.tier` key and `cropTier.mysticalagradditions.6`. |
| F8 | Farmland | Insanium essence converts vanilla farmland (moisture kept, one spent) and another tier's essence farmland (25% old essence pops) | Untested | New. `ItemPart::use_on` on `insanium_essence` (D-MAA2-D). Differs for the reverse direction (MA's inferium essence on insanium farmland does not convert) until MA has a farmland registry. |
| K1 | Client | Farmland tint `0xFF40005E`, block and item | Untested | Was half of S6-3. `VanillaTint::Constant` for the block; the item model's `minecraft:constant` tint. Tier 6's colour is `0x40005E`, not MA's `0x748E00`. |
| N1 | Creative | Tab `mysticalagradditions:creative_tab`, title "Mystical Agradditions", icon insanium essence, the 10 entries of `docs/slices/maa-2.md` §4.4 | Untested | Was half of S6-1. `data/mysticalagradditions/sunrise/creative_tab/creative_tab.json`. |
| N2 | Creative | The six tier-6 essences and seeds appear in MA's tab | Untested | Was half of S6-1. `build_creative_mode_tab_contents`, appended after MA's own entries (D-MAA2-E); order Differs, cosmetic. |
| H2 | Drops | Ripe tier-6 crop: 10% one `mysticalagriculture:fertilized_essence` on top of 1 essence + 1 seed | Untested | Was S2-3. Two-hook harvest (`block_drops`, `loot_drops` for explosions), chance a constant (D-MAA2-B). |
| H3 | Drops | Young tier-6 crop: never a fertilized essence; no second essence or seed on any farmland tier | Untested | Was S2-2. Tier 6 has no secondary drops, so no farmland-tier bonus exists to port. |
| G3 | Growth | Default config: either fertilizer on a tier-6 crop with its crux and below max age spends one and does not grow it; no crux or ripe, not spent | Untested | Was S2-6 (default). `ItemPart::use_on` on MA's two fertilizers; needs MA seam S1 (`#mysticalagriculture:addon_crops`). |
| G4 | Growth | `fertilizableTier6Crops = true`: fertilized essence adds 2-5 ages (cap 7); mystical fertilizer ripens at once; one spent | Untested | Was S2-6. Full parity through MA seam S1 and MAA's fertilizer Parts (D-MAA2-C). |
| CF1 | Config | `mysticalagradditions-common.toml`: written with defaults when missing, read at load, a changed value applies within about 2 s, a bad value is refused and logged | Untested | Was part of S6-4. `register_config` with a listener; pure `config::parse`. |
| CF2 | Config | `witheringSoulChance` (default 0.35, range 0-1) drives the Wither drop | Untested | Was part of S6-4. `runtime::mob_drops` takes the configured value (D-MAA2-A). |
| CF3 | Config | `dragonScalesAmount` (default 8, range 0-64) sets the dragon stack | Engine-blocked | Was part of S6-4. The dragon's death does not reach `living_drops` at the pin (D2, D3); unit-tested only. |
| R6 | Recipes | `insanium_farmland_till`: hoe + insanium essence + dirt gives insanium farmland, hoe worn by 1 | Untested | Was S6-7. Recipe type `mysticalagriculture:farmland_till`, registered by Mystical Agriculture; needs an MA build that contains MA-2. |
| A2 | Assets | English names and tooltip keys for everything MAA-2 adds | Untested | New. |
| AS2 | Assets | No missing model, texture or blockstate line naming `mysticalagradditions:` after MAA-2 | Untested | New. |
| L2 | Logic | The new pure rules' unit tests (`farm_rules`, `drops`, `fert_rules`, `config`, `runtime`, `seam`) | Untested | New. The tests are named in `docs/slices/maa-2.md` §5.1. |

## Slice 2: Growth and harvest

What is left of the growth and harvest logic after MAA-1 and MAA-2. S2-2 to S2-6 moved to the MAA-2 rows H3, H2, F3, F4, F5, G3 and G4.

| ID | Area | Feature | Status | Notes |
|---|---|---|---|---|
| S2-1 | Growth | `requiresEffectiveFarmland` option (default false) | Missing | Config-driven; needs the Common config. |

## Slice 3: Mob drops

All rows moved to MAA-1.

## Slice 4: Fuel, food and tools

The three item groups Horizon left out, six of each tier-6 crop.

| ID | Area | Feature | Status | Notes |
|---|---|---|---|---|
| S4-1 | Fuel | Six essence coal items (burn time) | Missing | `minecraft:cooking_fuel` item component (engine-checks family 6: available). Not carried by Horizon. |
| S4-2 | Fuel | Six essence coal blocks (burn time) | Missing | As above. |
| S4-3 | Food | Six essence apples (effects and `essenceAppleDuration`) | Missing | `minecraft:food` and `minecraft:consumable` components (engine-checks family 7: available). |
| S4-4 | Tools | Six essence paxels (mining of the shovel, axe and pickaxe tags) | Missing | `minecraft:tool` rules (engine-checks family 8: available). |
| S4-5 | Tools | Paxel strip, path and till | Missing | A workaround at the pin: item-class behaviour does not follow a template (engine-checks family 8). |
| S4-6 | Tools | Per-stack paxel break speed | Missing | `player_break_speed` or `item_attribute_modifier` (engine-checks family 8). |
| S4-7 | Recipes | Coal, apple and paxel recipes | Missing | Not carried by Horizon. |

## Slice 5: Materials, ores and fluids

The insanium chain, the essence-to-item recipes, worldgen and the molten fluids.

| ID | Area | Feature | Status | Notes |
|---|---|---|---|---|
| S5-1 | Items | Insanium Ingot | Missing | Needs the parent's `supremium_essence` and the `mysticalagriculture:infusion_crystals` tag. |
| S5-2 | Items | Insanium Gemstone | Missing | As above. |
| S5-3 | Items | Insanium Nugget | Missing | As above. |
| S5-4 | Blocks | Insanium Block | Missing | As above. |
| S5-5 | Recipes | Insanium Essence recipe | Missing | Needs the parent's `supremium_essence` and the infusion-crystal tag. |
| S5-6 | Recipes | Essence-to-item recipes (Nether Star Shard, Dragon Egg Chunk and the other four) | Missing | Use the parent's `*_essence` items by id and custom recipe types (engine-checks family 12: available). |
| S5-7 | Worldgen | Nether and End ore blocks | Missing | Template blocks; engine-checks family 10: available. |
| S5-8 | Worldgen | Configured and placed features and biome modifiers | Missing | Data-only; config gating is a workaround through a custom `LoadCondition`. |
| S5-9 | Fluids | Six molten fluids | Missing | `declare_world_fluid` with `bucket: true` (engine-checks family 9: available). |
| S5-10 | Fluids | Six molten buckets | Missing | As above. |

## Slice 6: Client, config and creative tab

The presentation and settings layer. S6-1 (creative tab), the farmland half of S6-3, the Common config file and S6-7 (the till recipe) moved to the MAA-2 rows N1, N2, K1, CF1-CF3 and R6.

| ID | Area | Feature | Status | Notes |
|---|---|---|---|---|
| S6-2 | Client | Crop flower tint (six crops) | Missing | `register_block_tint_sources` (engine-checks family 14: available). |
| S6-3 | Client | The essence item tints (the farmland tint is MAA-2 row K1) | Missing | `register_item_tint_sources`; the upstream source was not read in the MAA-2 pass. |
| S6-4 | Config | Common config keys of later slices (the four `generate*Ore` toggles, `essenceAppleDuration`) | Missing | Join `mysticalagradditions-common.toml` with their features; the file and its other three keys are MAA-2 rows CF1-CF3. |
| S6-5 | Data | Every recipe that uses a parent-mod serializer carries `neoforge:mod_loaded` | Missing | An unregistered serializer refuses the whole recipe load (engine-checks family 11, limit 1). |
| S6-6 | Data | Optional dependency on Mystical Agriculture and the load order | Missing | `[dependencies]` with `mod_api::if_installed!` (engine-checks family 16: available). |

## Gated families: other mods

Families that need a mod or data Sunrise may not have. They are counted, so the figure stays honest.

| ID | Area | Feature | Status | Notes |
|---|---|---|---|---|
| GT-1 | Recipes | Botania seed and crux recipes | Missing | Materials live in a mod not yet ported to Sunrise by this project; needs an optional dependency and `neoforge:mod_loaded` on each file. |
| GT-2 | Recipes | Avaritia seed and crux recipes | Missing | As above. |
| GT-3 | Recipes | Draconic Evolution seed and crux recipes | Missing | As above. |
| GT-4 | Recipes | Powah seed and crux recipes | Missing | As above. |
| GT-5 | Compat | Tinkers' Construct material, casting and melting data | Missing | Not portable: Tinkers' Construct is not available on Sunrise. |

## Multiplayer: a dedicated test server

Behaviour that only shows with a server and two clients.

| ID | Area | Feature | Status | Notes |
|---|---|---|---|---|
| MP-1 | Server | Crux-gated growth runs on the server only | Missing | Depends on Slice 2. |
| MP-2 | Server | Harvest and Wither drops roll once, on the server | Missing | Depends on MAA-1 and Slice 2. |
| MP-3 | Server | A second client sees the crop age and the farmland | Missing | Depends on MAA-1 and Slice 2. |
| MP-4 | Server | Insanium Farmland survives a second player's jump | Missing | Depends on Slice 2. |
| MP-5 | Server | Common config applies on a dedicated test server | Missing | Depends on Slice 6. |
| MP-6 | Client | Tints draw on a client that joins late | Missing | Depends on Slice 6. |
