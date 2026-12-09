//! The game glue: the tier-6 crops' Part, the two harvest hooks and the mob-drop hook.
//!
//! Every decision here is [`crate::runtime`]'s; this module only reads the state and the
//! blocks around it through the level, and turns the result into a `Flow`, an `Option<bool>`
//! or a list of stacks. The Part is attached to the six crop blocks alone, so the game asks it
//! only about this mod's crops.

use std::sync::OnceLock;

use mod_api::{
    self, BlockDropsEvent, BlockKey, BlockMetadata, BlockPart, BlockPos, BlockState, EntityRef,
    Flow, GameRuleReadError, GameRuleValue, HostBlockStates, IsBonemealSuccessEvent,
    IsValidBonemealTargetEvent, ItemDrop, ItemKey, ItemStack, LevelHost, LevelRandomHost,
    LevelSide, LevelWriteHost, LivingDropsEvent, LootDropsEvent, RandomTickEvent, Registrar,
    ServerHost,
};

use crate::drops::{self, Drop};
use crate::runtime::{self, Crop};
use crate::{config, seam};

/// The state property a crop's age is read from (vanilla `CropBlock.AGE`).
const AGE: &str = "age";

/// One crop of the table with the keys the game knows it by.
#[derive(Clone, Copy)]
struct Entry {
    crop: Crop,
    block: BlockKey,
    essence: ItemKey,
    seeds: ItemKey,
}

/// The six crops, resolved once at registration and indexed like `runtime::CROPS`.
static ENTRIES: OnceLock<[Entry; runtime::CROPS.len()]> = OnceLock::new();

/// The parent's fertilized essence, the ripe harvest's 10% extra stack.
static FERTILIZED: OnceLock<ItemKey> = OnceLock::new();

/// Resolve the content's ids and attach the growth Part to every crop block.
///
/// All six blocks and eighteen items are declared by this same package, and a requested key
/// is checked after all declarations, so a missing one refuses the mod at load instead of
/// failing silently at the first random tick.
pub(super) fn register(r: &mut dyn Registrar) {
    let entries: [Entry; runtime::CROPS.len()] = std::array::from_fn(|index| {
        let crop = runtime::CROPS[index];
        let block = r.block_key(crop.block);
        let essence = r.item_key(crop.essence);
        let seeds = r.item_key(crop.seeds);
        Entry {
            crop,
            block,
            essence,
            seeds,
        }
    });
    for entry in entries {
        r.block_part(entry.block, CropPart);
    }
    let withering_soul = r.item_key(runtime::WITHERING_SOUL);
    let dragon_scale = r.item_key(runtime::DRAGON_SCALE);
    let fertilized = r.item_key(seam::ma::FERTILIZED_ESSENCE);
    let _ = ENTRIES.set(entries);
    let _ = FERTILIZED.set(fertilized);
    let _ = MOB_KEYS.set(MobKeys {
        withering_soul,
        dragon_scale,
    });
}

/// The table entry whose block is `state`, or `None` for a block that is not a tier-6 crop.
fn entry_for(state: BlockState) -> Option<Entry> {
    let block = state.block();
    ENTRIES
        .get()?
        .iter()
        .copied()
        .find(|entry| entry.block == block)
}

/// `MysticalCropBlock.canGrow` and the two bone-meal answers, attached to every crop.
struct CropPart;

#[mod_api::sunrise_part]
impl BlockPart for CropPart {
    /// `MysticalCropBlock.randomTick`'s gate: the wheat template's own tick only runs while
    /// the crop's crux stands two blocks below it. `Flow::Cancel` sets the hook's `handled`,
    /// so a gated crop holds its age as upstream's `canGrow` branch does.
    fn random_tick(&self, level: &mut dyn LevelWriteHost, event: &mut RandomTickEvent) -> Flow {
        let Some(entry) = entry_for(event.state) else {
            return Flow::Continue;
        };
        let BlockPos { x, y, z } = event.pos;
        if may_grow(level, entry.crop, [x, y, z]) {
            Flow::Continue
        } else {
            Flow::Cancel
        }
    }

