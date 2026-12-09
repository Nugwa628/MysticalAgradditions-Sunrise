//! The essence apples' glue (upstream `EssenceAppleItem`): the `mysticalagradditions:essence_apple` consume effect, which
//! adds the tier's buffs to any running ones, and the shift-aware tooltip Part.

use crate::apple_rules::{self, EFFECTS, TIERS};
use crate::{config, seam};
use mod_api::{
    ActiveEffect, ClientHost, Compound, ConsumeEffectEvent, ConsumeEffectType, EffectKey,
    Identifier, ItemPart, LivingRef, Registrar, ServerHost, Tag, Text, TooltipEvent, Wire,
    text::TextStyle,
};
use std::sync::OnceLock;

/// The consume effect's one field, the apple's tier.
const TIER_FIELD: &str = "tier";
/// Every buff is applied at amplifier 1, shown as "II".
const AMPLIFIER: i32 = 1;
/// `AMPLIFIER`'s roman numeral in the tooltip.
const AMPLIFIER_NUMERAL: &str = "II";
/// The tooltip's colour, `ChatFormatting.GRAY`.
const TOOLTIP_COLOR: &str = "gray";

/// [`EFFECTS`]' keys, in the same order, resolved once in [`register`].
static EFFECT_KEYS: OnceLock<[EffectKey; 6]> = OnceLock::new();

/// The consume effect's value: `{type: "mysticalagradditions:essence_apple", tier: <1..=6>}`.
#[derive(Wire, Clone, Copy, Debug, PartialEq, Eq)]
struct EssenceApple {
    tier: i32,
}

/// Resolve the six effect keys, register the consume-effect kind and attach the tooltip to each apple.
pub(crate) fn register(r: &mut dyn Registrar) {
    let _ = EFFECT_KEYS.set(EFFECTS.map(|id| r.effect_key(id)));
    let kind =
        Identifier::parse(seam::CONSUME_EFFECT_KIND).expect("the seam's consume-effect kind");
    // A refusal is recorded by the registrar and refuses the mod at load.
    let _ = r.register_consume_effect_type(kind, ConsumeEffectType::new(load, save));
    for (tier, t) in (1..).zip(&TIERS) {
        let apple = r.item_key(&format!("{}:{}_apple", seam::NAMESPACE, t.name));
        r.item_part(apple, AppleTooltip { tier });
    }
}

/// The saved map to the value; a missing, non-`Int` or out-of-range tier is refused.
fn load(fields: &Compound) -> Result<EssenceApple, String> {
    match fields.get(&TIER_FIELD.into()) {
        Some(Tag::Int(tier)) => validate(*tier),
        _ => Err(format!(
            "{}: expected an Int `{TIER_FIELD}`",
            seam::CONSUME_EFFECT_KIND
        )),
    }
}

/// The value to its canonical saved map.
fn save(apple: &EssenceApple) -> Result<Compound, String> {
    validate(apple.tier).map(|apple| Compound::from([(TIER_FIELD.into(), Tag::Int(apple.tier))]))
}

fn validate(tier: i32) -> Result<EssenceApple, String> {
    if (1..=TIERS.len() as i32).contains(&tier) {
        Ok(EssenceApple { tier })
    } else {
        Err(format!(
            "{}: `{TIER_FIELD}` {tier} is outside 1..=6",
            seam::CONSUME_EFFECT_KIND
        ))
    }
}

/// `EssenceAppleItem.finishUsingItem`'s buffs: each of the tier's effects at amplifier 1 for `essenceAppleDuration`
/// seconds plus what is left of a running one; an infinite running effect stays infinite.
pub(crate) fn on_consume_effect(host: &mut dyn ServerHost, event: &mut ConsumeEffectEvent<'_>) {
    if event.kind != seam::CONSUME_EFFECT_KIND {
        return;
    }
    let (Some(keys), Some(Tag::Int(tier))) = (EFFECT_KEYS.get(), event.data.get(TIER_FIELD)) else {
        return;
    };
    let seconds = config::current().essence_apple_duration;
    let user = LivingRef::new(event.user);
    // `effects(tier)` is a prefix of `EFFECTS`, so zipping pairs each id with its own key.
    for (&key, _) in keys.iter().zip(apple_rules::effects(*tier)) {
        let current = user.effect(host, key).map_or(0, |effect| effect.duration);
        let duration = if current == -1 {
            -1
        } else {
            apple_rules::new_duration(current, seconds)
        };
        let _ = user.add_effect(
            host,
            &ActiveEffect::new(key, duration, AMPLIFIER, false, true, true),
        );
    }
}

