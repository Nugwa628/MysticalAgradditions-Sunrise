#!/bin/bash
# MAA-3 in game (docs/slices/maa-3.md §6.2): the insanium chain, the essence-to-item recipes, the registered gate and tier-6 seed infusion; SELFTEST=1 flips S1-S6, NEGATIVE=1 N1.

# shellcheck source=tests/lib/ingame-common.sh disable=SC1091
source "$(dirname "$0")/lib/ingame-common.sh"

# ---- Mystical Agriculture must carry MA-3 (the infusion recipe type, §3 EF); checked before the log opens.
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
ALTAR=$MA:infusion_altar
PED=$MA:infusion_pedestal
SEEDBASE=$MA:prosperity_seed_base
INS_ESS=$NS:insanium_essence
INS_FARM=$NS:insanium_farmland
BLK=$NS:insanium_block
IBLK=$NS:insanium_ingot_block
GBLK=$NS:insanium_gemstone_block
INGOT=$NS:insanium_ingot
NUG=$NS:insanium_nugget
GEM=$NS:insanium_gemstone
SHARD=$NS:nether_star_shard
CHUNK=$NS:dragon_egg_chunk
NESS=$NS:nether_star_essence
DESS=$NS:dragon_egg_essence
SCALE=$NS:dragon_scale
NSEEDS=$NS:nether_star_seeds
DSEEDS=$NS:dragon_egg_seeds
STAR=minecraft:nether_star
FARM=$((Y - 1))
# Pedestal offsets from the altar in recipe slot order (MA-3's suite, InfusionAltarTileEntity.java:34-36), as "DX DZ".
OFFS=("3 0" "0 3" "-3 0" "0 -3" "2 2" "2 -2" "-2 2" "-2 -2")
NS_RING=("$STAR" "$NESS" "$STAR" "$NESS" "$STAR" "$NESS" "$STAR" "$NESS")
DE_RING=("$SCALE" "$DESS" "$SCALE" "$DESS" "$SCALE" "$DESS" "$SCALE" "$DESS")
TAB_ORDER=(insanium_block insanium_ingot_block insanium_gemstone_block insanium_farmland nether_star_crux dragon_egg_crux
  gaia_spirit_crux awakened_draconium_crux neutronium_crux nitro_crystal_crux insanium_essence insanium_ingot insanium_nugget
  insanium_gemstone nether_star_shard withering_soul dragon_egg_chunk dragon_scale)
NAMES=("insanium_block:Insanium Block" "insanium_ingot_block:Insanium Ingot Block" "insanium_gemstone_block:Insanium Gemstone Block"
  "insanium_ingot:Insanium Ingot" "insanium_nugget:Insanium Nugget" "insanium_gemstone:Insanium Gemstone"
  "nether_star_shard:Nether Star Shard" "dragon_egg_chunk:Dragon Egg Chunk")
# The §2.2 and §2.3 recipes: FILE|RESULT|COUNT|INPUTS (ID*N, the tag #mysticalagriculture:infusion_crystals as its crystal).
ACTIVE=(
  "R7|insanium_ingot|$INGOT|1|$MA:prosperity_ingot*1 $INS_ESS*2"
  "R7|insanium_gemstone|$GEM|1|$MA:prosperity_gemstone*1 $INS_ESS*2"
  "R8|insanium_block|$BLK|1|$INS_ESS*9"
  "R8|insanium_block_uncraft|$INS_ESS|9|$BLK*1"
  "R8|insanium_ingot_block|$IBLK|1|$INGOT*9"
  "R8|insanium_ingot_block_uncraft|$INGOT|9|$IBLK*1"
  "R8|insanium_gemstone_block|$GBLK|1|$GEM*9"
  "R8|insanium_gemstone_block_uncraft|$GEM|9|$GBLK*1"
  "R8|insanium_ingot_uncraft|$NUG|9|$INGOT*1"
  "R8|insanium_ingot_recraft|$INGOT|1|$NUG*9"
  "R11|nether_star_shard|$SHARD|1|$NESS*9"
  "R11|dragon_egg_chunk|$CHUNK|1|$DESS*9"
  "R10|nether_star|$STAR|1|$SHARD*3"
  "R10|dragon_egg|minecraft:dragon_egg|1|$CHUNK*3"
  "R10|wither_skeleton_skull|minecraft:wither_skeleton_skull|3|$NS:withering_soul*3"
)
GATED=(
  "R9|insanium_essence|$INS_ESS|1|$MA:infusion_crystal*1 $MA:supremium_essence*4|$MA:supremium_essence"
  "R9|insanium_essence_uncraft|$MA:supremium_essence|4|$INS_ESS*1|$MA:supremium_essence"
  "R9|insanium_block_combine|$BLK|1|$MA:master_infusion_crystal*1 $MA:supremium_block*4|$MA:supremium_block"
  "R12|dragon_head|minecraft:dragon_head|1|$MA:blank_skull*1 $DESS*8|$MA:blank_skull"
)

