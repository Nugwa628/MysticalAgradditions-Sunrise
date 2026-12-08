//! Mystical Agradditions for Sunrise: the six tier-6 crops and the two mob drops.
//!
//! Upstream (Mystical Agradditions 9.0.5 on Mystical Agriculture 9.0.12) is `MysticalCropBlock`
//! from the parent Mystical Agriculture: a crop on the wheat template whose `canGrow` needs the
//! crop's own crux two blocks below, whose bone meal never grows it, and whose `getDrops`
//! returns the tier's essence and seeds. `MobDropHandler` adds the Wither's `withering_soul`
//! and the Ender Dragon's `dragon_scale`. The rules (the six-crop table, the crux gate, the
//! tier-6 harvest counts, the two drop rolls) live in [`runtime`], AdLf0208's Horizon port
//! 0.2.1 module unchanged, with no `mod_api` types, so `cargo test` exercises them without the
//! game. [`support`] is the glue: one block Part, the loot hook and the mob-drop hook.
//!
//! | Upstream moment | here |
//! |---|---|
//! | `MysticalCropBlock.randomTick` | [`BlockPart::random_tick`](mod_api::BlockPart::random_tick) → `Flow::Cancel` skips the wheat template's tick |
//! | `MysticalCropBlock.isValidBonemealTarget` | [`BlockPart::is_valid_bonemeal_target`](mod_api::BlockPart::is_valid_bonemeal_target) on the crops' own Part |
//! | `MysticalCropBlock.isBonemealSuccess` | [`BlockPart::is_bonemeal_success`](mod_api::BlockPart::is_bonemeal_success) on the same Part |
//! | `MysticalCropBlock.getDrops` | [`Hooks::loot_drops`]: a global hook; the broken block is `event.context.block` |
//! | `MobDropHandler.onLivingDrops` | [`Hooks::living_drops`]: the entity's whole collected drop list |
//!
//! At Sunrise `814d486` the Ender Dragon's death does not dispatch `living_drops`, so its
//! `dragon_scale` branch is kept but has no source there.
//!
//! The carried content is declared by this same package, so `register` resolves the six
//! crops' blocks and items, the two drop items, and attaches the Part to each crop block; a
//! missing id refuses the mod at load instead of failing silently at the first tick.
//!
//! [`seam`] holds this add-on's own namespace and the Mystical Agriculture ids it names.
pub mod runtime;
pub mod seam;
mod support;

use mod_api::{
    self, Flow, Hooks, LivingDropsEvent, LootDropsEvent, Registrar, RegistrationContext, ServerHost,
};

/// The mod has no settings: what it keeps is the content's own ids, resolved once.
#[derive(Default)]
struct Mod;

#[mod_api::sunrise_mod]
impl Hooks for Mod {
    /// Resolve the six crops' ids and attach their growth and bone-meal Part.
    fn register(&self, r: &mut dyn Registrar, _context: &RegistrationContext) {
        support::register(r);
    }

    /// A block broke: a tier-6 crop drops its essence and seeds instead of the rolled
    /// content table's fallback.
    fn loot_drops(&self, host: &mut dyn ServerHost, event: &mut LootDropsEvent<'_, '_>) {
        support::on_loot_drops(host, event);
    }

    /// A mob died: a Wither may leave a `withering_soul` and an Ender Dragon leaves
    /// `dragon_scale`, as `MobDropHandler` does. The drops are added, never cancelled.
    fn living_drops(&self, host: &mut dyn ServerHost, event: &mut LivingDropsEvent<'_>) -> Flow {
        support::on_living_drops(host, event);
        Flow::Continue
    }
}
