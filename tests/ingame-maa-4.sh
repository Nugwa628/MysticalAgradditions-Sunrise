#!/bin/bash
# MAA-4 in game (docs/slices/maa-4.md §6.2): essence coal, coal blocks, essence apples, essenceAppleDuration and their recipes; SELFTEST=1 flips S1-S8, NEGATIVE=1 N1.

# shellcheck source=tests/lib/ingame-common.sh disable=SC1091
source "$(dirname "$0")/lib/ingame-common.sh"

# ---- Mystical Agriculture must carry MA-3 (as MAA-3's suite); checked before the log opens.
MA_MIN=47c4ede
ma_dir=${MA_WITH-$MA_REPO_DEFAULT}
case $ma_dir in
  ''|*.smod) ;;
  *) ma_show=${ma_dir/#$HOME/\~}
     grep -q register_recipe_type "$ma_dir/src/infusion_recipe.rs" 2>/dev/null \
       || refuse "MA_WITH $ma_show: src/infusion_recipe.rs has no register_recipe_type (MA-3 is not merged there)"
     git -C "$ma_dir" merge-base --is-ancestor "$MA_MIN" HEAD 2>/dev/null \
       || refuse "MA_WITH $ma_show: its HEAD does not contain $MA_MIN (MA-3 merged)" ;;
esac

NS=mysticalagradditions
MA=mysticalagriculture
TIERS=(inferium prudentium tertium imperium supremium insanium)
GATED_TIERS=(prudentium tertium imperium supremium)
COAL_TICKS=(2400 4800 9600 19200 38400 76800)
BLOCK_TICKS=(21600 43200 86400 172800 345600 691200)
NUTRITION=(6 8 10 12 16 20)
SATURATION=(3.6 6.4 10.0 14.4 22.4 32.0)
EFFECTS=(absorption speed resistance regeneration strength haste)
APPLE_TICKS=3600 # essenceAppleDuration 180 s x 20
EAT_SLACK=60 # the 1.6 s eat finishes inside the 1.7 s hold; a few ticks pass before the readout
INS_ESS=$NS:insanium_essence
ess_of(){ if [ "$1" = insanium ]; then echo "$INS_ESS"; else echo "$MA:$1_essence"; fi; } # TIER: its essence id
TAB_ORDER=(insanium_block insanium_ingot_block insanium_gemstone_block insanium_farmland
  inferium_coal_block prudentium_coal_block tertium_coal_block imperium_coal_block supremium_coal_block insanium_coal_block
  nether_star_crux dragon_egg_crux gaia_spirit_crux awakened_draconium_crux neutronium_crux nitro_crystal_crux
  insanium_essence insanium_ingot insanium_nugget insanium_gemstone nether_star_shard withering_soul dragon_egg_chunk dragon_scale
  inferium_coal prudentium_coal tertium_coal imperium_coal supremium_coal insanium_coal
  inferium_apple prudentium_apple tertium_apple imperium_apple supremium_apple insanium_apple)
# The §2.2 recipes: ROW|FILE|RESULT|COUNT|INPUTS (ID*N); GATED adds |TIER.
ACTIVE=()
for t in inferium insanium; do
  e=$(ess_of "$t")
  ACTIVE+=("R13|${t}_coal|$NS:${t}_coal|1|minecraft:coal*1 $e*2" "R15|${t}_apple|$NS:${t}_apple|1|minecraft:golden_apple*1 $e*4")
done
for t in "${TIERS[@]}"; do
  ACTIVE+=("R14|${t}_coal_block|$NS:${t}_coal_block|1|$NS:${t}_coal*9" "R14|${t}_coal_block_uncraft|$NS:${t}_coal|9|$NS:${t}_coal_block*1")
done
GATED=()
for t in "${GATED_TIERS[@]}"; do
  GATED+=("R13|${t}_coal|$NS:${t}_coal|1|minecraft:coal*1 $MA:${t}_essence*2|$t" "R15|${t}_apple|$NS:${t}_apple|1|minecraft:golden_apple*1 $MA:${t}_essence*4|$t")
done

# ---- Suite helpers (MAA-3's shapes, kept local).
mode(){ cmd "gamemode $1 @s"; w 2; }
clear_items(){ cmd "kill @e[type=minecraft:item]"; cmd "kill @e[type=minecraft:experience_orb]"; w 5; }
stand(){ cmd "tp @s $1.5 $Y $(($2 + 2)).5"; c --timeout 180 wait-ready >/dev/null; w 3; } # X Z: the player two blocks south of X Z (a server teleport), its chunks on the client
go(){ cmd "tp @s $1.5 $Y $2.5"; c --timeout 180 wait-ready >/dev/null; w 5; } # X Z: the player there (a server teleport), its chunks sent to the client
set_at(){ c setblock "$1" "$2" "$3" "$4" >/dev/null; w 2; } # X Y Z STATE
is_air(){ case $(block_state "$1" "$2" "$3") in minecraft:air*) echo yes ;; *) echo no ;; esac; } # X Y Z
yes_if(){ if "$@"; then echo yes; else echo no; fi; } # TEST...: `yes` when the test holds
success_of(){ say "$*" | python3 -c 'import json, sys; print(str(json.load(sys.stdin).get("success")).lower())' 2>/dev/null; } # COMMAND: true when it ran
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
d = json.load(sys.stdin)
'
INV0='' INV1='' GROUND=''
snap_before(){ INV0=$(c inventory); }
snap_after(){ INV1=$(c inventory); GROUND=$(c entities "$1"); } # RADIUS: the inventory and the entities within RADIUS now
broke(){ # ITEM: how many of ITEM the last snapshot pair shows gained, on the ground or in the inventory
  python3 -c '
import json, sys
w = sys.argv[1]
inv0 = json.loads(sys.argv[2]).get("counts", {})
inv1 = json.loads(sys.argv[3]).get("counts", {})
ground = json.loads(sys.argv[4]).get("entities", [])
print(inv1.get(w, 0) - inv0.get(w, 0) + sum(e["item"]["count"] for e in ground if e.get("item", {}).get("item") == w))' "$1" "$INV0" "$INV1" "$GROUND" 2>/dev/null || echo NaN
}
brk(){ # X Z SECONDS: clear old drops, then break X Y Z as the player with the held item and let the drops settle
  clear_items
  stand "$1" "$2"
  snap_before
  BRK=$(c break "$1" "$Y" "$2" --timeout "$3" 2>&1); w 20
  snap_after 6
  echo "  break $1 $Y $2: $(printf '%s' "$BRK" | head -c 200)"
}
nbt(){ data_value "block $1 $Y $2 $3"; } # X Z PATH: the saved value at PATH of the block entity at X Y Z, `absent` when none