# ---- Suite helpers (MA-3's and MAA-2's shapes, kept local).
mode(){ cmd "gamemode $1 @s"; w 2; }
clear_items(){ cmd "kill @e[type=minecraft:item]"; cmd "kill @e[type=minecraft:experience_orb]"; w 5; }
stand(){ cmd "tp @s $1.5 $Y $(($2 + 2)).5"; c --timeout 180 wait-ready >/dev/null; w 3; } # X Z: the player two blocks south of X Z (a server teleport), its chunks on the client
go(){ c tp "$1.5" "$Y" "$2.5" >/dev/null; c --timeout 180 wait-ready >/dev/null; w 5; } # X Z: the player there, its chunks sent to the client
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
aim_face(){ # X YY Z: the player two blocks south of X Z, the crosshair on the top face of X YY Z; a FAIL SETUP and false when it is not
  local t
  stand "$1" "$3"; c look-at block "$1" "$2" "$3" up >/dev/null; w 2
  t=$(target "$1" "$2" "$3")
  case $t in off*) no "SETUP the crosshair is not on $1 $2 $3" "$t"; return 1 ;; esac
}
use_held(){ c use-item >/dev/null; w 5; }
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

# ---- Block entity slots, read on the server (MA-3's reader: `data get block`, the slots saved as vanilla `Items`).
PY_SLOT='
import json, re, sys
d = json.load(sys.stdin)
chat = " ".join(str(x) for x in d.get("chat", []))
m = re.search(r"has the following block data: (.*)$", chat)
if not m or d.get("success") is False:
    print("no entity")
    sys.exit()
s = m.group(1)
k = re.search(r"\"?Items\"?\s*:\s*\[", s)
if not k:
    print("empty")
    sys.exit()
entries, depth, cur, quote, esc = [], 0, "", None, False
for ch in s[k.end():]:
    if quote:
        if depth == 1:
            cur += ch
        if esc:
            esc = False
        elif ch == "\\":
            esc = True
        elif ch == quote:
            quote = None
        continue
    if ch in "\"'"'"'":
        quote = ch
        if depth == 1:
            cur += ch
        continue
    if ch in "{[":
        depth += 1
        if depth == 1 and ch == "{":
            cur = ""
        continue
    if ch in "}]":
        if depth == 0:
            break
        if depth == 1:
            entries.append(cur)
        depth -= 1
        continue
    if depth == 1:
        cur += ch
want = int(sys.argv[1])
for e in entries:
    sl = re.search(r"\"?Slot\"?\s*:\s*(-?\d+)", e)
    it = re.search(r"\"?\bid\"?\s*:\s*\"([^\"]+)\"", e)
    n = re.search(r"\"?\bcount\"?\s*:\s*(\d+)", e)
    if sl and it and int(sl.group(1)) == want:
        print("%s x%s" % (it.group(1), n.group(1) if n else 1))
        break
else:
    print("empty")
