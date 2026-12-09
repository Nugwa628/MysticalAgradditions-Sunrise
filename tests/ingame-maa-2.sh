#!/bin/bash
# MAA-2 in game (docs/slices/maa-2.md §7): farmland, tint, creative tab, config, fertilizers and the 10% fertilized essence; SELFTEST=1 flips S1-S7, NEGATIVE=1 N1, DROPS_SELFTEST=1 the soul batch.

# shellcheck source=tests/lib/ingame-common.sh disable=SC1091
source "$(dirname "$0")/lib/ingame-common.sh"

# ---- Mystical Agriculture must carry MA-2 (the farmland_till serializer, D-MAA2 §2.1); checked before the log opens.
MA_MIN=2a55fd2
ma_dir=${MA_WITH-$MA_REPO_DEFAULT}
case $ma_dir in
  ''|*.smod) ;;
  *) ma_show=${ma_dir/#$HOME/\~}
     grep -q register_crafting_recipe_serializer "$ma_dir/src/farmland.rs" 2>/dev/null \
       || refuse "MA_WITH $ma_show: src/farmland.rs has no register_crafting_recipe_serializer (MA-2 is not merged there)"
     git -C "$ma_dir" merge-base --is-ancestor "$MA_MIN" HEAD 2>/dev/null \
       || refuse "MA_WITH $ma_show: its HEAD does not contain $MA_MIN (MA-2 merged)" ;;
esac

NS=mysticalagradditions
MA=mysticalagriculture
INS=$NS:insanium_farmland
INS_ESS=$NS:insanium_essence
INF=$MA:inferium_farmland
INF_ESS=$MA:inferium_essence
FERT=$MA:fertilized_essence
MYST=$MA:mystical_fertilizer
NCROP=$NS:nether_star_crop
NCRUX=$NS:nether_star_crux
NESS=$NS:nether_star_essence
NSEEDS=$NS:nether_star_seeds
WHEAT=minecraft:wheat
CROPS=(nether_star dragon_egg gaia_spirit awakened_draconium neutronium nitro_crystal)
TAB_ORDER=(insanium_farmland nether_star_crux dragon_egg_crux gaia_spirit_crux awakened_draconium_crux neutronium_crux
  nitro_crystal_crux insanium_essence withering_soul dragon_scale)
FARM=$((Y - 1))
PROBE=(python3 -I tests/png_probe.py)
CFG_NAME=$NS-common.toml

# ---- Suite helpers (MA-2's shapes, kept local).
mode(){ cmd "gamemode $1 @s"; w 2; }
clear_items(){ cmd "kill @e[type=minecraft:item]"; cmd "kill @e[type=minecraft:experience_orb]"; w 5; }
stand(){ c tp "$1.5" "$Y" "$(($2 + 2)).5" >/dev/null; w 3; } # X Z: the player two blocks south of X Z
go(){ c tp "$1.5" "$Y" "$2.5" >/dev/null; c --timeout 180 wait-ready >/dev/null; w 5; } # X Z: the player there, its chunks sent to the client
set_at(){ c setblock "$1" "$2" "$3" "$4" >/dev/null; w 2; } # X Y Z STATE
cell(){ # STATE X Z [GROUND] [UNDER]: UNDER at Y-2, GROUND (vanilla wet farmland) at Y-1, STATE at Y; a FAIL SETUP when it does not read back
  local got
  [ -z "${5:-}" ] || set_at "$2" $((Y - 2)) "$3" "$5"
  set_at "$2" $FARM "$3" "${4:-minecraft:farmland[moisture=7]}"
  set_at "$2" "$Y" "$3" "$1"
  got=$(block_state "$2" "$Y" "$3")
  [ "$got" = "$1" ] || no "SETUP $1 at $2 $Y $3" "reads back [$got]"
}
age_of(){ block_state "$2" "$Y" "$3" | sed -nE "s/^$1\[(.*,)?age=([0-9]+).*/\2/p"; } # BLOCK X Z: its age, empty when another block stands there
is_air(){ case $(block_state "$1" "$2" "$3") in minecraft:air*) echo yes ;; *) echo no ;; esac; } # X Y Z
yes_if(){ if "$@"; then echo yes; else echo no; fi; } # TEST...: `yes` when the test holds
rule(){ # NAME VALUE: set, then read back
  local r
  cmd "gamerule $1 $2"
  r=$(say "gamerule $1")
  case $r in *"Game rule $1 is currently set to $2"*) ;; *) no "SETUP gamerule $1 $2" "reads back: $r" ;; esac
}
try(){ OUT=$(c "$@" 2>&1); RC=$?; } # CTL-ARGS: the reply in OUT, the exit status in RC
refused(){ # true when the last `try` reply is an error
  [ "$RC" -ne 0 ] && return 0
  printf '%s' "$OUT" | python3 -c '
import json, sys
try:
    d = json.load(sys.stdin)
except ValueError:
    sys.exit(0)
sys.exit(0 if "error" in d or d.get("ok") is False or d.get("success") is False else 1)'
}
refusal(){ if [ "$2" = yes ] && refused; then ok "$1"; else no "$1" "rc=$RC no-effect=$2 reply=$OUT"; fi; } # LABEL NO-EFFECT
PY_FIND='
import json, sys
def find(o, key):
    if isinstance(o, dict):
        if key in o:
            return o
        for v in o.values():
            r = find(v, key)
            if r is not None:
                return r
    elif isinstance(o, list):
        for v in o:
            r = find(v, key)
            if r is not None:
                return r
    return None
def vec(p):
    return [p["x"], p["y"], p["z"]] if isinstance(p, dict) else list(p)