# ---- Furnaces: input slot 0, fuel slot 1, result slot 2 (MA-2's furnace_load, the fuel chosen; `container` fills the first empty slot as a hopper does).
furnace_fuel(){ # KIND X Z FUEL: a fresh KIND at X Y Z holding raw_iron x1, then FUEL x2 (ignition burns one, one stays in the slot), then 5 ticks
  set_at "$2" "$Y" "$3" minecraft:air; set_at "$2" "$Y" "$3" "$1"
  c container "$2" "$Y" "$3" minecraft:raw_iron 1 >/dev/null; c container "$2" "$Y" "$3" "$4" 2 >/dev/null
  w 5
}
furnace_slot(){ # X Z N: the item id in slot N of the furnace at X Y Z, or `empty`
  c container "$1" "$Y" "$2" | python3 -c '
import json, sys
s = json.load(sys.stdin).get("slots", [])
n = int(sys.argv[1])
o = s[n] if len(s) > n else None
print(o["item"] if o else "empty")' "$3" 2>/dev/null || echo NaN
}
burn_total(){ nbt "$1" "$2" lit_total_time; } # X Z: the furnace's lit_total_time

# ---- Food and effects (sunrise-ctl `state` player.food/saturation, `effects` active[{id, duration, amplifier}]).
food_sat(){ # `FOOD SATURATION` of the player
  c state | python3 -c "$PY_FIND"'
p = find(d, "saturation")
print(p["food"], p["saturation"])' 2>/dev/null || echo "NaN NaN"
}
PY_EFF='
e = find(d, "active")
out = []
for x in (e or {}).get("active", []):
    i = str(x.get("id", "")).split(":")[-1]
    out.append((i, x.get("amplifier"), x.get("duration")))
mode = sys.argv[1]
if mode == "ids":
    print(" ".join(sorted(i for i, _, _ in out)))
elif mode == "amps":
    print(" ".join(sorted("%s=%s" % (i, a) for i, a, _ in out)))
else:
    print(next((str(dur) for i, _, dur in out if i == mode), "none"))
'
eff(){ c effects | python3 -c "$PY_FIND$PY_EFF" "$1" 2>/dev/null || echo NaN; } # ids|amps|EFFECT: sorted ids, sorted id=amplifier, or EFFECT's ticks left (`none`)
want_ids(){ printf '%s\n' "${EFFECTS[@]:0:$1}" | LC_ALL=C sort | paste -sd' '; } # N: the first N effects, sorted
want_amps(){ printf '%s=1\n' "${EFFECTS[@]:0:$1}" | LC_ALL=C sort | paste -sd' '; } # N: the first N effects at amplifier 1, sorted
eat(){ hand "$1" 1; c use-item --hold 1.7 >/dev/null; w 5; } # ITEM: one ITEM in the main hand, held use for 1.7 s
fl_close(){ python3 -c 'import sys; print("yes" if abs(float(sys.argv[1]) - float(sys.argv[2])) <= 0.05 else "no")' "$1" "$2" 2>/dev/null || echo no; } # GOT WANT: `yes` within 0.05
fmin(){ python3 -c 'import sys; print("%.1f" % min(float(a) for a in sys.argv[1:]))' "$@" 2>/dev/null || echo NaN; } # A B...: the smallest
drain_to(){ # FOOD: a hunger effect until the food level is at most FOOD (saturation first), then cleared
  local k f
  cmd "effect give @s minecraft:hunger 60 255 true"
  for ((k = 0; k < 100; k++)); do
    w 4
    read -r f _ <<< "$(food_sat)"
    isnum "$f" && [ "$f" -le "$1" ] && break
  done
  cmd "effect clear @s"; w 2
  read -r f _ <<< "$(food_sat)"
  if ! isnum "$f" || [ "$f" -gt "$1" ]; then no "SETUP the hunger effect brought the food level to $1 or less" "food=$f"; fi
}

# ---- The config file (MAA-2 CF1: <game dir>/config/<mod id>-common.toml, polled once a second).
CFG_NAME=$NS-common.toml
cfg_write(){ # DURATION: the whole file with the other keys at their defaults, then 40 ticks (2 s) for the once-a-second reload
  printf '[General]\nwitheringSoulChance = 0.35\ndragonScalesAmount = 8\nfertilizableTier6Crops = false\nessenceAppleDuration = %s\n' "$1" > "$CFG"
  w 40
}
cfg_key(){ sed -nE "s/^[[:space:]]*$1[[:space:]]*=[[:space:]]*([^[:space:]#]+).*/\1/p" "$CFG" 2>/dev/null | head -1; } # KEY: its value in the file
cfg_errors(){ all_logs | grep -F "$CFG_NAME" | grep -F essenceAppleDuration | grep -iE 'refus|err|invalid|range'; } # the game-log lines refusing essenceAppleDuration