'
slot(){ say "data get block $1 $Y $2" | python3 -c "$PY_SLOT" "$3" 2>/dev/null || echo NaN; } # X Z N: `ITEM xCOUNT` in slot N of the block entity at X Y Z, `empty`, or `no entity`
set_slot(){ cmd "item replace block $1 $Y $2 container.$3 with $4"; } # X Z N ITEM: slot N of the block entity at X Y Z (minecraft:air empties it)
nbt(){ data_value "block $1 $Y $2 $3"; } # X Z PATH: the saved value at PATH of the block entity at X Y Z, `absent` when none
ring_build(){ # AX AZ: an altar at AX Y AZ and the eight pedestals at their offsets
  local o dx dz
  put "$ALTAR" "$1" "$2"
  for o in "${OFFS[@]}"; do read -r dx dz <<< "$o"; put "$PED" $(($1 + dx)) $(($2 + dz)); done
}
ring_load(){ # AX AZ INPUT ITEM...: the output emptied, INPUT in the altar and each ITEM on the pedestal of its offset (`-` or missing: empty)
  local ax=$1 az=$2 k dx dz it
  set_slot "$ax" "$az" 1 minecraft:air
  set_slot "$ax" "$az" 0 "$3"
  shift 3
  for k in 0 1 2 3 4 5 6 7; do
    it=${1:--}; [ $# -gt 0 ] && shift
    [ "$it" = - ] && it=minecraft:air
    read -r dx dz <<< "${OFFS[$k]}"
    set_slot $((ax + dx)) $((az + dz)) 0 "$it"
  done
  w 3
}
ring_items(){ # AX AZ: the item id on each pedestal in offset order, `-` for an empty one
  local o dx dz s out=()
  for o in "${OFFS[@]}"; do
    read -r dx dz <<< "$o"
    s=$(slot $(($1 + dx)) $(($2 + dz)) 0)
    case $s in empty) out+=(-) ;; *) out+=("${s% x*}") ;; esac
  done
  echo "${out[*]}"
}
power(){ # AX AZ on|off: a redstone block east of the altar, or air there
  if [ "$3" = on ]; then cmd "setblock $(($1 + 1)) $Y $2 minecraft:redstone_block"; else cmd "setblock $(($1 + 1)) $Y $2 minecraft:air"; fi
  w 1
}
crafted(){ slot "$1" "$2" 1; } # AX AZ: the altar output

# ---- Crafting at a table: grid 100-108, result 200 (MA-3's helpers).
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
TAGS = {"mysticalagriculture:infusion_crystals": "mysticalagriculture:infusion_crystal"}
def one(ing):
    if isinstance(ing, list):
        ing = ing[0]
    if isinstance(ing, dict):
        ing = ing.get("item") or "#" + ing["tag"]
    if ing.startswith("#"):
        if ing[1:] not in TAGS:
            sys.exit("no stand-in item for the tag " + ing)
        return TAGS[ing[1:]]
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
recipe_file(){ # NAME: the recipe file of NAME, flat or in the essence/ sub-folder
  local f
  for f in "data/$NS/recipe/$1.json" "data/$NS/recipe/essence/$1.json"; do [ -f "$f" ] && { echo "$f"; return; }; done
}
craft_recipe(){ # ROW NAME RESULT COUNT INPUTS [wrong]: the file's inputs must be INPUTS; craft it on the grid and want COUNT RESULT, or empty with `wrong` (its first ingredient a stick)
  local row=$1 name=$2 want_id=$3 want_n=$4 want_in=$5 how=${6:-right} f plan kind it slots p left file_in='' file_res='' gives=() ins=() puts=()
  f=$(recipe_file "$name")
  [ -n "$f" ] || { no "$row recipe $name" "no data/$NS/recipe/{,essence/}$name.json"; return; }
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
used = [k for k in sys.argv[2:] if not k.endswith("infusion_crystal")]
print("made=%s left=%s" % (counts.get(sys.argv[1], 0), sum(counts.get(k, 0) for k in used)))' "$want_id" "${ins[@]}" 2>/dev/null)
  same "$row ${CTL_NOTE}$name: the result reaches the inventory and the inputs are consumed (a crystal stays)" "$left" "made=$want_n left=0"
}
craft_entry(){ # ENTRY [wrong]: craft_recipe for one ACTIVE or GATED entry
  local row name res n ins
  IFS='|' read -r row name res n ins _ <<< "$1"
  craft_recipe "$row" "$name" "$res" "$n" "$ins" "${2:-}"
}

# ---- The creative screen (its tabs are no ui widgets: they are clicked at their GUI points; an item tab shows its list in slots 900-944).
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

# ---- The game log: lines after a mark, and the error shapes the gate and the dormant files are scanned for.
ERR_RE='error|fail|invalid|refus|unknown|could not|cannot|unable'
log_mark(){ wc -l < "$GAMELOG" 2>/dev/null || echo 0; } # the game log's current line count
log_since(){ tail -n +$(($1 + 1)) "$GAMELOG" 2>/dev/null; } # MARK: the game-log lines written after MARK
all_logs(){ cat "$GAMELOG" "$GAME_DIR/logs/latest.log" 2>/dev/null; } # every game-log line of this run