    /// `MysticalCropBlock.isValidBonemealTarget`: `canGrow && !isMaxAge`. Without the crux the
    /// meal is not even a target, so it is not spent; a ripe crop refuses it and keeps it.
    fn is_valid_bonemeal_target(
        &self,
        level: LevelSide<'_>,
        event: &mut IsValidBonemealTargetEvent,
    ) -> Option<bool> {
        let entry = entry_for(event.state)?;
        let level: &dyn LevelHost = match level {
            LevelSide::Server(level) | LevelSide::Client(level) => level,
        };
        let age = age_of(level, event.state)?;
        let BlockPos { x, y, z } = event.pos;
        Some(!runtime::is_ripe(age) && may_grow(level, entry.crop, [x, y, z]))
    }

    /// `MysticalCropBlock.isBonemealSuccess` is always false: a meal spent on a target crop
    /// never advances it.
    fn is_bonemeal_success(
        &self,
        _level: &mut dyn LevelRandomHost,
        event: &mut IsBonemealSuccessEvent,
    ) {
        event.success = false;
    }
}

/// `MysticalCropBlock.canGrow` for the crop at `pos`: the crux two blocks below, plus the
/// tier's farmland when the parent's `requiresEffectiveFarmland` asks for it.
///
/// An unloaded or out-of-height read answers air, which is no crop's crux, so a crop over an
/// unloaded column simply does not grow.
fn may_grow(level: &dyn LevelHost, crop: Crop, [x, y, z]: [i32; 3]) -> bool {
    let below_two = block_name(level, [x, y - 2, z]);
    let below = block_name(level, [x, y - 1, z]);
    runtime::can_grow(
        crop,
        &below_two,
        &below,
        runtime::REQUIRES_EFFECTIVE_FARMLAND,
    )
}

/// The block at `pos` as a registry name; an unreadable state is the empty string, which no
/// crop's crux or farmland matches.
fn block_name(level: &dyn LevelHost, pos: [i32; 3]) -> String {
    level
        .block_state(pos)
        .and_then(|state| level.state_block(state))
        .unwrap_or_default()
        .to_owned()
}

/// The `age` of the crop `state` carries, read from the level's serialized state.
fn age_of(level: &dyn LevelHost, state: BlockState) -> Option<u8> {
    age_in(&level.state_string(state)?)
}

/// The `age` in a serialized state (`mysticalagradditions:nether_star_crop[age=3]`), or `None`
/// for another block or a state without one.
fn age_in(text: &str) -> Option<u8> {
    let (name, properties) = text.split_once('[')?;
    if !runtime::CROPS.iter().any(|crop| crop.block == name) {
        return None;
    }
    properties
        .strip_suffix(']')?
        .split(',')
        .find_map(|entry| entry.strip_prefix(AGE)?.strip_prefix('='))
        .and_then(|age| age.parse().ok())
}

/// `MysticalCropBlock.getDrops` for every non-explosion break of a tier-6 crop: replace the
/// prepared drops with the harvest. An empty list (creative, `block_drops` off) stays empty.
pub(super) fn on_block_drops(level: &dyn LevelHost, event: &mut BlockDropsEvent<'_>) {
    if event.drops.is_empty() {
        return;
    }
    let Some(entry) = entry_for(event.state) else {
        return;
    };
    let Some(age) = age_of_state(&level.block_states(), event.state) else {
        return;
    };
    let Some(stacks) = harvest_stacks(entry, age) else {
        return;
    };
    let replaced: Vec<ItemDrop> = stacks
        .into_iter()
        .enumerate()
        .filter_map(|(index, (item, count))| {
            let template = event.drops.get(index).or_else(|| event.drops.get(0))?;
            Some(ItemDrop::new(
                ItemStack::new(item, count)?,
                template.position(),
                template.delta_movement(),
                template.pickup_delay(),
            ))
        })
        .collect();
    event.drops.clear();
    for drop in replaced {
        // A resolved key with a count of one is always a valid stack.
        let _ = event.drops.push(drop);
    }
}

