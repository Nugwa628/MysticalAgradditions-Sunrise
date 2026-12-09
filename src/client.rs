//! The farmland tint and the creative-tab entries (owned by `maa-2-rust-client`); a stub until that lane lands.

use mod_api::{
    BuildCreativeModeTabContentsEvent, HostSide, RegisterBlockTintSourcesEvent, Registrar,
    RegistrationContext,
};

/// No registry content of its own: the tints are client hooks and the creative tab is data.
pub(crate) fn register(_: &mut dyn Registrar) {}

/// The insanium farmland's block tint.
pub(crate) fn register_block_tint_sources(
    _: &RegistrationContext,
    _: &mut RegisterBlockTintSourcesEvent<'_>,
) {
}

/// The tier-6 seeds and essences in the parent's creative tab.
pub(crate) fn build_creative_mode_tab_contents(
    _: HostSide,
    _: &mut BuildCreativeModeTabContentsEvent<'_>,
) {
}