# ---- Plots on one platform (dirt at y 99, Y = 100): blocks z 24-34, rings A 0 0, B 20 0, C 40 0, soils z 14, table 40 36.
ingame_init "## MAA-3:"
launch fresh
ingame_platform -8 -8 72 40 30 38
rule random_tick_speed 0
mode creative

echo "== leg 0: bind (z 30)"
go 4 32
i=0
for b in "BL1:$BLK" "BL2:$IBLK" "BL3:$GBLK"; do
  put "${b#*:}" $((2 * i)) 30
  same "${b%%:*} ${b#*:} reads back" "$(block_state $((2 * i)) "$Y" 30)" "${b#*:}"
  i=$((i + 1))
done
try setblock 8 "$Y" 30 "$NS:not_a_block"; w 2
refusal "BL1 control: setblock of $NS:not_a_block is refused and the block stays air" "$(is_air 8 "$Y" 30)"
for pair in "M1:$INGOT" "M2:$NUG" "M3:$GEM" "M4:$SHARD" "M5:$CHUNK"; do
  cmd "clear @s"; c give "${pair#*:}" 5 >/dev/null; w 3
  same "${pair%%:*} give ${pair#*:} 5" "$(inv_count "${pair#*:}")" 5
done
cmd "clear @s"
ma_has(){ cmd "clear @s"; try command "give @s $1 1"; w 3; if [ "$(inv_count "$1")" -ge 1 ] 2>/dev/null; then echo yes; else echo no; fi; } # ITEM: `yes` when MA registers ITEM
MA_HAS_SUPREMIUM=no
[ "$(ma_has "$MA:supremium_essence")" = yes ] && [ "$(ma_has "$MA:supremium_block")" = yes ] && MA_HAS_SUPREMIUM=yes
MA_HAS_BLANK_SKULL=$(ma_has "$MA:blank_skull")
cmd "clear @s"
echo "  MA_HAS_SUPREMIUM=$MA_HAS_SUPREMIUM (supremium_essence and supremium_block), MA_HAS_BLANK_SKULL=$MA_HAS_BLANK_SKULL"
cmd "fill 0 $Y 30 8 $Y 30 minecraft:air"

echo "== leg 1: blocks break tool-free (x 0..8, z 34, survival) and their tool tags"
mode survival
k=0
for b in "BL1:$BLK" "BL2:$IBLK" "BL3:$GBLK"; do
  row=${b%%:*}; id=${b#*:}
  put "$id" $((2 * k)) 34
  cmd "clear @s"; c select 1 >/dev/null
  brk $((2 * k)) 34 40
  same "$row a bare hand breaks ${id#"$NS":}" "$(is_air $((2 * k)) "$Y" 34)" yes
  if [ "$row" = BL1 ] && inject SELFTEST; then want=0; else want=1; fi # S1
  same "$row a bare hand on ${id#"$NS":} drops it x1 (no tool needed)" "$(broke "$id")" "$want"
  put "$id" $((2 * k)) 34
  cmd "clear @s"; hand minecraft:wooden_pickaxe
  brk $((2 * k)) 34 40
  same "$row a wooden pickaxe on ${id#"$NS":} drops it x1" "$(broke "$id")" 1
  k=$((k + 1))
done
put minecraft:iron_block 8 34
cmd "clear @s"; c select 1 >/dev/null
brk 8 34 60
same "BL2 control: a bare hand breaks minecraft:iron_block" "$(is_air 8 "$Y" 34)" yes
same "BL2 control: minecraft:iron_block broken by hand drops nothing (its template needs a tool)" "$(broke minecraft:iron_block)" 0
cmd "clear @s"
mode creative
clear_items
go 4 28
put "$BLK" 0 24; put "$IBLK" 2 24; put "$GBLK" 4 24; put minecraft:dirt 6 24
for x in 0 2 4; do
  same "T3 $(block_state "$x" "$Y" 24) is in #minecraft:mineable/pickaxe" "$(test_count "block $x $Y 24 #minecraft:mineable/pickaxe")" 1
done
same "T3 control: minecraft:dirt is not in #minecraft:mineable/pickaxe" "$(test_count "block 6 $Y 24 #minecraft:mineable/pickaxe")" 0
same "T3 #minecraft:needs_stone_tool holds only the ingot block (block, ingot block, gemstone block)" \
  "$(test_count "block 0 $Y 24 #minecraft:needs_stone_tool") $(test_count "block 2 $Y 24 #minecraft:needs_stone_tool") $(test_count "block 4 $Y 24 #minecraft:needs_stone_tool")" "0 1 0"
same "T3 #minecraft:needs_iron_tool holds only the gemstone block (block, ingot block, gemstone block)" \
  "$(test_count "block 0 $Y 24 #minecraft:needs_iron_tool") $(test_count "block 2 $Y 24 #minecraft:needs_iron_tool") $(test_count "block 4 $Y 24 #minecraft:needs_iron_tool")" "0 0 1"

echo "== leg 7: tags (blocks at z 24, items in the main hand)"
for t in "0:storage_blocks/insanium_essence" "2:storage_blocks/insanium_ingot" "4:storage_blocks/insanium_gemstone"; do
  x=${t%%:*}
  same "T2 the block at $x $Y 24 is in #c:${t#*:} and #c:storage_blocks" \
    "$(test_count "block $x $Y 24 #c:${t#*:}") $(test_count "block $x $Y 24 #c:storage_blocks")" "1 1"
done
same "T2 control: the ingot block is not in #c:storage_blocks/insanium_essence" "$(test_count "block 2 $Y 24 #c:storage_blocks/insanium_essence")" 0
for t in "$INGOT:ingots/insanium:ingots" "$NUG:nuggets/insanium:nuggets" "$GEM:gems/insanium:gems" \
  "$BLK:storage_blocks/insanium_essence:storage_blocks" "$IBLK:storage_blocks/insanium_ingot:storage_blocks" \
  "$GBLK:storage_blocks/insanium_gemstone:storage_blocks"; do
  IFS=: read -r ns id leaf parent <<< "$t"
  hand "$ns:$id"
  same "T2 $ns:$id in the hand is in #c:$leaf and #c:$parent" \
    "$(test_count "items entity @s weapon.mainhand #c:$leaf") $(test_count "items entity @s weapon.mainhand #c:$parent")" "1 1"
done
hand minecraft:iron_ingot
same "T2 control: minecraft:iron_ingot is not in #c:ingots/insanium" "$(test_count "items entity @s weapon.mainhand #c:ingots/insanium")" 0
hand "$MA:prosperity_ingot"
same "T2 control: MA's prosperity_ingot is still in #c:ingots (the tag files merge)" "$(test_count "items entity @s weapon.mainhand #c:ingots")" 1
cmd "clear @s"
cmd "fill 0 $Y 24 6 $Y 24 minecraft:air"

echo "== leg 2: the active recipes (table at $CX $Y $CZ)"
for e in "${ACTIVE[@]}"; do
  craft_entry "$e"
  craft_entry "$e" wrong
done
craft_open "$NUG" 8
grid "$NUG" 100 101 102 103 104 105 106 107
if inject SELFTEST; then want="$INGOT x1"; else want=empty; fi # S2
same "R8 control: 8 insanium_nugget (one short of the recraft) make nothing" "$(slot_item 200)" "$want"
c close >/dev/null 2>&1; w 5
cmd "clear @s"

echo "== leg 3: the neoforge:registered gate (world pack maa3probe)"
PACK=$GAME_DIR/saves/$WORLD/datapacks/maa3probe
R=$PACK/data/maa3probe/recipe
mkdir -p "$R"
# Data pack format 121: DATA_PACK_FORMAT in crates/sunrise-core/src/version.rs:15 at the pin, as MA-2's and MA-3's probes.
printf '%s\n' '{"pack":{"description":"MAA-3 registered-gate probe","min_format":[121,0],"max_format":[121,0]}}' > "$PACK/pack.mcmeta"
printf '%s\n' '{"type":"minecraft:crafting_shapeless","ingredients":["minecraft:dead_bush","minecraft:stick"],"result":{"id":"minecraft:paper","count":1}}' > "$R/pack_probe.json"
printf '%s\n' '{"neoforge:conditions":[{"type":"neoforge:registered","registry":"minecraft:item","value":"mysticalagriculture:prosperity_ingot"}],"type":"minecraft:crafting_shapeless","ingredients":["minecraft:dead_bush","minecraft:dirt"],"result":{"id":"minecraft:paper","count":1}}' > "$R/reg_present.json"
printf '%s\n' '{"neoforge:conditions":[{"type":"neoforge:registered","registry":"minecraft:item","value":"mysticalagriculture:not_an_item"}],"type":"minecraft:crafting_shapeless","ingredients":["minecraft:dead_bush","minecraft:cobblestone"],"result":{"id":"minecraft:paper","count":1}}' > "$R/reg_absent.json"
printf 'ERROR condition neoforge:registered failed in maa3probe:reg_absent\n' | grep -iE 'condition|maa3probe' | grep -qiE "$ERR_RE" \
  || no "SETUP the CG1 log pattern matches a sample error line"
mark=$(log_mark)
RELOAD=$(success_of reload)
w 40
GATE_LOG=$(log_since "$mark")
if [ "$RELOAD" != true ]; then
  no "CG1 /reload with the maa3probe pack is accepted" "reload reported success=$RELOAD"
  echo "STOP CG1: the recipe load refused the registered gate; the lane files D-MAA3-B (c)"
  log_since "$mark" | grep -iE "$ERR_RE" | head -5 | sed 's/^/  log: /'
else
  ok "CG1 /reload with the maa3probe pack is accepted"
  craft_open minecraft:dead_bush 1 minecraft:stick 1
  grid minecraft:dead_bush 100; grid minecraft:stick 101
  same "CG1 control: the unconditioned pack_probe crafts (the pack is loaded)" "$(slot_item 200)" "minecraft:paper x1"
  craft_open minecraft:dead_bush 1 minecraft:dirt 1
  grid minecraft:dead_bush 100; grid minecraft:dirt 101
  same "CG1 reg_present (registered $MA:prosperity_ingot) crafts" "$(slot_item 200)" "minecraft:paper x1"
  craft_open minecraft:dead_bush 1 minecraft:cobblestone 1
  grid minecraft:dead_bush 100; grid minecraft:cobblestone 101
  if inject SELFTEST; then want="minecraft:paper x1"; else want=empty; fi # S3
  same "CG1 reg_absent (registered $MA:not_an_item) is dropped: makes nothing" "$(slot_item 200)" "$want"
  c close >/dev/null 2>&1; w 5
  cmd "clear @s"
  hits=$(printf '%s\n' "$GATE_LOG" | grep -iE 'condition|maa3probe' | grep -iE "$ERR_RE" | head -5)
  same "CG1 the reload logs no condition or maa3probe error line" "$hits" ""
fi

echo "== leg 4: the four gated files (MA_HAS_SUPREMIUM=$MA_HAS_SUPREMIUM, MA_HAS_BLANK_SKULL=$MA_HAS_BLANK_SKULL)"
printf 'ERROR recipe %s:insanium_essence: unknown item %s:supremium_essence\n' "$NS" "$MA" \
  | grep -E "$NS:(insanium_essence|insanium_essence_uncraft|insanium_block_combine|(essence/)?dragon_head)\b|$MA:(supremium_essence|supremium_block|blank_skull)\b" \
  | grep -iE 'recipe|condition' | grep -qiE "$ERR_RE" || no "SETUP the R9/R12 log pattern matches a sample error line"
for e in "${GATED[@]}"; do
  IFS='|' read -r row name res n ins need_id <<< "$e"
  case $need_id in *blank_skull) has=$MA_HAS_BLANK_SKULL ;; *) has=$MA_HAS_SUPREMIUM ;; esac
  if [ "$has" = yes ]; then
    echo "  $name: branch active ($need_id is registered)"
    craft_entry "$e"
    craft_entry "$e" wrong
  else
    echo "  $name: branch dormant ($need_id is not registered)"
    cmd "clear @s"; try command "give @s $need_id 1"; w 3
    refusal "$row dormant: give $need_id is refused (MA does not register it)" "$(yes_if [ "$(inv_count "$need_id")" = 0 ])"
    hits=$(all_logs | grep -E "$NS:$name\b|$NS:essence/$name\b|$need_id\b" | grep -iE 'recipe|condition' | grep -iE "$ERR_RE" | head -5)
    same "$row dormant: no recipe or condition error line of the world load or the reload names $name or $need_id" "$hits" ""
  fi