/// `MysticalCropBlock.getDrops` for an explosion break of a tier-6 crop, the one break
/// `block_drops` does not hear: replace the rolled loot with the harvest. Every other break
/// runs `block_drops` too, so answering here as well would roll the harvest twice.
pub(super) fn on_loot_drops(host: &mut dyn ServerHost, event: &mut LootDropsEvent<'_, '_>) {
    let context = event.context;
    let Some((_, state)) = context.block else {
        return;
    };
    if context.explosion.is_none() || event.drops.is_empty() {
        return;
    }
    let Some(entry) = entry_for(state) else {
        return;
    };
    let Some(age) = age_of_state(&host.block_states(), state) else {
        return;
    };
    let Some(stacks) = harvest_stacks(entry, age) else {
        return;
    };
    let drops = &mut *event.drops;
    drops.clear();
    for (item, count) in stacks {
        if let Some(stack) = ItemStack::new(item, count) {
            // The list logs a refused entry itself.
            let _ = drops.push(stack);
        }
    }
}

/// [`drops::plan`] for `entry` at `age` as `(item, count)` stacks, rolled from the mod's own
/// source at the parent's default chance; `None` before registration resolved the keys.
fn harvest_stacks(entry: Entry, age: u8) -> Option<Vec<(ItemKey, u32)>> {
    let fertilized = *FERTILIZED.get()?;
    let stacks = drops::plan(age, drops::next_f64, drops::FERTILIZED_ESSENCE_CHANCE);
    Some(
        stacks
            .into_iter()
            .map(|(drop, count)| {
                let item = match drop {
                    Drop::Essence => entry.essence,
                    Drop::Seeds => entry.seeds,
                    Drop::Fertilized => fertilized,
                };
                (item, count)
            })
            .collect(),
    )
}

/// The crop's `age`, read from the host's own state table (both drop hooks are given the state
/// itself, and the block is already gone from the world).
fn age_of_state(states: &impl BlockMetadata, state: BlockState) -> Option<u8> {
    state.property(states, AGE).ok().flatten()?.parse().ok()
}

/// The `mob_drops` answer as [`runtime::MobLoot`]: only an explicit `false` turns the
/// handler off, as `MobDropHandler` returns only when the rule reads false.
fn loot_from(rule: Result<GameRuleValue, GameRuleReadError>) -> runtime::MobLoot {
    match rule {
        Ok(GameRuleValue::Bool(false)) => runtime::MobLoot::Disabled,
        _ => runtime::MobLoot::Enabled,
    }
}

/// The server-wide rule vanilla's `GameRules.MOB_DROPS` is stored under at this pin
/// (`/gamerule mob_drops`).
const MOB_DROPS: &str = "minecraft:mob_drops";

/// The two items the drop handler adds, resolved once at registration.
#[derive(Clone, Copy)]
struct MobKeys {
    withering_soul: ItemKey,
    dragon_scale: ItemKey,
}

/// The Wither's and the Ender Dragon's drop items.
static MOB_KEYS: OnceLock<MobKeys> = OnceLock::new();