d = json.load(sys.stdin)
'
target(){ # X Y Z: the crosshair hit height above Y when the crosshair is on block X Y Z, else `off: <looking-at>`
  c looking-at | python3 -c "$PY_FIND"'
want = [int(a) for a in sys.argv[1:4]]
h = find(d, "point")
if h is None or "pos" not in h or [int(round(v)) for v in vec(h["pos"])] != want:
    print("off: " + json.dumps(d)[:300])
else:
    print("%.4f" % (vec(h["point"])[1] - want[1]))' "$1" "$2" "$3" 2>/dev/null || echo "off: no reply"
}
aim_low(){ # X Z: the crosshair on the low point of the block at X Y Z; a FAIL SETUP and false when it is not on X Y Z
  local t
  stand "$1" "$2"; c look-at "$1.5" "$Y.1" "$2.5" >/dev/null; w 2
  t=$(target "$1" "$Y" "$2")
  case $t in off*) no "SETUP the crosshair is not on $1 $Y $2" "$t"; return 1 ;; esac
}
aim_ground(){ # X Z: the crosshair on the top face of the block at X FARM Z, from two blocks south; false when it is not
  local t
  stand "$1" "$2"; c look-at block "$1" $FARM "$2" up >/dev/null; w 2
  t=$(target "$1" $FARM "$2")
  case $t in off*) no "SETUP the crosshair is not on $1 $FARM $2" "$t"; return 1 ;; esac
}
use_held(){ c use-item >/dev/null; w 5; }
health(){ c state | python3 -c "$PY_FIND"'
h = find(d, "health")
print(int(float(h["health"])) if h else "NaN")' 2>/dev/null || echo NaN; }
INV0='' INV1='' GROUND=''
snap_before(){ INV0=$(c inventory); }
snap_after(){ INV1=$(c inventory); GROUND=$(c entities "$1"); } # RADIUS: the inventory and the entities within RADIUS now
brk(){ # X Z: clear old drops, then break X Y Z as the player with the held item and let the drops settle
  clear_items
  stand "$1" "$2"
  snap_before
  c break "$1" "$Y" "$2" --timeout 40 >/dev/null 2>&1; w 20
  snap_after 6
}
broke(){ # ITEM: how many of ITEM the last snapshot pair shows gained, on the ground or in the inventory
  python3 -c '
import json, sys
w = sys.argv[1]
inv0 = json.loads(sys.argv[2]).get("counts", {})
inv1 = json.loads(sys.argv[3]).get("counts", {})
ground = json.loads(sys.argv[4]).get("entities", [])
print(inv1.get(w, 0) - inv0.get(w, 0) + sum(e["item"]["count"] for e in ground if e.get("item", {}).get("item") == w))' "$1" "$INV0" "$INV1" "$GROUND" 2>/dev/null || echo NaN
}
census(){ # X0 Y0 Z0 X1 Y1 Z1: the block counts of the box as one JSON object, read in pieces of at most 32768 blocks
  local x z x1 z1
  for ((x = $1; x <= $4; x += 16)); do
    x1=$((x + 15 < $4 ? x + 15 : $4))
    for ((z = $3; z <= $6; z += 16)); do
      z1=$((z + 15 < $6 ? z + 15 : $6))
      c blocks "$x" "$2" "$z" "$x1" "$5" "$z1"; echo
    done
  done | python3 -c '
import json, sys
total, errors = {}, []
for line in sys.stdin:
    if not line.strip():
        continue
    try:
        d = json.loads(line)
    except ValueError:
        errors.append(line.strip()[:120])
        continue
    if "error" in d:
        errors.append(d["error"])
    for k, v in d.get("counts", {}).items():
        total[k] = total.get(k, 0) + v
print(json.dumps({"counts": total, "errors": errors}))'
}
of(){ # CENSUS ID...: the summed count of the ids in a census reply; NaN when the census had errors
  python3 -c '
import json, sys
d = json.loads(sys.argv[1])
print("NaN" if d.get("errors") else sum(d["counts"].get(k, 0) for k in sys.argv[2:]))' "$@" 2>/dev/null || echo NaN
}
need(){ [ "$2" = "$3" ] || no "SETUP $1" "got [$2], want [$3]"; } # WHAT GOT WANT: a FAIL SETUP only when the arrangement is not as built

# ---- The config file $CFG (mod-settings: <game dir>/config/<mod id>-common.toml, polled once a second).
cfg_write(){ # SOUL SCALES FERTILIZABLE: the whole file, then 80 ticks (4 s) for the once-a-second reload
  printf '[General]\nwitheringSoulChance = %s\ndragonScalesAmount = %s\nfertilizableTier6Crops = %s\n' "$1" "$2" "$3" > "$CFG"
  w 80
}
cfg_key(){ sed -nE "s/^[[:space:]]*$1[[:space:]]*=[[:space:]]*([^[:space:]#]+).*/\1/p" "$CFG" 2>/dev/null | head -1; } # KEY: its value in the file
cfg_errors(){ # the game-log lines that report a failed load of the config file
  cat "$GAMELOG" "$GAME_DIR/logs/latest.log" 2>/dev/null | grep -F "$CFG_NAME" | grep -iE 'err|fail|refus|invalid|range'
}

# ---- Crafting at a table: grid 100-108, result 200 (MA-2's helpers).
CX=70 CZ=96
menu_slot(){ # ITEM: the player-inventory slot of the open menu that holds ITEM
  c screen | python3 -c '
import json, sys
for s in json.load(sys.stdin).get("slots", []):
    if s.get("item") == sys.argv[1] and s.get("slot", 999) < 100:
        print(s["slot"])
        break' "$1" 2>/dev/null
}
slot_item(){ # SLOT: `ITEM xCOUNT`, `empty`, or `no menu`
  c screen | python3 -c '
import json, sys
d = json.load(sys.stdin)
if "slots" not in d:
    print("no menu")
    sys.exit()
for s in d["slots"]:
    if s.get("slot") == int(sys.argv[1]) and s.get("item"):
        print("%s x%s" % (s["item"], s.get("count")))
        break
else:
    print("empty")' "$1" 2>/dev/null
}
slot_stack(){ # SLOT: `ITEM d=DAMAGE`, `empty`, or `no menu`
  c screen | python3 -c '
import json, sys
d = json.load(sys.stdin)
if "slots" not in d:
    print("no menu")
    sys.exit()
for s in d["slots"]:
    if s.get("slot") == int(sys.argv[1]) and s.get("item"):
        print("%s d=%s" % (s["item"], s.get("damage", 0)))
        break
else:
    print("empty")' "$1" 2>/dev/null
}
craft_open(){ # ITEM COUNT...: a fresh crafting table, the inventory holding exactly these items, its menu open
  c close >/dev/null 2>&1; w 5
  set_at "$CX" "$Y" "$CZ" minecraft:air; set_at "$CX" "$Y" "$CZ" minecraft:crafting_table
  c tp "$((CX - 1)).5" "$Y" "$CZ.5" >/dev/null; w 3
  cmd "clear @s"
  while [ $# -ge 2 ]; do
    case $1 in *'['*) cmd "give @s $1 $2" ;; *) c give "$1" "$2" >/dev/null ;; esac
    shift 2
  done
  w 3
  c interact "$CX" "$Y" "$CZ" >/dev/null; w 5
  [ "$(slot_item 200)" != "no menu" ] || no "SETUP the crafting table at $CX $Y $CZ did not open"
}
grid(){ # ITEM SLOT...: one ITEM into each grid SLOT, the rest of the stack put back
  local from t
  from=$(menu_slot "$1"); shift
  [ -n "$from" ] || { no "SETUP no ${1:-item} in the open menu"; return 1; }
  c click-slot "$from" >/dev/null; w 1
  for t in "$@"; do c click-slot "$t" right >/dev/null; w 1; done
  c click-slot "$from" >/dev/null; w 2
}
craft_pick(){ c click-slot 200 >/dev/null; w 5; c click-slot 9 >/dev/null; w 3; } # the result into slot 9, the menu still open