done
hits=$(all_logs | grep -iE 'condition' | grep -iE "$ERR_RE" | head -5)
same "R9 the game log has no condition error line (the gate drops the dormant files cleanly)" "$hits" ""
CTL_NOTE="control after the reload: "
craft_entry "${ACTIVE[0]/#R7/R9}"
craft_entry "${ACTIVE[13]/#R10/R12}"
CTL_NOTE=

echo "== leg 5: seed infusion (rings A 0 0, B 20 0, C 40 0)"
stand 0 4; ring_build 0 0
stand 20 4; ring_build 20 0
stand 40 4; ring_build 40 0
stand 0 4
ring_load 0 0 "$SEEDBASE" "${NS_RING[@]}"
w 5
same "SI1 the nether star ring matches while unpowered (recipe_id)" "$(nbt 0 0 recipe_id)" "\"$NS:nether_star_seeds_infusion\""
power 0 0 on; w 120; power 0 0 off
if inject SELFTEST; then want=empty; else want="$NSEEDS x1"; fi # S4
same "SI1 seed base + [nether_star, nether_star_essence] x4, powered 120 ticks: the altar output is nether_star_seeds x1" "$(crafted 0 0)" "$want"
same "SI1 the altar input is consumed" "$(slot 0 0 0)" empty
same "SI1 all eight pedestals are emptied" "$(ring_items 0 0)" "- - - - - - - -"
stand 20 4
ring_load 20 0 "$SEEDBASE" "${DE_RING[@]}"
power 20 0 on; w 120; power 20 0 off
same "SI2 seed base + [dragon_scale, dragon_egg_essence] x4, powered 120 ticks: the altar output is dragon_egg_seeds x1" "$(crafted 20 0)" "$DSEEDS x1"
same "SI2 the altar input is consumed" "$(slot 20 0 0)" empty
same "SI2 all eight pedestals are emptied" "$(ring_items 20 0)" "- - - - - - - -"
stand 40 4
ring_load 40 0 "$SEEDBASE" minecraft:dirt "$NESS" "$STAR" "$NESS" "$STAR" "$NESS" "$STAR" "$NESS"
power 40 0 on; w 120
same "SI1 control: dirt on the pedestal of one nether star, powered 120 ticks: no craft" "$(crafted 40 0)" empty
same "SI1 control: with no match the progress stays 0" "$(nbt 40 0 progress)" 0
same "SI1 control: the input stays when nothing matches" "$(slot 40 0 0)" "$SEEDBASE x1"
power 40 0 off
ring_load 40 0 "$SEEDBASE" "$SCALE" "$DESS" "$SCALE" "$DESS" "$SCALE" "$DESS" "$SCALE" -
power 40 0 on; w 120
if inject NEGATIVE; then want="$DSEEDS x1"; else want=empty; fi # N1
same "SI2 control: seven of the eight pedestals filled, powered 120 ticks: no craft" "$(crafted 40 0)" "$want"
power 40 0 off
ring_load 40 0 minecraft:air