# ---- Crafting at a table: grid 100-108, result 200 (MAA-3's helpers).
CX=40 CZ=36
CTL_NOTE=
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
table_open(){ # a fresh crafting table, its menu open, the inventory kept
  c close >/dev/null 2>&1; w 5
  set_at "$CX" "$Y" "$CZ" minecraft:air; set_at "$CX" "$Y" "$CZ" minecraft:crafting_table
  c tp "$((CX - 1)).5" "$Y" "$CZ.5" >/dev/null; w 3
  c interact "$CX" "$Y" "$CZ" >/dev/null; w 5
  [ "$(slot_item 200)" != "no menu" ] || no "SETUP the crafting table at $CX $Y $CZ did not open"
}
craft_open(){ # ITEM COUNT...: the inventory holding exactly these items, a fresh table's menu open
  c close >/dev/null 2>&1; w 5
  cmd "clear @s"
  while [ $# -ge 2 ]; do c give "$1" "$2" >/dev/null; shift 2; done
  w 3
  table_open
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
craft_take(){ craft_pick; c close >/dev/null; w 5; } # the result into slot 9, then close
PY_PLAN='
import json, sys
def one(ing):
    if isinstance(ing, list):
        ing = ing[0]
    if isinstance(ing, dict):
        ing = ing.get("item") or "#" + ing["tag"]
    if ing.startswith("#"):
        sys.exit("no stand-in item for the tag " + ing)
    return ing
r = json.load(open(sys.argv[1]))
kind = r.get("type", "")
if ":" not in kind:
    kind = "minecraft:" + kind
place = {}
if kind == "minecraft:crafting_shaped":
    for row, line in enumerate(r["pattern"]):
        for col, ch in enumerate(line):
            if ch != " ":
                place[100 + row * 3 + col] = one(r["key"][ch])
elif kind == "minecraft:crafting_shapeless":
    for i, ing in enumerate(r["ingredients"]):
        place[100 + i] = one(ing)
else:
    sys.exit("not a crafting recipe: %s" % kind)
items = {}
for s in sorted(place):
    items.setdefault(place[s], []).append(s)
print("INPUTS", " ".join("%s*%d" % (k, len(v)) for k, v in sorted(items.items())))
res = r["result"]
print("RESULT", res.get("id") or res.get("item"), res.get("count", 1))
if sys.argv[2] == "wrong":
    place[min(place)] = "minecraft:stick"
    items = {}
    for s in sorted(place):
        items.setdefault(place[s], []).append(s)
for it, slots in items.items():
    print("PUT", it, " ".join(str(s) for s in slots))
'
recipe_file(){ local f="data/$NS/recipe/$1.json"; [ -f "$f" ] && echo "$f"; } # NAME: the recipe file of NAME
craft_recipe(){ # ROW NAME RESULT COUNT INPUTS [wrong]: the file's inputs must be INPUTS; craft it on the grid and want COUNT RESULT, or empty with `wrong` (its first ingredient a stick)
  local row=$1 name=$2 want_id=$3 want_n=$4 want_in=$5 how=${6:-right} f plan kind it slots p left file_in='' file_res='' gives=() ins=() puts=()
  f=$(recipe_file "$name")
  [ -n "$f" ] || { no "$row recipe $name" "no data/$NS/recipe/$name.json"; return; }
  plan=$(python3 -I -c "$PY_PLAN" "$f" "$how" 2>&1) || { no "$row recipe $name" "$plan"; return; }
  while read -r kind it slots; do
    case $kind in
      INPUTS) file_in="$it${slots:+ $slots}" ;;
      RESULT) file_res="$it x$slots" ;;
      PUT) read -ra p <<< "$slots"; gives+=("$it" "${#p[@]}"); ins+=("$it"); puts+=("$it $slots") ;;
    esac
  done <<< "$plan"
  if [ "$how" != wrong ]; then
    same "$row ${CTL_NOTE}$name: the file's inputs" "$file_in" "$(printf '%s\n' "$want_in" | tr ' ' '\n' | LC_ALL=C sort | paste -sd' ')"
    same "$row ${CTL_NOTE}$name: the file's result" "$file_res" "$want_id x$want_n"
  fi
  craft_open "${gives[@]}"
  for p in "${puts[@]}"; do
    read -r it slots <<< "$p"
    # shellcheck disable=SC2086
    grid "$it" $slots
  done
  if [ "$how" = wrong ]; then
    same "$row control: $name with a stick for its first ingredient makes nothing" "$(slot_item 200)" empty
    c close >/dev/null 2>&1; w 5
    return
  fi
  same "$row ${CTL_NOTE}$name makes $want_id x$want_n" "$(slot_item 200)" "$want_id x$want_n"
  craft_take
  left=$(c inventory | python3 -c '
import json, sys
counts = json.load(sys.stdin).get("counts", {})
print("made=%s left=%s" % (counts.get(sys.argv[1], 0), sum(counts.get(k, 0) for k in sys.argv[2:] if k != sys.argv[1])))' "$want_id" "${ins[@]}" 2>/dev/null)
  same "$row ${CTL_NOTE}$name: the result reaches the inventory and the inputs are consumed" "$left" "made=$want_n left=0"
}
craft_entry(){ # ENTRY [wrong]: craft_recipe for one ACTIVE or GATED entry
  local row name res n ins
  IFS='|' read -r row name res n ins _ <<< "$1"
  craft_recipe "$row" "$name" "$res" "$n" "$ins" "${2:-}"
}

# ---- Screens: the creative tabs clicked at their GUI points (no ui widgets), the item list in slots 900-944; slot centres for hovering.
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
PY_TEXT='
import sys
sys.dont_write_bytecode = True
sys.path.insert(0, "tests")
import png_probe
width, height, rows = png_probe.decode(open(sys.argv[1], "rb").read())
s = width / float(sys.argv[2])
hx, hy = float(sys.argv[3]), float(sys.argv[4])
x0, x1 = max(0, int((hx - 16) * s)), min(width, int((hx + 260) * s))
y0, y1 = max(0, int((hy - 140) * s)), min(height, int((hy + 100) * s))
box = [row[x0:x1] for row in rows[y0:y1]]
def gray(p):
    return all(abs(v - 170) <= 8 for v in p)
def yellow(p):
    r, g, b = p
    return r >= 220 and g >= 220 and abs(b - 85) <= 40
print(sum(1 for row in box if sum(gray(p) for p in row) >= 2), sum(yellow(p) for row in box for p in row))'
text_px(){ python3 -I -c "$PY_TEXT" "$@" 2>/dev/null || echo "NaN NaN"; } # PNG GUI-WIDTH HX HY: `GRAY-ROWS YELLOW-PIXELS` near the hovered point: rows holding 0xAAAAAA text, pixels of 0xFFFF55 text
gui_width(){ c ui | python3 -c 'import json, sys; print(round(json.load(sys.stdin)["gui_size"][0]))' 2>/dev/null; } # the open screen's GUI width, whole (`ui` reports a float)