# ---- The creative screen (its tabs are no ui widgets; an item tab shows its list in slots 900-944).
tab_points(){ # `X,Y` GUI points of the six top and six bottom tabs (CreativeModeInventoryScreen: 195x136, tabs 26x32 every 27)
  c ui | python3 -c '
import json, sys
gw, gh = json.load(sys.stdin)["gui_size"]
left, top = int((gw - 195) / 2), int((gh - 136) / 2)
for y in (top - 28 + 16, top + 136 - 4 + 16):
    for col in range(6):
        print("%d,%d" % (left + 27 * col + 13, y))' 2>/dev/null
}
ui_ids(){ # KIND [LABEL]: the ids of the enabled widgets of KIND (and LABEL) on the open screen
  c ui | python3 -c '
import json, sys
for w in json.load(sys.stdin).get("widgets", []):
    if w.get("kind") == sys.argv[1] and (len(sys.argv) < 3 or w.get("label") == sys.argv[2]) and w.get("enabled", True):
        print(w["id"])' "$@" 2>/dev/null
}
ui_display(){ # the item ids in the display slots 900-944 of the open creative tab, `-` for an empty one
  c ui | python3 -c '
import json, sys
by = {w["id"]: w for w in json.load(sys.stdin).get("widgets", [])}
out = []
for i in range(900, 945):
    st = by.get("slot-%d" % i, {}).get("stack")
    out.append(st["item"] if st and st.get("item") else "-")
print(" ".join(out))' 2>/dev/null
}
ui_center(){ # SLOT: `X Y`, the GUI-pixel centre of slot SLOT on the open screen
  c ui | python3 -c '
import json, sys
w = {x["id"]: x for x in json.load(sys.stdin).get("widgets", [])}.get("slot-" + sys.argv[1])
if w:
    b = w["bounds"]
    print(int(b[0] + b[2] / 2), int(b[1] + b[3] / 2))' "$1" 2>/dev/null
}

# ---- Screenshots: pixel boxes of an open screen's slots (ui bounds are GUI pixels; the PNG is window pixels).
slot_box(){ # UI-JSON PNG SLOT: `X0 Y0 X1 Y1`, the item interior of SLOT in the PNG
  local size
  size=$("${PROBE[@]}" size "$2") || return 1
  python3 -c '
import json, sys
d = json.loads(sys.argv[1])
w = {x["id"]: x for x in d.get("widgets", [])}["slot-" + sys.argv[3]]
s = float(sys.argv[2].split()[0]) / d["gui_size"][0]
x, y = w["bounds"][0], w["bounds"][1]
print(" ".join(str(int(v * s)) for v in (x + 3, y + 3, x + 13, y + 13)))' "$1" "$size" "$3" 2>/dev/null
}
PY_COUNT='
import sys
sys.dont_write_bytecode = True
sys.path.insert(0, "tests")
import png_probe
_, _, rows = png_probe.decode(open(sys.argv[1], "rb").read())
def hit(p):
    r, g, b = p
    if sys.argv[2] == "dark_purple":
        return abs(r - 170) <= 24 and g <= 24 and abs(b - 170) <= 24
    return r >= 220 and g >= 220 and b <= 120
print(sum(hit(p) for row in rows for p in row))'
colour_count(){ python3 -I -c "$PY_COUNT" "$1" "$2" 2>/dev/null || echo NaN; } # PNG dark_purple|yellow: how many pixels of the frame have that text colour (0xAA00AA / 0xFFFF55)
brown(){ yes_if test "$1" -gt "$2" -a "$2" -gt "$3"; } # R G B: `yes` when R > G > B
tint_ok(){ yes_if test $((10 * $2)) -lt $((3 * $5)) -a "$3" -gt "$2" -a "$(brown "$4" "$5" "$6")" = yes; } # IR IG IB VR VG VB: `yes` when insanium G < 0.3 x vanilla G and B > G, vanilla R > G > B
has_id(){ printf '%s\n' "$1" | tr ' ' '\n' | grep -qxF "$2"; } # LIST ID: true when the space-separated LIST holds ID

# ---- Start: a missing config file so the game writes its defaults (CF1).
ingame_init "## MAA-2:"
CFG=$GAME_DIR/config/$CFG_NAME
"${PROBE[@]}" --self-test >/dev/null || no "SETUP tests/png_probe.py --self-test failed"
rm -f "$CFG"
launch fresh
ingame_platform -2 -2 92 100 50 104
rule random_tick_speed 0
mode creative

echo "== leg 0: bind (z 0)"
go 0 4
for n in 0 1 2 3 4 5 6 7; do
  set_at 0 "$Y" 0 "${INS}[moisture=$n]"
  same "F5 ${INS}[moisture=$n] reads back" "$(block_state 0 "$Y" 0)" "${INS}[moisture=$n]"