echo "== leg 6: the crafted seeds plant on insanium farmland (z 14); the old grid recipes are gone"
set_at 0 $FARM 14 "${INS_FARM}[moisture=7]"
set_at 4 $FARM 14 "${INS_FARM}[moisture=7]"
set_at 8 $FARM 14 "minecraft:farmland[moisture=7]"
mode survival
for s in "0:0:$NSEEDS:nether_star_crop" "20:4:$DSEEDS:dragon_egg_crop"; do
  IFS=: read -r ax fx sns sid crop <<< "$s"
  seeds=$sns:$sid
  cmd "clear @s"; c select 1 >/dev/null
  if aim_face "$ax" "$Y" 0; then
    use_held
    same "IE1 an empty hand on the altar takes the crafted $sid (inventory)" "$(inv_count "$seeds")" 1
    c select 1 >/dev/null
    if aim_face "$fx" $FARM 14; then
      use_held
      same "IE1 the altar-crafted $sid plant $crop at age 0 on insanium farmland" "$(block_state "$fx" "$Y" 14)" "$NS:${crop}[age=0]"
      same "IE1 the planted seed is spent" "$(inv_count "$seeds")" 0
    fi
  fi
done
cmd "clear @s"; hand "$NSEEDS" 1
if aim_face 8 $FARM 14; then
  use_held
  same "IE1 control: nether_star_seeds still plant on vanilla farmland" "$(block_state 8 "$Y" 14)" "$NS:nether_star_crop[age=0]"