/// An apple's `appendHoverText`: the shift hint, or with Shift the buffs it gives.
struct AppleTooltip {
    tier: i32,
}

#[mod_api::sunrise_part]
impl ItemPart for AppleTooltip {
    fn tooltip(&self, host: &dyn ClientHost, event: &mut TooltipEvent<'_, '_>) {
        let lines = if host.modifiers().shift() {
            buff_lines(self.tier, config::current().essence_apple_duration)
        } else {
            vec![Text::translate(
                "tooltip.cucumber.hold_shift_for_info",
                vec![],
            )]
        };
        for line in lines {
            let _ = event.lines.push((line.with_style(gray()), u32::MAX));
        }
    }
}

/// "Gives Buffs:" then ` - <effect> II (m:ss)` per effect of the tier.
fn buff_lines(tier: i32, seconds: i32) -> Vec<Text> {
    let time = apple_rules::tooltip_time(seconds);
    let buffs = apple_rules::effects(tier).iter().map(|id| {
        Text::translate(
            "tooltip.mysticalagradditions.buff_line",
            vec![
                Text::translate(effect_name_key(id), vec![]),
                Text::literal(AMPLIFIER_NUMERAL),
                Text::literal(time.clone()),
            ],
        )
    });
    std::iter::once(Text::translate(
        "tooltip.mysticalagradditions.gives_buffs",
        vec![],
    ))
    .chain(buffs)
    .collect()
}

/// `minecraft:speed` → `effect.minecraft.speed`.
fn effect_name_key(id: &str) -> String {
    format!("effect.{}", id.replacen(':', ".", 1))
}

fn gray() -> TextStyle {
    let mut style = TextStyle::default();
    style.color = Some(TOOLTIP_COLOR.into());
    style
}

#[cfg(test)]
mod tests {
    use super::*;
    use mod_api::wire::{Reader, Writer};

    fn fields(tag: Tag) -> Compound {
        Compound::from([(TIER_FIELD.into(), tag)])
    }

    #[test]
    fn each_tier_loads_and_saves_its_int_field() {
        for tier in 1..=6 {
            let apple = load(&fields(Tag::Int(tier))).unwrap();
            assert_eq!(apple, EssenceApple { tier });
            assert_eq!(save(&apple).unwrap(), fields(Tag::Int(tier)));
        }
    }

    #[test]
    fn a_tier_outside_one_to_six_is_refused() {
        for tier in [0, 7, -1, i32::MIN, i32::MAX] {
            let error = load(&fields(Tag::Int(tier))).unwrap_err();
            assert!(error.contains(TIER_FIELD), "{error}");
            assert!(save(&EssenceApple { tier }).is_err());
        }
    }

    #[test]
    fn a_missing_or_non_int_tier_is_refused() {
        assert!(load(&Compound::new()).is_err());
        assert!(load(&fields(Tag::Byte(1))).is_err());
        assert!(load(&fields(Tag::Long(1))).is_err());
        assert!(load(&fields(Tag::String("1".into()))).is_err());
    }

    #[test]
    fn the_wire_value_round_trips() {
        for tier in 1..=6 {
            let mut out = Writer::new();
            out.put(&EssenceApple { tier });
            assert!(out.error().is_none());
            let bytes = out.into_bytes();
            let mut reader = Reader::new(&bytes);
            assert_eq!(
                reader.take::<EssenceApple>().unwrap(),
                EssenceApple { tier }
            );
            assert!(reader.rest().is_empty());
        }
    }

    #[test]
    fn an_effect_id_names_its_vanilla_translation_key() {
        assert_eq!(
            effect_name_key("minecraft:absorption"),
            "effect.minecraft.absorption"
        );
        assert_eq!(effect_name_key("minecraft:haste"), "effect.minecraft.haste");
    }

    #[test]
    fn the_buff_lines_start_with_the_header_and_follow_the_tier() {
        let lines = buff_lines(6, 180);
        assert_eq!(lines.len(), 1 + apple_rules::effects(6).len());
        assert_eq!(
            lines[0],
            Text::translate("tooltip.mysticalagradditions.gives_buffs", vec![])
        );
        assert_eq!(buff_lines(0, 180).len(), 1);
    }
}
