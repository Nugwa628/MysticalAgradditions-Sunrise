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
mod apple;
mod apple_rules;
mod client;
mod config;
#[cfg(test)]
mod data_shape;
mod drops;
mod farm_rules;
mod farmland;
mod fert_rules;
mod fertilizers;
#[cfg(test)]
mod fuel_shape;
pub mod runtime;
pub mod seam;
mod support;

use mod_api::{
    self, BlockDropsEvent, BuildCreativeModeTabContentsEvent, FarmlandTrampleEvent, Flow, Hooks,
    HostSide, LevelHost, LivingDropsEvent, LivingEntityUseItemFinishEvent, LootDropsEvent,
    RegisterBlockTintSourcesEvent, Registrar, RegistrationContext, ServerHost,
};

/// What the mod keeps is the content's own ids, resolved once, and the Common config's snapshot.
#[derive(Default)]
struct Mod;

#[mod_api::sunrise_mod]
impl Hooks for Mod {
    /// Resolve the six crops' ids and attach their growth and bone-meal Part, then each module's own.
    fn register(&self, r: &mut dyn Registrar, _context: &RegistrationContext) {
        support::register(r);
        farmland::register(r);
        fertilizers::register(r);
        config::register(r);
        client::register(r);
        apple::register(r);
    }

    /// The insanium farmland is never trampled.
    fn farmland_trample(
        &self,
        host: &mut dyn ServerHost,
        event: &mut FarmlandTrampleEvent,
    ) -> Flow {
        farmland::on_trample(host, event)
    }

    /// The insanium farmland's block tint.
    fn register_block_tint_sources(
        &self,
        context: &RegistrationContext,
        event: &mut RegisterBlockTintSourcesEvent<'_>,
    ) {
        client::register_block_tint_sources(context, event);
    }

    /// The tier-6 seeds and essences join the parent's creative tab.
    fn build_creative_mode_tab_contents(
        &self,
        host: HostSide,
        event: &mut BuildCreativeModeTabContentsEvent<'_>,
    ) {
        client::build_creative_mode_tab_contents(host, event);
    }

    /// An essence apple is eaten: its tier's effects, added to any running ones.
    fn living_entity_use_item_finish(
        &self,
        host: HostSide,
        event: &mut LivingEntityUseItemFinishEvent<'_>,
    ) {
        apple::on_use_item_finish(host, event);
    }

    /// A non-explosion break of a tier-6 crop drops its harvest.
    fn block_drops(&self, level: &dyn LevelHost, event: &mut BlockDropsEvent<'_>) -> Flow {
        support::on_block_drops(level, event);
        Flow::Continue
    }

    /// An explosion break of a tier-6 crop: the harvest instead of the rolled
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
