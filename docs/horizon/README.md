# Horizon 0.2.1 archive

Files kept from AdLf0208's Horizon port of Mystical Agradditions
(<https://github.com/AdLf0208/mystical_agradditions>, `0.2.1`, head `30d17d51e061da45709df14097b906cc8427ac40`, MIT).
They describe the Horizon build and are not compiled here.

| File | Horizon path | What it is |
|---|---|---|
| `notes.md` | `notes.md` | The port log: slices, hook mapping, coverage table, gaps |
| `FINDINGS.md` | `FINDINGS.md` | Upstream behaviour read for the clean-room rewrite |
| `VALIDATION.md` | `VALIDATION.md` | The in-game validation log |
| `lib.rs.horizon` | `src/lib.rs` | The Horizon `impl Hooks` root |
| `support.rs.horizon` | `src/support.rs` | The Horizon game glue: the crop Part, the loot hook and the mob-drop hook |

## What moved into the Sunrise tree

- `src/runtime.rs` is carried byte-identical (sha256 `ce7b1312f0673634ddad6ba6c41ece7f560e4e4b73695c68bb731cd124264382`).
  Its 14 unit tests run under `cargo test`.
- `assets/` is carried unchanged. `data/` is carried unchanged except:
  - `data/mysticalagradditions/horizon/{block,item}/` is now `data/mysticalagradditions/sunrise/{block,item}/`,
    the path Sunrise reads content declarations from. The files are unchanged.
  - `data/mysticalagradditions/license/` (Horizon's stamped copies of the licence files) is dropped. Sunrise packs the
    root `LICENSE` and `LICENSE-NOTICE.md` into the `.smod`, and the stamped licence held the copyright line D11 drops.
- `tools/` carries `carry_content.py`, `craft_check.py`, `e2e.sh` and `e2e-all.sh` unchanged. They still name Horizon
  paths and commands.

## Glue tests not yet ported

`support.rs.horizon` has 3 unit tests. They need `mod_api` types, so they return when the glue is ported to Sunrise:

- `only_an_explicit_false_do_mob_loot_turns_the_handler_off`
- `the_age_is_read_from_a_tier_six_crop_state`
- `another_block_or_a_stateless_one_is_not_ours`
