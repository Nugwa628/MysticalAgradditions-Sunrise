# Licence provenance

- Mod: `mysticalagradditions` — original: <https://github.com/BlakeBr0/MysticalAgradditions> (Mystical Agradditions).
- Original author(s): BlakeBr0.
- Original jar the Horizon port was written against: `MysticalAgradditions-1.21.1-8.0.15.jar`, which declares **MIT (its `META-INF/neoforge.mods.toml` declares `license="MIT"`)**.
- Copyright of the original: Copyright (c) 2018 BlakeBr0. `LICENSE` carries that one line above the MIT permission text.
- Parity baseline of this Sunrise port: Mystical Agradditions `9.0.5` (Minecraft `26.1.2`, upstream branch `26.1`, MIT).
- Slice 3 (insanium chain) carries the 9.0.5 recipes, loot tables, tags, textures, models and English names of the insanium, nether star shard and dragon egg chunk items and blocks from upstream commit `f3765383be0705f4fa6f7eccddf268c4219e2f47` (MIT), with namespaces and the loot-table shape adapted.
- Slice 4 (essence coal and apples) carries the 9.0.5 textures, models, block states, item definitions, loot tables, tags, recipes and English names of the six essence coals, coal blocks and apples from upstream commit `f3765383be0705f4fa6f7eccddf268c4219e2f47` (MIT), with namespaces and the loot-table shape adapted, and the English line for `tooltip.cucumber.hold_shift_for_info` from Cucumber (BlakeBr0, MIT; a lang string only, no code).
- Some carried crop-stage, seed and essence models come from the parent mod, Mystical Agriculture by BlakeBr0 (<https://github.com/BlakeBr0/MysticalAgriculture>, MIT, jar `MysticalAgriculture-1.21.1-8.0.29.jar`), re-pointed into the `mysticalagradditions` namespace (`tools/carry_content.py`).
- Cucumber (BlakeBr0, MIT): no code is carried; only the one English tooltip string named above.

## Where this port comes from

This is a Sunrise port of AdLf0208's Horizon port of Mystical Agradditions
(<https://github.com/AdLf0208/mystical_agradditions>, `0.2.1`, head `30d17d5`, MIT), itself a
clean-room Rust rewrite from the mod's behaviour. `src/runtime.rs` is that port's file, unchanged.
The Horizon port's notes, findings, validation log and game glue are archived in `docs/horizon/`.
This port is distributed under MIT (`LICENSE`).

`LICENSE` and this file sit at the repository root, and the Sunrise packer carries both into the
`.smod`.
