# Parity audit: Mystical Agradditions

**Parity: 52%** (64 of 122 rows are Same). The MAA-1 rows rest on the in-game run of `2ec08a4` (see Evidence); the MAA-2 rows rest on the in-game run of `e426c33` (`CF3` is Engine-blocked); the MAA-3 rows are Missing until its run; every other row is still Missing (or Engine-blocked where the engine audit says so). The 23 coverage families of the Horizon port are split here per item group and re-counted as each slice lands. Every table row has an id in its first cell (`MAA-1`, `MAA-2` and `MAA-3` rows use the ids of `docs/slices/maa-1.md`, `docs/slices/maa-2.md` and `docs/slices/maa-3.md`; the others are `S<slice>-<n>`, `GT-<n>` and `MP-<n>`).

Same 64 · Differs 3 · Missing 52 · Untested 0 · Engine-blocked 3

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
- MAA-2 in game: `tests/ingame-maa-2.sh`, offscreen singleplayer, commit `e426c33` with `mysticalagriculture@5040e72` (MA-2 with its `ma-2-run` log, and seam S1): exit 0, every checked MAA-2 ROW line `ok` (L2 and CF3 `no check`), `RESULT pass=104 fail=0 skip=0`. The log is `tests/results/ingame-maa-2-e426c33.log`; each MAA-2 row cites its ROW line and the check lines behind it. The fail-capable modes on the same commit each exit 1, failing only at their injection points, and their logs are kept: `SELFTEST=1` (`tests/results/ingame-maa-2-e426c33-selftest.log`, F3 F4 H2 G3 R6 K1 N1 at lines 21, 26, 73, 103, 115, 135, 140; `INJECT SELFTEST=1 armed=7 failed=7`, `RESULT pass=97 fail=7 skip=0`); `NEGATIVE=1` (`…-negative.log`, F8 at line 62; `INJECT NEGATIVE=1 armed=1 failed=1`, `RESULT pass=103 fail=1 skip=0`); `DROPS_SELFTEST=1` (`…-drops-selftest.log`, CF2 at line 126; `INJECT DROPS_SELFTEST=1 armed=1 failed=1`, `RESULT pass=103 fail=1 skip=0`). The screenshots the K1 and F7 rows cite are `tests/results/maa2-*.png`. MAA-1 regression on the same commit and MA: `tests/results/ingame-maa-1-e426c33.log`, `RESULT pass=95 fail=0 skip=0`.
- Unit tests: the 17 rules tests in `src/runtime.rs` (SHA-256 `7d7b5feebfba51b47fe4a988a3051be920ef93442e46b0749d8347c1bf60bf7f` after the narrow D-MAA2-A `MobTuning` edit, up from `ce7b1312…4382`) plus the Slice 2 pure-rule tests in `farm_rules`, `drops`, `fert_rules`, `config`, `client`, and `seam` run with `cargo test` (62 passed, 1 ignored); they cover the pure logic only and make only the pure-logic rows L1/L2 Same, never a hook row.
- Multiplayer rows are checked on a dedicated test server with two clients.
- Run `python3 tools/parity_counts.py` for the figures below.

