#!/bin/bash
# MAA-1 in game: the tier-6 crops, cruxes, harvest, insanium farmland, recipes and mob drops (docs/slices/maa-1.md section 6).
# shellcheck source=tests/lib/ingame-common.sh disable=SC1091
source "$(dirname "$0")/lib/ingame-common.sh"
ingame_init "## MAA-1:"

NS=mysticalagradditions
CROPS=(nether_star dragon_egg gaia_spirit awakened_draconium neutronium nitro_crystal)
FARM="minecraft:farmland[moisture=7]"
INSANIUM="$NS:insanium_farmland[moisture=7]"
Z_BIND=2; Z_SEED=10; Z_GROW=16; Z_LINE=22; Z_MEAL=28; Z_ROW=34
HX=4; XX=12; FX=20; TX=28
KX=30; KZ=8; PZ=18

# ---- Helpers only this suite needs.
setb(){ c setblock "$1" "$2" "$3" "$4" >/dev/null; } # X Y Z STATE
place(){ # X Y Z STATE: setblock, and a FAIL SETUP only when the block id did not take
  local st
  setb "$@"; w 2
  st=$(block_state "$1" "$2" "$3")
  [ "${st%%\[*}" = "${4%%\[*}" ] || no "SETUP $4 at $1 $2 $3" "$st"
}
id_at(){ local st; st=$(block_state "$1" "$2" "$3"); echo "${st%%\[*}"; } # X Y Z
age_at(){ # X Y Z: the age property there, `none` when it has none
  local a
  a=$(block_state "$1" "$2" "$3" | sed -nE 's/.*[[,]age=([0-9]+).*/\1/p')
  echo "${a:-none}"
}
crop_cell(){ # X Z CROP_STATE [UNDER]: UNDER (a crux, stone or air) at Y-2, wet farmland at Y-1, the crop at Y
  [ -z "${4:-}" ] || setb "$1" $((Y - 2)) "$2" "$4"
  setb "$1" $((Y - 1)) "$2" "$FARM"
  place "$1" "$Y" "$2" "$3"
}
water_at(){ setb "$1" $((Y - 2)) "$2" minecraft:stone; setb "$1" $((Y - 1)) "$2" minecraft:water; } # X Z: a still source in the floor
stand(){ c tp "$1.5" "$Y" "$2.5" >/dev/null; w 4; } # X Z: the player on the floor there
aim(){ # X Y Z: the crosshair on that block's top face; a FAIL SETUP when it lands elsewhere
  local at
  c look-at block "$1" "$2" "$3" up >/dev/null; w 2
  at=$(c looking-at | python3 -c '
import json, sys
d = json.load(sys.stdin)
print(" ".join(str(v) for v in ((d.get("block") or {}).get("pos") or [])))' 2>/dev/null)
  [ "$at" = "$1 $2 $3" ] || no "SETUP aim at $1 $2 $3" "looking at [$at]"
}
no_items(){ cmd "kill @e[type=minecraft:item]"; w 3; }
mine(){ # X Y Z [TIMEOUT]: stand 3 blocks south, clear the ground, break it as the player, let the drops land
  stand "$1" $(($3 + 3))
  no_items
  c break "$1" "$2" "$3" --timeout "${4:-10}" >/dev/null
  w 10
}
clear_rows(){ cmd "fill -2 $Y $1 40 $((Y + 8)) $2 minecraft:air"; cmd "fill -2 $((Y - 2)) $1 40 $((Y - 1)) $2 minecraft:dirt"; } # Z0 Z1
survival(){ cmd "gamemode survival"; cmd "clear @s"; w 2; }
creative(){ cmd "gamemode creative"; cmd "clear @s"; w 2; }

# ---- The crafting table: source slots and the grid are read from `menu`.
menu_find(){ # ITEM: the inventory slot (0-35) the open menu shows holding ITEM, -1 when none
  c menu | python3 -c '
import json, sys
d = json.load(sys.stdin)
hit = [s["slot"] for s in d.get("slots", []) if s["slot"] < 36 and (s.get("stack") or {}).get("item") == sys.argv[1]]
print(hit[0] if hit else -1)' "$1" 2>/dev/null
}
menu_grid(){ # the open menu's crafting grid as "SLOT=ITEMxN ..." in slot order
  c menu | python3 -c '
import json, sys
d = json.load(sys.stdin)
cells = sorted((s["slot"], s["stack"]["item"], s["stack"]["count"]) for s in d.get("slots", []) if 100 <= s["slot"] < 200)
print(" ".join("%d=%sx%d" % c for c in cells))' 2>/dev/null
}
menu_result(){ # the open menu's result slot as ITEMxN, `empty` when there is none
  c menu | python3 -c '
import json, sys
d = json.load(sys.stdin)
r = [s["stack"] for s in d.get("slots", []) if s["slot"] == 200 and (s.get("stack") or {}).get("item")]
print("%sx%d" % (r[0]["item"], r[0]["count"]) if r else "empty")' 2>/dev/null
}
CRAFTED=
craft(){ # LABEL WANT ITEM=CELL,CELL...: CELL 0-8 row-major in the 3x3 grid; WANT is ITEMxN or `empty`; sets CRAFTED
  local label=$1 want=$2 spec item src p cells=() wantgrid grid
  local -a ps
  shift 2
  CRAFTED=
  c close >/dev/null 2>&1; w 2
  survival
  for spec; do IFS=, read -ra ps <<< "${spec#*=}"; cmd "give @s ${spec%%=*} ${#ps[@]}"; done
  w 3
  stand $TX $((Z_ROW + 2))
  c look-at block $TX "$Y" $Z_ROW >/dev/null
  c interact $TX "$Y" $Z_ROW >/dev/null
  if ! c wait-for screen inventory --timeout 10 >/dev/null; then no "$label" "the crafting table did not open"; c close >/dev/null 2>&1; return; fi
  for spec; do
    item=${spec%%=*}; IFS=, read -ra ps <<< "${spec#*=}"
    src=$(menu_find "$item")
    if ! isnum "$src" || [ "$src" -lt 0 ]; then no "$label" "$item is not in the menu"; c close >/dev/null; return; fi
    c click-slot "$src" >/dev/null; w 1
    for p in "${ps[@]}"; do c click-slot $((100 + p)) right >/dev/null; w 1; cells+=("$((100 + p))=${item}x1"); done
    c click-slot "$src" >/dev/null; w 1
  done
  w 3
  wantgrid=$(printf '%s\n' "${cells[@]}" | sort -n | paste -sd' ')
  grid=$(menu_grid)
  if [ "$grid" != "$wantgrid" ]; then no "$label" "the grid holds [$grid], want [$wantgrid]"; c close >/dev/null; return; fi
  CRAFTED=$(menu_result)
  same "$label" "$CRAFTED" "$want"
  c close >/dev/null; w 2
}

launch fresh
ingame_platform -2 -2 40 40 20 44
cmd "gamerule random_tick_speed 0"

echo "== leg 0: the crops, cruxes, farmland and items bind"
for i in "${!CROPS[@]}"; do
  cr=${CROPS[$i]}; n=$((i + 1)); x=$((2 + i))
  crop_cell $x $Z_BIND "$NS:${cr}_crop[age=0]"
  same "C$n ${cr}_crop binds and reads back at age 0" "$(id_at $x "$Y" $Z_BIND) age=$(age_at $x "$Y" $Z_BIND)" "$NS:${cr}_crop age=0"
  place $x "$Y" $((Z_BIND + 2)) "$NS:${cr}_crux"
  same "X$n ${cr}_crux binds" "$(id_at $x "$Y" $((Z_BIND + 2)))" "$NS:${cr}_crux"
done
place 2 "$Y" $((Z_BIND + 4)) "$INSANIUM"
same "F1 insanium_farmland binds" "$(id_at 2 "$Y" $((Z_BIND + 4)))" "$NS:insanium_farmland"
cmd "clear @s"
for i in "${!CROPS[@]}"; do
  cmd "give @s $NS:${CROPS[$i]}_essence 1"; w 2
  same "E$((i + 1)) ${CROPS[$i]}_essence gives 1" "$(inv_count "$NS:${CROPS[$i]}_essence")" 1
done
for pair in I1:insanium_essence W1:withering_soul D1:dragon_scale; do
  cmd "give @s $NS:${pair#*:} 1"; w 2
  same "${pair%%:*} ${pair#*:} gives 1" "$(inv_count "$NS:${pair#*:}")" 1
done
cmd "clear @s"
clear_rows $Z_BIND $((Z_BIND + 4))

echo "== leg 1: seeds plant their crop on farmland; a stick plants nothing"
for i in "${!CROPS[@]}"; do
  cr=${CROPS[$i]}; n=$((i + 1)); x=$((2 + i))
  if [ $n -eq 1 ]; then soil=$INSANIUM; kind=insanium; else soil=$FARM; kind=plain; fi
  setb $x $((Y - 1)) $Z_SEED "$soil"
  hand "$NS:${cr}_seeds" 4
  stand $x $((Z_SEED + 3))
  c interact $x $((Y - 1)) $Z_SEED up >/dev/null; w 5
  same "S$n ${cr}_seeds plant ${cr}_crop at age 0 on $kind farmland" "$(id_at $x "$Y" $Z_SEED) age=$(age_at $x "$Y" $Z_SEED)" "$NS:${cr}_crop age=0"
done
setb 9 $((Y - 1)) $Z_SEED "$INSANIUM"
hand minecraft:stick 4
stand 9 $((Z_SEED + 3))
c interact 9 $((Y - 1)) $Z_SEED up >/dev/null; w 5
same "S1 control: a stick on insanium farmland leaves air above" "$(id_at 9 "$Y" $Z_SEED)" minecraft:air
cmd "clear @s"
clear_rows $Z_SEED $Z_SEED

echo "== leg 2: growth needs the crop's own crux two blocks below"
water_at 4 $((Z_GROW + 1)); water_at 9 $((Z_GROW + 1))
for i in "${!CROPS[@]}"; do crop_cell $((2 + i)) $Z_GROW "$NS:${CROPS[$i]}_crop[age=0]" "$NS:${CROPS[$i]}_crux"; done
crop_cell 9 $Z_GROW "$NS:nether_star_crop[age=0]" minecraft:stone
crop_cell 11 $Z_GROW "$NS:nether_star_crop[age=3]" "$NS:dragon_egg_crux"
grow_ages(){ local x a=(); for x in 2 3 4 5 6 7 9 11; do a+=("$(age_at $x "$Y" $Z_GROW)"); done; echo "${a[*]}"; }
w 300
same "G1 random_tick_speed 0 holds every cell for 300 ticks (six crux cells, no crux, wrong crux)" "$(grow_ages)" "0 0 0 0 0 0 0 3"
cmd "gamerule random_tick_speed 400"
t=0
while [ $t -lt 1800 ]; do
  w 20; t=$((t + 20))
  read -ra ages <<< "$(grow_ages)"
  grown=0
  for a in "${ages[@]:0:6}"; do isnum "$a" && [ "$a" -gt 0 ] && grown=$((grown + 1)); done
  [ $grown -lt 6 ] || break
done
read -ra ages <<< "$(grow_ages)"
cmd "gamerule random_tick_speed 0"
echo "  growth after $t ticks at random_tick_speed 400: ${ages[*]} (crux cells, no crux, wrong crux)"
for i in "${!CROPS[@]}"; do between "X$((i + 1)) ${CROPS[$i]}_crop over its own crux grows under random ticks" "${ages[$i]}" 1 7; done
if inject SELFTEST; then between "G1 nether_star_crop with stone two below holds at age 0" "${ages[6]}" 1 7; else same "G1 nether_star_crop with stone two below holds at age 0" "${ages[6]}" 0; fi
same "G2 nether_star_crop over dragon_egg_crux holds at age 3" "${ages[7]}" 3
clear_rows $Z_GROW $((Z_GROW + 1))

echo "== leg 2b: awakened draconium from seed to harvest"
setb $HX $((Y - 2)) $Z_LINE "$NS:awakened_draconium_crux"
setb $HX $((Y - 1)) $Z_LINE "$FARM"
water_at $((HX + 2)) $Z_LINE
hand "$NS:awakened_draconium_seeds" 4
stand $HX $((Z_LINE + 3))
c interact $HX $((Y - 1)) $Z_LINE up >/dev/null; w 5
same "S4 awakened_draconium_seeds plant on plain farmland over the crux" "$(id_at $HX "$Y" $Z_LINE) age=$(age_at $HX "$Y" $Z_LINE)" "$NS:awakened_draconium_crop age=0"
w 100
same "G1 random_tick_speed 0 holds the planted awakened_draconium_crop for 100 ticks" "$(age_at $HX "$Y" $Z_LINE)" 0
cmd "gamerule random_tick_speed 400"
t=0
while [ $t -lt 2400 ] && [ "$(id_at $HX "$Y" $Z_LINE)" = "$NS:awakened_draconium_crop" ] && [ "$(age_at $HX "$Y" $Z_LINE)" != 7 ]; do w 20; t=$((t + 20)); done
cmd "gamerule random_tick_speed 0"
aw=$(age_at $HX "$Y" $Z_LINE)
echo "  awakened_draconium_crop at age $aw after $t ticks at random_tick_speed 400"
same "C4 awakened_draconium_crop over its crux reaches age 7" "$aw" 7
if [ "$aw" = 7 ]; then
  survival
  mine $HX "$Y" $Z_LINE
  same "H1 the ripe awakened_draconium_crop broken by hand drops essence+seeds" \
    "$(dropped "$NS:awakened_draconium_essence" 6)+$(dropped "$NS:awakened_draconium_seeds" 6)" "1+1"
  creative
else
  skip "H1 the ripe awakened_draconium_crop broken by hand drops essence+seeds" "the crop did not ripen"
fi
clear_rows $Z_LINE $Z_LINE

echo "== leg 3: bone meal is spent and refused with the crux, not a target without it"
crop_cell 2 $Z_MEAL "$NS:nether_star_crop[age=0]" "$NS:nether_star_crux"
crop_cell 5 $Z_MEAL "$NS:nether_star_crop[age=0]" minecraft:stone
crop_cell 8 $Z_MEAL "minecraft:wheat[age=0]"
crop_cell 11 $Z_MEAL "$NS:nether_star_crop[age=7]" "$NS:nether_star_crux"
survival
hand minecraft:bone_meal 16
meal(){ # X: bone meal on the crop at X; sets MEAL_AGE and MEAL
  local before after
  stand "$1" $((Z_MEAL + 3))
  aim "$1" "$Y" $Z_MEAL
  before=$(inv_count minecraft:bone_meal)
  c use-item >/dev/null; w 10
  after=$(inv_count minecraft:bone_meal)
  MEAL_AGE=$(age_at "$1" "$Y" $Z_MEAL)
  MEAL="age=$MEAL_AGE spent=$((before - after))"
}
meal 2; same "B1 bone meal on nether_star_crop with its crux: the age stays 0 and the meal is spent" "$MEAL" "age=0 spent=1"
meal 5; same "B1 bone meal on nether_star_crop without a crux: the age stays 0 and the meal is kept" "$MEAL" "age=0 spent=0"
meal 8; between "B1 control: bone meal grows minecraft:wheat ($MEAL)" "$MEAL_AGE" 1 7
meal 11; same "B1 bone meal on a ripe nether_star_crop with its crux: not a target, the meal is kept" "$MEAL" "age=7 spent=0"
creative
clear_rows $Z_MEAL $Z_MEAL

echo "== leg 4: harvest counts"
setb $HX $((Y - 1)) $Z_ROW "$FARM"
survival
harvest(){ # STATE ITEM ITEM: the crop at HX, broken by hand; sets GOT1 and GOT2 to the two counts on the ground
  place $HX "$Y" $Z_ROW "$1"
  mine $HX "$Y" $Z_ROW
  GOT1=$(dropped "$2" 6); GOT2=$(dropped "$3" 6)
}
for i in "${!CROPS[@]}"; do
  cr=${CROPS[$i]}; n=$((i + 1))
  harvest "$NS:${cr}_crop[age=7]" "$NS:${cr}_essence" "$NS:${cr}_seeds"
  same "E$n ripe ${cr}_crop broken by hand drops essence+seeds" "$GOT1+$GOT2" "1+1"
  harvest "$NS:${cr}_crop[age=0]" "$NS:${cr}_essence" "$NS:${cr}_seeds"
  if [ $n -eq 1 ] && inject NEGATIVE; then want=1; else want=0; fi
  same "H1 young ${cr}_crop (age 0) drops no essence" "$GOT1" "$want"
  same "H1 young ${cr}_crop (age 0) drops 1 seeds" "$GOT2" 1
done
harvest "minecraft:wheat[age=7]" minecraft:wheat minecraft:wheat_seeds
between "H1 control: ripe minecraft:wheat drops minecraft:wheat (wheat+seeds $GOT1+$GOT2)" "$GOT1" 1 64
place $HX "$Y" $Z_ROW "$NS:nether_star_crop[age=7]"
stand $HX $((Z_ROW + 3)); no_items
cmd "setblock $HX $Y $Z_ROW minecraft:air destroy"; w 10
same "CL1 setblock destroy on a ripe nether_star_crop (the loot-table path) drops essence+seeds" \
  "$(dropped "$NS:nether_star_essence" 6)+$(dropped "$NS:nether_star_seeds" 6)" "1+1"

echo "== leg 5: cruxes drop themselves to an iron pickaxe, nothing to a wooden one"
hand minecraft:iron_pickaxe
for i in "${!CROPS[@]}"; do
  cr=${CROPS[$i]}
  place $XX "$Y" $Z_ROW "$NS:${cr}_crux"
  mine $XX "$Y" $Z_ROW 20
  same "XL$((i + 1)) ${cr}_crux broken with an iron pickaxe drops 1 of itself" "$(dropped "$NS:${cr}_crux" 6)" 1
done
hand minecraft:wooden_pickaxe
place $XX "$Y" $Z_ROW "$NS:nether_star_crux"
mine $XX "$Y" $Z_ROW 40
if [ "$(id_at $XX "$Y" $Z_ROW)" = minecraft:air ]; then
  same "X1 nether_star_crux broken with a wooden pickaxe drops 0 (needs_stone_tool)" "$(dropped "$NS:nether_star_crux" 6)" 0
else
  no "X1 nether_star_crux broken with a wooden pickaxe drops 0 (needs_stone_tool)" "the wooden pickaxe did not break it"
fi

echo "== leg 6: insanium farmland silk-touches itself, else drops dirt and a 25% essence"
hand minecraft:diamond_pickaxe
r=$(say "enchant @s minecraft:silk_touch")
printf '%s' "$r" | grep -q '"success": *true' || no "SETUP enchant the pickaxe with silk touch" "$r"
place $FX "$Y" $Z_ROW "$INSANIUM"
mine $FX "$Y" $Z_ROW
same "F2 silk touch on insanium_farmland drops farmland+dirt" \
  "$(dropped "$NS:insanium_farmland" 6)+$(dropped minecraft:dirt 6)" "1+0"
hand minecraft:iron_shovel
bad=0; essence=0; dirt=0
for ((k = 1; k <= 40; k++)); do
  place $FX "$Y" $Z_ROW "$INSANIUM"
  mine $FX "$Y" $Z_ROW
  d=$(dropped minecraft:dirt 6); f=$(dropped "$NS:insanium_farmland" 6); e=$(dropped "$NS:insanium_essence" 6)
  if isnum "$d" && isnum "$f" && isnum "$e" && [ "$d" -ge 1 ] && [ "$f" -eq 0 ]; then
    dirt=$((dirt + d)); essence=$((essence + e))
  else
    bad=$((bad + 1)); echo "  plain break $k: dirt=$d farmland=$f essence=$e"
  fi
done
echo "  40 plain breaks: dirt=$dirt insanium_essence=$essence"
same "F2 40 plain breaks of insanium_farmland each drop dirt and no farmland (breaks that did not)" "$bad" 0
between "I1 insanium_essence from 40 plain insanium_farmland breaks (25% each)" "$essence" 1 20
creative

echo "== leg 7: the five carried recipes and their wrong-ingredient controls"
place $TX "$Y" $Z_ROW minecraft:crafting_table
C4=0,2,6,8; E4=1,3,5,7
craft "R1 4 nether_star + 4 nether_star_essence + 1 wheat_seeds craft nether_star_seeds" "$NS:nether_star_seedsx1" \
  "minecraft:nether_star=$C4" "$NS:nether_star_essence=$E4" minecraft:wheat_seeds=4
craft "R1 control: a stick for the wheat_seeds crafts nothing" empty \
  "minecraft:nether_star=$C4" "$NS:nether_star_essence=$E4" minecraft:stick=4
craft "R2 4 dragon_scale + 4 dragon_egg_essence + 1 wheat_seeds craft dragon_egg_seeds" "$NS:dragon_egg_seedsx1" \
  "$NS:dragon_scale=$C4" "$NS:dragon_egg_essence=$E4" minecraft:wheat_seeds=4
craft "R2 control: a stick for the wheat_seeds crafts nothing" empty \
  "$NS:dragon_scale=$C4" "$NS:dragon_egg_essence=$E4" minecraft:stick=4
craft "R3 4 insanium_essence + 2 nether_star + 2 withering_soul + diamond_block craft nether_star_crux" "$NS:nether_star_cruxx1" \
  "$NS:insanium_essence=$C4" minecraft:nether_star=1,7 "$NS:withering_soul=3,5" minecraft:diamond_block=4
r3=$CRAFTED
craft "R3 control: dirt for the diamond_block crafts nothing" empty \
  "$NS:insanium_essence=$C4" minecraft:nether_star=1,7 "$NS:withering_soul=3,5" minecraft:dirt=4
craft "R4 4 insanium_essence + 4 dragon_scale + diamond_block craft dragon_egg_crux" "$NS:dragon_egg_cruxx1" \
  "$NS:insanium_essence=$C4" "$NS:dragon_scale=$E4" minecraft:diamond_block=4
r4=$CRAFTED
craft "R4 control: dirt for the diamond_block crafts nothing" empty \
  "$NS:insanium_essence=$C4" "$NS:dragon_scale=$E4" minecraft:dirt=4
craft "R5 insanium_essence + farmland craft insanium_farmland (shapeless)" "$NS:insanium_farmlandx1" \
  "$NS:insanium_essence=0" minecraft:farmland=1
craft "R5 control: dirt for the farmland crafts nothing" empty \
  "$NS:insanium_essence=0" minecraft:dirt=1
same "T1 the crux recipes take minecraft:diamond_block through #c:storage_blocks/diamond (R3 R4)" "$r3 $r4" \
  "$NS:nether_star_cruxx1 $NS:dragon_egg_cruxx1"
creative

echo "== leg 8: the Wither's withering soul"
cmd "difficulty easy"; cmd "gamerule mob_griefing false"; cmd "gamerule spawn_mobs false"
stand $KX $PZ
summon(){ # TYPE N: N NoAI mobs at the kill point; a FAIL SETUP unless N stand there
  local k
  for ((k = 0; k < $2; k++)); do cmd "summon $1 $KX.5 $Y $KZ.5 {Invul:0,NoAI:1b,Silent:1b,PersistenceRequired:1b}"; done
  w 10
  [ "$(entity_count "type=$1")" = "$2" ] || no "SETUP $2 $1 at the kill point" "$(entity_count "type=$1") there"
}
cmd "gamerule mob_drops false"
no_items
summon minecraft:wither 5
cmd "kill @e[type=minecraft:wither]"; w 40
same "W3 with mob_drops false, all 5 killed withers died" "$(entity_count type=minecraft:wither)" 0
same "W3 with mob_drops false, 5 killed withers leave no withering_soul" "$(dropped "$NS:withering_soul" 16)" 0
cmd "gamerule mob_drops true"
no_items
summon minecraft:wither 30
cmd "kill @e[type=minecraft:wither]"; w 40
same "W2 all 30 killed withers died" "$(entity_count type=minecraft:wither)" 0
souls=$(dropped "$NS:withering_soul" 16)
echo "  30 withers: withering_soul=$souls nether_star=$(dropped minecraft:nether_star 16)"
if inject DROPS_SELFTEST; then same "W2 30 killed withers leave withering_soul (binomial 30, 0.35)" "$souls" 0
else between "W2 30 killed withers leave withering_soul (binomial 30, 0.35)" "$souls" 2 20; fi
no_items
summon minecraft:zombie 1
cmd "kill @e[type=minecraft:zombie]"; w 40
[ "$(entity_count type=minecraft:zombie)" = 0 ] || no "SETUP the zombie died" "it is still there"
same "W2 control: a zombie killed the same way leaves withering_soul+dragon_scale" \
  "$(dropped "$NS:withering_soul" 16)+$(dropped "$NS:dragon_scale" 16)" "0+0"

echo "== leg 9: the Ender Dragon"
no_items
cmd "summon minecraft:ender_dragon $KX.5 $((Y + 6)) $KZ.5"; w 10
[ "$(entity_count type=minecraft:ender_dragon)" = 1 ] || no "SETUP one ender dragon at the kill point" "$(entity_count type=minecraft:ender_dragon) there"
cmd "kill @e[type=minecraft:ender_dragon]"
t=0
while [ $t -lt 400 ] && [ "$(entity_count type=minecraft:ender_dragon)" != 0 ]; do w 20; t=$((t + 20)); done
D2="D2 /kill removes the ender dragon with 0 dragon_scale (smoke check; Engine-blocked at 814d486 per source audit)"
if [ "$(entity_count type=minecraft:ender_dragon)" = 0 ]; then
  ok "SETUP the ender dragon is gone within $t ticks of the kill"
  w 20
  same "$D2" "$(dropped "$NS:dragon_scale" 32)" 0
else
  no "SETUP the ender dragon is gone within 400 ticks of the kill" "it is still there"
  skip "$D2" "the dragon did not die, so 0 scales proves nothing"
fi
cmd "gamerule mob_griefing true"; cmd "difficulty peaceful"

echo "== leg 10: the game log"
AS_RE='missing[ _-]?(model|texture)|unknown[ _-]?resource'
echo "  pattern: lines naming $NS: that match /$AS_RE/ (case-insensitive) in the game log"
printf 'WARN Missing texture %s:block/x\n' "$NS" | grep -i "$NS:" | grep -qiE "$AS_RE" || no "SETUP the AS1 pattern matches a sample warning"
hits=$(grep -i "$NS:" "$GAMELOG" | grep -iE "$AS_RE" | head -5)
same "AS1 the game log has no missing-model, missing-texture or unknown-resource line for $NS" "$hits" ""

ingame_finish
