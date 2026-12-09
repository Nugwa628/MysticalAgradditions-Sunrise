# 0.1.0-alpha.1 (Unreleased)

Not yet released: no tag exists. The manifests already read `0.1.0-alpha.1`, so `cargo sunrise-mod release
0.1.0-alpha.1` is the first release; pre-release versions follow SemVer (`0.1.0-alpha.2`, then `0.1.0-beta.1`).
Targets game 26.3 on Sunrise Dev `814d486a73389a36d02a4e5b1e04e43edd13a439`, the pin in `sunrise-mod.toml`.

Requires Mystical Agriculture (`mysticalagriculture >= 0.1.0-alpha.1`, decision D4: the add-on keeps its own
namespace and uses the parent mod's items by id). Release and install Mystical Agriculture first.

First Sunrise release of Mystical Agradditions (Slice 1, Horizon 0.2.1 parity):

- Six tier-6 crops (Nether Star, Dragon Egg, Gaia Spirit, Awakened Draconium, Neutronium, Nitro Crystal) with their
  crop blocks, seeds, essences, cruxes, crux-gated random-tick growth, bone-meal refusal, and tier-6 harvest drops.
- Insanium Essence and Insanium Farmland (with silk-touch and `explosion_decay` dirt/essence loot table), and five recipes.
- The Dragon Scale and Withering Soul items, with the Wither's 35% Withering Soul drop wired via `living_drops`
  (honouring `minecraft:mob_drops`) and the pure drop rules tested in `src/runtime.rs`.
- `LICENSE` and `LICENSE-NOTICE.md` (MIT) travel in the package.
- Registry page (`page.toml`, `icon.png`) and the release workflow (`.github/workflows/sunrise-release.yml`).

Slice 2 (farmland behaviour, creative tab, tint, config and the Fertilized Essence drop):

- `insanium_farmland_till`: hoe + Insanium Essence + dirt tills to Insanium Farmland (Mystical Agriculture's
  `farmland_till` recipe kind), carried verbatim from 9.0.5.
- The Mystical Agradditions creative tab (`mysticalagradditions:creative_tab`) and the Insanium Farmland item's
  constant tint (`0x40005E`).

Known gaps: the Ender Dragon's Dragon Scale drop is Engine-blocked at Sunrise `814d486` (`living_drops` does not fire
for the dragon), so the Dragon Scale item has no survival drop yet.