done
try setblock 2 "$Y" 0 "$NS:not_a_block"; w 2
refusal "F5 control: setblock of $NS:not_a_block is refused and the block stays air" "$(is_air 2 "$Y" 0)"
for pair in H2:fertilized_essence G3:mystical_fertilizer; do
  cmd "clear @s"; c give "$MA:${pair#*:}" 5 >/dev/null; w 3
  same "${pair%%:*} give $MA:${pair#*:} 5 (the MA id resolves)" "$(inv_count "$MA:${pair#*:}")" 5
done
cmd "clear @s"
cmd "fill 0 $Y 0 4 $Y 0 minecraft:air"

echo "== CF1: the config file written with its defaults at start"
if [ -f "$CFG" ]; then
  ok "CF1 $CFG_NAME was written into the game's config folder"
  same "CF1 the written defaults" "$(cfg_key witheringSoulChance) $(cfg_key dragonScalesAmount) $(cfg_key fertilizableTier6Crops)" "0.35 8 false"
  check "CF1 the keys sit under [General]" "$(cat "$CFG")" '^\[General\]'
else
  found=$(find "$GAME_DIR" -name "$CFG_NAME" 2>/dev/null | head -3)
  no "CF1 $CFG_NAME was written into the game's config folder" "not at config/$CFG_NAME; found: [${found:-none}]"
fi

echo "== leg 1: trample (z 10, survival)"
set_at 0 $FARM 10 "${INS}[moisture=7]"
set_at 4 $FARM 10 "minecraft:farmland[moisture=7]"
mode survival
rule natural_health_regeneration false
cmd "effect give @s minecraft:instant_health 1 5"; w 10
h0=$(health)
c tp 0.5 $((Y + 4)) 10.5 >/dev/null; w 40
h1=$(health)
echo "  health before the fall $h0, after landing on insanium farmland $h1"
if inject SELFTEST; then want=minecraft:dirt; else want="${INS}[moisture=7]"; fi # S1
same "F3 a survival player landing from 4 blocks leaves insanium farmland" "$(block_state 0 $FARM 10)" "$want"
if isnum "$h0" && isnum "$h1"; then
  same "F3 the landing on insanium farmland still deals fall damage (health $h0 -> $h1)" "$(yes_if [ "$h1" -lt "$h0" ])" yes
else
  no "F3 the landing on insanium farmland still deals fall damage" "health not read: [$h0] [$h1]"
fi
c tp 4.5 $((Y + 4)) 10.5 >/dev/null; w 40
same "F3 control: the same landing tramples vanilla farmland to dirt" "$(block_state 4 $FARM 10)" minecraft:dirt
cmd "effect give @s minecraft:instant_health 1 5"
rule natural_health_regeneration true
mode creative

echo "== leg 2: dry-out and wetting (z 20; random_tick_speed 1000 for 300 ticks)"
set_at 0 $FARM 20 "${INS}[moisture=7]"
set_at 2 $FARM 20 "${INS}[moisture=0]"
set_at 4 $FARM 20 "minecraft:farmland[moisture=0]"
set_at 15 $((FARM - 1)) 20 minecraft:stone; set_at 15 $FARM 20 minecraft:water
set_at 12 $FARM 20 "${INS}[moisture=0]"
c tp 8.5 "$Y" 24.5 >/dev/null; w 5
rule random_tick_speed 1000
long_wait 300
rule random_tick_speed 0
same "F4 insanium farmland at moisture 7 with no water dries to moisture 0" "$(block_state 0 $FARM 20)" "${INS}[moisture=0]"
if inject SELFTEST; then want=minecraft:dirt; else want="${INS}[moisture=0]"; fi # S2
same "F4 insanium farmland at moisture 0 with no water stays farmland, never dirt" "$(block_state 2 $FARM 20)" "$want"
same "F4 control: vanilla farmland at moisture 0 with no crop turns to dirt" "$(block_state 4 $FARM 20)" minecraft:dirt
same "F4 insanium farmland 3 blocks from water is wetted to 7" "$(block_state 12 $FARM 20)" "${INS}[moisture=7]"
set_at 20 $FARM 20 "${INS}[moisture=7]"
set_at 20 "$Y" 20 minecraft:stone; w 3
same "F6 a solid block set above insanium farmland turns it to dirt" "$(block_state 20 $FARM 20)" minecraft:dirt
set_at 22 $FARM 20 "minecraft:farmland[moisture=7]"
set_at 22 "$Y" 20 minecraft:stone; w 3
same "F6 control: the same block above vanilla farmland turns it to dirt" "$(block_state 22 $FARM 20)" minecraft:dirt

echo "== leg 3: moist soil (z 30)"
set_at 0 $FARM 30 "${INS}[moisture=7]"
set_at 2 $FARM 30 minecraft:stone
for tag in minecraft:grows_crops minecraft:supports_crops; do
  same "F5 $INS is in #$tag" "$(test_count "block 0 $FARM 30 #$tag")" 1
  same "F5 control: minecraft:stone is not in #$tag" "$(test_count "block 2 $FARM 30 #$tag")" 0
done
cell "${NCROP}[age=0]" 6 30 "${INS}[moisture=7]" "$NCRUX"
set_at 9 $((FARM - 1)) 30 minecraft:stone; set_at 9 $FARM 30 minecraft:water
c tp 6.5 "$Y" 34.5 >/dev/null; w 5
rule random_tick_speed 400
t=0
while [ $t -lt 1800 ]; do
  w 20; t=$((t + 20))
  a=$(age_of "$NCROP" 6 30)
  isnum "$a" && [ "$a" -ge 1 ] && break
done
rule random_tick_speed 0
a=$(age_of "$NCROP" 6 30)
echo "  nether_star_crop on insanium farmland at age ${a:-none} after $t ticks at random_tick_speed 400"
between "F5 nether_star_crop over its crux on insanium farmland grows" "${a:-none}" 1 7
same "F5 the insanium farmland under the growing crop stays at moisture 7" "$(block_state 6 $FARM 30)" "${INS}[moisture=7]"

echo "== leg 4: tooltip and names"
check "A2 give $INS names it \"Insanium Farmland\"" "$(say "give @s $INS")" "Insanium Farmland"
check "A2 control: give minecraft:stick names it \"Stick\"" "$(say "give @s minecraft:stick")" "Stick"
check "A2 the tier line keys read \"Tier: 6\"" \
  "$(say 'tellraw @s {"translate":"tooltip.mysticalagriculture.tier","with":[{"translate":"cropTier.mysticalagradditions.6"}]}')" "Tier: 6"
check "A2 the tab title key itemGroup.$NS reads \"Mystical Agradditions\"" "$(say "tellraw @s {\"translate\":\"itemGroup.$NS\"}")" "Mystical Agradditions"
cmd "clear @s"
mode survival
cmd "item replace entity @s hotbar.0 with $INS"
cmd "item replace entity @s hotbar.1 with $INF"
cmd "item replace entity @s hotbar.2 with minecraft:stick"
cmd "item replace entity @s hotbar.3 with minecraft:farmland"
c select 9 >/dev/null; w 5
c open-inventory >/dev/null; w 10
UI=$(c ui)
shot maa2-hotbar-tint.png
declare -A HOVER=()
read -r ex ey <<< "$(ui_center 20)" # an empty main-inventory slot: a drag from it leaves the cursor over the hotbar slot with nothing carried
for s in 0 1 2; do
  read -r hx hy <<< "$(ui_center "$s")"
  if [ -z "${hy:-}" ]; then no "SETUP slot-$s has no bounds in the inventory screen"; continue; fi
  c drag-at "$ex" "$ey" "$hx" "$hy" >/dev/null; w 10
  shot "maa2-tooltip-$s.png"
  HOVER[$s]=tests/results/maa2-tooltip-$s.png
done
pur_ins=$(colour_count "${HOVER[0]:-}" dark_purple); yel_inf=$(colour_count "${HOVER[1]:-}" yellow)
pur_stick=$(colour_count "${HOVER[2]:-}" dark_purple); yel_stick=$(colour_count "${HOVER[2]:-}" yellow)
echo "  text-colour pixels: insanium hover dark purple $pur_ins; inferium hover yellow $yel_inf; stick hover dark purple $pur_stick, yellow $yel_stick"
if isnum "$pur_ins" && isnum "$yel_inf" && isnum "$pur_stick" && isnum "$yel_stick"; then
  same "F7 control: hovering MA's inferium farmland shows its yellow tier line (>= 4 more yellow pixels than the stick)" "$(yes_if [ "$yel_inf" -ge $((yel_stick + 4)) ])" yes
  same "F7 control: hovering a stick shows no dark purple text" "$pur_stick" 0
  same "F7 hovering insanium farmland shows its tier line in dark purple (>= 4 pixels of 0xAA00AA)" "$(yes_if [ "$pur_ins" -ge 4 ])" yes
else
  no "F7 the tooltip screenshots decode" "counts [$pur_ins] [$yel_inf] [$pur_stick] [$yel_stick]"
fi

echo "== leg 12 (item half): the farmland item tint in the hotbar"
PNG=tests/results/maa2-hotbar-tint.png
read -ra bi <<< "$(slot_box "$UI" "$PNG" 0)"
read -ra bv <<< "$(slot_box "$UI" "$PNG" 3)"
if [ "${#bi[@]}" -eq 4 ] && [ "${#bv[@]}" -eq 4 ]; then
  read -r ir ig ib < <("${PROBE[@]}" mean "$PNG" "${bi[@]}")
  read -r vr vg vb < <("${PROBE[@]}" mean "$PNG" "${bv[@]}")
  echo "  insanium farmland item RGB $ir $ig $ib; vanilla farmland item RGB $vr $vg $vb"
  same "K1 control: the vanilla farmland item is brown (R > G > B)" "$(brown "${vr:-0}" "${vg:-0}" "${vb:-0}")" yes
  same "K1 the insanium farmland item is tinted 0x40005E (G < 0.3 x vanilla G, B > G)" "$(tint_ok "${ir:-0}" "${ig:-0}" "${ib:-0}" "${vr:-0}" "${vg:-0}" "${vb:-0}")" yes
else
  no "K1 the hotbar slots are found in the inventory screen" "ui has no slot-0/slot-3 bounds or the PNG did not decode"
fi
c close >/dev/null; w 5
cmd "clear @s"; c select 1 >/dev/null
mode creative

echo "== leg 5: insanium essence converts farmland (z 40, survival)"
set_at 0 $FARM 40 "minecraft:farmland[moisture=5]"
set_at 3 $FARM 40 "${INF}[moisture=5]"
set_at 6 $FARM 40 "${INS}[moisture=5]"
set_at 9 $FARM 40 minecraft:dirt
mode survival
cmd "clear @s"; hand "$INS_ESS" 3
if aim_ground 0 40; then
  use_held
  same "F8 insanium essence on vanilla farmland makes insanium farmland, moisture kept" "$(block_state 0 $FARM 40)" "${INS}[moisture=5]"
  same "F8 the conversion spends one essence (3 -> 2)" "$(inv_count "$INS_ESS")" 2
fi
cmd "clear @s"; hand "$INS_ESS" 3
if aim_ground 3 40; then
  use_held
  same "F8 insanium essence on inferium farmland makes insanium farmland, moisture kept" "$(block_state 3 $FARM 40)" "${INS}[moisture=5]"
  same "F8 the inferium conversion spends one essence (3 -> 2)" "$(inv_count "$INS_ESS")" 2
fi
cmd "clear @s"; hand "$INS_ESS" 3
if aim_ground 6 40; then
  use_held
  same "F8 control: insanium essence on insanium farmland leaves it" "$(block_state 6 $FARM 40)" "${INS}[moisture=5]"
  if inject NEGATIVE; then want=2; else want=3; fi # N1
  same "F8 control: insanium essence on insanium farmland is not spent (stays 3)" "$(inv_count "$INS_ESS")" "$want"
fi
cmd "clear @s"; hand "$INS_ESS" 3
if aim_ground 9 40; then
  use_held
  same "F8 control: insanium essence on dirt leaves it" "$(block_state 9 $FARM 40)" minecraft:dirt
  same "F8 control: insanium essence on dirt is not spent (stays 3)" "$(inv_count "$INS_ESS")" 3
fi
echo "  80 conversions of inferium farmland at 20 $FARM 40 (25% pop of inferium essence each)"
cmd "clear @s"; clear_items
converted=0
set_at 20 $FARM 40 "${INF}[moisture=5]"
if aim_ground 20 40; then
  snap_before
  for ((k = 1; k <= 80; k++)); do
    hand "$INS_ESS" 8
    set_at 20 $FARM 40 "${INF}[moisture=5]"
    use_held
    [ "$(block_state 20 $FARM 40)" = "${INS}[moisture=5]" ] && converted=$((converted + 1))
  done
  w 20
  snap_after 8
  pops=$(broke "$INF_ESS")
  echo "  converted $converted of 80; inferium essence popped $pops"
  same "F8 80 uses on inferium farmland convert 80 times" "$converted" 80
  between "F8 80 conversions of inferium farmland pop 8..32 inferium essence (p 0.25, mean 20)" "$pops" 8 32
fi
cmd "clear @s"; clear_items
mode creative

echo "== leg 6: harvest of 400 ripe crops per soil (z 50..69), 100 young (z 72..81)"
harvest_patch(){ # X0 SOIL LABEL: 400 ripe nether_star_crop on SOIL at x X0..X0+19, z 50..69, filled away with destroy
  local x0=$1 soil=$2 label=$3 x1=$(($1 + 19)) fert
  cmd "fill $x0 $FARM 50 $x1 $FARM 69 $soil"
  cmd "fill $x0 $Y 50 $x1 $Y 69 ${NCROP}[age=7]"
  go $((x0 + 10)) 60
  need "400 ripe crops on $label" "$(of "$(census "$x0" "$Y" 50 "$x1" "$Y" 69)" "$NCROP")" 400
  clear_items
  snap_before
  cmd "fill $x0 $Y 50 $x1 $Y 69 minecraft:air destroy"; w 40
  snap_after 24
  fert=$(broke "$FERT")
  echo "  $label: essence $(broke "$NESS"), seeds $(broke "$NSEEDS"), fertilized essence $fert"
  same "H2 400 ripe crops on $label drop exactly 400 essence" "$(broke "$NESS")" 400
  same "H3 400 ripe crops on $label drop exactly 400 seeds (no secondary seed on any tier)" "$(broke "$NSEEDS")" 400
  if [ "$label" = "insanium farmland" ] && inject SELFTEST; then lo=0; hi=0; else lo=16; hi=64; fi # S3
  between "H2 400 ripe crops on $label drop 16..64 fertilized essence (binomial 400, 0.1)" "$fert" "$lo" "$hi"
  clear_items
}
harvest_patch 0 "${INS}[moisture=7]" "insanium farmland"
harvest_patch 30 "${INF}[moisture=7]" "inferium farmland"
harvest_patch 60 "minecraft:farmland[moisture=7]" "vanilla farmland"
cmd "fill 0 $FARM 72 9 $FARM 81 ${INS}[moisture=7]"
cmd "fill 0 $Y 72 9 $Y 81 ${NCROP}[age=0]"
go 5 77
need "100 young crops on insanium farmland" "$(of "$(census 0 "$Y" 72 9 "$Y" 81)" "$NCROP")" 100
snap_before
cmd "fill 0 $Y 72 9 $Y 81 minecraft:air destroy"; w 40
snap_after 16
same "H3 100 young crops drop seeds+essence+fertilized" "$(broke "$NSEEDS")+$(broke "$NESS")+$(broke "$FERT")" "100+0+0"
clear_items

echo "== leg 7: hand breaks (z 75) and five explosions (x 82..87, z 16..68)"
mode survival
for hx in 30 32 34 36 38; do
  cell "${NCROP}[age=7]" "$hx" 75 "${INS}[moisture=7]"
  cmd "clear @s"
  brk "$hx" 75
  same "H2 a ripe crop on insanium farmland broken by hand drops essence+seeds 1+1" "$(broke "$NESS")+$(broke "$NSEEDS")" "1+1"
done
cell "${WHEAT}[age=7]" 40 75
cmd "clear @s"
brk 40 75
between "H2 control: ripe minecraft:wheat broken by hand drops minecraft:wheat" "$(broke minecraft:wheat)" 1 64
same "H2 control: ripe minecraft:wheat drops no fertilized essence" "$(broke "$FERT")" 0
cmd "clear @s"
mode creative
boom_ess=0
for z0 in 16 28 40 52 64; do # one blast often leaves 0 or 1 essence (decay and the blast itself), so five apart are summed
  cmd "fill 82 $FARM $z0 87 $FARM $((z0 + 4)) ${INS}[moisture=7]"
  cmd "fill 82 $Y $z0 87 $Y $((z0 + 4)) ${NCROP}[age=7]"
  go 74 $((z0 + 2))
  need "30 ripe crops for the explosion at z $z0" "$(of "$(census 82 "$Y" "$z0" 87 "$Y" $((z0 + 4)))" "$NCROP")" 30
  clear_items
  snap_before
  cmd "summon minecraft:tnt 84.5 $Y $((z0 + 2)).5 {fuse:1}"; w 40
  snap_after 16
  e=$(broke "$NESS")
  echo "  explosion over 30 ripe crops at z $z0: essence $e, seeds $(broke "$NSEEDS"), fertilized $(broke "$FERT"), crops left $(of "$(census 82 "$Y" "$z0" 87 "$Y" $((z0 + 4)))" "$NCROP")"
  if isnum "$e"; then boom_ess=$((boom_ess + e)); else boom_ess=NaN; fi
done
between "H2 five explosions over 30 ripe crops each drop their essence (the loot_drops path)" "$boom_ess" 1 150
clear_items

echo "== leg 8: fertilizers on tier-6 crops, default config (z 86, survival)"
fert_on(){ # ITEM X Z BLOCK: ITEM x8 in hand, used on the crop at X Y Z; sets USED (the age of BLOCK there) to `age=A spent=N`, empty when the aim failed
  local before
  USED=
  cmd "clear @s"; hand "$1" 8
  aim_low "$2" "$3" || return 1
  before=$(inv_count "$1")
  use_held
  USED="age=$(age_of "$4" "$2" "$3") spent=$((before - $(inv_count "$1")))"
}
cell "${NCROP}[age=0]" 0 86 "" "$NCRUX"
cell "${NCROP}[age=0]" 2 86 "" "$NCRUX"
cell "${NCROP}[age=0]" 4 86 "" minecraft:stone
cell "${NCROP}[age=7]" 6 86 "" "$NCRUX"
cell "${WHEAT}[age=0]" 8 86
mode survival
fert_on "$FERT" 0 86 "$NCROP" && same "G3 fertilized essence on a young tier-6 crop with its crux: no growth, one spent" "$USED" "age=0 spent=1"
fert_on "$MYST" 2 86 "$NCROP" && same "G3 mystical fertilizer on a young tier-6 crop with its crux: no growth, one spent" "$USED" "age=0 spent=1"
fert_on "$FERT" 4 86 "$NCROP" && same "G3 fertilized essence on a tier-6 crop with no crux: not spent" "$USED" "age=0 spent=0"
fert_on "$MYST" 4 86 "$NCROP" && same "G3 mystical fertilizer on a tier-6 crop with no crux: not spent" "$USED" "age=0 spent=0"
fert_on "$FERT" 6 86 "$NCROP" && same "G3 fertilized essence on a ripe tier-6 crop: not spent" "$USED" "age=7 spent=0"
if fert_on "$FERT" 8 86 "$WHEAT"; then
  wa=$(age_of "$WHEAT" 8 86)
  if inject SELFTEST; then lo=0; hi=0; else lo=2; hi=5; fi # S4
  between "G3 control: fertilized essence grows minecraft:wheat 2..5 ages ($USED, MA's path unchanged)" "${wa:-none}" "$lo" "$hi"
fi
cmd "clear @s"
mode creative

echo "== leg 9: fertilizableTier6Crops = true (z 92), then back to false"
cfg_write 0.35 8 true
cell "${NCROP}[age=0]" 0 92 "" "$NCRUX"
cell "${NCROP}[age=5]" 2 92 "" "$NCRUX"
cell "${NCROP}[age=0]" 4 92 "" "$NCRUX"
cell "${NCROP}[age=0]" 6 92 "" minecraft:stone
cell "${NCROP}[age=7]" 8 92 "" "$NCRUX"
cell "${NCROP}[age=0]" 10 92 "" "$NCRUX"
mode survival
if fert_on "$FERT" 0 92 "$NCROP"; then
  between "G4 fertilized essence grows a young tier-6 crop 2..5 ages ($USED)" "$(age_of "$NCROP" 0 92)" 2 5
  check "G4 the fertilized essence is spent on the young crop" "$USED" 'spent=1$'
  check "CF1 a changed value applies while the game runs (fertilizableTier6Crops = true)" "$USED" '^age=[2-5] spent=1$'
fi
fert_on "$FERT" 2 92 "$NCROP" && same "G4 fertilized essence on an age-5 tier-6 crop caps at 7, one spent" "$USED" "age=7 spent=1"
fert_on "$MYST" 4 92 "$NCROP" && same "G4 mystical fertilizer ripens a young tier-6 crop at once, one spent" "$USED" "age=7 spent=1"
fert_on "$FERT" 6 92 "$NCROP" && same "G4 fertilized essence on a tier-6 crop with no crux: unchanged, not spent" "$USED" "age=0 spent=0"
fert_on "$FERT" 8 92 "$NCROP" && same "G4 control: a ripe tier-6 crop takes no fertilized essence" "$USED" "age=7 spent=0"
cmd "clear @s"
mode creative
cfg_write 0.35 8 false
mode survival
fert_on "$FERT" 10 92 "$NCROP" && same "G3 back to false (live reload): fertilized essence spends one and does not grow the crop" "$USED" "age=0 spent=1"
cmd "clear @s"
mode creative

echo "== leg 10: insanium_farmland_till (table at $CX $Y $CZ)"
craft_open minecraft:wooden_hoe 1 "$INS_ESS" 1 minecraft:dirt 1
grid minecraft:wooden_hoe 100; grid "$INS_ESS" 101; grid minecraft:dirt 102
same "R6 a wooden hoe + insanium essence + dirt make insanium farmland" "$(slot_item 200)" "$INS x1"
craft_pick
if inject SELFTEST; then want="minecraft:wooden_hoe d=0"; else want="minecraft:wooden_hoe d=1"; fi # S5
same "R6 the hoe stays in the grid with damage 1" "$(slot_stack 100)" "$want"
c close >/dev/null; w 5
same "R6 the crafted insanium farmland reaches the inventory" "$(inv_count "$INS")" 1
craft_open "minecraft:wooden_hoe[minecraft:damage=58]" 1 "$INS_ESS" 1 minecraft:dirt 1
grid minecraft:wooden_hoe 100; grid "$INS_ESS" 101; grid minecraft:dirt 102
same "R6 a hoe at damage 58 + insanium essence + dirt make insanium farmland" "$(slot_item 200)" "$INS x1"
craft_pick
same "R6 a hoe at damage 58 (max 59) is used up by the craft" "$(slot_stack 100)" empty
c close >/dev/null; w 5
craft_open "$INS_ESS" 1 minecraft:dirt 1
grid "$INS_ESS" 100; grid minecraft:dirt 101
same "R6 control: insanium essence + dirt with no hoe make nothing" "$(slot_item 200)" empty
c close >/dev/null; w 5
cmd "clear @s"

echo "== leg 11: the Wither's soul follows witheringSoulChance (kill point 40 96)"
KX=40 KZ=96
rule spawn_mobs false; rule mob_griefing false; cmd "difficulty easy"
c tp "$KX.5" "$Y" "$((KZ - 6)).5" >/dev/null; w 5
summon(){ # TYPE N: N NoAI mobs at the kill point; a FAIL SETUP unless N stand there
  local k
  for ((k = 0; k < $2; k++)); do cmd "summon $1 $KX.5 $Y $KZ.5 {Invul:0,NoAI:1b,Silent:1b,PersistenceRequired:1b}"; done
  w 10
  [ "$(entity_count "type=$1")" = "$2" ] || no "SETUP $2 $1 at the kill point" "$(entity_count "type=$1") there"
}
kill_batch(){ # TYPE N: summon N, kill them, let the drops land; sets SOULS
  clear_items
  summon "$1" "$2"
  cmd "kill @e[type=$1]"; w 40
  same "CF2 all $2 killed ${1#minecraft:} died" "$(entity_count "type=$1")" 0
  SOULS=$(dropped "$NS:withering_soul" 16)
}
cfg_write 1.0 8 false
kill_batch minecraft:wither 10
same "CF2 witheringSoulChance = 1.0: 10 killed withers leave exactly 10 withering_soul" "$SOULS" 10
kill_batch minecraft:zombie 1
same "CF2 control: at chance 1.0 a killed zombie leaves no withering_soul" "$SOULS" 0
cfg_write 0.0 8 false
kill_batch minecraft:wither 10
if inject DROPS_SELFTEST; then lo=1; hi=10; else lo=0; hi=0; fi
between "CF2 witheringSoulChance = 0.0: 10 killed withers leave no withering_soul" "$SOULS" "$lo" "$hi"
err0=$(cfg_errors | grep -c .)
cfg_write 7 8 false
err1=$(cfg_errors | grep -c .)
cfg_errors | tail -3 | sed 's/^/  log: /'
same "CF1 witheringSoulChance = 7 is refused with a log line naming $CFG_NAME" "$(yes_if [ "$err1" -gt "$err0" ])" yes
kill_batch minecraft:wither 10
same "CF1 after the refused value the previous chance (0.0) still holds: 10 withers leave no soul" "$SOULS" 0
cfg_write 0.35 8 false
cmd "difficulty peaceful"; rule mob_griefing true
clear_items

echo "== leg 12: the farmland tint in the world (x 20..35, z 86..95 seen from above)"
cmd "fill 20 $Y 84 35 $((Y + 8)) 95 minecraft:air"
cmd "fill 20 $FARM 86 27 $FARM 95 minecraft:farmland[moisture=7]"
cmd "fill 28 $FARM 86 35 $FARM 95 ${INS}[moisture=7]"
cmd "time set 6000"
mode spectator
c tp 28.0 $((Y + 4)) 90.5 >/dev/null; w 10
c look 180 90 >/dev/null; w 10
c key f1 tap >/dev/null; w 20
shot maa2-farmland-tint.png
c key f1 tap >/dev/null; w 5
mode creative
PNG=tests/results/maa2-farmland-tint.png
if read -r pw ph < <("${PROBE[@]}" size "$PNG" 2>/dev/null); then
  read -r vr vg vb < <("${PROBE[@]}" mean "$PNG" $((pw * 15 / 100)) $((ph * 30 / 100)) $((pw * 40 / 100)) $((ph * 70 / 100)))
  read -r ir ig ib < <("${PROBE[@]}" mean "$PNG" $((pw * 60 / 100)) $((ph * 30 / 100)) $((pw * 85 / 100)) $((ph * 70 / 100)))
  echo "  vanilla farmland patch mean RGB $vr $vg $vb; insanium farmland patch mean RGB $ir $ig $ib"
  same "K1 control: the vanilla farmland patch is brown (R > G > B)" "$(brown "${vr:-0}" "${vg:-0}" "${vb:-0}")" yes
  if inject SELFTEST; then # S6
    same "K1 the insanium farmland patch is not darker in green than vanilla (G >= vanilla G)" "$(yes_if [ "${ig:-0}" -ge "${vg:-0}" ])" yes
  else
    same "K1 the insanium farmland patch is tinted 0x40005E (G < 0.3 x vanilla G, B > G)" "$(tint_ok "${ir:-0}" "${ig:-0}" "${ib:-0}" "${vr:-0}" "${vg:-0}" "${vb:-0}")" yes
  fi
else
  no "K1 the farmland screenshot decodes" "tests/png_probe.py size $PNG failed"
fi

echo "== leg 13: creative tabs"
mode creative
cmd "clear @s"
c open-inventory >/dev/null; w 10
maa_list="" ma_ids="" building=no
for page in 1 2 3 4 5; do
  for t in $(tab_points); do
    c click-at "${t%,*}" "${t#*,}" >/dev/null; w 3
    shown=$(ui_display)
    case $shown in "minecraft:oak_log "*) building=yes ;; esac
    case $shown in
      "$NS:"*) [ -n "$maa_list" ] || { maa_list=$shown; echo "  the $NS tab is $t on page $page"; } ;;
      "$MA:"*)
        if [ -z "$ma_ids" ]; then
          echo "  the $MA tab is $t on page $page"
          read -r gx gy <<< "$(ui_center 922)"
          ma_ids=$shown
          if [ -n "${gy:-}" ]; then c scroll-at "$gx" "$gy" -20 >/dev/null; w 3; ma_ids+=" $(ui_display)"; fi
        fi ;;
    esac
  done
  [ -n "$maa_list" ] && [ -n "$ma_ids" ] && break
  nxt=$(ui_ids button ">" | head -1)
  [ -n "$nxt" ] || break
  c click "$nxt" >/dev/null; w 3