fi
cmd "clear @s"
mode creative
for g in "$STAR:$NESS:$NSEEDS" "$SCALE:$DESS:$DSEEDS"; do
  IFS=: read -r mns mid ens eid _ <<< "$g"
  craft_open "$mns:$mid" 4 "$ens:$eid" 4 minecraft:wheat_seeds 1
  grid "$mns:$mid" 100 102 106 108; grid "$ens:$eid" 101 103 105 107; grid minecraft:wheat_seeds 104
  if [ "$mid" = nether_star ] && inject SELFTEST; then want="$NSEEDS x1"; else want=empty; fi # S5
  same "IE1 the Horizon grid recipe (4 ${mid} + 4 ${eid} + wheat_seeds) no longer crafts" "$(slot_item 200)" "$want"
  c close >/dev/null 2>&1; w 5
done
cmd "clear @s"

echo "== leg 10: the insanium_essence chain (MA_HAS_SUPREMIUM=$MA_HAS_SUPREMIUM)"
if [ "$MA_HAS_SUPREMIUM" = yes ]; then
  echo "  branch: supremium registered, the chain runs from crafted essence"
  craft_open "$MA:supremium_essence" 8 "$MA:infusion_crystal" 1 "$MA:prosperity_ingot" 1
  for n in 1 2; do
    [ "$(slot_item 104)" != empty ] || grid "$MA:infusion_crystal" 104
    grid "$MA:supremium_essence" 101 103 105 107
    same "R9 crafted insanium_essence #$n from 4 supremium_essence and an infusion crystal" "$(slot_item 200)" "$INS_ESS x1"
    craft_pick
  done
  c close >/dev/null 2>&1; w 5
  same "R9 two crafted insanium_essence reach the inventory" "$(inv_count "$INS_ESS")" 2
  cmd "clear @s $MA:infusion_crystal"; cmd "clear @s $MA:supremium_essence"; w 3
  table_open
  grid "$MA:prosperity_ingot" 100; grid "$INS_ESS" 101 102
  same "R9 the crafted essence + prosperity_ingot make insanium_ingot (the §2.2 chain)" "$(slot_item 200)" "$INGOT x1"
  c close >/dev/null 2>&1; w 5
  cmd "clear @s"
