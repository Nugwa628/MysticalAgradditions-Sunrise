//! The essence apples' glue: the `mysticalagradditions:essence_apple` consume effect and the tooltip Part.
// Seam stub: `maa-4-rust-apple` owns this file.

use mod_api::{ConsumeEffectEvent, Registrar, ServerHost};

/// Register the consume-effect kind, the effect keys and the tooltip Part.
pub(crate) fn register(_r: &mut dyn Registrar) {}

/// Apply the tier's effects when an apple is eaten.
pub(crate) fn on_consume_effect(_host: &mut dyn ServerHost, _event: &mut ConsumeEffectEvent<'_>) {}
