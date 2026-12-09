#!/bin/bash
# Page screenshot page/tier-6-crops.png: the six tier-6 crops ripe on insanium farmland over their cruxes, a young row behind them, in daylight, HUD hidden, offscreen 1600x900.
#   tests/page-shot.sh [OUT.png]
export SUITE=page-shot
# shellcheck source=tests/lib/ingame-common.sh disable=SC1091
source "$(dirname "$0")/lib/ingame-common.sh"
ingame_init "## MAA-1:"
OUT=${1:-page/tier-6-crops.png}

NS=mysticalagradditions
CROPS=(nether_star dragon_egg gaia_spirit awakened_draconium neutronium nitro_crystal)
INSANIUM="$NS:insanium_farmland[moisture=7]"
set_b(){ c setblock "$1" "$2" "$3" "$4" >/dev/null; } # X Y Z STATE
printf "tutorialStep:none\n" > "$GAME_DIR/options.txt"
launch fresh
cmd "gamerule random_tick_speed 0"; cmd "gamerule spawn_mobs false"; cmd "gamemode creative"
c options-set lang en_us >/dev/null; c options-set chatVisibility 2 >/dev/null
ingame_platform -10 -12 26 24 8 14
cmd "time set 6000"
cmd "fill -10 $((Y - 1)) -12 26 $((Y - 1)) 24 minecraft:grass_block"
# Rows z 0 (ripe, in front) and z -3 (growing): insanium farmland with each crop over its own crux, a trench in front baring the front row's cruxes.
cmd "fill -1 $((Y - 2)) -4 11 $((Y - 2)) 0 minecraft:dirt"
cmd "fill -1 $((Y - 1)) 0 11 $((Y - 1)) 0 $INSANIUM"; cmd "fill -1 $((Y - 1)) -3 11 $((Y - 1)) -3 $INSANIUM"
cmd "fill -1 $((Y - 3)) 1 11 $((Y - 3)) 4 minecraft:stone_bricks"
cmd "fill -1 $((Y - 2)) 1 11 $((Y - 1)) 4 minecraft:air"
cmd "fill -1 $((Y - 2)) 1 -1 $((Y - 1)) 4 minecraft:stone_bricks"; cmd "fill 11 $((Y - 2)) 1 11 $((Y - 1)) 4 minecraft:stone_bricks"
for i in "${!CROPS[@]}"; do
  x=$((i * 2))
  set_b "$x" $((Y - 2)) 0 "$NS:${CROPS[$i]}_crux"; set_b "$x" "$Y" 0 "$NS:${CROPS[$i]}_crop[age=7]"
  set_b "$x" $((Y - 2)) -3 "$NS:${CROPS[$i]}_crux"; set_b "$x" "$Y" -3 "$NS:${CROPS[$i]}_crop[age=$((i % 4 + 2))]"
done
cmd "fill -1 $Y -5 11 $Y -5 minecraft:oak_fence"
for p in "-3 -2" "13 -4" "-3 4" "13 3" "6 -7" "2 -6" "12 -1"; do read -r px pz <<<"$p"; set_b "$px" "$Y" "$pz" minecraft:dandelion; done
for p in "-4 1" "14 0" "9 -7" "-2 -6" "13 -6"; do read -r px pz <<<"$p"; set_b "$px" "$Y" "$pz" minecraft:poppy; done
for p in "-3 6" "13 6" "4 -7" "0 -7" "-5 -3" "14 -3"; do read -r px pz <<<"$p"; set_b "$px" "$Y" "$pz" minecraft:short_grass; done
w 20
c tp 5.5 "$Y" 7.5 >/dev/null; w 20
c look-at 5.5 $((Y - 1)).0 -1.0 >/dev/null; w 20
c key f1 tap >/dev/null; w 10
cmd "kill @e[type=minecraft:item]"; w 40
mkdir -p "$(dirname "$OUT")"
c screenshot "$PWD/$OUT" >/dev/null && echo "wrote $OUT"
# shellcheck disable=SC2034
FINISHED=1
shutdown
exit 0