else
  skip "R9 the insanium_essence chain from crafted essence" "MA has no supremium_essence"
fi

echo "== leg 8: the creative tab and the English names"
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
if inject SELFTEST; then want=no; else want=yes; fi # S6
same "N3 control: the Building Blocks tab (first item minecraft:oak_log) is found" "$building" "$want"
same "N3 a creative tab lists this add-on's items first" "$(if [ -n "$maa_list" ]; then echo found; else echo absent; fi)" found
want_list=$(printf '%s ' "${TAB_ORDER[@]/#/$NS:}")
got_list=$(printf '%s\n' "$maa_list" | tr ' ' '\n' | grep -v '^-$' | tr '\n' ' ')
same "N3 the tab lists the 18 ids of 9.0.5 in order" "${got_list% }" "${want_list% }"
for pair in "${NAMES[@]}"; do
  check "A3 give $NS:${pair%%:*} names it \"${pair#*:}\"" "$(say "give @s $NS:${pair%%:*}")" "${pair#*:}"
done
check "A3 control: give minecraft:stick names it \"Stick\"" "$(say "give @s minecraft:stick")" "Stick"
cmd "clear @s"

shutdown
echo "== leg 9: the game log (after quit)"
AS_RE='missing[ _-]?(model|texture)|using the missing texture|unknown[ _-]?resource|blockstate definition'
echo "  pattern: lines naming $NS that match /$AS_RE/ (case-insensitive) in the game log"
printf 'WARN Missing texture %s:block/x\n' "$NS" | grep -i "$NS" | grep -qiE "$AS_RE" || no "SETUP the AS3 pattern matches a sample warning"
between "AS3 control: the game log names the mod as started" "$(all_logs | grep -c -E "^Starting .* with $MOD_ID\$")" 1 99
hits=$(all_logs | grep -i "$NS" | grep -iE "$AS_RE" | head -5)
same "AS3 the game log has no missing-model, missing-texture, unknown-resource or blockstate line for $NS" "$hits" ""

ingame_finish
