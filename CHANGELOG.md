# 0.1.0-alpha.1 (Unreleased)

Not yet released: no tag exists. The manifests already read `0.1.0-alpha.1`, so `cargo sunrise-mod release
0.1.0-alpha.1` is the first release; pre-release versions follow SemVer (`0.1.0-alpha.2`, then `0.1.0-beta.1`).
Targets game 26.3 on Sunrise Dev `814d486a73389a36d02a4e5b1e04e43edd13a439`, the pin in `sunrise-mod.toml`.

Requires Mystical Agriculture (`mysticalagriculture >= 0.1.0-alpha.1`, decision D4: the add-on keeps its own
namespace and uses the parent mod's items by id). Release and install Mystical Agriculture first.

First Sunrise scaffold of Mystical Agradditions, carried over from AdLf0208's Horizon 0.2.1 port:

- Six tier-6 crops (Nether Star, Dragon Egg, Gaia Spirit, Awakened Draconium, Neutronium, Nitro Crystal) with their
  crop blocks, seeds, essences and cruxes.
- Insanium Essence and Insanium Farmland, and five recipes.
- The Dragon Scale and Withering Soul items, with the drop rules as a unit-tested runtime (`src/runtime.rs`).
- `LICENSE` and `LICENSE-NOTICE.md` (MIT, BlakeBr0 and the Horizon port) travel in the package.
- Registry page (`page.toml`, `icon.png`) and the release workflow (`.github/workflows/sunrise-release.yml`).

Known gaps: the crux-gated growth and the harvest are not ported to Sunrise; the Wither's Withering Soul drop is not
wired up; nothing drops the Dragon Scale, so the Ender Dragon leaves none.