/// `MobDropHandler.onLivingDrops` (9.0.5): a dying Wither leaves one `withering_soul` on its
/// configured roll (35 % by default), and a dying Ender Dragon leaves the configured stack of
/// `dragon_scale` (eight by default); `mob_drops` off means no
/// handler. The stacks join the entity's own collected drops, so nothing spawns before the
/// game does. At Sunrise `814d486` the dragon's death does not reach `living_drops`, so its
/// branch is unreachable there.
pub(super) fn on_living_drops(host: &mut dyn ServerHost, event: &mut LivingDropsEvent<'_>) {
    let loot = loot_from(host.game_rule(MOB_DROPS));
    if loot == runtime::MobLoot::Disabled {
        return;
    }
    let Some(keys) = MOB_KEYS.get() else {
        return;
    };
    let Some(entity) = host.entity(event.entity) else {
        return;
    };
    let config = config::current();
    let tuning = runtime::MobTuning {
        withering_soul_chance: config.withering_soul_chance,
        dragon_scales_amount: config.dragon_scales_amount,
    };
    let drawn = runtime::mob_drops(
        event.kind,
        soul_roll(host, entity, event.kind),
        loot,
        tuning,
    );
    if drawn.withering_souls == 0 && drawn.dragon_scales == 0 {
        return;
    }
    let Some(position) = entity.position(&*host) else {
        return;
    };
    let velocity = drop_velocity(host, entity);
    push_drop(
        event.drops,
        keys.withering_soul,
        drawn.withering_souls,
        position,
        velocity,
    );
    push_drop(
        event.drops,
        keys.dragon_scale,
        drawn.dragon_scales,
        position,
        velocity,
    );
}

/// The `Math.random()` draw `MobDropHandler` makes for the Wither, taken from the server
/// level's own random so the port needs no global stream. No other kind's roll is read, so
/// no other death moves that stream.
fn soul_roll(host: &mut dyn ServerHost, entity: EntityRef, kind: &str) -> f64 {
    if kind != runtime::WITHER {
        return 1.0;
    }
    entity
        .level(&*host)
        .and_then(|level| level.with_random(host, |random| random.next_double()))
        .unwrap_or(1.0)
}

/// The velocity vanilla's `new ItemEntity(level, x, y, z, stack)` gives a death drop:
/// `(rand(0.2) - 0.1, 0.2, rand(0.2) - 0.1)` from the level's random.
fn drop_velocity(host: &mut dyn ServerHost, entity: EntityRef) -> [f64; 3] {
    let jitter = entity
        .level(&*host)
        .and_then(|level| {
            level.with_random(host, |random| [random.next_double(), random.next_double()])
        })
        .unwrap_or([0.5, 0.5]);
    [
        jitter[0].mul_add(0.2, -0.1),
        0.2,
        jitter[1].mul_add(0.2, -0.1),
    ]
}

/// Append `count` of `item` at `position`, with vanilla's ten-tick pickup delay.
fn push_drop(
    drops: &mut Vec<ItemDrop>,
    item: ItemKey,
    count: u32,
    position: [f64; 3],
    velocity: [f64; 3],
) {
    if count == 0 {
        return;
    }
    if let Some(stack) = ItemStack::new(item, count) {
        drops.push(ItemDrop::new(stack, position, velocity, 10));
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn only_an_explicit_false_do_mob_loot_turns_the_handler_off() {
        assert_eq!(
            loot_from(Ok(GameRuleValue::Bool(false))),
            runtime::MobLoot::Disabled
        );
        assert_eq!(
            loot_from(Ok(GameRuleValue::Bool(true))),
            runtime::MobLoot::Enabled
        );
        assert_eq!(
            loot_from(Err(GameRuleReadError::UnknownRule)),
            runtime::MobLoot::Enabled
        );
    }

    #[test]
    fn the_age_is_read_from_a_tier_six_crop_state() {
        assert_eq!(
            age_in("mysticalagradditions:nether_star_crop[age=3]"),
            Some(3)
        );
        assert_eq!(
            age_in("mysticalagradditions:awakened_draconium_crop[age=7]"),
            Some(7)
        );
    }

    #[test]
    fn another_block_or_a_stateless_one_is_not_ours() {
        assert_eq!(age_in("minecraft:wheat[age=7]"), None);
        assert_eq!(age_in("mysticalagriculture:inferium_crop[age=2]"), None);
        assert_eq!(age_in("mysticalagradditions:nether_star_crop"), None);
        assert_eq!(age_in("mysticalagradditions:nether_star_crux[age=1]"), None);
    }
}