# ---- The game log: lines after a mark, and the error shapes the gate and the dormant files are scanned for.
ERR_RE='error|fail|invalid|refus|unknown|could not|cannot|unable'
log_mark(){ wc -l < "$GAMELOG" 2>/dev/null || echo 0; } # the game log's current line count
log_since(){ tail -n +$(($1 + 1)) "$GAMELOG" 2>/dev/null; } # MARK: the game-log lines written after MARK
all_logs(){ cat "$GAMELOG" "$GAME_DIR/logs/latest.log" 2>/dev/null; } # every game-log line of this run

# ---- Plots on one platform (dirt at y 99, Y = 100): furnaces z 16-20, tags z 24, binds z 30, breaks z 34, table 40 36.
ingame_init "## MAA-4:"
CFG=$GAME_DIR/config/$CFG_NAME
python3 -I tests/png_probe.py --self-test >/dev/null || no "SETUP tests/png_probe.py --self-test failed"
rm -f "$CFG"
launch fresh
ingame_platform -8 -8 72 40 30 38
rule random_tick_speed 0
rule spawn_mobs false
mode creative

echo "== leg 0: bind (z 30)"
go 6 32
k=0
for t in "${TIERS[@]}"; do
  put "$NS:${t}_coal_block" $((2 * k)) 30
  same "FU2 $NS:${t}_coal_block reads back" "$(block_state $((2 * k)) "$Y" 30)" "$NS:${t}_coal_block"
  k=$((k + 1))