done
c close >/dev/null; w 5
same "N1 control: the Building Blocks tab (first item minecraft:oak_log) is found" "$building" yes
if inject SELFTEST; then want=absent; else want=found; fi # S7
same "N1 a creative tab lists this add-on's items first" "$(if [ -n "$maa_list" ]; then echo found; else echo absent; fi)" "$want"
want_list=$(printf '%s ' "${TAB_ORDER[@]/#/$NS:}")
got_list=$(printf '%s\n' "$maa_list" | tr ' ' '\n' | grep -v '^-$' | tr '\n' ' ')
same "N1 the tab lists the 10 ids of 9.0.5 in order" "${got_list% }" "${want_list% }"
if [ -n "$ma_ids" ]; then
  missing=()
  for cr in "${CROPS[@]}"; do
    for kind in essence seeds; do
      has_id "$ma_ids" "$NS:${cr}_$kind" || missing+=("${cr}_$kind")
    done
  done
  same "N2 the $MA tab holds the six tier-6 essences and seeds (missing)" "${missing[*]}" ""
  same "N2 control: the $MA tab holds $INF_ESS" "$(yes_if has_id "$ma_ids" "$INF_ESS")" yes
else
  no "N2 the $MA tab is found" "no creative tab starts with a $MA: item"
fi

shutdown
echo "== leg 14: the game log (after quit)"
AS_RE='missing[ _-]?(model|texture)|unknown[ _-]?resource|blockstate definition'
echo "  pattern: lines naming $NS: or $NS that match /$AS_RE/ (case-insensitive) in the game log"
printf 'WARN Missing texture %s:block/x\n' "$NS" | grep -i "$NS" | grep -qiE "$AS_RE" || no "SETUP the AS2 pattern matches a sample warning"
logs=("$GAMELOG")
[ -f "$GAME_DIR/logs/latest.log" ] && logs+=("$GAME_DIR/logs/latest.log")
between "AS2 control: the game log names the mod as started" "$(cat "${logs[@]}" | grep -c -E "^Starting .* with $MOD_ID\$")" 1 99
hits=$(cat "${logs[@]}" | grep -i "$NS" | grep -iE "$AS_RE" | head -5)
same "AS2 the game log has no missing-model, missing-texture, unknown-resource or blockstate line for $NS" "$hits" ""

ingame_finish
