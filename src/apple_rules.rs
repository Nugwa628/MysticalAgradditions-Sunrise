//! The essence apples' pure rules (upstream `util/EssenceAppleTier.java`), with no `mod_api` types.
// Seam stub: `maa-4-rust-rules` owns this file; nothing calls it until `maa-4-rust-apple` lands.
#![allow(dead_code)]

/// The effects in tier order; tier *t* grants the first `effect_count` of them.
pub const EFFECTS: [&str; 6] = [
    "minecraft:absorption",
    "minecraft:speed",
    "minecraft:resistance",
    "minecraft:regeneration",
    "minecraft:strength",
    "minecraft:haste",
];

/// One apple tier's food values and effect count.
pub struct Tier {
    pub name: &'static str,
    pub nutrition: i32,
    pub saturation_modifier: f32,
    pub effect_count: usize,
}

/// The six tiers, inferium to insanium (`EssenceAppleTier`).
pub const TIERS: [Tier; 6] = [
    Tier {
        name: "inferium",
        nutrition: 6,
        saturation_modifier: 0.3,
        effect_count: 1,
    },
    Tier {
        name: "prudentium",
        nutrition: 8,
        saturation_modifier: 0.4,
        effect_count: 2,
    },
    Tier {
        name: "tertium",
        nutrition: 10,
        saturation_modifier: 0.5,
        effect_count: 3,
    },
    Tier {
        name: "imperium",
        nutrition: 12,
        saturation_modifier: 0.6,
        effect_count: 4,
    },
    Tier {
        name: "supremium",
        nutrition: 16,
        saturation_modifier: 0.7,
        effect_count: 5,
    },
    Tier {
        name: "insanium",
        nutrition: 20,
        saturation_modifier: 0.8,
        effect_count: 6,
    },
];

/// `nutrition * modifier * 2.0`, the `minecraft:food` saturation.
pub fn saturation(_tier: &Tier) -> f32 {
    0.0
}

/// Tier `1..=6` to its effects, `EFFECTS[..effect_count]`; any other tier has none.
pub fn effects(_tier: i32) -> &'static [&'static str] {
    &[]
}

/// The effect's new duration in ticks: the current one plus `seconds * 20`, saturating and never below 0.
pub fn new_duration(_current_ticks: i32, _seconds: i32) -> i32 {
    0
}

/// The tooltip's `m:ss` form of a duration in seconds.
pub fn tooltip_time(_seconds: i32) -> String {
    String::new()
}