done
try setblock 12 "$Y" 30 "$NS:not_a_block"; w 2
refusal "FU2 control: setblock of $NS:not_a_block is refused and the block stays air" "$(is_air 12 "$Y" 30)"
for t in "${TIERS[@]}"; do
  for p in "FU1:${t}_coal" "FU3:${t}_coal_block" "AP1:${t}_apple"; do
    cmd "clear @s"; c give "$NS:${p#*:}" 5 >/dev/null; w 3
    same "${p%%:*} give $NS:${p#*:} 5" "$(inv_count "$NS:${p#*:}")" 5
  done
done
cmd "clear @s"
ma_has(){ cmd "clear @s"; try command "give @s $1 1"; w 3; if [ "$(inv_count "$1")" -ge 1 ] 2>/dev/null; then echo yes; else echo no; fi; } # ITEM: `yes` when MA registers ITEM
declare -A MA_HAS=()
for t in "${GATED_TIERS[@]}"; do MA_HAS[$t]=$(ma_has "$MA:${t}_essence"); done
cmd "clear @s"
echo "  MA_HAS: prudentium=${MA_HAS[prudentium]} tertium=${MA_HAS[tertium]} imperium=${MA_HAS[imperium]} supremium=${MA_HAS[supremium]} (give $MA:<tier>_essence)"
cmd "fill 0 $Y 30 12 $Y 30 minecraft:air"

echo "== leg 1: burn times (furnaces z 20 coal, z 18 coal blocks, z 16 controls and blast furnaces)"
go 6 22
k=0
for t in "${TIERS[@]}"; do
  furnace_fuel minecraft:furnace $((2 * k)) 20 "$NS:${t}_coal"
  furnace_fuel minecraft:furnace $((2 * k)) 18 "$NS:${t}_coal_block"
  k=$((k + 1))
done
furnace_fuel minecraft:furnace 0 16 minecraft:coal
furnace_fuel minecraft:furnace 2 16 minecraft:coal_block
furnace_fuel minecraft:blast_furnace 4 16 "$NS:inferium_coal"
furnace_fuel minecraft:blast_furnace 6 16 "$NS:inferium_coal_block"
furnace_fuel minecraft:blast_furnace 8 16 minecraft:coal
same "FU1 control: minecraft:coal in a furnace burns 1600 ticks" "$(burn_total 0 16)" 1600
same "FU3 control: minecraft:coal_block in a furnace burns 16000 ticks" "$(burn_total 2 16)" 16000
k=0
for t in "${TIERS[@]}"; do
  same "FU1 a furnace takes $NS:${t}_coal into its fuel slot (hopper-style insert)" "$(furnace_slot $((2 * k)) 20 1)" "$NS:${t}_coal"
  if [ "$t" = inferium ] && inject SELFTEST; then want=1600; else want=${COAL_TICKS[$k]}; fi # S1
  same "FU1 $NS:${t}_coal burns ${COAL_TICKS[$k]} ticks in a furnace (lit_total_time)" "$(burn_total $((2 * k)) 20)" "$want"
  same "FU3 a furnace takes $NS:${t}_coal_block into its fuel slot (hopper-style insert)" "$(furnace_slot $((2 * k)) 18 1)" "$NS:${t}_coal_block"
  if [ "$t" = inferium ] && inject SELFTEST; then want=16000; else want=${BLOCK_TICKS[$k]}; fi # S2
  same "FU3 $NS:${t}_coal_block burns ${BLOCK_TICKS[$k]} ticks in a furnace (lit_total_time)" "$(burn_total $((2 * k)) 18)" "$want"
  k=$((k + 1))
done
same "FU1 $NS:inferium_coal burns the same 2400 ticks in a blast furnace (a constant, D-MAA4-C)" "$(burn_total 4 16)" 2400
same "FU3 $NS:inferium_coal_block burns the same 21600 ticks in a blast furnace (a constant, D-MAA4-C)" "$(burn_total 6 16)" 21600
echo "  for comparison: minecraft:coal in a blast furnace reads lit_total_time $(burn_total 8 16) (vanilla's time_coal provider)"
cmd "fill 0 $Y 16 12 $Y 20 minecraft:air"
clear_items

echo "== leg 2: coal blocks break tool-free (x 0..10, z 34, survival) and their tags (z 24)"
mode survival
k=0
for t in "${TIERS[@]}"; do
  id=$NS:${t}_coal_block
  put "$id" $((2 * k)) 34
  cmd "clear @s"; c select 1 >/dev/null
  brk $((2 * k)) 34 40
  same "FU2 a bare hand breaks ${t}_coal_block" "$(is_air $((2 * k)) "$Y" 34)" yes
  same "FU2 a bare hand on ${t}_coal_block drops it x1 (no tool needed)" "$(broke "$id")" 1
  put "$id" $((2 * k)) 34
  cmd "clear @s"; hand minecraft:wooden_pickaxe
  brk $((2 * k)) 34 40
  same "FU2 a wooden pickaxe on ${t}_coal_block drops it x1" "$(broke "$id")" 1
  k=$((k + 1))
done
put minecraft:iron_block 12 34
cmd "clear @s"; c select 1 >/dev/null
brk 12 34 60
same "FU2 control: a bare hand breaks minecraft:iron_block" "$(is_air 12 "$Y" 34)" yes
same "FU2 control: minecraft:iron_block broken by hand drops nothing (its template needs a tool)" "$(broke minecraft:iron_block)" 0
cmd "clear @s"
mode creative
clear_items
go 6 28
k=0
for t in "${TIERS[@]}"; do put "$NS:${t}_coal_block" $((2 * k)) 24; k=$((k + 1)); done
put minecraft:dirt 12 24
put minecraft:coal_block 14 24
k=0
for t in "${TIERS[@]}"; do
  x=$((2 * k))
  same "FU2 ${t}_coal_block is in #minecraft:mineable/pickaxe" "$(test_count "block $x $Y 24 #minecraft:mineable/pickaxe")" 1
  same "FU2 ${t}_coal_block is in no needs_*_tool tag (stone, iron, diamond)" \
    "$(test_count "block $x $Y 24 #minecraft:needs_stone_tool") $(test_count "block $x $Y 24 #minecraft:needs_iron_tool") $(test_count "block $x $Y 24 #minecraft:needs_diamond_tool")" "0 0 0"
  same "T4 the ${t}_coal_block block is in #c:storage_blocks/${t}_coal and #c:storage_blocks" \
    "$(test_count "block $x $Y 24 #c:storage_blocks/${t}_coal") $(test_count "block $x $Y 24 #c:storage_blocks")" "1 1"
  hand "$NS:${t}_coal_block"
  same "T4 the ${t}_coal_block item is in #c:storage_blocks/${t}_coal and #c:storage_blocks" \
    "$(test_count "items entity @s weapon.mainhand #c:storage_blocks/${t}_coal") $(test_count "items entity @s weapon.mainhand #c:storage_blocks")" "1 1"
  k=$((k + 1))
done
same "FU2 control: minecraft:dirt is not in #minecraft:mineable/pickaxe" "$(test_count "block 12 $Y 24 #minecraft:mineable/pickaxe")" 0
same "T4 control: minecraft:coal_block is not in #c:storage_blocks/inferium_coal" "$(test_count "block 14 $Y 24 #c:storage_blocks/inferium_coal")" 0
same "T4 control: the inferium coal block is not in #c:storage_blocks/insanium_coal" "$(test_count "block 0 $Y 24 #c:storage_blocks/insanium_coal")" 0
hand "$NS:inferium_coal"
same "T4 control: the inferium_coal item is not in #c:storage_blocks" "$(test_count "items entity @s weapon.mainhand #c:storage_blocks")" 0
cmd "clear @s"
cmd "fill 0 $Y 24 14 $Y 24 minecraft:air"

echo "== leg 3: food (survival, difficulty easy so the food level holds)"
go 20 20
cmd "difficulty easy"
mode survival
cmd "effect clear @s"; w 2
k=0
for t in "${TIERS[@]}"; do
  read -r f0 s0 <<< "$(food_sat)"
  eat "$NS:${t}_apple"
  read -r f1 s1 <<< "$(food_sat)"
  same "AP1 ${t}_apple is eaten at food $f0 (always edible): none left in the hand" "$(inv_count "$NS:${t}_apple")" 0
  same "AP1 ${t}_apple at a full food level leaves it at 20" "$f1" 20
  ws=$(fmin "$(python3 -c 'import sys; print(float(sys.argv[1]) + float(sys.argv[2]))' "$s0" "${SATURATION[$k]}" 2>/dev/null)" 20)
  same "AP1 ${t}_apple raises saturation $s0 by ${SATURATION[$k]} (capped at the food level 20): $s1" "$(fl_close "$s1" "$ws")" yes
  k=$((k + 1))
done
cmd "effect clear @s"; w 2
read -r f0 _ <<< "$(food_sat)"
hand minecraft:apple 1
c use-item --hold 1.7 >/dev/null; w 5
if inject NEGATIVE; then want=0; else want=1; fi # N1
same "AP1 control: a minecraft:apple at food $f0 is not eaten" "$(inv_count minecraft:apple)" "$want"
cmd "clear @s"
k=0
for t in "${TIERS[@]}"; do
  drain_to 6
  read -r f0 s0 <<< "$(food_sat)"
  eat "$NS:${t}_apple"
  cmd "effect clear @s"
  read -r f1 s1 <<< "$(food_sat)"
  if [ "$t" = inferium ] && inject SELFTEST; then n=4; else n=${NUTRITION[$k]}; fi # S3
  wf=$((f0 + n)); [ "$wf" -le 20 ] || wf=20
  same "AP1 ${t}_apple at food $f0 adds nutrition ${NUTRITION[$k]} (capped at 20)" "$f1" "$wf"
  ws=$(fmin "$(python3 -c 'import sys; print(float(sys.argv[1]) + float(sys.argv[2]))' "$s0" "${SATURATION[$k]}" 2>/dev/null)" "$wf")
  same "AP1 ${t}_apple at food $f0 sets saturation $s0 + ${SATURATION[$k]} (capped at the food level): $s1" "$(fl_close "$s1" "$ws")" yes
  k=$((k + 1))
done
cmd "clear @s"
cmd "effect clear @s"
cmd "difficulty peaceful"

echo "== leg 4: effects (survival; one creative eat)"
k=0
for t in "${TIERS[@]}"; do
  cmd "effect clear @s"; w 2
  eat "$NS:${t}_apple"
  same "AP2 ${t}_apple gives exactly $((k + 1)) effects" "$(eff ids)" "$(want_ids $((k + 1)))"
  same "AP2 ${t}_apple gives each at amplifier 1 (II)" "$(eff amps)" "$(want_amps $((k + 1)))"
  for e in "${EFFECTS[@]:0:$((k + 1))}"; do
    between "AP2 ${t}_apple gives $e for essenceAppleDuration 180 s" "$(eff "$e")" $((APPLE_TICKS - EAT_SLACK)) "$APPLE_TICKS"
  done
  k=$((k + 1))
done
cmd "effect clear @s"; w 2
eat "$NS:inferium_apple"
if inject SELFTEST; then want=yes; else want=no; fi # S4
same "AP2 control: an inferium_apple gives no speed" "$(yes_if [ "$(eff speed)" != none ])" "$want"
cmd "effect clear @s"; w 2
eat "$NS:prudentium_apple"
w 100
r_abs=$(eff absorption); r_spd=$(eff speed)
eat "$NS:prudentium_apple"
for p in "absorption:$r_abs" "speed:$r_spd"; do
  e=${p%%:*}; r=${p#*:}
  if isnum "$r"; then
    between "AP2 a second prudentium_apple adds 3600 ticks to the running $e ($r left)" "$(eff "$e")" $((r + APPLE_TICKS - EAT_SLACK)) $((r + APPLE_TICKS))
  else
    no "AP2 a second prudentium_apple adds 3600 ticks to the running $e" "no $e running before it: [$r]"
  fi
done
cmd "effect clear @s"; w 2
mode creative
eat "$NS:inferium_apple"
same "AP2 a creative-mode eat applies the effects too (inferium: absorption at amplifier 1)" "$(eff amps)" "absorption=1"
between "AP2 the creative-mode absorption lasts essenceAppleDuration" "$(eff absorption)" $((APPLE_TICKS - EAT_SLACK)) "$APPLE_TICKS"
cmd "effect clear @s"
cmd "clear @s"

echo "== leg 5: essenceAppleDuration ($CFG_NAME)"
if [ -f "$CFG" ]; then
  same "AP3 the written file holds essenceAppleDuration = 180" "$(cfg_key essenceAppleDuration)" 180
  check "AP3 the key sits under [General]" "$(cat "$CFG")" '^\[General\]'
else
  found=$(find "$GAME_DIR" -name "$CFG_NAME" 2>/dev/null | head -3)
  no "AP3 $CFG_NAME was written into the game's config folder" "not at config/$CFG_NAME; found: [${found:-none}]"
fi
mode survival
cfg_write 30
cmd "effect clear @s"; w 2
eat "$NS:inferium_apple"
if inject SELFTEST; then lo=$((APPLE_TICKS - EAT_SLACK)); hi=$APPLE_TICKS; else lo=$((600 - EAT_SLACK)); hi=600; fi # S5
between "AP3 essenceAppleDuration = 30 applies without a restart: absorption for 600 ticks" "$(eff absorption)" "$lo" "$hi"
for bad in 0 abc; do
  err0=$(cfg_errors | grep -c .)
  cfg_write "$bad"
  err1=$(cfg_errors | grep -c .)
  cfg_errors | tail -1 | sed 's/^/  log: /'
  same "AP3 essenceAppleDuration = $bad is refused with a log line naming the key" "$(yes_if [ "$err1" -gt "$err0" ])" yes
  cmd "effect clear @s"; w 2
  eat "$NS:inferium_apple"
  between "AP3 after the refused $bad the previous 30 s still holds: absorption for 600 ticks" "$(eff absorption)" $((600 - EAT_SLACK)) 600
done
cfg_write 180
cmd "effect clear @s"; w 2
eat "$NS:inferium_apple"
between "AP3 control: back to 180, absorption for 3600 ticks" "$(eff absorption)" $((APPLE_TICKS - EAT_SLACK)) "$APPLE_TICKS"
cmd "effect clear @s"
cmd "clear @s"

echo "== leg 6: the apple tooltip (survival inventory; hover by a drag from an empty slot, Shift held by key down)"
check "A4 tooltip.cucumber.hold_shift_for_info reads \"Hold SHIFT for info\"" \
  "$(say 'tellraw @s {"translate":"tooltip.cucumber.hold_shift_for_info"}')" "SHIFT.*for info"
check "A4 tooltip.$NS.gives_buffs reads \"Gives Buffs:\"" "$(say "tellraw @s {\"translate\":\"tooltip.$NS.gives_buffs\"}")" "Gives Buffs:"
check "A4 tooltip.$NS.buff_line reads \" - Absorption II (3:00)\"" \
  "$(say "tellraw @s {\"translate\":\"tooltip.$NS.buff_line\",\"with\":[{\"translate\":\"effect.minecraft.absorption\"},\"II\",\"3:00\"]}")" " - Absorption II (3:00)"
mode survival
cmd "clear @s"
k=0
for t in "${TIERS[@]}"; do cmd "item replace entity @s hotbar.$k with $NS:${t}_apple"; k=$((k + 1)); done
cmd "item replace entity @s hotbar.6 with minecraft:stick"
c select 9 >/dev/null; w 5
c open-inventory >/dev/null; w 10
long_wait 220 # chat lines fade after 200 ticks; none may fade between the two captures of a pair
echo "  pass criterion (a box around the hovered slot): with Shift the capture has >= 6 more rows of gray (0xAAAAAA) text than without; without Shift it has >= 4 more yellow (0xFFFF55, \"SHIFT\") pixels than with"
read -r ex ey <<< "$(ui_center 20)"
GW=$(gui_width)
isnum "$GW" || no "SETUP the inventory screen reports its GUI width" "[$GW]"
hover_pair(){ # SLOT BASE: hover SLOT, capture BASE-0 without and BASE-1 with Shift held; sets G0 Y0 G1 Y1
  local hx hy
  G0=NaN Y0=NaN G1=NaN Y1=NaN
  read -r hx hy <<< "$(ui_center "$1")"
  if [ -z "${hy:-}" ] || [ -z "${ey:-}" ]; then no "SETUP slot-$1 or slot-20 has no bounds in the inventory screen"; return 1; fi
  c drag-at "$ex" "$ey" "$hx" "$hy" >/dev/null; w 10
  shot "$2-0.png"
  c key shift down >/dev/null; w 10
  shot "$2-1.png"
  c key shift up >/dev/null; w 5
  read -r G0 Y0 <<< "$(text_px "tests/results/$2-0.png" "$GW" "$hx" "$hy")"
  read -r G1 Y1 <<< "$(text_px "tests/results/$2-1.png" "$GW" "$hx" "$hy")"
}
k=0
for t in "${TIERS[@]}"; do
  if [ "$t" = inferium ]; then base=maa4-tooltip; else base=maa4-tooltip-$t; fi
  if hover_pair "$k" "$base"; then
    echo "  $t: gray rows $G0 -> $G1 with Shift, yellow pixels $Y0 -> $Y1"
    if isnum "$G0" && isnum "$G1" && isnum "$Y0" && isnum "$Y1"; then
      same "AP4 ${t}_apple without Shift shows the \"Hold SHIFT for info\" hint (yellow SHIFT gone with Shift held)" "$(yes_if [ "$Y0" -ge $((Y1 + 4)) ])" yes
      same "AP4 ${t}_apple with Shift shows \"Gives Buffs:\" and $((k + 1)) gray buff lines (>= 6 more gray rows)" "$(yes_if [ "$G1" -ge $((G0 + 6)) ])" yes
    else
      no "AP4 the ${t}_apple tooltip screenshots decode" "gray [$G0] [$G1] yellow [$Y0] [$Y1]"
    fi
  fi
  k=$((k + 1))
done
if hover_pair 6 maa4-tooltip-stick; then
  echo "  stick: gray rows $G0 -> $G1 with Shift, yellow pixels $Y0 -> $Y1"
  cp -f tests/results/maa4-tooltip-stick-1.png tests/results/maa4-tooltip-2.png 2>/dev/null && echo "  screenshot: tests/results/maa4-tooltip-2.png"
  if isnum "$G0" && isnum "$G1" && isnum "$Y0" && isnum "$Y1"; then
    same "AP4 control: a stick's tooltip lacks both the hint and the buff lines" "$(yes_if [ "$Y0" -lt $((Y1 + 4)) ] && [ "$G1" -lt $((G0 + 6)) ])" yes
  else
    no "AP4 the stick tooltip screenshots decode" "gray [$G0] [$G1] yellow [$Y0] [$Y1]"
  fi
fi
c release >/dev/null 2>&1
c close >/dev/null; w 5
cmd "clear @s"
mode creative

echo "== leg 7: recipes (table at $CX $Y $CZ)"
for e in "${ACTIVE[@]}"; do
  craft_entry "$e"
  craft_entry "$e" wrong
done
for e in "${GATED[@]}"; do
  IFS='|' read -r _ name _ _ _ t <<< "$e"
  if [ "${MA_HAS[$t]}" = yes ]; then
    echo "  $name: branch active ($MA:${t}_essence is registered)"
    craft_entry "$e"
    craft_entry "$e" wrong
  else
    echo "  $name: branch dormant ($MA:${t}_essence is not registered; leg 8 checks it)"
  fi
done
craft_open minecraft:coal 1 "$MA:inferium_essence" 1
grid minecraft:coal 100; grid "$MA:inferium_essence" 101
if inject SELFTEST; then want="$NS:inferium_coal x1"; else want=empty; fi # S6
same "R13 control: coal + one inferium_essence (one short) makes nothing" "$(slot_item 200)" "$want"
c close >/dev/null 2>&1; w 5
craft_open minecraft:apple 1 "$MA:inferium_essence" 4
grid "$MA:inferium_essence" 101 103 105 107; grid minecraft:apple 104
same "R15 control: inferium_essence ringing a minecraft:apple (not golden) makes nothing" "$(slot_item 200)" empty
c close >/dev/null 2>&1; w 5
cmd "clear @s"

echo "== leg 8: the registered gate (world pack maa4probe; MA_HAS printed in leg 0)"
PACK=$GAME_DIR/saves/$WORLD/datapacks/maa4probe
R=$PACK/data/maa4probe/recipe
mkdir -p "$R"
# Data pack format 121: DATA_PACK_FORMAT in crates/sunrise-core/src/version.rs:15 at the pin, as MAA-3's probe.
printf '%s\n' '{"pack":{"description":"MAA-4 registered-gate probe","min_format":[121,0],"max_format":[121,0]}}' > "$PACK/pack.mcmeta"
printf '%s\n' '{"type":"minecraft:crafting_shapeless","ingredients":["minecraft:dead_bush","minecraft:stick"],"result":{"id":"minecraft:paper","count":1}}' > "$R/pack_probe.json"
printf '%s\n' '{"neoforge:conditions":[{"type":"neoforge:registered","registry":"minecraft:item","value":"mysticalagriculture:inferium_essence"}],"type":"minecraft:crafting_shapeless","ingredients":["minecraft:dead_bush","minecraft:dirt"],"result":{"id":"minecraft:paper","count":1}}' > "$R/reg_present.json"
printf '%s\n' '{"neoforge:conditions":[{"type":"neoforge:registered","registry":"minecraft:item","value":"mysticalagriculture:not_an_item"}],"type":"minecraft:crafting_shapeless","ingredients":["minecraft:dead_bush","minecraft:cobblestone"],"result":{"id":"minecraft:paper","count":1}}' > "$R/reg_absent.json"
printf 'ERROR recipe %s:prudentium_coal: unknown item %s:prudentium_essence\n' "$NS" "$MA" \
  | grep -E "$NS:prudentium_(coal|apple)\b|$MA:prudentium_essence\b" | grep -iE 'recipe|condition' | grep -qiE "$ERR_RE" \
  || no "SETUP the CG2 log pattern matches a sample error line"
mark=$(log_mark)
RELOAD=$(success_of reload)
w 40
GATE_LOG=$(log_since "$mark")
if [ "$RELOAD" != true ]; then
  no "CG2 /reload with the maa4probe pack is accepted" "reload reported success=$RELOAD"
  log_since "$mark" | grep -iE "$ERR_RE" | head -5 | sed 's/^/  log: /'
else
  ok "CG2 /reload with the maa4probe pack is accepted"
  craft_open minecraft:dead_bush 1 minecraft:stick 1
  grid minecraft:dead_bush 100; grid minecraft:stick 101
  same "CG2 control: the unconditioned pack_probe crafts (the pack is loaded)" "$(slot_item 200)" "minecraft:paper x1"
  craft_open minecraft:dead_bush 1 minecraft:dirt 1
  grid minecraft:dead_bush 100; grid minecraft:dirt 101
  same "CG2 reg_present (registered $MA:inferium_essence) crafts" "$(slot_item 200)" "minecraft:paper x1"
  craft_open minecraft:dead_bush 1 minecraft:cobblestone 1
  grid minecraft:dead_bush 100; grid minecraft:cobblestone 101
  if inject SELFTEST; then want="minecraft:paper x1"; else want=empty; fi # S7
  same "CG2 reg_absent (registered $MA:not_an_item) is dropped: makes nothing" "$(slot_item 200)" "$want"
  c close >/dev/null 2>&1; w 5
  cmd "clear @s"
  hits=$(printf '%s\n' "$GATE_LOG" | grep -iE 'condition|maa4probe' | grep -iE "$ERR_RE" | head -5)
  same "CG2 the reload logs no condition or maa4probe error line" "$hits" ""
fi
for t in "${GATED_TIERS[@]}"; do
  need=$MA:${t}_essence
  if [ "${MA_HAS[$t]}" = yes ]; then
    echo "  $t: branch awake ($need is registered; ${t}_coal and ${t}_apple crafted in leg 7)"
    CTL_NOTE="awake after the reload, no change to this add-on: "
    craft_entry "CG2|${t}_coal|$NS:${t}_coal|1|minecraft:coal*1 $need*2"
    craft_entry "CG2|${t}_apple|$NS:${t}_apple|1|minecraft:golden_apple*1 $need*4"
    CTL_NOTE=
  else
    echo "  $t: branch dormant ($need is not registered; dormancy rests on CG1's semantics and a clean log)"
    cmd "clear @s"; try command "give @s $need 1"; w 3
    refusal "CG2 dormant: give $need is refused (MA does not register it)" "$(yes_if [ "$(inv_count "$need")" = 0 ])"
    hits=$(all_logs | grep -E "$NS:${t}_(coal|apple)\b|$need\b" | grep -iE 'recipe|condition' | grep -iE "$ERR_RE" | head -5)
    same "CG2 dormant: no recipe or condition error line of the world load or the reload names ${t}_coal, ${t}_apple or $need" "$hits" ""
  fi
done
hits=$(all_logs | grep -iE 'condition' | grep -iE "$ERR_RE" | head -5)
same "CG2 the game log has no condition error line (the gate drops the dormant files cleanly)" "$hits" ""
CTL_NOTE="control after the reload: "
craft_entry "${ACTIVE[0]/#R13/CG2}"
craft_entry "${ACTIVE[3]/#R15/CG2}"
CTL_NOTE=

echo "== leg 9: the creative tab and the English names"
mode creative
cmd "clear @s"
c open-inventory >/dev/null; w 10
maa_list="" building=no
for page in 1 2 3 4 5; do
  for t in $(tab_points); do
    c click-at "${t%,*}" "${t#*,}" >/dev/null; w 3
    shown=$(ui_display)
    case $shown in "minecraft:oak_log "*) building=yes ;; esac
    case $shown in "$NS:"*) [ -n "$maa_list" ] || { maa_list=$shown; echo "  the $NS tab is $t on page $page"; } ;; esac
  done
  [ -n "$maa_list" ] && [ "$building" = yes ] && break
  nxt=$(ui_ids button ">" | head -1)
  [ -n "$nxt" ] || break
  c click "$nxt" >/dev/null; w 3
