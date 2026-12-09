//! The farmland glue (owned by `maa-2-rust-farm`); a stub until that lane lands.

use mod_api::{FarmlandTrampleEvent, Flow, Registrar, ServerHost};

/// Attach the farmland Part, the tooltip and the essence Part.
pub(crate) fn register(_: &mut dyn Registrar) {}

/// A landing on farmland: the insanium farmland is never trampled.
pub(crate) fn on_trample(_: &mut dyn ServerHost, _: &mut FarmlandTrampleEvent) -> Flow {
    Flow::Continue
}