Coverage family to slice: crops, seeds, essences, cruxes, bone meal, insanium farmland, insanium essence, the five carried recipes, the Wither and the Ender Dragon (MAA-1); coal, apples, paxels (Slice 4); ores, fluids (Slice 5); the insanium chain, tier-6 seed infusion and essence-to-item recipes (MAA-3); farmland behaviour, creative tab, farmland tint, Common config, the 10% fertilized essence, the fertilizers and the till recipe (MAA-2); the remaining config keys, the crop and essence tints (Slices 2 and 6); the four mod recipe families and Tinkers' Construct data (Gated families).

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
| CL1 | Crops | Tier-6 crop loot tables (six) | Same | `loot_table/blocks/*_crop.json`, the 26.3 singular typed shape. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW CL1 ok` (line 146). `setblock … destroy` on a ripe `nether_star_crop` drops 1 essence + 1 seeds (line 76); since MAA-2, `block_drops` also hears `setblock … destroy`, so the carried loot tables now serve `/loot` directly. |
| F1 | Farmland | Insanium Farmland block | Same | `insanium_farmland.json` on the farmland template, in `#minecraft:supports_crops`, `#minecraft:grows_crops` and `#minecraft:mineable/shovel`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW F1 ok` (line 147). Binds (line 16); `nether_star_seeds` plant on it, so it supports crops (line 27). |
| F2 | Farmland | Insanium Farmland loot table (silk touch gives itself, else dirt and a 25% essence) | Same | `loot_table/blocks/insanium_farmland.json`, the dirt entry with `minecraft:explosion_decay` as in 9.0.5. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW F2 ok` (line 148). Silk touch: 1 farmland, 0 dirt (line 86); 40 plain shovel breaks each drop dirt and no farmland (lines 87-88). |
| I1 | Items | Insanium Essence item | Same | `insanium_essence.json`. In `tests/results/ingame-maa-1-2ec08a4.log`: `ROW I1 ok` (line 149). `give` holds 1 (line 23); 12 essence from 40 plain farmland breaks, in [1, 20] at 25% (lines 87, 89). Its own recipe is a Slice 5 row. |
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

> `R1` and `R2` (the Horizon grid seed recipes, which `docs/slices/maa-3.md` §2.4 deletes, D-MAA3-D) are replaced by `SI1` and `SI2` in the MAA-3 section; the 9.0.5 Infusion Altar recipes are the parity target. Their MAA-1 evidence stays in `tests/results/ingame-maa-1-2ec08a4.log` as history.

## MAA-2: Farmland behaviour, creative tab, tint, config and the 10% fertilized essence

The farmland behaviour of 9.0.5's `InfusedFarmlandBlock(ModCropTiers.SIX)`, its tier tint, the add-on's creative tab and its entries in the parent's tab, the Common config file with the three options whose behaviour exists, the 10% fertilized essence on a ripe tier-6 crop, the fertilizers on tier-6 crops and the `insanium_farmland_till` recipe. The slice spec is `docs/slices/maa-2.md` in the coordination repository. The rows rest on `tests/results/ingame-maa-2-e426c33.log` (see Evidence); `CF3` is Engine-blocked. The options owned by Mystical Agriculture (`fertilizedEssenceChance`, `requiresEffectiveFarmland`) use its defaults as constants (D-MAA2-B), so S2-1 stays Missing.

| ID | Area | Feature | Status | Notes |
|---|---|---|---|---|
| F3 | Farmland | Insanium Farmland is never trampled; fall damage still applies (`farmland_trample` cancel) | Same | `Hooks::farmland_trample` cancels for `insanium_farmland`; `fallOn` only skips the trample (Mystical Agriculture's listener does not cover this block). In `tests/results/ingame-maa-2-e426c33.log`: `ROW F3 ok` (line 149). A survival player landing from 4 blocks leaves `insanium_farmland[moisture=7]` (line 21) and still takes fall damage, health 20 -> 19 with `natural_health_regeneration false` (lines 20, 22); the same landing tramples vanilla farmland to dirt (line 23). `SELFTEST=1` flips line 21 and fails. |
| F4 | Farmland | Dry-out and wetting: near water or rain, moisture 7; otherwise -1 per random tick, stopping at 0, never to dirt | Same | `BlockPart::random_tick` always cancels the template's own tick; pure `farm_rules::farmland_tick`. In `tests/results/ingame-maa-2-e426c33.log`: `ROW F4 ok` (line 150). At `random_tick_speed 1000` for 300 ticks with no water, moisture 7 dries to 0 (line 25) and moisture 0 stays farmland (line 26) while vanilla farmland turns to dirt (line 27); 3 blocks from water it is wetted to 7 (line 28). `SELFTEST=1` flips line 26 and fails. |
| F5 | Farmland | Counts as moist soil: `#minecraft:grows_crops`, `supports_crops`; moisture 7 is readable and a crop on it grows | Same | The tags are carried; no `is_fertile` Part is needed. In `tests/results/ingame-maa-2-e426c33.log`: `ROW F5 ok` (line 151). All eight `moisture` states bind and read back (lines 4-11; an unknown id is refused, line 12); it is in `#minecraft:grows_crops` and `#minecraft:supports_crops`, stone in neither (lines 32-35); `nether_star_crop` over its crux on it grows, and the farmland stays at moisture 7 (lines 36-38). |
| F6 | Farmland | A solid block above turns it to dirt (template behaviour, no base block) | Same | Template behaviour, no code. In `tests/results/ingame-maa-2-e426c33.log`: `ROW F6 ok` (line 152). A stone block set above insanium farmland turns it to dirt (line 29), as above vanilla farmland (line 30). |
| F7 | Farmland | Item tooltip "Tier: 6" in dark purple | Same | `ItemPart::tooltip` with MA's `tooltip.mysticalagriculture.tier` key and `cropTier.mysticalagradditions.6`. In `tests/results/ingame-maa-2-e426c33.log`: `ROW F7 ok` (line 153). Pass criterion written before the capture: hovering the item shows at least 4 pixels of 0xAA00AA. The hover (a drag from an empty slot onto the hotbar slot) shows 135 dark-purple pixels for insanium farmland, 0 for a stick; MA's inferium farmland shows its yellow tier line (lines 48-51; `tests/results/maa2-tooltip-0.png`, `-1.png`, `-2.png`). |
| F8 | Farmland | Insanium essence converts vanilla farmland (moisture kept, one spent) and another tier's essence farmland (25% old essence pops) | Same | `ItemPart::use_on` on `insanium_essence` (D-MAA2-D). In `tests/results/ingame-maa-2-e426c33.log`: `ROW F8 ok` (line 154). On vanilla farmland and on MA's inferium farmland: converted, moisture 5 kept, one essence spent (lines 57-60); on insanium farmland and on dirt: unchanged, not spent (lines 61-64); 80 conversions of inferium farmland pop 23 inferium essence, in [8, 32] at 25% (lines 65-68). `NEGATIVE=1` flips line 62 and fails. The reverse direction (MA's inferium essence on insanium farmland does not convert) Differs until MA has a farmland registry; this row covers the forward direction only. |
| K1 | Client | Farmland tint `0xFF40005E`, block and item | Same | `VanillaTint::Constant` for the block; the item model's `minecraft:constant` tint. Tier 6's colour is `0x40005E`, not MA's `0x748E00`. In `tests/results/ingame-maa-2-e426c33.log`: `ROW K1 ok` (line 155). Pass criterion written before the capture: insanium G < 0.3 x vanilla G and B > G, vanilla R > G > B. Hotbar item: insanium RGB 25 1 18, vanilla 97 70 49 (lines 53-55; `tests/results/maa2-hotbar-tint.png`); the block seen from above: insanium RGB 22 1 7, vanilla 83 46 17 (lines 133-135; `tests/results/maa2-farmland-tint.png`). `SELFTEST=1` flips line 135 and fails. |
| N1 | Creative | Tab `mysticalagradditions:creative_tab`, title "Mystical Agradditions", icon insanium essence, the 10 entries of `docs/slices/maa-2.md` §4.4 | Same | `data/mysticalagradditions/sunrise/creative_tab/creative_tab.json`. In `tests/results/ingame-maa-2-e426c33.log`: `ROW N1 ok` (line 156). The Building Blocks control tab is found (line 139); a tab lists this add-on's items first, the 10 ids of 9.0.5 in order (lines 137, 140-141); the title key reads "Mystical Agradditions" (line 43). `SELFTEST=1` flips line 140 and fails. |
| N2 | Creative | The six tier-6 essences and seeds appear in MA's tab | Differs | `build_creative_mode_tab_contents`, appended after MA's own entries (D-MAA2-E): the position Differs from 9.0.5, cosmetic. In `tests/results/ingame-maa-2-e426c33.log`: `ROW N2 ok` (line 157). MA's tab holds all six tier-6 essences and seeds (line 142) and its own `inferium_essence` (line 143). |
| H2 | Drops | Ripe tier-6 crop: 10% one `mysticalagriculture:fertilized_essence` on top of 1 essence + 1 seed | Same | Two-hook harvest (`block_drops`, `loot_drops` for explosions), chance a constant (D-MAA2-B). In `tests/results/ingame-maa-2-e426c33.log`: `ROW H2 ok` (line 158). `mysticalagriculture:fertilized_essence` resolves (line 13). 400 ripe crops on insanium, inferium and vanilla farmland each drop exactly 400 essence and 16..64 fertilized essence (40, 43, 38) for binomial(400, 0.1) (lines 70-81); 5 hand breaks drop 1 essence + 1 seeds each (lines 84-88); wheat control drops wheat and no fertilized essence (lines 89-90); five TNT blasts drop 9 essence through the `loot_drops` path (lines 91-96). `SELFTEST=1` flips line 73 and fails. |
| H3 | Drops | Young tier-6 crop: never a fertilized essence; no second essence or seed on any farmland tier | Same | Tier 6 has no secondary drops, so no farmland-tier bonus exists to port. In `tests/results/ingame-maa-2-e426c33.log`: `ROW H3 ok` (line 159). 400 ripe crops drop exactly 400 seeds on each soil (lines 72, 76, 80); 100 young crops drop 100 seeds, 0 essence, 0 fertilized essence (line 82). |
| G3 | Growth | Default config: either fertilizer on a tier-6 crop with its crux and below max age spends one and does not grow it; no crux or ripe, not spent | Same | `ItemPart::use_on` on MA's two fertilizers, through MA seam S1 (`#mysticalagriculture:addon_crops`). In `tests/results/ingame-maa-2-e426c33.log`: `ROW G3 ok` (line 160). `mystical_fertilizer` resolves (line 14). At the default config either fertilizer on a young crop with its crux spends one and does not grow it (lines 98-99); with no crux or on a ripe crop it is not spent (lines 100-102); wheat control grows 2..5 (line 103); back to false by live reload it holds again (line 112). `SELFTEST=1` flips line 103 and fails. |
| G4 | Growth | `fertilizableTier6Crops = true`: fertilized essence adds 2-5 ages (cap 7); mystical fertilizer ripens at once; one spent | Same | Full parity through MA seam S1 and MAA's fertilizer Parts (D-MAA2-C). In `tests/results/ingame-maa-2-e426c33.log`: `ROW G4 ok` (line 161). With `fertilizableTier6Crops = true`: fertilized essence adds 2 ages and is spent (lines 105-106), caps at 7 from age 5 (line 108); mystical fertilizer ripens at once (line 109); no crux or ripe: unchanged, not spent (lines 110-111). |
| CF1 | Config | `mysticalagradditions-common.toml`: written with defaults when missing, read at load, a changed value applies within about 2 s, a bad value is refused and logged | Same | `register_config` with a listener; pure `config::parse`. The pinned client installs no `log` backend, so the listener also writes a refusal to stderr, which reaches the game log. In `tests/results/ingame-maa-2-e426c33.log`: `ROW CF1 ok` (line 162). Written with the defaults `0.35 8 false` under `[General]` when missing (lines 16-18); a changed value applies while the game runs (line 107); `witheringSoulChance = 7` is refused with a log line naming the file (lines 127-128) and the previous 0.0 still holds (line 130). |
| CF2 | Config | `witheringSoulChance` (default 0.35, range 0-1) drives the Wither drop | Same | `runtime::mob_drops` takes the configured value (D-MAA2-A). In `tests/results/ingame-maa-2-e426c33.log`: `ROW CF2 ok` (line 163). At 1.0, 10 killed withers leave exactly 10 souls and a zombie none (lines 121-124); at 0.0, 10 withers leave none (lines 125-126). `DROPS_SELFTEST=1` flips line 126 and fails. |
| CF3 | Config | `dragonScalesAmount` (default 8, range 0-64) sets the dragon stack | Engine-blocked | Was part of S6-4. The dragon's death does not reach `living_drops` at the pin (D2, D3); unit-tested only. |
| R6 | Recipes | `insanium_farmland_till`: hoe + insanium essence + dirt gives insanium farmland, hoe worn by 1 | Same | Recipe type `mysticalagriculture:farmland_till`, registered by Mystical Agriculture (MA-2). In `tests/results/ingame-maa-2-e426c33.log`: `ROW R6 ok` (line 165). A wooden hoe + insanium essence + dirt make insanium farmland, the hoe stays at damage 1 and the farmland reaches the inventory (lines 114-116); a hoe at damage 58 is used up (lines 117-118); no hoe, nothing (line 119). `SELFTEST=1` flips line 115 and fails. |
| A2 | Assets | English names and tooltip keys for everything MAA-2 adds | Same | In `tests/results/ingame-maa-2-e426c33.log`: `ROW A2 ok` (line 166). `give` names "Insanium Farmland" (line 40, stick control line 41); the tier keys read "Tier: 6" (line 42); the tab title key reads "Mystical Agradditions" (line 43). |
| AS2 | Assets | No missing model, texture or blockstate line naming `mysticalagradditions:` after MAA-2 | Same | In `tests/results/ingame-maa-2-e426c33.log`: `ROW AS2 ok` (line 167). The game log names the mod as started (line 146) and has no missing-model, missing-texture, unknown-resource or blockstate line for `mysticalagradditions` (line 147); the pattern is printed and self-checked (line 145). |
| L2 | Logic | The new pure rules' unit tests (`farm_rules`, `drops`, `fert_rules`, `config`, `runtime`, `seam`) | Same | Pure logic, on the unit tests named in `docs/slices/maa-2.md` §5.1 (`farm_rules`, `drops`, `fert_rules`, `config`, `runtime`, `seam`), all passing under `cargo test` in `tools/gate.sh` on `e426c33`: `test result: ok. 62 passed; 0 failed; 1 ignored` (the ignored one needs an MA checkout). `ROW L2 no check` (line 168) in `tests/results/ingame-maa-2-e426c33.log` is expected: it has no in-game check. |

## MAA-3: The insanium chain, tier-6 seed infusion and the essence-to-item recipes

The insanium block, ingot block, gemstone block, ingot, nugget and gemstone, the nether star shard and dragon egg chunk, their recipes, the nether star and dragon egg seeds on Mystical Agriculture's Infusion Altar (replacing the Horizon grid recipes), the four recipes that stay dormant until Mystical Agriculture registers `supremium_essence`, `supremium_block` and `blank_skull`, the tags, the 18-entry creative tab and the English names. Coal, apples (MAA-4), paxels (MAA-5), ores and fluids (MAA-6) and the four mod-gated crops' recipes (`GT-1` to `GT-4`) are not here. The slice spec is `docs/slices/maa-3.md` in the coordination repository. Nothing has run: every row is Missing at the seam.

| ID | Area | Feature | Status | Notes |
|---|---|---|---|---|
| BL1 | Blocks | Insanium Block: stone 4.0/6.0, drops itself, no tool needed, pickaxe | Missing | Moves from S5-4 (part). `block/insanium_block.json`, `loot_table/blocks/insanium_block.json`. |
| BL2 | Blocks | Insanium Ingot Block: METAL 5.0/6.0, drops itself, no tool needed | Missing | Moves from S5-4 (part). `block/insanium_ingot_block.json` on the `iron_block` template. |
| BL3 | Blocks | Insanium Gemstone Block: as BL2 | Missing | Moves from S5-4 (part). `block/insanium_gemstone_block.json`. |
| M1 | Items | Insanium Ingot | Missing | Moves from S5-1. `item/insanium_ingot.json` on the `iron_ingot` template. |
| M2 | Items | Insanium Nugget | Missing | Moves from S5-3. `item/insanium_nugget.json` on the `iron_nugget` template. |
| M3 | Items | Insanium Gemstone | Missing | Moves from S5-2. `item/insanium_gemstone.json`. |
| M4 | Items | Nether Star Shard | Missing | New in MAA-3. `item/nether_star_shard.json`. |
| M5 | Items | Dragon Egg Chunk | Missing | New in MAA-3. `item/dragon_egg_chunk.json`. |
| R7 | Recipes | `insanium_ingot`, `insanium_gemstone` from the prosperity item + 2 essence | Missing | Moves from S5-1 and S5-2 (recipes). Shapeless, `docs/slices/maa-3.md` §2.2. |
| R8 | Recipes | Block packing (3), block uncrafting (3), ingot uncraft to nuggets, nuggets recraft | Missing | Moves from S5-4 (recipes). |
| R9 | Recipes | `insanium_essence`, `insanium_essence_uncraft`, `insanium_block_combine`: dormant until MA registers `supremium_essence` and `supremium_block` | Missing | Moves from S5-5. Behind `neoforge:registered` (D-MAA3-B); Differs until MA ships the items or CG1 shows the affirmative leg. |
| R10 | Recipes | `nether_star` (3 shards), `dragon_egg` (3 chunks), `wither_skeleton_skull` (3 souls to 3 skulls) | Missing | Moves from S5-6 (part); new. |
| R11 | Recipes | Essence to item: `nether_star_shard`, `dragon_egg_chunk` | Missing | Moves from S5-6. Nine essences each. |
| R12 | Recipes | `dragon_head`: dormant until MA registers `blank_skull` | Missing | Moves from S5-6 (part). Behind `neoforge:registered` (D-MAA3-B). |
| SI1 | Recipes | Nether star seeds on the Infusion Altar (`prosperity_seed_base` + `[nether_star, nether_star_essence]` x4) | Missing | Replaces R1. `mysticalagriculture:infusion` type from this namespace (§2.4). |
| SI2 | Recipes | Dragon egg seeds on the altar (`dragon_scale`, `dragon_egg_essence`) | Missing | Replaces R2. No survival source for `dragon_scale` while D2 is Engine-blocked. |
| IE1 | Cross-mod | A crafted `*_seeds` plants on insanium farmland; the Horizon grid seed recipes no longer craft | Missing | New. D-MAA3-D deletes `recipe/nether_star_seeds.json` and `recipe/dragon_egg_seeds.json`. |
| CG1 | Cross-mod | `neoforge:registered` gate: a present MA item enables a file, an absent one drops it, and the recipe load stays clean | Missing | New. Gates the four §2.3 files (§3 ED). |
| T2 | Tags | `c:ingots/insanium`, `c:nuggets/insanium`, `c:gems/insanium`, `c:storage_blocks/insanium_{essence,ingot,gemstone}` (item and block) | Missing | New. |
| T3 | Tags | `mineable/pickaxe` for the three blocks; `needs_stone_tool` (ingot block), `needs_iron_tool` (gemstone block) | Missing | New. The `needs_*` tags are inert because the blocks are tool-free (D-MAA3-C). |
| N3 | Creative | The 18 entries of `docs/slices/maa-3.md` §2.5 | Missing | New. MAA-2's tab had 10. |
| A3 | Assets | English names for every new id | Missing | New. |
| AS3 | Assets | No missing model, texture or blockstate line naming `mysticalagradditions:` | Missing | New. |
| L3 | Logic | The data-shape and seam unit tests (`docs/slices/maa-3.md` §6.1) | Missing | New. `src/data_shape.rs` and `src/seam.rs`. |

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

The insanium chain and the essence-to-item recipes moved to MAA-3 (`S5-1` to `S5-6` are replaced by the MAA-3 rows `BL1` to `BL3`, `M1` to `M5`, `R7` to `R12`); worldgen and the molten fluids remain here.

| ID | Area | Feature | Status | Notes |
|---|---|---|---|---|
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
