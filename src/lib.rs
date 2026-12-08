//! Mystical Agradditions for Sunrise: the scaffold.
//!
//! [`runtime`] is the Horizon port's rules module (AdLf0208's `mystical_agradditions` 0.2.1), unchanged: the six-crop
//! table, the crux gate, the tier-6 harvest counts and the two mob-drop rolls, with no `mod_api` types, so `cargo test`
//! runs them without the game. The Horizon game glue that used them is archived in `docs/horizon/` and is not yet
//! ported, so this root registers no hooks.
//!
//! [`seam`] holds this add-on's own namespace and the Mystical Agriculture ids it names.
pub mod runtime;
pub mod seam;

use mod_api::{self, Hooks};

#[derive(Default)]
struct Mod;

#[mod_api::sunrise_mod]
impl Hooks for Mod {}