done
c close >/dev/null; w 5
if inject SELFTEST; then want=no; else want=yes; fi # S8
same "N4 control: the Building Blocks tab (first item minecraft:oak_log) is found" "$building" "$want"
same "N4 a creative tab lists this add-on's items first" "$(if [ -n "$maa_list" ]; then echo found; else echo absent; fi)" found
want_list=$(printf '%s ' "${TAB_ORDER[@]/#/$NS:}")
got_list=$(printf '%s\n' "$maa_list" | tr ' ' '\n' | grep -v '^-$' | tr '\n' ' ')
same "N4 the tab lists the 36 ids of 9.0.5 in order" "${got_list% }" "${want_list% }"
for t in "${TIERS[@]}"; do
  T=${t^}
  for p in "${t}_coal_block:$T Coal Block" "${t}_coal:$T Coal" "${t}_apple:$T Apple"; do
    check "A4 give $NS:${p%%:*} names it \"${p#*:}\"" "$(say "give @s $NS:${p%%:*}")" "${p#*:}"
  done
done
check "A4 control: give minecraft:stick names it \"Stick\"" "$(say "give @s minecraft:stick")" "Stick"
cmd "clear @s"

shutdown
echo "== leg 10: the game log (after quit)"
AS_RE='missing[ _-]?(model|texture)|using the missing texture|unknown[ _-]?resource|blockstate definition'
echo "  pattern: lines naming $NS that match /$AS_RE/ (case-insensitive) in the game log"
printf 'WARN Missing texture %s:block/x\n' "$NS" | grep -i "$NS" | grep -qiE "$AS_RE" || no "SETUP the AS4 pattern matches a sample warning"
between "AS4 control: the game log names the mod as started" "$(all_logs | grep -c -E "^Starting .* with $MOD_ID\$")" 1 99
hits=$(all_logs | grep -i "$NS" | grep -iE "$AS_RE" | head -5)
same "AS4 the game log has no missing-model, missing-texture, unknown-resource or blockstate line for $NS" "$hits" ""
echo "  L4: no in-game check; the pure-rule and data-shape unit tests (docs/slices/maa-4.md §6.1, cargo test) are its evidence, hardness and resistance included"

ingame_finish
