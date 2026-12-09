//! The Common config (owned by `maa-2-rust-config`); the interface the other lanes compile against, defaults only until that lane lands.

use crate::runtime;

/// The three options whose behaviour exists, with 9.0.5's defaults.
#[derive(Clone, Copy, Debug, PartialEq)]
pub(crate) struct Config {
    /// `witheringSoulChance`, 0.0 to 1.0.
    pub(crate) withering_soul_chance: f64,
    /// `dragonScalesAmount`, 0 to 64.
    pub(crate) dragon_scales_amount: u32,
    /// `fertilizableTier6Crops`.
    pub(crate) fertilizable_tier6_crops: bool,
}

impl Default for Config {
    fn default() -> Self {
        Self {
            withering_soul_chance: runtime::WITHERING_SOUL_CHANCE,
            dragon_scales_amount: runtime::DRAGON_SCALES_AMOUNT,
            fertilizable_tier6_crops: false,
        }
    }
}

/// The current snapshot.
#[allow(dead_code, reason = "read by the rust lanes once they land")]
pub(crate) fn current() -> Config {
    Config::default()
}

/// Declare the Common config file.
pub(crate) fn register(_: &mut dyn mod_api::Registrar) {}
