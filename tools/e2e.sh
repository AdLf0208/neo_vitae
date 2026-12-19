#!/usr/bin/env bash
# In-game check for NeoVitae slice 1: the Ara Vitae altar, the Capacity Rune
# family and the Novicius Orb of Vitae — against a **launcher-built** game.
#
# The SDK package (`neovitae.hmod`, api 0.2) is native code *and* content in one
# file: the game must be built by the launcher with this mod in it, because a
# native `.hmod` cannot load on an unmodded game (there is no `--dev-mod` folder
# path and no embedded content file any more — that was the retired `.hnmod`).
#
#   horizon-launcher native-build ports/neovitae --instance neovitae-e2e \
#       --trust-native-code
#
# then point GAME at that build's `horizon-client`.
#
# Mod commands are typed with `ctl chat "/cmd"` so the player is the command's
# source (its permission level decides `lp`/`insert`; both chat and the console
# reach `Hooks::run_mod_command`).
#
# The End, in the void at x=200 (away from the central island and its ambient
# item entities). The altar stands on the stone floor at y=101 with its runes at
# y=100.
#
# Default run:
#  A  an altar placed from its item is tier 0 with a 10,000 LP tank;
#  B  eight runes at y-1 (the apprentice layout) make it tier 1 with an 18,000
#     LP tank: only the four orthogonal `upgrade` positions are counted, as
#     upstream's scanForRunes does (10,000 * (1 + 4 * 0.2)) — the differential;
#  C  a creative orb right click fills the altar's room (BloodOrbItem's
#     instabuild branch), exactly to its capacity;
#  D  in survival the same click pays exactly 200 LP (2 health x the jar's
#     self_sacrifice_conversion of 100) and costs 2 health;
#  E  a right click with a diamond puts it in the altar's slot and a dry altar
#     leaves it there;
#  F  the altar crafts the weak orb at 2,000 LP: 200 ticks at 10 LP a tick;
#  G  an empty-hand right click takes the orb back;
#  H  an orb click outside the altar's 5-block range pays it nothing;
#  I  LP overflowed into the reserve moves back into the main tank on the next
#     tick (upstream's `tickReserve`): a full tank takes a 2-health sacrifice's
#     200 LP in the reserve, and emptying the main tank brings it back;
#  J  four speed runes finish the 2,000 LP weak-orb craft inside 130 ticks;
#  K  the same 130 ticks on a capacity ring leave the diamond working;
#  L  the self-sacrifice runes raise the orb's LP credit: the same 2-health
#     click pays 200 LP bare and 20 more per upgrade rune (the 0..4 sweep);
#  M  a dry altar bleeds crafting progress back: the Blood Lantern recipe
#     (drainSpeed 2) loses 2 a tick on the bare ring;
#  N  one efficiency rune multiplies that drain by 0.85, and the truncating cast
#     (int)(2 x 0.85) = 1 loses half as much over the same measured span;
#  O  a tier-0 altar short of LP drains a nearby orbless player (the bootstrap
#     leech): the player 2 blocks away loses health and the altar gains whole
#     200-LP credits, while an orb holder and a player 8 blocks away gain
#     nothing (the in-run differential);
#  P  the fluid I/O: a full bucket used on the altar fills its input tank, and
#     the altar moves that fluid through the main tank into the output tank on
#     its own tick period (input -> main -> output); acceleration runes shorten
#     the period and dislocation runes widen each step, measured against the
#     altar's own tick stamps;
#  Q  a bucket used on a bare block stays in the hand and moves no fluid (the
#     control);
#  R  the charging rune stores LP in the altar's charging tank while it is idle:
#     four runes store 40 mB a step into a 4,000 mB tank (the span's own t=
#     stamps give the steps), the main tank pays exactly that, the tank stops
#     at its capacity, and a craft spends the charge before the main tank where
#     the same 1,000 LP alone leaves the diamond working (the in-run
#     differential);
#  S  a comparator beside the altar reads the main tank: Mth.lerpDiscrete(fill,
#     0, 15) is 0 at empty, 8 at half and 15 only at full - one redstone dust
#     carries the exact signal (power 0/8/15) into a lamp (lit false/true);
#  T  a completed craft pulses the altar's digital signal: isSignalSource is
#     true and getSignal is 15 for the one tick the pulse lives, so a dust
#     beside an altar standing on a redstone lamp (PULSE_ON_CRAFTING) reads
#     power 15 on the completion tick and 0 after it, while the same craft on
#     an altar standing on stone never pulses (the differential);
#  U  the reinforced rune family: every rune_2_* twin registers as a block and
#     an item; four reinforced capacity runes make a 26,000 LP tank, four
#     reinforced augmented ones 17,834, four reinforced speed runes finish the
#     2,000 LP orb inside 100 ticks (the base ring needs 112) and four
#     reinforced self-sacrifice runes credit 360 LP from the same 2-health
#     click;
#  V  the mage tier: the twenty-four runes (eight at y-1, sixteen at y-2) and
#     four blood-stained-glass capstones make tier 2, while the outer ring
#     alone is still the apprentice tier 1 and one missing capstone drops it
#     back to 1; the optional pillar positions take any block; all twenty-four
#     upgrade positions count (24 capacity runes: 57,999 LP); and the first
#     minTier-2 recipe matches only at mage - a ghast tear draws its 1,000 LP
#     at 5 a tick, where the apprentice altar leaves it inert (the in-run
#     differential);
#  W  the master tier: the fifty-two runes (the mage's twenty-four plus
#     twenty-eight at y-3), the four t3 capstones and four bloodstone_brick
#     t4 capstones at y+2 make tier 3; 52 capacity runes read 113,999 LP; and
#     the 3/3 layout descent - one missing t4 capstone drops it to the mage's
#     2, one missing t3 capstone as well to the apprentice's 1;
#  X  the archmage tier: the master's runes and capstones plus a y-4 ring of
#     forty-eight runes and four hellforged_block t5 capstones on the y-4 axes
#     make tier 4; 100 capacity runes read 210,000 LP; and the 4/4 descent -
#     one missing t5 capstone drops it to the master's 3, one missing t4
#     capstone as well to the mage's 2;
#  Y  the transcendent tier: the archmage's runes and capstones plus a y-5 ring
#     of seventy-two runes, twenty-eight more optional pillar positions and
#     four crystal-cluster t6 capstones at y+3 on the radius-twelve axes make
#     tier 5; 172 capacity runes read 354,000 LP; and the 5/5 descent - one
#     missing t6 capstone drops it to the archmage's 4, one missing t5
#     capstone as well to the master's 3;
#  Y2 the transcendent orb recipe: a crystal cluster in a tier-5 altar holding
#     200,000 LP becomes a transcendent orb (2,000 ticks at 100 LP a tick) with
#     the tank at 0, and the same insert on the tier-4 ring leaves the cluster
#     working (progress 0: the minTier-5 recipe does not match);
#  Z  the bucket_life altar recipe: an empty bucket in a tier-0 altar holding
#     exactly 1,000 LP becomes an Essentia Vitae bucket with the tank at 0,
#     and the crafted bucket used on the altar gives its 1,000 mB back through
#     the input tank (the bare-block differential is Q);
#  AA the archmage orb recipe: a hellforged block in the restored tier-4 altar
#     holding 80,000 LP becomes an archmage orb (1,600 ticks at 50 LP a tick)
#     with the tank at 0, and the same insert on the master ring leaves the
#     block working (progress 0: the minTier-4 recipe does not match).
#
# CONTROL_GAME=<an unmodified horizon-client> launches that instead and asserts
# the altar item and block are unknown there, so the phases above prove the mod.
#
# SELFTEST=1 flips AA's master-ring differential (the block must NOT have become
# an orb), so the inverted run must FAIL, proving the scenario can fail.
set -Eeuo pipefail
export LC_ALL=C
[ -z "${NV_DEBUG:-}" ] || set -x

# The campaign layout nests the port under ports/<id> (three levels down from
# tools/); the hosted slice checks the port out at the repository root, one
# level up. Pick whichever layout this script is running in.
CLONE=${CLONE:-$(cd "$(dirname "$0")/../../.." && pwd)}
if [ ! -d "$CLONE/ports" ]; then CLONE=$(cd "$(dirname "$0")/.." && pwd); fi
PORT=${PORT:-$CLONE}
[ -d "$PORT" ] || PORT=$CLONE
PIN_BIN=$CLONE/ports/_shared/bin/horizon-7ec3f5b
CTL=${CTL:-$PIN_BIN/horizon-ctl}
GAME=${GAME:-}
CONTROL_GAME=${CONTROL_GAME:-}
RES=${RES:-${HORIZON_RES:-/home/adlf/Desktop/horizon/.local/horizon-client/26.3}}
SOCK=${SOCK:-/tmp/opencode/neovitae-e2e.sock}
SELFTEST=${SELFTEST:-0}
KEEP=${KEEP:-0}
WORLD=NeoVitaeE2E
CONTROL_WORLD=NeoVitaeControl
X0=200
AX=$((X0 + 2))
# A second, fresh altar for the bootstrap leech: tier 0, no runes, no
# leftover progress, far enough (13 blocks) from the first for neither
# altar's 4-block leech box to see the other's player.
AX2=$((X0 + 12))
# A third altar for the fluid I/O, out of both leech boxes.
AX3=$((X0 + 20))
# A fourth altar for the charging tank, out of the other leech boxes.
AX4=$((X0 + 28))
ALTAR_Y=101
RUNE_Y=100
CAPACITY_BARE=10000
CAPACITY_RUNED=18000
ORB_LP=200
ORB_COST=2000
CRAFT_TICKS=220
# The archmage orb: 80,000 LP at 50 a tick is exactly 1,600 ticks.
ARCHMAGE_CRAFT_TICKS=1600
# The window both halves of the speed differential use: four speed runes need
# 112 ticks for the 2,000 LP orb (18 LP a tick), the capacity ring needs 200.
CRAFT_WINDOW=130
# The fluid I/O: a bucket is 1,000 mB, each I/O tank holds 1,000 at the base
# capacity, and one transfer step moves 20 mB (four dislocation runes: 41).
BUCKET_MB=1000
IO_CAP=1000
BASE_IO=20
BASE_TICK=20
DISLOCATED_IO=41
# Four charging runes: 40 mB a step (4 x 10) into a 4,000 mB tank
# (1,000 x max(0.5 x capacity, 1) x 4).
WANT_RATE=40
WANT_CHARGE=4000
# A fifth altar for the comparator output, out of the other leech boxes.
AX5=$((X0 + 36))

command -v jq >/dev/null || { echo "missing jq (every assertion parses a ctl reply)" >&2; exit 1; }
[ -x "$CTL" ] || { echo "missing horizon-ctl: $CTL" >&2; exit 1; }
if [ -z "$GAME" ]; then
    cat >&2 <<'GUIDE'
GAME is not set: this package is native code and needs a game the launcher built with it:
  horizon-launcher native-build ports/neovitae --instance neovitae-e2e --trust-native-code
then run: GAME=<that build's horizon-client> tools/e2e.sh
GUIDE
    exit 2
fi
[ -x "$GAME" ] || { echo "missing horizon-client: $GAME" >&2; exit 1; }
if [ -n "$CONTROL_GAME" ] && [ ! -x "$CONTROL_GAME" ]; then
    echo "missing control horizon-client: $CONTROL_GAME" >&2; exit 1
fi
[ -d "$RES/assets" ] || { echo "missing prepared resources: $RES" >&2; exit 1; }

SCRATCH=$(mktemp -d /tmp/opencode/neovitae-home.XXXXXX)
# A scratch home per leg: the control game must never share the modded leg's
# saves or caches.
set_home() { # set_home DIR
    export HORIZON_HOME=$1/game
    export HORIZON_LAUNCHER_HOME=$1/launcher
    export XDG_DATA_HOME=$1/data
    export XDG_CONFIG_HOME=$1/config
    export HORIZON_NO_AUDIO=1
    mkdir -p "$(dirname "$SOCK")" "$XDG_CONFIG_HOME"
    rm -f "$SOCK"
}
set_home "$SCRATCH"

ctl() { "$CTL" --socket "$SOCK" "$@"; }
say() { ctl chat "/$1" >/dev/null; }
fail() { echo "FAIL: $*" >&2; ctl logs --lines 60 >&2 || true; exit 1; }
on_error() { echo "FAIL: line $1: '$2' exited $?" >&2; ctl logs --lines 40 >&2 || true; }
trap 'on_error "$LINENO" "$BASH_COMMAND"' ERR

cleanup() {
    local status=$?
    ctl quit >/dev/null 2>&1 || true
    sleep 1
    if [ "$KEEP" = 1 ]; then
        echo "kept scratch: $SCRATCH ${CONTROL_SCRATCH:-}" >&2
    else
        rm -rf "$SCRATCH" ${CONTROL_SCRATCH:-} 2>/dev/null || true
    fi
    # Last line of every run: `check-e2e-logs.py` reads it as the verdict.
    echo "EXIT:$status"
}
trap cleanup EXIT

launch() { # launch GAME WORLDDIRNAME
    local game=$1 world=$2
    rm -f "$SOCK"
    cd "$SCRATCH"
    local args=(--game "$game" --world "$world" --seed 20261105 --creative --headless
                --wait --resources "$RES")
    echo "  launch: $game (no --dev-mod: the package carries its own content)" >&2
    "$CTL" --socket "$SOCK" launch "${args[@]}" >/dev/null
    ctl wait-ready 120
    ctl wait 40
}

block_name() { ctl block "$1" "$2" "$3" | jq -r '.name // .block // empty'; }
player_health() { ctl state | jq -r '.player.health'; }

# The lowest health sampled over N ticks: natural (and peaceful) regeneration
# can restore health before a later read, but not before a sample.
health_floor() { # health_floor TICKS
    local ticks=$1 i h floor
    floor=$(player_health)
    for i in $(seq 1 "$ticks"); do
        ctl wait 1 >/dev/null
        h=$(player_health)
        floor=$(python3 -c "print(min(float('$floor'), float('$h')))")
    done
    printf '%s\n' "$floor"
}

# The End's void at X0: a stone floor and clear air above it.
arena() {
    ctl command "execute in minecraft:the_end run tp @s $X0.5 104 0.5" >/dev/null
    # The fills below span twelve chunks (x 196..276, z -14..14), and the End
    # generates them lazily: the player's own chunk can be loaded while a
    # corner of the box is not, and `fill` then answers "That position is not
    # loaded" and places nothing (measured in run 50466051948: both fills
    # refused and the floor check failed). Wait for all three probe points.
    local loaded=false
    for _ in $(seq 1 120); do
        # Keep a block under the player while the End generates: the tp above
        # the future floor would otherwise drop them into the void (measured in
        # run 50466593580: "fell out of the world" before the fill landed).
        ctl command "execute in minecraft:the_end run setblock $X0 100 0 minecraft:stone" >/dev/null
        ctl wait 5 >/dev/null
        if [ "$(ctl block "$X0" 100 0 | jq -r '.loaded // false')" = true ] \
            && [ "$(ctl block $((X0 - 4)) 100 -14 | jq -r '.loaded // false')" = true ] \
            && [ "$(ctl block $((X0 + 76)) 100 14 | jq -r '.loaded // false')" = true ]; then
            loaded=true
            break
        fi
    done
    [ "$loaded" = true ] || fail "the End arena box never loaded"
    ctl command "execute in minecraft:the_end run fill $((X0 - 4)) 100 -14 $((X0 + 76)) 100 14 minecraft:stone" >/dev/null
    ctl wait 6 >/dev/null
    ctl command "execute in minecraft:the_end run fill $((X0 - 4)) 101 -14 $((X0 + 76)) 108 14 minecraft:air" >/dev/null
    ctl wait 6 >/dev/null
    ctl command "execute in minecraft:the_end run kill @e[type=!player]" >/dev/null
    # The arena needs no mobs, and an Enderman once slew the player mid-run
    # (red runs 49955355652 and 49999063345), which breaks every
    # position-dependent phase.
    ctl command "gamerule do_mob_spawning false" >/dev/null
    ctl command "difficulty peaceful" >/dev/null
    # Peaceful heals a player every second unless natural regeneration is off;
    # the leech's 1-HP drop must stay visible to the per-tick health samples.
    ctl command "gamerule natural_health_regeneration false" >/dev/null
    ctl command "execute in minecraft:the_end run tp @s $X0.5 $ALTAR_Y 0.5" >/dev/null
    ctl wait 20
    [ "$(block_name "$X0" 100 0)" = "minecraft:stone" ] || fail "the arena floor is not stone"
    [ "$(block_name "$X0" 101 0)" = "minecraft:air" ] || fail "the arena air above the floor is not air"
}

# `/neovitae altar X Y Z`: the line, then TIER, LP, CAP, RESERVE, PROGRESS,
# SLOT, T.
info() { # info X Y Z
    say "neovitae altar $1 $2 $3"
    ctl wait 12 >/dev/null
    INFO_LINE=$(ctl messages 12 | jq -r '.chat[]' | grep -m1 'Ara Vitae at.*progress' || true)
    [ -n "$INFO_LINE" ] || fail "no /neovitae altar reply"
    eval "$(python3 "$PORT/tools/parse_info.py" "$INFO_LINE")"
    [ "${ok:-0}" = 1 ] || fail "the info line did not parse: $INFO_LINE"
    echo "  $INFO_LINE" >&2
}

expect() { # expect NAME GOT WANT
    [ "$2" = "$3" ] || fail "$1 is $2, expected $3"
}

hold() { # hold ITEM
    ctl command "item replace entity @s hotbar.0 with $1 1" >/dev/null
    ctl wait 4 >/dev/null
    ctl select 1 >/dev/null
    ctl wait 2 >/dev/null
}

# Place the altar from its item at X Y Z (a player invites a neighbour's top
# face), and check the block appeared.
place_altar() { # place_altar X Y Z
    local x=$1 y=$2 z=$3
    ctl command "execute in minecraft:the_end run tp @s $((x - 2)).5 $y $z.5" >/dev/null
    ctl wait 6 >/dev/null
    hold neovitae:ara_vitae
    ctl look-at-block "$x" $((y - 1)) "$z" up >/dev/null || fail "cannot aim at the floor under $x,$y,$z"
    ctl place "$x" "$y" "$z" --item neovitae:ara_vitae >/dev/null \
        || fail "ctl place at $x,$y,$z failed"
    ctl wait 6 >/dev/null
    local name
    name=$(block_name "$x" "$y" "$z")
    [ "$name" = "neovitae:ara_vitae" ] || fail "the altar did not place at $x,$y,$z (got '$name')"
    seal_output "$x" "$y" "$z"
}

# Keeps the altar's output tank full, so its every-tick-period fluid transfer
# moves nothing out of the main tank: the LP assertions that predate the fluid
# I/O stay exact. The fluid phases empty it again on purpose.
seal_output() { # seal_output X Y Z
    say "neovitae tank $1 $2 $3 1 2147483647"
    ctl wait 4 >/dev/null
}

# The eight apprentice runes at y-1, the jar's own layout (four orthogonal
# `upgrade` positions, four corners).
ring() { # ring X Y Z RUNE
    local x=$1 y=$2 z=$3 rune=$4
    for dx in -1 0 1; do
        for dz in -1 0 1; do
            [ "$dx" = 0 ] && [ "$dz" = 0 ] && continue
            ctl command "execute in minecraft:the_end run setblock $((x + dx)) $((y - 1)) $((z + dz)) $rune" >/dev/null
        done
    done
    # The altar revalidates its structure every 100 ticks
    # (`AltarConstants.STRUCTURE_CHECK_INTERVAL`).
    ctl wait 120 >/dev/null
    seal_output "$x" "$y" "$z"
}

# The four orthogonal `upgrade` positions hold N of RUNE and the other upgrade
# positions blank runes (the corners stay blank too): the altar counts only the
# upgrade positions, so this sweeps the rune count 0..4.
upgrade_ring() { # upgrade_ring X Y Z N RUNE
    local x=$1 y=$2 z=$3 n=$4 rune_name=$5 dx dz i rune
    local ux=(1 0 -1 0) uz=(0 1 0 -1)
    for dx in -1 0 1; do
        for dz in -1 0 1; do
            [ "$dx" = 0 ] && [ "$dz" = 0 ] && continue
            rune=neovitae:rune_blank
            for i in 0 1 2 3; do
                if [ "${ux[$i]}" -eq "$dx" ] && [ "${uz[$i]}" -eq "$dz" ] && [ "$i" -lt "$n" ]; then
                    rune=$rune_name
                fi
            done
            ctl command "execute in minecraft:the_end run setblock $((x + dx)) $((y - 1)) $((z + dz)) $rune" >/dev/null
        done
    done
    # The altar revalidates its structure every 100 ticks.
    ctl wait 120 >/dev/null
    seal_output "$x" "$y" "$z"
}

# The mage layout's rune positions: the eight at y-1 and the sixteen at y-2,
# every one an `upgrade` position. The y-2 offsets are mage.json's rounded
# square (|x|=3 -> |z|<=1, |x|=2 -> |z|=2, |x|<=1 -> |z|=3).
mage_runes() { # mage_runes X Y Z RUNE
    local x=$1 y=$2 z=$3 rune=$4 dx dz o
    for dx in -1 0 1; do
        for dz in -1 0 1; do
            [ "$dx" = 0 ] && [ "$dz" = 0 ] && continue
            ctl command "execute in minecraft:the_end run setblock $((x + dx)) $((y - 1)) $((z + dz)) $rune" >/dev/null
        done
    done
    for o in -3,-1 -3,0 -3,1 -2,-2 -2,2 -1,-3 -1,3 0,-3 0,3 1,-3 1,3 2,-2 2,2 3,-1 3,0 3,1; do
        dx=${o%,*}
        dz=${o#*,}
        ctl command "execute in minecraft:the_end run setblock $((x + dx)) $((y - 2)) $((z + dz)) $rune" >/dev/null
    done
}

# The mage layout's four required capstones at y+1 (the jar's t3_capstones tag
# holds one block, blood_stained_glass).
mage_caps() { # mage_caps X Y Z BLOCK
    local x=$1 y=$2 z=$3 block=$4 d
    for d in 4 -4; do
        ctl command "execute in minecraft:the_end run setblock $((x + d)) $((y + 1)) $z $block" >/dev/null
        ctl command "execute in minecraft:the_end run setblock $x $((y + 1)) $((z + d)) $block" >/dev/null
    done
}

# The mage layout's eight optional pillar positions (the jar's pillars tag is
# empty, so upstream's optional wrapper accepts any block there).
mage_pillars() { # mage_pillars X Y Z BLOCK
    local x=$1 y=$2 z=$3 block=$4 dy d
    for dy in -1 0; do
        for d in 4 -4; do
            ctl command "execute in minecraft:the_end run setblock $((x + d)) $((y + dy)) $z $block" >/dev/null
            ctl command "execute in minecraft:the_end run setblock $x $((y + dy)) $((z + d)) $block" >/dev/null
        done
    done
}

# The master layout's y-3 ring: twenty-eight positions at radius five
# (master.json's rounded square: |x|=5 -> |z|<=2, |x|=4 -> |z|<=3,
# |x|=3 -> |z|<=4, |x|<=2 -> |z|<=5) on top of the mage rings.
master_runes() { # master_runes X Y Z RUNE
    local x=$1 y=$2 z=$3 rune=$4 o dx dz
    mage_runes "$x" "$y" "$z" "$rune"
    for o in -5,-2 -5,-1 -5,0 -5,1 -5,2 -4,-3 -4,3 -3,-4 -3,4 -2,-5 -2,5 \
        -1,-5 -1,5 0,-5 0,5 1,-5 1,5 2,-5 2,5 3,-4 3,4 4,-3 4,3 \
        5,-2 5,-1 5,0 5,1 5,2; do
        dx=${o%,*}
        dz=${o#*,}
        ctl command "execute in minecraft:the_end run setblock $((x + dx)) $((y - 3)) $((z + dz)) $rune" >/dev/null
    done
}

# The master layout's four t4 capstones at y+2 (the jar's t4_capstones tag holds
# one block, bloodstone_brick).
master_caps() { # master_caps X Y Z BLOCK
    local x=$1 y=$2 z=$3 block=$4 dx dz
    for dx in 6 -6; do
        for dz in 6 -6; do
            ctl command "execute in minecraft:the_end run setblock $((x + dx)) $((y + 2)) $((z + dz)) $block" >/dev/null
        done
    done
}

# The archmage layout's y-4 ring: forty-eight positions at radius eight
# (archmage.json's rounded square: |x|=8 -> |z|<=2, |x|=7 -> |z| in 3..4,
# |x|=6 -> |z| in 5..6, |x|=5 -> |z|=6, |x|=4 -> |z|=7, |x|=3 -> |z|=7,
# |x|=2 -> |z|=8, |x|=1 -> |z|=8, |x|=0 -> |z|=8) on top of the master rings.
archmage_runes() { # archmage_runes X Y Z RUNE
    local x=$1 y=$2 z=$3 rune=$4 o dx dz
    master_runes "$x" "$y" "$z" "$rune"
    for o in -8,-2 -8,-1 -8,0 -8,1 -8,2 -7,-4 -7,-3 -7,3 -7,4 -6,-6 -6,-5 -6,5 -6,6 \
        -5,-6 -5,6 -4,-7 -4,7 -3,-7 -3,7 -2,-8 -2,8 -1,-8 -1,8 0,-8 0,8 1,-8 1,8 \
        2,-8 2,8 3,-7 3,7 4,-7 4,7 5,-6 5,6 6,-6 6,-5 6,5 6,6 7,-4 7,-3 7,3 7,4 \
        8,-2 8,-1 8,0 8,1 8,2; do
        dx=${o%,*}
        dz=${o#*,}
        ctl command "execute in minecraft:the_end run setblock $((x + dx)) $((y - 4)) $((z + dz)) $rune" >/dev/null
    done
}

# The archmage layout's four t5 capstones at y-4, on the radius-nine axes (the
# jar's t5_capstones tag holds one block, hellforged_block).
archmage_caps() { # archmage_caps X Y Z BLOCK
    local x=$1 y=$2 z=$3 block=$4 d
    for d in 9 -9; do
        ctl command "execute in minecraft:the_end run setblock $((x + d)) $((y - 4)) $z $block" >/dev/null
        ctl command "execute in minecraft:the_end run setblock $x $((y - 4)) $((z + d)) $block" >/dev/null
    done
}

# The transcendent layout's y-5 ring: seventy-two positions at radius eleven
# (transcendent.json's rounded square) on top of the archmage rings.
transcendent_runes() { # transcendent_runes X Y Z RUNE
    local x=$1 y=$2 z=$3 rune=$4 o dx dz
    archmage_runes "$x" "$y" "$z" "$rune"
    for o in -11,-3 -11,-2 -11,-1 -11,0 -11,1 -11,2 -11,3 -10,-5 -10,-4 -10,4 -10,5 \
        -9,-7 -9,-6 -9,6 -9,7 -8,-8 -8,-7 -8,7 -8,8 -7,-9 -7,-8 -7,8 -7,9 -6,-9 -6,9 \
        -5,-10 -5,10 -4,-10 -4,10 -3,-11 -3,11 -2,-11 -2,11 -1,-11 -1,11 0,-11 0,11 \
        1,-11 1,11 2,-11 2,11 3,-11 3,11 4,-10 4,10 5,-10 5,10 6,-9 6,9 7,-9 7,-8 7,8 \
        7,9 8,-8 8,-7 8,7 8,8 9,-7 9,-6 9,6 9,7 10,-5 10,-4 10,4 10,5 11,-3 11,-2 \
        11,-1 11,0 11,1 11,2 11,3; do
        dx=${o%,*}
        dz=${o#*,}
        ctl command "execute in minecraft:the_end run setblock $((x + dx)) $((y - 5)) $((z + dz)) $rune" >/dev/null
    done
}

# The transcendent layout's four t6 capstones at y+3, on the radius-twelve axes
# (the jar's t6_capstones tag holds crystal_cluster and crystal_cluster_brick).
transcendent_caps() { # transcendent_caps X Y Z BLOCK
    local x=$1 y=$2 z=$3 block=$4 d
    for d in 12 -12; do
        ctl command "execute in minecraft:the_end run setblock $((x + d)) $((y + 3)) $z $block" >/dev/null
        ctl command "execute in minecraft:the_end run setblock $x $((y + 3)) $((z + d)) $block" >/dev/null
    done
}

# CONTROL_GAME: the same scenario on a game built without this package, where the
# altar's item and block must be unknown. That is what makes the phases above
# prove the mod rather than the game.
control_leg() {
    echo "== control: an unmodified game (no NeoVitae) =="
    local main=$SCRATCH
    SCRATCH=$(mktemp -d /tmp/opencode/neovitae-control.XXXXXX)
    CONTROL_SCRATCH=$SCRATCH
    set_home "$SCRATCH"
    launch "$CONTROL_GAME" "$CONTROL_WORLD"
    arena
    ctl command "item replace entity @s hotbar.0 with neovitae:ara_vitae 1" >/dev/null || true
    ctl wait 4 >/dev/null
    ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:ara_vitae")] | length == 0' >/dev/null \
        || fail "the control game has the altar item, so the item is not the mod's"
    ctl command "execute in minecraft:the_end run setblock $AX $ALTAR_Y 0 neovitae:ara_vitae" >/dev/null || true
    ctl wait 4 >/dev/null
    local name
    name=$(block_name "$AX" "$ALTAR_Y" 0)
    [ "$name" = "minecraft:air" ] || fail "the control game holds $name, so the block id was known"
    echo "  without the package: no altar item, the block stayed $name"
    ctl quit >/dev/null 2>&1 || true
    sleep 2
    SCRATCH=$main
    CONTROL_SCRATCH=
    set_home "$SCRATCH"
}

echo "== launch (The End arena, the launcher-built game with neovitae) =="
if [ -n "$CONTROL_GAME" ]; then control_leg; fi
launch "$GAME" "$WORLD"
arena

ctl command "item replace entity @s hotbar.0 with neovitae:ara_vitae 1" >/dev/null
ctl wait 4 >/dev/null
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:ara_vitae")] | length >= 1' >/dev/null \
    || fail "the altar item did not register: $(ctl inventory | jq -c '{hotbar,main}')"

echo "== A: an altar placed from its item is tier 0, 10,000 LP =="
place_altar "$AX" "$ALTAR_Y" 0
info "$AX" "$ALTAR_Y" 0
expect tier "$TIER" 0
expect capacity "$CAP" "$CAPACITY_BARE"
expect "the tank" "$LP" 0
expect "the slot" "$SLOT" empty
echo "  tier $TIER, $LP/$CAP LP"

echo "== B: eight runes make the apprentice altar, 18,000 LP =="
ring "$AX" "$ALTAR_Y" 0 neovitae:rune_capacity
info "$AX" "$ALTAR_Y" 0
expect tier "$TIER" 1
expect capacity "$CAP" "$CAPACITY_RUNED"
echo "  tier $TIER, $LP/$CAP LP (4 upgrade runes x 0.2 of 10,000)"

echo "== C: a creative orb click fills the altar's room =="
hold neovitae:blood_orb_weak
ctl look 0 -90 >/dev/null
ctl wait 2 >/dev/null
ctl use-item >/dev/null
ctl wait 8 >/dev/null
info "$AX" "$ALTAR_Y" 0
expect "the tank" "$LP" "$CAPACITY_RUNED"
echo "  creative: $LP/$CAP LP (instabuild fills the room)"

echo "== D: in survival the same click pays exactly 200 LP for 2 health =="
say "neovitae lp $AX $ALTAR_Y 0 0"
ctl wait 8 >/dev/null
ctl command "gamemode survival" >/dev/null
ctl command "effect give @s minecraft:instant_health 1 10" >/dev/null
ctl wait 20 >/dev/null
BEFORE_HEALTH=$(player_health)
hold neovitae:blood_orb_weak
ctl look 0 -90 >/dev/null
ctl wait 2 >/dev/null
ctl use-item >/dev/null
AFTER_HEALTH=$(health_floor 12)
info "$AX" "$ALTAR_Y" 0
echo "  health $BEFORE_HEALTH -> $AFTER_HEALTH (lowest over 12 ticks), lp $LP"
expect "the tank" "$LP" "$ORB_LP"
# The LP is the strong claim: 200 LP is exactly the 2 points the altar
# measured. Health itself regenerates within the wait, so it is held to a
# sampled drop below its starting value.
python3 - "$BEFORE_HEALTH" "$AFTER_HEALTH" <<'HEALTH' || fail "the orb did not cost health"
import sys
before, after = (float(value) for value in sys.argv[1:3])
assert after < before, f"health went {before} -> {after}: nothing was paid"
HEALTH
ctl command "gamemode creative" >/dev/null
ctl wait 4 >/dev/null

echo "== E: a right click with a diamond fills the altar's slot =="
say "neovitae lp $AX $ALTAR_Y 0 0"
ctl wait 8 >/dev/null
hold minecraft:diamond
ctl command "execute in minecraft:the_end run tp @s $((AX - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
INTERACT=$(ctl interact "$AX" "$ALTAR_Y" 0 up 2>&1) || fail "ctl interact on the altar failed: $INTERACT"
echo "  interact: $INTERACT" >&2
ctl wait 6 >/dev/null
info "$AX" "$ALTAR_Y" 0
echo "  hook counters: uses=$USES right=$RIGHT" >&2
expect "the slot" "$SLOT" "minecraft:diamond x1"
# A dry altar is the control for the loop: the item sits there untouched.
ctl wait 30 >/dev/null
info "$AX" "$ALTAR_Y" 0
expect "the slot" "$SLOT" "minecraft:diamond x1"
expect "the tank" "$LP" 0

echo "== F: the altar crafts the weak orb at 2,000 LP =="
say "neovitae lp $AX $ALTAR_Y 0 $CAPACITY_RUNED"
ctl wait 8 >/dev/null
ctl wait "$CRAFT_TICKS" >/dev/null
info "$AX" "$ALTAR_Y" 0
expect "the slot" "$SLOT" "neovitae:blood_orb_weak x1"
expect "the tank" "$LP" $((CAPACITY_RUNED - ORB_COST))
echo "  the diamond became a weak orb, $ORB_COST LP spent in 200 ticks"

echo "== G: an empty-hand right click takes the orb back =="
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl look-at-block "$AX" "$ALTAR_Y" 0 up >/dev/null
ctl interact "$AX" "$ALTAR_Y" 0 up >/dev/null || fail "ctl interact on the altar failed"
ctl wait 6 >/dev/null
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:blood_orb_weak")] | length >= 1' >/dev/null \
    || fail "the orb did not come back: $(ctl inventory | jq -c '{hotbar,main}')"
info "$AX" "$ALTAR_Y" 0
expect "the slot" "$SLOT" empty
echo "  the orb is in the player's inventory"

echo "== H: an orb click outside the altar's range pays it nothing =="
say "neovitae lp $AX $ALTAR_Y 0 1000"
ctl wait 8 >/dev/null
ctl command "execute in minecraft:the_end run tp @s $((AX + 28)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 10 >/dev/null
hold neovitae:blood_orb_weak
ctl look 0 -90 >/dev/null
ctl wait 2 >/dev/null
ctl use-item >/dev/null
ctl wait 8 >/dev/null
info "$AX" "$ALTAR_Y" 0
expect "the tank" "$LP" 1000
echo "  the altar 28 blocks away still holds $LP LP"

echo "== I: the reserve refills the main tank =="
ctl command "execute in minecraft:the_end run tp @s $((AX - 2)).5 $ALTAR_Y 0.5" >/dev/null
say "neovitae lp $AX $ALTAR_Y 0 $CAPACITY_RUNED"
ctl wait 8 >/dev/null
ctl command "gamemode survival" >/dev/null
ctl command "effect give @s minecraft:instant_health 1 10" >/dev/null
ctl wait 20 >/dev/null
hold neovitae:blood_orb_weak
ctl look 0 -90 >/dev/null
ctl wait 2 >/dev/null
ctl use-item >/dev/null
ctl wait 8 >/dev/null
info "$AX" "$ALTAR_Y" 0
# A full main tank sends the 2-health sacrifice's 200 LP to the reserve.
expect "the tank" "$LP" "$CAPACITY_RUNED"
expect "the reserve" "$RESERVE" 200
# Emptying the main tank must bring the 200 back on the next tick: without the
# reserve move the two reads below would be lp 0, reserve 200.
say "neovitae lp $AX $ALTAR_Y 0 0"
ctl wait 5 >/dev/null
info "$AX" "$ALTAR_Y" 0
expect "the tank" "$LP" 200
expect "the reserve" "$RESERVE" 0
echo "  the overflowed 200 LP moved from the reserve back into the main tank"
ctl command "gamemode creative" >/dev/null
ctl wait 4 >/dev/null

echo "== J: four speed runes finish the 2,000 LP orb inside 130 ticks =="
# The Speed Rune's consumption_mod is additive: 10 * (1 + 4 * 0.2) = 18 LP a
# tick, so 111 x 18 = 1,998 and the 112th tick draws the last 2.
ring "$AX" "$ALTAR_Y" 0 neovitae:rune_speed
info "$AX" "$ALTAR_Y" 0
expect tier "$TIER" 1
expect capacity "$CAP" "$CAPACITY_BARE"
[ "$(block_name $((AX + 1)) $((ALTAR_Y - 1)) 0)" = "neovitae:rune_speed" ] \
    || fail "the speed rune did not place at the upgrade position"
hold neovitae:rune_speed
ctl wait 4 >/dev/null
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:rune_speed")] | length >= 1' >/dev/null \
    || fail "the speed rune item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
say "neovitae lp $AX $ALTAR_Y 0 4000"
ctl wait 8 >/dev/null
# The harness insert command (level 2) is the deterministic way into the slot;
# the click insert/take pair is proven by phases E and G.
say "neovitae insert $AX $ALTAR_Y 0 minecraft:diamond"
ctl wait 8 >/dev/null
ctl wait "$CRAFT_WINDOW" >/dev/null
info "$AX" "$ALTAR_Y" 0
expect "the slot" "$SLOT" "neovitae:blood_orb_weak x1"
expect "the tank" "$LP" $((4000 - ORB_COST))
echo "  speed ring: the orb is done and $ORB_COST LP spent inside $CRAFT_WINDOW ticks"

echo "== K: the capacity ring leaves the diamond working after the same 130 ticks =="
# The differential: the same window and the same LP, only the runes differ.
ring "$AX" "$ALTAR_Y" 0 neovitae:rune_capacity
say "neovitae lp $AX $ALTAR_Y 0 4000"
ctl wait 8 >/dev/null
say "neovitae insert $AX $ALTAR_Y 0 minecraft:diamond"
ctl wait 8 >/dev/null
ctl wait "$CRAFT_WINDOW" >/dev/null
info "$AX" "$ALTAR_Y" 0
expect "the slot" "$SLOT" "minecraft:diamond x1"
[ "$PROGRESS" -lt 2000 ] || fail "the capacity ring finished the craft: progress $PROGRESS"
[ $((LP + PROGRESS)) -eq 4000 ] || fail "the tank and progress do not account for the 4,000 LP: lp $LP, progress $PROGRESS"
echo "  capacity ring: progress $PROGRESS after $CRAFT_WINDOW ticks, no orb"

echo "== L: the self-sacrifice runes raise the orb's LP credit =="
# The Self-Sacrifice Rune's self_sacrifice_mod is additive (0.1 a rune) and the
# orb credits (int)((1 + mod) * 200), upstream's truncating cast: the same
# 2-health click pays 200 LP bare and 20 more a rune (220, 240, 260, 280). The
# 0..4 sweep is the differential; D is the same click with no such rune.
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl look-at-block "$AX" "$ALTAR_Y" 0 up >/dev/null
ctl interact "$AX" "$ALTAR_Y" 0 up >/dev/null || fail "ctl interact on the altar failed"
ctl wait 6 >/dev/null
info "$AX" "$ALTAR_Y" 0
expect "the slot" "$SLOT" empty
hold neovitae:rune_sacrifice_self
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:rune_sacrifice_self")] | length >= 1' >/dev/null \
    || fail "the self-sacrifice rune item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
ctl command "gamemode survival" >/dev/null
ctl wait 4 >/dev/null
for n in 0 1 2 3 4; do
    upgrade_ring "$AX" "$ALTAR_Y" 0 "$n" neovitae:rune_sacrifice_self
    placed=0
    for offset in "1 0" "0 1" "-1 0" "0 -1"; do
        set -- $offset
        if [ "$(block_name $((AX + $1)) $((ALTAR_Y - 1)) $((0 + $2)))" = "neovitae:rune_sacrifice_self" ]; then
            placed=$((placed + 1))
        fi
    done
    expect "the self-sacrifice runes placed" "$placed" "$n"
    say "neovitae lp $AX $ALTAR_Y 0 0"
    ctl wait 8 >/dev/null
    ctl command "effect give @s minecraft:instant_health 1 10" >/dev/null
    ctl wait 20 >/dev/null
    hold neovitae:blood_orb_weak
    ctl look 0 -90 >/dev/null
    ctl wait 2 >/dev/null
    ctl use-item >/dev/null
    ctl wait 8 >/dev/null
    info "$AX" "$ALTAR_Y" 0
    expect "the tank with $n self-sacrifice rune(s)" "$LP" $((ORB_LP + 20 * n))
done
ctl command "gamemode creative" >/dev/null
ctl wait 4 >/dev/null

# The dry altar's loss between two readouts: the readouts' own `t=` stamps give
# the span, so the assertion is exact even when a command lands a tick late.
drain_span() { # drain_span NAME EXPECTED_PER_TICK
    local name=$1 rate=$2 lines first second p1 t1 p2 t2 span lost want
    say "neovitae altar $AX $ALTAR_Y 0"
    ctl wait 20 >/dev/null
    say "neovitae altar $AX $ALTAR_Y 0"
    ctl wait 20 >/dev/null
    lines=$(ctl messages 40 | jq -r '.chat[]' | grep 'Ara Vitae at.*progress' || true)
    if [ "$(printf '%s\n' "$lines" | grep -c . || true)" -lt 2 ]; then
        ctl wait 10 >/dev/null
        lines=$(ctl messages 40 | jq -r '.chat[]' | grep 'Ara Vitae at.*progress' || true)
    fi
    # `messages` returns the chat newest-first: order the readouts by their own
    # `t=` stamp and keep the two newest.
    lines=$(printf '%s\n' "$lines" | awk -F't=' 'NF > 1 { print $NF, $0 }' | sort -n | tail -2 | cut -d' ' -f2- || true)
    [ "$(printf '%s\n' "$lines" | grep -c . || true)" = 2 ] || fail "$name: expected two altar readouts, got: $lines"
    first=$(printf '%s\n' "$lines" | sed -n 1p)
    second=$(printf '%s\n' "$lines" | sed -n 2p)
    eval "$(python3 "$PORT/tools/parse_info.py" "$first")"
    [ "${ok:-0}" = 1 ] || fail "$name: the first readout did not parse: $first"
    p1=$PROGRESS t1=$T
    eval "$(python3 "$PORT/tools/parse_info.py" "$second")"
    [ "${ok:-0}" = 1 ] || fail "$name: the second readout did not parse: $second"
    p2=$PROGRESS t2=$T
    span=$((t2 - t1))
    [ "$span" -gt 0 ] || fail "$name: the two readouts share a tick"
    lost=$((p1 - p2))
    want=$((rate * span))
    echo "  $name: progress $p1 -> $p2 over $span ticks (lost $lost, expected $want)" >&2
    expect "$name: progress lost" "$lost" "$want"
}

echo "== M: a dry altar bleeds progress back at 2 a tick =="
# The Blood Lantern recipe drains 2 progress a tick with no LP to draw. Build
# 400+ progress at 5 a tick on the blank ring, empty the tank, and measure the
# loss between two readouts: the bare altar loses 2 a tick.
upgrade_ring "$AX" "$ALTAR_Y" 0 0 neovitae:rune_blank
say "neovitae insert $AX $ALTAR_Y 0 minecraft:soul_lantern"
ctl wait 8 >/dev/null
say "neovitae lp $AX $ALTAR_Y 0 1000"
ctl wait 80 >/dev/null
info "$AX" "$ALTAR_Y" 0
expect "the reserve" "$RESERVE" 0
[ "$PROGRESS" -ge 400 ] || fail "the altar built only $PROGRESS progress, expected at least 400"
BUILT=$PROGRESS
say "neovitae lp $AX $ALTAR_Y 0 0"
drain_span "bare drain" 2
echo "  bare: $BUILT progress built, then 2 a tick lost"
# Let the progress drain to zero before the next leg builds again.
ctl wait 260 >/dev/null
info "$AX" "$ALTAR_Y" 0
expect "the drained progress" "$PROGRESS" 0

echo "== N: one efficiency rune halves the drain =="
# rune_efficiency's efficiency_power is 0.85, multiplied: (int)(2 x 0.85) = 1.
upgrade_ring "$AX" "$ALTAR_Y" 0 1 neovitae:rune_efficiency
[ "$(block_name $((AX + 1)) $((ALTAR_Y - 1)) 0)" = "neovitae:rune_efficiency" ] \
    || fail "the efficiency rune did not place at the upgrade position"
hold neovitae:rune_efficiency
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:rune_efficiency")] | length >= 1' >/dev/null \
    || fail "the efficiency rune item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
say "neovitae lp $AX $ALTAR_Y 0 1000"
ctl wait 80 >/dev/null
info "$AX" "$ALTAR_Y" 0
[ "$PROGRESS" -ge 400 ] || fail "the altar built only $PROGRESS progress, expected at least 400"
say "neovitae lp $AX $ALTAR_Y 0 0"
drain_span "efficiency drain" 1
echo "  one efficiency rune: (int)(2 x 0.85) = 1 a tick"

echo "== O: a tier-0 altar short of LP leeches a nearby orbless player =="
# The bootstrap leech (AraVitaeTile.leechNearbyPlayers): every fifth tick, a
# tier-0 recipe short of LP takes 1 health from each survival player in the
# altar's 4-block box (above 3 health, no blood orb anywhere in the inventory)
# and credits (int)(ceil(lost) x 100 x 2) LP through the same hurt path D uses.
# Three windows on one altar: an orb holder and a player 8 blocks away gain
# nothing; the orbless player 2 blocks away loses health and the altar gains
# whole 200-LP credits (the in-run differential).
ctl command "gamemode survival" >/dev/null
ctl command "effect clear @s" >/dev/null
ctl command "effect give @s minecraft:instant_health 1 10" >/dev/null
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl command "clear @s neovitae:blood_orb_weak" >/dev/null
ctl wait 20 >/dev/null
# A fresh altar: tier 0, no runes, no leftover progress. Its trigger is a
# tier-0 recipe in the slot, short of LP; both controls run in the same
# condition, so only the nearby player differs. The weak-orb recipe drains
# nothing, so the windows' lp+progress accounting is exact.
place_altar "$AX2" "$ALTAR_Y" 6
say "neovitae insert $AX2 $ALTAR_Y 6 minecraft:diamond"
ctl wait 8 >/dev/null
info "$AX2" "$ALTAR_Y" 6
expect "the fresh altar's tier" "$TIER" 0
# Whatever a setup tick already leeched is the windows' baseline, not an error.
ctl command "execute in minecraft:the_end run tp @s $((AX2 + 2)).5 $ALTAR_Y 6.5" >/dev/null
ctl wait 6 >/dev/null

# One leech window: the altar's lp+progress before and after (each leech credits
# exactly 200 and the craft only moves LP into progress), and the lowest health
# sampled every tick (natural regen can restore health, but not before a sample).
leech_span() { # leech_span NAME
    local name=$1 crafted=0
    info "$AX2" "$ALTAR_Y" 6
    LEECH_LP0=$LP LEECH_P0=$PROGRESS
    LEECH_H0=$(player_health)
    LEECH_MIN=$(health_floor 25)
    info "$AX2" "$ALTAR_Y" 6
    # A craft that completes inside the window turns 2,000 LP of progress into
    # the orb: count it so lp+progress still accounts for what was leeched.
    case "$SLOT" in neovitae:blood_orb_weak*) crafted=$ORB_COST;; esac
    LEECH_GAINED=$(( (LP + PROGRESS + crafted) - (LEECH_LP0 + LEECH_P0) ))
    echo "  $name: lp+progress $LEECH_LP0+$LEECH_P0 -> $LP+$PROGRESS (crafted $crafted, gained $LEECH_GAINED), health $LEECH_H0, lowest $LEECH_MIN" >&2
}

hold neovitae:blood_orb_weak
leech_span "orb holder"
expect "the orb holder's leech gain" "$LEECH_GAINED" 0
python3 -c "assert float('$LEECH_MIN') >= float('$LEECH_H0'), 'the orb holder lost health'" \
    || fail "the orb holder lost health"
ctl command "clear @s neovitae:blood_orb_weak" >/dev/null
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null

ctl command "execute in minecraft:the_end run tp @s $((AX2 + 8)).5 $ALTAR_Y 6.5" >/dev/null
ctl wait 6 >/dev/null
leech_span "out of range"
expect "the out-of-range leech gain" "$LEECH_GAINED" 0
python3 -c "assert float('$LEECH_MIN') >= float('$LEECH_H0'), 'the out-of-range player lost health'" \
    || fail "the out-of-range player lost health"
ctl command "execute in minecraft:the_end run tp @s $((AX2 + 2)).5 $ALTAR_Y 6.5" >/dev/null
ctl wait 6 >/dev/null

leech_span "orbless nearby"
[ "$LEECH_GAINED" -gt 0 ] || fail "no leech: the altar gained no LP"
[ $((LEECH_GAINED % 200)) -eq 0 ] \
    || fail "the leech gain $LEECH_GAINED is not whole 200-LP credits"
python3 -c "assert float('$LEECH_MIN') < float('$LEECH_H0'), 'the leeched player lost no health'" \
    || fail "the leeched player lost no health"
ctl command "gamemode creative" >/dev/null
ctl wait 4 >/dev/null

# ---------------------------------------------------------------------------
# The fluid I/O (P and Q)
# ---------------------------------------------------------------------------

settle() { ctl wait 8 >/dev/null; }

# `/neovitae tank X Y Z <tank> <amount>`: tank 0 is the input, 1 the output.
set_tank() { # set_tank X Y Z TANK AMOUNT
    say "neovitae tank $1 $2 $3 $4 $5"
    settle
}

# Both I/O tanks empty and the main tank at MAIN.
reset_tanks() { # reset_tanks X Y Z MAIN
    set_tank "$1" "$2" "$3" 0 0
    set_tank "$1" "$2" "$3" 1 0
    say "neovitae lp $1 $2 $3 $4"
    settle
}

# The input tank's loss over a 400-tick span, measured against the altar's own
# `t=` stamps: a transfer runs every TICK_RATE ticks (the altar's tick counter is
# one per tick) and moves IO_PER_STEP mB a step, so a span of S ticks moves
# floor(S/TICK_RATE) or one more step. The globals FL_{T,I,L,O}0/1 are the two
# readouts, FL_MOVED the mB the input tank lost and FL_STEPS the steps that is.
fluid_span() { # fluid_span NAME TICK_RATE IO_PER_STEP
    local name=$1 rate=$2 per=$3 span moved steps want
    info "$AX3" "$ALTAR_Y" 0
    FL_T0=$T FL_I0=$IN FL_L0=$LP FL_O0=$OUT
    ctl wait 400 >/dev/null
    info "$AX3" "$ALTAR_Y" 0
    span=$((T - FL_T0))
    moved=$((FL_I0 - IN))
    [ "$span" -gt 380 ] || fail "$name: the span is only $span ticks"
    [ "$moved" -ge 0 ] || fail "$name: the input tank grew ($FL_I0 -> $IN)"
    [ $((moved % per)) -eq 0 ] || fail "$name: $moved mB is not whole $per mB steps"
    steps=$((moved / per))
    want=$((span / rate))
    echo "  $name: in $FL_I0 -> $IN over $span ticks (moved $moved = $steps steps of $per; expected $want or $((want + 1)))" >&2
    [ "$steps" -ge "$want" ] && [ "$steps" -le $((want + 1)) ] \
        || fail "$name: $steps transfer steps in $span ticks, expected $want or $((want + 1)) at one per $rate ticks"
    FL_MOVED=$moved FL_STEPS=$steps
    FL_I1=$IN FL_L1=$LP FL_O1=$OUT
}

# Puts a full bucket in the hand and uses it on the altar.
bucket_on_altar() { # bucket_on_altar X Y Z
    hold neovitae:essentia_vitae_bucket
    ctl command "execute in minecraft:the_end run tp @s $(($1 - 2)).5 $2 0.5" >/dev/null
    ctl wait 6 >/dev/null
    ctl look-at-block "$1" "$2" "$3" up >/dev/null
    ctl interact "$1" "$2" "$3" up >/dev/null || fail "ctl interact on the fluid altar failed"
    ctl wait 6 >/dev/null
}

echo "== P: the altar's fluid I/O (a bucket in, the main tank, the output tank) =="
place_altar "$AX3" "$ALTAR_Y" 0
# This phase wants the transfer to run, so its output tank is emptied again.
reset_tanks "$AX3" "$ALTAR_Y" 0 0
ctl command "gamemode survival" >/dev/null
ctl command "item replace entity @s hotbar.0 with neovitae:essentia_vitae_bucket 1" >/dev/null
ctl wait 4 >/dev/null
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:essentia_vitae_bucket")] | length >= 1' >/dev/null \
    || fail "the essentia vitae bucket did not register: $(ctl inventory | jq -c '{hotbar,main}')"
ctl select 1 >/dev/null
ctl command "execute in minecraft:the_end run tp @s $((AX3 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
info "$AX3" "$ALTAR_Y" 0
expect "the bare altar's input tank" "$IN" 0
expect "the bare altar's output tank" "$OUT" 0
bucket_on_altar "$AX3" "$ALTAR_Y" 0
info "$AX3" "$ALTAR_Y" 0
# A transfer may already have run (one every 20 ticks), so the bucket's 1,000 mB
# is asserted where it can be: in the altar's essence (input + main + output).
expect "the bucket's fluid in the altar (in + main + out)" "$((IN + OUT + LP))" "$BUCKET_MB"
[ "$IN" -ge 900 ] || fail "the input tank took only $IN mB of the bucket"
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "minecraft:bucket")] | length >= 1' >/dev/null \
    || fail "the bucket was not exchanged for an empty one: $(ctl inventory | jq -c '{hotbar,main}')"
echo "  the bucket filled the input tank: in $IN/$IN_CAP, out $OUT, lp $LP, the hand holds an empty bucket"

# The altar's own rhythm: every 20 ticks it takes 20 mB from the input tank
# into the main tank and gives 20 mB of the main tank to the output tank. The
# helper's two numbers are the assertion (20 mB a step, one step per 20 ticks).
fluid_span "base transfer" "$BASE_TICK" "$BASE_IO"
expect "the output tank's gain" "$((FL_O1 - FL_O0))" "$FL_MOVED"
expect "the main tank (the output had room)" "$FL_L1" "$FL_L0"
BASE_MOVED=$FL_MOVED
BASE_STEPS=$FL_STEPS
echo "  base: $FL_STEPS steps of $BASE_IO mB, the input went through main into out"

# Four acceleration runes: the period falls from 20 ticks to 16, so the same
# span runs more steps (the helper's 16 is the assertion).
upgrade_ring "$AX3" "$ALTAR_Y" 0 4 neovitae:rune_acceleration
reset_tanks "$AX3" "$ALTAR_Y" 0 0
[ "$(block_name $((AX3 + 1)) $((ALTAR_Y - 1)) 0)" = "neovitae:rune_acceleration" ] \
    || fail "the acceleration rune did not place at the upgrade position"
hold neovitae:rune_acceleration
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:rune_acceleration")] | length >= 1' >/dev/null \
    || fail "the acceleration rune item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
bucket_on_altar "$AX3" "$ALTAR_Y" 0
fluid_span "accelerated transfer" 16 "$BASE_IO"
[ "$FL_STEPS" -gt "$BASE_STEPS" ] || fail "acceleration did not run more steps than the base"
echo "  acceleration: $FL_STEPS steps of $BASE_IO mB in the same span (the 16-tick period)"

# Four dislocation runes: the period is back to 20 ticks but each step moves
# (int)(20 x 1.2^4) = 41 mB (the helper's 41 is the assertion).
upgrade_ring "$AX3" "$ALTAR_Y" 0 4 neovitae:rune_dislocation
reset_tanks "$AX3" "$ALTAR_Y" 0 0
[ "$(block_name $((AX3 + 1)) $((ALTAR_Y - 1)) 0)" = "neovitae:rune_dislocation" ] \
    || fail "the dislocation rune did not place at the upgrade position"
hold neovitae:rune_dislocation
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:rune_dislocation")] | length >= 1' >/dev/null \
    || fail "the dislocation rune item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
bucket_on_altar "$AX3" "$ALTAR_Y" 0
fluid_span "dislocated transfer" "$BASE_TICK" "$DISLOCATED_IO"
[ "$FL_MOVED" -gt "$BASE_MOVED" ] || fail "dislocation did not move more than the base"
echo "  dislocation: $FL_STEPS steps of $DISLOCATED_IO mB (the widened channel)"

# A full output tank stops the outmove: the input now raises the main tank.
reset_tanks "$AX3" "$ALTAR_Y" 0 0
set_tank "$AX3" "$ALTAR_Y" 0 1 "$IO_CAP"
bucket_on_altar "$AX3" "$ALTAR_Y" 0
fluid_span "main room" "$BASE_TICK" "$DISLOCATED_IO"
expect "the output tank (full)" "$FL_O1" "$IO_CAP"
expect "the main tank's gain" "$((FL_L1 - FL_L0))" "$FL_MOVED"
echo "  a full output: the input raised the main tank by $FL_MOVED mB"

echo "== Q: a bucket on a bare block stays in the hand (the control) =="
reset_tanks "$AX3" "$ALTAR_Y" 0 0
hold neovitae:essentia_vitae_bucket
# A stone floor block within reach, away from the altar: interact clicks it
# directly (no crosshair aim, no reach problem).
ctl command "execute in minecraft:the_end run tp @s $((AX3 + 2)).5 $ALTAR_Y 6.5" >/dev/null
ctl wait 6 >/dev/null
ctl interact "$((AX3 + 2))" $((ALTAR_Y - 1)) 7 up >/dev/null || fail "ctl interact on the stone floor failed"
ctl wait 6 >/dev/null
info "$AX3" "$ALTAR_Y" 0
expect "the altar's input tank after the bare-block click" "$IN" 0
BARE_BUCKET=$(ctl inventory | jq '[.hotbar[], .main[] | select(.item == "neovitae:essentia_vitae_bucket")] | length')
[ "$BARE_BUCKET" -ge 1 ] \
    || fail "the bare block consumed the bucket: $(ctl inventory | jq -c '{hotbar,main}')"
echo "  the stone floor kept the bucket in the hand"
ctl command "gamemode creative" >/dev/null
ctl wait 4 >/dev/null

# ---------------------------------------------------------------------------
# The charging tank (R)
# ---------------------------------------------------------------------------

echo "== R: the charging rune stores LP while the altar is idle =="
# The Charging Rune (AraVitaeTile.calculateStats/tickFluidTransfer): every
# transfer period an idle altar moves min(main, 10 x runes x (1 + speed / 2))
# LP from the main tank into a charging tank of 1,000 x max(0.5 x capacity, 1)
# x runes mB; a craft spends that tank before the main one.
place_altar "$AX4" "$ALTAR_Y" 0
set_tank "$AX4" "$ALTAR_Y" 0 0 0
set_tank "$AX4" "$ALTAR_Y" 0 1 "$IO_CAP"
upgrade_ring "$AX4" "$ALTAR_Y" 0 4 neovitae:rune_charging
[ "$(block_name $((AX4 + 1)) $((ALTAR_Y - 1)) 0)" = "neovitae:rune_charging" ] \
    || fail "the charging rune did not place at the upgrade position"
hold neovitae:rune_charging
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:rune_charging")] | length >= 1' >/dev/null \
    || fail "the charging rune item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
say "neovitae tank $AX4 $ALTAR_Y 0 2 0"
say "neovitae lp $AX4 $ALTAR_Y 0 4000"
settle
info "$AX4" "$ALTAR_Y" 0
expect "the charging capacity" "$CHARGE_CAP" "$WANT_CHARGE"
expect "the charging tank" "$CHARGE" 0

# The charge over a span the readouts' own t= stamps give: whole WANT_RATE mB
# steps, and the main tank pays exactly what the charging tank gained.
charge_span() { # charge_span NAME
    info "$AX4" "$ALTAR_Y" 0
    local c0=$CHARGE l0=$LP t0=$T span steps want moved spent
    ctl wait 400 >/dev/null
    info "$AX4" "$ALTAR_Y" 0
    span=$((T - t0))
    moved=$((CHARGE - c0))
    spent=$((l0 - LP))
    [ "$span" -gt 380 ] || fail "charge span: the span is only $span ticks"
    [ $((moved % WANT_RATE)) -eq 0 ] \
        || fail "charge span: $moved mB is not whole $WANT_RATE mB steps"
    steps=$((moved / WANT_RATE))
    want=$((span / 20))
    echo "  charge: $c0 -> $CHARGE over $span ticks ($steps steps of $WANT_RATE; expected $want or $((want + 1))), main $l0 -> $LP" >&2
    [ "$steps" -ge "$want" ] && [ "$steps" -le $((want + 1)) ] \
        || fail "charge span: $steps steps in $span ticks, expected $want or $((want + 1)) at one per 20 ticks"
    expect "the main tank paid the charge" "$spent" "$moved"
}
charge_span "charge rise"

echo "== R: the charging tank stops at its capacity =="
say "neovitae lp $AX4 $ALTAR_Y 0 4000"
say "neovitae tank $AX4 $ALTAR_Y 0 2 $((WANT_CHARGE - 100))"
settle
info "$AX4" "$ALTAR_Y" 0
CAP_C0=$CHARGE CAP_L0=$LP
ctl wait 400 >/dev/null
info "$AX4" "$ALTAR_Y" 0
echo "  cap: charge $CAP_C0 -> $CHARGE (capacity $CHARGE_CAP), main $CAP_L0 -> $LP" >&2
expect "the charging tank at its cap" "$CHARGE" "$CHARGE_CAP"
expect "the main tank paid the room left" "$((CAP_L0 - LP))" "$((CHARGE_CAP - CAP_C0))"
CAP_L1=$LP
ctl wait 200 >/dev/null
info "$AX4" "$ALTAR_Y" 0
expect "the charging tank stays at its cap" "$CHARGE" "$CHARGE_CAP"
expect "the main tank stops paying" "$LP" "$CAP_L1"

echo "== R: a craft spends the charging tank before the main tank =="
# The main tank sits at the cap-filled charging tank's room: it is stable while
# nothing charges, then 2,000 charge + 1,000 main finishes the orb. The transfer
# resumes after the craft, so the assertion is the conserved charge + main
# (exactly 1,000 was not spent on the orb).
say "neovitae lp $AX4 $ALTAR_Y 0 1000"
say "neovitae tank $AX4 $ALTAR_Y 0 2 2000"
say "neovitae insert $AX4 $ALTAR_Y 0 minecraft:diamond"
settle
ctl wait 40 >/dev/null
info "$AX4" "$ALTAR_Y" 0
expect "the slot" "$SLOT" "neovitae:blood_orb_weak x1"
expect "the tank's LP after the craft (charge + main)" "$((CHARGE + LP))" 1000
echo "  the 2,000 charge paid the orb; $CHARGE charge + $LP main left"

echo "== R: the same 1,000 LP alone leaves the diamond working (the control) =="
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl look-at-block "$AX4" "$ALTAR_Y" 0 up >/dev/null
ctl interact "$AX4" "$ALTAR_Y" 0 up >/dev/null || fail "ctl interact on the charging altar failed"
ctl wait 8 >/dev/null
info "$AX4" "$ALTAR_Y" 0
expect "the taken orb" "$SLOT" empty
# Empty the main tank first, then the charging tank: with 0 LP no transfer can
# refill the charge in between, so the last line starts an exact 1,000.
say "neovitae lp $AX4 $ALTAR_Y 0 0"
say "neovitae tank $AX4 $ALTAR_Y 0 2 0"
say "neovitae lp $AX4 $ALTAR_Y 0 1000"
# Away from the leech box before the insert: a short altar would otherwise
# drain the player and credit LP the control does not expect.
ctl command "execute in minecraft:the_end run tp @s $((AX4 + 8)).5 $ALTAR_Y 0.5" >/dev/null
say "neovitae insert $AX4 $ALTAR_Y 0 minecraft:diamond"
ctl wait 40 >/dev/null
info "$AX4" "$ALTAR_Y" 0
expect "the control's slot" "$SLOT" "minecraft:diamond x1"
expect "the control's tank, progress and charge" "$((LP + PROGRESS + CHARGE))" 1000
ctl command "execute in minecraft:the_end run tp @s $((AX4 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 4 >/dev/null

# ---------------------------------------------------------------------------
# The comparator output (S)
# ---------------------------------------------------------------------------

echo "== S: a comparator beside the altar reads its main tank =="
# AraVitaeTile.analogSignal: Mth.lerpDiscrete(main / capacity, 0, 15), which
# vanilla defines as floor(ratio x 14) + (ratio > 0): 0 at empty, 8 at half,
# 15 only at full. A fresh altar, no runes, and place_altar sealed its output
# tank, so nothing drains the main tank between the reads.
place_altar "$AX5" "$ALTAR_Y" 0
say "neovitae lp $AX5 $ALTAR_Y 0 0"
settle
# The comparator reads the block its facing points at (diode_input_signal:
# target = pos + facing), so facing=west puts the altar on its input side; its
# output goes east into one dust and a lamp after it.
ctl command "execute in minecraft:the_end run setblock $((AX5 + 1)) $ALTAR_Y 0 minecraft:comparator[facing=west]" >/dev/null
ctl command "execute in minecraft:the_end run setblock $((AX5 + 2)) $ALTAR_Y 0 minecraft:redstone_wire" >/dev/null
ctl command "execute in minecraft:the_end run setblock $((AX5 + 3)) $ALTAR_Y 0 minecraft:redstone_lamp" >/dev/null
ctl wait 10 >/dev/null

state_at() { ctl block "$1" "$2" "$3" | jq -r '.state // .block // empty'; }
prop_of() { sed -nE "s/.*[,[]$2=([A-Za-z0-9_]+).*/\1/p" <<<"$1"; }

# The dust's `power` is the comparator's exact signal (0..15); the lamp's `lit`
# is what a player sees. Both are read from the same tick's block states.
read_signal() { # read_signal LABEL
    local dust lamp
    dust=$(state_at $((AX5 + 2)) "$ALTAR_Y" 0)
    lamp=$(state_at $((AX5 + 3)) "$ALTAR_Y" 0)
    SIGNAL=$(prop_of "$dust" power)
    LIT=$(prop_of "$lamp" lit)
    echo "  $1: dust $dust, lamp $lamp" >&2
}

info "$AX5" "$ALTAR_Y" 0
expect "the readout's LP at the comparator gate" "$LP" 0
read_signal "lp 0"
expect "the dust at lp 0" "$SIGNAL" 0
expect "the lamp at lp 0" "$LIT" false

say "neovitae lp $AX5 $ALTAR_Y 0 5000"
settle
ctl wait 20 >/dev/null
info "$AX5" "$ALTAR_Y" 0
expect "the readout's LP at half" "$LP" 5000
expect "the readout's capacity" "$CAP" "$CAPACITY_BARE"
read_signal "lp 5000"
expect "the dust at lp 5000" "$SIGNAL" 8
expect "the lamp at lp 5000" "$LIT" true

say "neovitae lp $AX5 $ALTAR_Y 0 10000"
settle
ctl wait 20 >/dev/null
read_signal "lp 10000"
expect "the dust at lp 10000" "$SIGNAL" 15
expect "the lamp at lp 10000" "$LIT" true

# ---------------------------------------------------------------------------
# The digital redstone pulse (T)
# ---------------------------------------------------------------------------

echo "== T: a completed craft pulses a redstone signal beside the altar =="
# AraVitaeBlock.isSignalSource is true and getSignal answers
# altar.isSignaling() ? 15 : 0; completeCrafting sets the pulse when the block
# below is in PULSE_ON_CRAFTING (redstone_lamp, note_block) and the next tick
# clears it. A dust beside the altar reads the pulse; the poll starts two ticks
# before the completion the readout's own progress predicts, and the trace is
# the assertion.
AX6=$((X0 + 44))
place_altar "$AX6" "$ALTAR_Y" 0
ctl command "execute in minecraft:the_end run setblock $AX6 $((ALTAR_Y - 1)) 0 minecraft:redstone_lamp" >/dev/null
ctl command "execute in minecraft:the_end run setblock $((AX6 + 1)) $ALTAR_Y 0 minecraft:redstone_wire" >/dev/null
ctl wait 6 >/dev/null
[ "$(block_name $AX6 $((ALTAR_Y - 1)) 0)" = "minecraft:redstone_lamp" ] \
    || fail "the block below the pulse altar is not a redstone lamp"

# The pulse is one tick, so it is asserted from a trace: poll the dust beside
# the altar around the craft's completion (the readout gives the progress; the
# weak-orb recipe draws 10 a tick) in bursts of reads with one tick between
# them, so every tick of the window is sampled whatever the read speed. Sets
# PULSE_HITS (reads of power 15), PULSE_CLEARED (a 0 read after them),
# PULSE_LAMP_LIT (the tag block below the altar ever read lit) and PULSE_TRACE.
pulse_poll() { # pulse_poll NAME X
    local name=$1 x=$2 remaining round i power lamp
    PULSE_HITS=0 PULSE_CLEARED=0 PULSE_LAMP_LIT=0 PULSE_TRACE=""
    info "$x" "$ALTAR_Y" 0
    expect "$name: the slot before the poll" "$SLOT" "minecraft:diamond x1"
    remaining=$(( (ORB_COST - PROGRESS + 9) / 10 ))
    [ "$remaining" -gt 20 ] || fail "$name: the craft is already at $PROGRESS"
    # info waits 12 ticks reading its reply after the readout's own t= stamp:
    # correct for that so the poll starts a few ticks before the completion.
    ctl wait $((remaining - 16)) >/dev/null
    for round in $(seq 1 40); do
        for i in $(seq 1 30); do
            power=$(state_at $((x + 1)) "$ALTAR_Y" 0 | sed -nE 's/.*[,[]power=([0-9]+).*/\1/p')
            power=${power:-0}
            PULSE_TRACE+=" $power"
            if [ "$power" = 15 ]; then
                PULSE_HITS=$((PULSE_HITS + 1))
            elif [ "$PULSE_HITS" -gt 0 ] && [ "$power" = 0 ]; then
                PULSE_CLEARED=1
            fi
        done
        # The block below the altar is the tag member: a lit lamp is the pulse
        # seen through the weak signal alone (a second indicator, easier to
        # catch than the dust, but not the assertion).
        lamp=$(state_at "$x" $((ALTAR_Y - 1)) 0)
        case "$lamp" in *lit=true*) PULSE_LAMP_LIT=1 ;; esac
        ctl wait 1 >/dev/null
    done
    echo "  $name: $PULSE_HITS read(s) of power 15, a 0 after them: $PULSE_CLEARED, the lamp below lit: $PULSE_LAMP_LIT" >&2
}

say "neovitae lp $AX6 $ALTAR_Y 0 4000"
ctl wait 8 >/dev/null
say "neovitae insert $AX6 $ALTAR_Y 0 minecraft:diamond"
ctl wait 4 >/dev/null
pulse_poll "altar on a redstone lamp" "$AX6"
[ "$PULSE_HITS" -gt 0 ] || fail "the dust never read the altar's pulse (trace:$(printf '%s' "$PULSE_TRACE" | cut -c1-300))"
[ "$PULSE_CLEARED" = 1 ] || fail "the pulse never cleared (trace:$(printf '%s' "$PULSE_TRACE" | cut -c1-300))"
info "$AX6" "$ALTAR_Y" 0
expect "the pulse altar's slot" "$SLOT" "neovitae:blood_orb_weak x1"
echo "  the craft completed and the dust carried one 15 pulse"

# The differential: the same craft, the same dust, only the block below the
# altar differs (stone instead of the tag's redstone lamp).
AX7=$((X0 + 52))
place_altar "$AX7" "$ALTAR_Y" 0
ctl command "execute in minecraft:the_end run setblock $((AX7 + 1)) $ALTAR_Y 0 minecraft:redstone_wire" >/dev/null
ctl wait 6 >/dev/null
say "neovitae lp $AX7 $ALTAR_Y 0 4000"
ctl wait 8 >/dev/null
say "neovitae insert $AX7 $ALTAR_Y 0 minecraft:diamond"
ctl wait 4 >/dev/null
pulse_poll "altar on stone (control)" "$AX7"
[ "$PULSE_HITS" = 0 ] || fail "the control altar pulsed on stone (trace:$(printf '%s' "$PULSE_TRACE" | cut -c1-300))"
info "$AX7" "$ALTAR_Y" 0
expect "the control altar's slot" "$SLOT" "neovitae:blood_orb_weak x1"
echo "  the same craft on stone never pulsed"

# ---------------------------------------------------------------------------
# The reinforced rune family (U)
# ---------------------------------------------------------------------------

echo "== U: the reinforced rune family =="
# Each rune_2_* twin is the jar's reinforced version of a carried rune: its
# data-map value is twice the base rune's (or, for the multipliers, its square).
# Four reinforced capacity runes: (1 + 4 x 0.4) x 10,000 = 26,000 LP; four
# reinforced augmented ones: 10,000 x 1.155625^4 = 17,834; four reinforced
# speed runes draw (int)(10 x (1 + 1.6)) = 26 LP a tick, so the 2,000 LP orb is
# done in 77 ticks - inside 100, where the base ring's 112 is not; four
# reinforced self-sacrifice runes credit (int)((1 + 0.8) x 200) = 360 LP.
AX8=$((X0 + 56))
place_altar "$AX8" "$ALTAR_Y" 6

upgrade_ring "$AX8" "$ALTAR_Y" 6 4 neovitae:rune_2_capacity
info "$AX8" "$ALTAR_Y" 6
expect "the reinforced capacity tank" "$CAP" 26000
echo "  four reinforced capacity runes: $LP/$CAP LP"

upgrade_ring "$AX8" "$ALTAR_Y" 6 4 neovitae:rune_2_capacity_augmented
info "$AX8" "$ALTAR_Y" 6
expect "the reinforced augmented capacity tank" "$CAP" 17834

upgrade_ring "$AX8" "$ALTAR_Y" 6 4 neovitae:rune_2_speed
say "neovitae lp $AX8 $ALTAR_Y 6 4000"
ctl wait 8 >/dev/null
say "neovitae insert $AX8 $ALTAR_Y 6 minecraft:diamond"
ctl wait 8 >/dev/null
ctl wait 100 >/dev/null
info "$AX8" "$ALTAR_Y" 6
expect "the reinforced speed ring's slot" "$SLOT" "neovitae:blood_orb_weak x1"
expect "the reinforced speed ring's tank" "$LP" 2000
echo "  four reinforced speed runes: the 2,000 LP orb is done inside 100 ticks (the base ring needs 112)"

upgrade_ring "$AX8" "$ALTAR_Y" 6 4 neovitae:rune_2_sacrifice_self
# The orb click is an item use: an occupied altar would consume it as an insert
# (phase L empties its slot for the same reason). Take the crafted orb back out.
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl look-at-block "$AX8" "$ALTAR_Y" 6 up >/dev/null
ctl interact "$AX8" "$ALTAR_Y" 6 up >/dev/null || fail "ctl interact on the reinforced altar failed"
ctl wait 6 >/dev/null
info "$AX8" "$ALTAR_Y" 6
expect "the reinforced altar's slot before the orb click" "$SLOT" empty
ctl command "gamemode survival" >/dev/null
ctl command "effect give @s minecraft:instant_health 1 10" >/dev/null
ctl wait 20 >/dev/null
say "neovitae lp $AX8 $ALTAR_Y 6 0"
ctl wait 8 >/dev/null
hold neovitae:blood_orb_weak
ctl look 0 -90 >/dev/null
ctl wait 2 >/dev/null
ctl use-item >/dev/null
ctl wait 8 >/dev/null
info "$AX8" "$ALTAR_Y" 6
expect "the tank with four reinforced self-sacrifice runes" "$LP" 360
ctl command "gamemode creative" >/dev/null
ctl wait 4 >/dev/null

# Every twin registers as a block and an item, including the four whose stat is
# unit-tested rather than asserted above (their base rune's effect is proven in
# phases P and R).
for twin in rune_2_capacity rune_2_capacity_augmented rune_2_speed rune_2_sacrifice_self \
            rune_2_efficiency rune_2_acceleration rune_2_dislocation rune_2_charging; do
    ctl command "execute in minecraft:the_end run setblock $((AX8 + 1)) $RUNE_Y 6 neovitae:$twin" >/dev/null
    ctl wait 4 >/dev/null
    twin_name=$(block_name $((AX8 + 1)) $RUNE_Y 6)
    [ "$twin_name" = "neovitae:$twin" ] || fail "the $twin block did not place (got '$twin_name')"
    hold "neovitae:$twin"
    ctl inventory | jq -e --arg id "neovitae:$twin" '[.hotbar[], .main[] | select(.item == $id)] | length >= 1' >/dev/null \
        || fail "the $twin item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
done
echo "  all eight reinforced twins register as blocks and items"

# ---------------------------------------------------------------------------
# The mage tier (V)
# ---------------------------------------------------------------------------

echo "== V: the mage altar tier =="
# mage.json: the altar, twenty-four runes at y-1 and y-2 (every one an upgrade
# position) and four blood_stained_glass capstones at y+1. The outer ring alone
# is still the apprentice layout; a missing capstone is no mage. The first
# minTier-2 recipe (air_tool: a ghast tear, 1,000 LP at 5 a tick) is the
# operation: it matches only at tier 2, so the same tear is inert on the
# apprentice altar.
AX9=$((X0 + 64))
place_altar "$AX9" "$ALTAR_Y" 6
mage_runes "$AX9" "$ALTAR_Y" 6 neovitae:rune_blank
ctl wait 120 >/dev/null
info "$AX9" "$ALTAR_Y" 6
expect "the tier of the full outer ring without capstones" "$TIER" 1
echo "  24 runes, no capstones: tier $TIER"

say "neovitae lp $AX9 $ALTAR_Y 6 1000"
ctl wait 8 >/dev/null
say "neovitae insert $AX9 $ALTAR_Y 6 minecraft:ghast_tear"
ctl wait 8 >/dev/null
ctl wait 60 >/dev/null
info "$AX9" "$ALTAR_Y" 6
expect "the tank under the tier-2 recipe at apprentice" "$LP" 1000
expect "the progress under the tier-2 recipe at apprentice" "$PROGRESS" 0
echo "  apprentice: the ghast tear drew nothing"
# Take the tear back out (an occupied slot would eat the next insert).
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl look-at-block "$AX9" "$ALTAR_Y" 6 up >/dev/null
ctl interact "$AX9" "$ALTAR_Y" 6 up >/dev/null || fail "ctl interact on the mage altar failed"
ctl wait 6 >/dev/null
info "$AX9" "$ALTAR_Y" 6
expect "the mage altar's slot before the capstones" "$SLOT" empty

mage_caps "$AX9" "$ALTAR_Y" 6 neovitae:blood_stained_glass
ctl wait 120 >/dev/null
info "$AX9" "$ALTAR_Y" 6
expect "the mage tier" "$TIER" 2
echo "  with the four capstones: tier $TIER"

# The operation at mage: the same tear now draws its 1,000 LP at 5 a tick and
# the craft completes. Its output item is not carried, so the slot keeps the
# tear: the crafting tree above the altar is a gap.
say "neovitae lp $AX9 $ALTAR_Y 6 1000"
ctl wait 8 >/dev/null
say "neovitae insert $AX9 $ALTAR_Y 6 minecraft:ghast_tear"
ctl wait 8 >/dev/null
ctl wait 240 >/dev/null
info "$AX9" "$ALTAR_Y" 6
expect "the tank after the tier-2 craft" "$LP" 0
echo "  mage: the tear drew its 1,000 LP and the craft completed"

# Every one of the twenty-four upgrade positions counts: 24 capacity runes.
mage_runes "$AX9" "$ALTAR_Y" 6 neovitae:rune_capacity
ctl wait 120 >/dev/null
info "$AX9" "$ALTAR_Y" 6
expect "the mage capacity" "$CAP" 57999
echo "  24 capacity runes: $CAP LP (10,000 x (1 + 24 x 0.2), the f32 sum truncating)"

# The pillar positions are optional and the jar's tag is empty: a block there
# is accepted and the tier stays 2.
mage_pillars "$AX9" "$ALTAR_Y" 6 minecraft:stone_bricks
ctl wait 120 >/dev/null
info "$AX9" "$ALTAR_Y" 6
expect "the tier with pillar blocks" "$TIER" 2
echo "  the optional pillar positions took stone bricks"

# ---------------------------------------------------------------------------
# The master tier (W)
# ---------------------------------------------------------------------------

echo "== W: the master altar tier =="
# master.json: the mage's runes and t3 capstones, plus a y-3 ring of
# twenty-eight runes and four bloodstone_brick capstones at y+2. The descent
# is the layout check: the full ring is tier 3, one missing t4 capstone is the
# mage's 2, and one missing t3 capstone as well is the apprentice's 1.
AX10=$((X0 + 68))
place_altar "$AX10" "$ALTAR_Y" -6
master_runes "$AX10" "$ALTAR_Y" -6 neovitae:rune_blank
mage_caps "$AX10" "$ALTAR_Y" -6 neovitae:blood_stained_glass
master_caps "$AX10" "$ALTAR_Y" -6 neovitae:bloodstone_brick
ctl wait 120 >/dev/null
info "$AX10" "$ALTAR_Y" -6
expect "the master tier" "$TIER" 3
echo "  the full ring: tier $TIER"

# Fifty-two capacity runes: every upgrade position of the master layout counts.
master_runes "$AX10" "$ALTAR_Y" -6 neovitae:rune_capacity
ctl wait 120 >/dev/null
info "$AX10" "$ALTAR_Y" -6
expect "the master capacity" "$CAP" 113999
echo "  52 capacity runes: $CAP LP (10,000 x (1 + 52 x 0.2), the f32 sum truncating)"

# 3/3 layout check: drop one t4 capstone -> mage (2), drop one t3 capstone too -> apprentice (1).
ctl command "execute in minecraft:the_end run setblock $((AX10 + 6)) $((ALTAR_Y + 2)) 0 minecraft:air" >/dev/null
ctl wait 120 >/dev/null
info "$AX10" "$ALTAR_Y" -6
expect "the tier without one t4 capstone" "$TIER" 2
echo "  one t4 capstone missing: tier $TIER"
ctl command "execute in minecraft:the_end run setblock $((AX10 + 4)) $((ALTAR_Y + 1)) -6 minecraft:air" >/dev/null
ctl wait 120 >/dev/null
info "$AX10" "$ALTAR_Y" -6
expect "the tier without one t4 and one t3 capstone" "$TIER" 1
echo "  one t4 and one t3 capstone missing: tier $TIER"

# ---------------------------------------------------------------------------
# The archmage tier (X)
# ---------------------------------------------------------------------------

echo "== X: the archmage altar tier =="
# archmage.json: the master's runes, t3 and t4 capstones, plus a y-4 ring of
# forty-eight runes and four hellforged_block t5 capstones on the y-4 axes.
# The arena is widened first: the archmage ring reaches nine blocks out.
AX11=$((X0 + 84))
ctl command "execute in minecraft:the_end run tp @s $((AX11 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((X0 + 77)) 100 -14 $((X0 + 96)) 100 14 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((X0 + 77)) 101 -14 $((X0 + 96)) 108 14 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX11" "$ALTAR_Y" 0
archmage_runes "$AX11" "$ALTAR_Y" 0 neovitae:rune_blank
mage_caps "$AX11" "$ALTAR_Y" 0 neovitae:blood_stained_glass
master_caps "$AX11" "$ALTAR_Y" 0 neovitae:bloodstone_brick
archmage_caps "$AX11" "$ALTAR_Y" 0 neovitae:hellforged_block
ctl wait 120 >/dev/null
info "$AX11" "$ALTAR_Y" 0
expect "the archmage tier" "$TIER" 4
echo "  the full ring: tier $TIER"

# A hundred capacity runes: every upgrade position of the archmage layout counts.
archmage_runes "$AX11" "$ALTAR_Y" 0 neovitae:rune_capacity
ctl wait 120 >/dev/null
info "$AX11" "$ALTAR_Y" 0
expect "the archmage capacity" "$CAP" 210000
echo "  100 capacity runes: $CAP LP (10,000 x (1 + 100 x 0.2), the f32 sum truncating)"

# 4/4 layout check: drop one t5 capstone -> master (3), drop one t4 capstone too -> mage (2).
ctl command "execute in minecraft:the_end run setblock $((AX11 + 9)) $((ALTAR_Y - 4)) 0 minecraft:air" >/dev/null
ctl wait 120 >/dev/null
info "$AX11" "$ALTAR_Y" 0
expect "the tier without one t5 capstone" "$TIER" 3
echo "  one t5 capstone missing: tier $TIER"
ctl command "execute in minecraft:the_end run setblock $((AX11 + 6)) $((ALTAR_Y + 2)) 6 minecraft:air" >/dev/null
ctl wait 120 >/dev/null
info "$AX11" "$ALTAR_Y" 0
expect "the tier without one t5 and one t4 capstone" "$TIER" 2
echo "  one t5 and one t4 capstone missing: tier $TIER"

# ---------------------------------------------------------------------------
# The transcendent tier (Y)
# ---------------------------------------------------------------------------

echo "== Y: the transcendent altar tier =="
# transcendent.json: the archmage's runes, t3/t4/t5 capstones, plus a y-5 ring
# of seventy-two runes, twenty-eight more optional pillar positions and four
# crystal-cluster t6 capstones at y+3 on the radius-twelve axes. The arena is
# widened first: the transcendent ring reaches twelve blocks out.
AX12=$((X0 + 100))
ctl command "execute in minecraft:the_end run tp @s $((AX12 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX12 - 14)) 100 -14 $((AX12 + 14)) 100 14 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX12 - 14)) 101 -14 $((AX12 + 14)) 108 14 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX12" "$ALTAR_Y" 0
transcendent_runes "$AX12" "$ALTAR_Y" 0 neovitae:rune_blank
mage_caps "$AX12" "$ALTAR_Y" 0 neovitae:blood_stained_glass
master_caps "$AX12" "$ALTAR_Y" 0 neovitae:bloodstone_brick
archmage_caps "$AX12" "$ALTAR_Y" 0 neovitae:hellforged_block
transcendent_caps "$AX12" "$ALTAR_Y" 0 neovitae:crystal_cluster
ctl wait 120 >/dev/null
info "$AX12" "$ALTAR_Y" 0
expect "the transcendent tier" "$TIER" 5
echo "  the full ring: tier $TIER"

# A hundred and seventy-two capacity runes: every upgrade position counts.
transcendent_runes "$AX12" "$ALTAR_Y" 0 neovitae:rune_capacity
ctl wait 120 >/dev/null
info "$AX12" "$ALTAR_Y" 0
expect "the transcendent capacity" "$CAP" 354000
echo "  172 capacity runes: $CAP LP (10,000 x (1 + 172 x 0.2), the f32 sum truncating)"

# Y2: the transcendent orb. recipe/ara_vitae/transcendent_blood_orb.json is a
# crystal cluster in, a transcendent orb out, 200,000 LP at 100 a tick, tier 5.
# The ring holds 354,000 LP, so the 200,000 fits; the craft is 2,000 ticks.
# The output tank is re-sealed at the ring's own I/O capacity: place_altar
# sealed it at the bare 1,000, and the 172-rune ring's I/O tank is 35,400, so
# without this the every-period transfer would move LP out of the main tank.
seal_output "$AX12" "$ALTAR_Y" 0
say "neovitae lp $AX12 $ALTAR_Y 0 200000"
settle
info "$AX12" "$ALTAR_Y" 0
expect "the tank before the orb craft" "$LP" 200000
say "neovitae insert $AX12 $ALTAR_Y 0 neovitae:crystal_cluster"
settle
ctl wait 2000 >/dev/null
info "$AX12" "$ALTAR_Y" 0
expect "the orb" "$SLOT" "neovitae:blood_orb_transcendent x1"
expect "the tank after the orb" "$LP" 0
echo "  the crystal cluster became a transcendent orb, 200,000 LP spent in 2,000 ticks"

# 5/5 layout check: drop one t6 capstone -> archmage (4), drop one t5 capstone too -> master (3).
ctl command "execute in minecraft:the_end run setblock $((AX12 + 12)) $((ALTAR_Y + 3)) 0 minecraft:air" >/dev/null
ctl wait 120 >/dev/null
info "$AX12" "$ALTAR_Y" 0
expect "the tier without one t6 capstone" "$TIER" 4
echo "  one t6 capstone missing: tier $TIER"

# Y3: the differential. The same cluster insert on the tier-4 ring must leave
# the cluster working: the minTier-5 recipe does not match, so the altar draws
# nothing and makes no progress (a matched recipe would draw 100 a tick).
seal_output "$AX12" "$ALTAR_Y" 0
say "neovitae lp $AX12 $ALTAR_Y 0 200000"
settle
say "neovitae insert $AX12 $ALTAR_Y 0 neovitae:crystal_cluster"
settle
ctl wait 40 >/dev/null
info "$AX12" "$ALTAR_Y" 0
expect "the tier-4 slot" "$SLOT" "neovitae:crystal_cluster x1"
expect "the tier-4 progress" "$PROGRESS" 0
echo "  at tier 4 the same cluster stays a cluster: progress $PROGRESS"

ctl command "execute in minecraft:the_end run setblock $((AX12 + 9)) $((ALTAR_Y - 4)) 0 minecraft:air" >/dev/null
ctl wait 120 >/dev/null
info "$AX12" "$ALTAR_Y" 0
expect "the tier without one t6 and one t5 capstone" "$TIER" 3
echo "  one t6 and one t5 capstone missing: tier $TIER"

# ---------------------------------------------------------------------------
# The bucket_life altar recipe (Z)
# ---------------------------------------------------------------------------

echo "== Z: the altar fills an empty bucket at 1,000 LP =="
# recipe/ara_vitae/bucket_life.json: minecraft:bucket in,
# neovitae:essentia_vitae_bucket out, 1,000 LP, craftSpeed 5, drainSpeed 0,
# minTier 0. The altar can fill the bucket where only the fluid hand path could
# (P/Q), and the crafted bucket gives its 1,000 mB back through the input tank.
AX13=$((X0 + 110))
place_altar "$AX13" "$ALTAR_Y" 6
reset_tanks "$AX13" "$ALTAR_Y" 0 0
seal_output "$AX13" "$ALTAR_Y" 6
say "neovitae lp $AX13 $ALTAR_Y 6 1000"
settle
info "$AX13" "$ALTAR_Y" 6
expect "the tank before the craft" "$LP" 1000
say "neovitae insert $AX13 $ALTAR_Y 6 minecraft:bucket"
settle
ctl wait "$CRAFT_TICKS" >/dev/null
info "$AX13" "$ALTAR_Y" 6
expect "the slot" "$SLOT" "neovitae:essentia_vitae_bucket x1"
expect "the tank" "$LP" 0
echo "  the empty bucket became a full one, 1,000 LP spent in 200 ticks"

# The round trip: the crafted bucket used on the altar fills the input tank.
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl look-at-block "$AX13" "$ALTAR_Y" 6 up >/dev/null
ctl interact "$AX13" "$ALTAR_Y" 6 up >/dev/null || fail "ctl interact (take the crafted bucket) failed"
ctl wait 6 >/dev/null
info "$AX13" "$ALTAR_Y" 6
expect "the slot after the take" "$SLOT" empty
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:essentia_vitae_bucket")] | length >= 1' >/dev/null \
    || fail "the crafted bucket is not in the player's inventory: $(ctl inventory | jq -c '{hotbar,main}')"
ctl interact "$AX13" "$ALTAR_Y" 6 up >/dev/null || fail "ctl interact (use the crafted bucket) failed"
ctl wait 6 >/dev/null
info "$AX13" "$ALTAR_Y" 6
# The output tank is sealed, so the bucket's 1,000 mB is exactly what the
# altar holds (a transfer may already have moved some into the main tank).
expect "the bucket's fluid in the altar (in + main)" "$((IN + LP))" "$BUCKET_MB"
echo "  the crafted bucket gave its 1,000 mB back: in $IN, lp $LP"
ctl wait 100 >/dev/null
info "$AX13" "$ALTAR_Y" 6
expect "the fluid still in the altar" "$((IN + LP))" "$BUCKET_MB"
[ "$LP" -ge 80 ] || fail "the input tank did not feed the main tank (lp $LP after 100 ticks)"
echo "  the altar moved it into the main tank: in $IN, lp $LP"

# ---------------------------------------------------------------------------
# The archmage orb recipe (AA)
# ---------------------------------------------------------------------------

echo "== AA: the archmage orb recipe =="
# recipe/ara_vitae/archmage_blood_orb.json: one hellforged block in, one
# archmage orb out, 80,000 LP at 50 a tick, drain 100, tier 4. The archmage
# altar at AX11 is restored to tier 4 and holds 210,000 LP with its hundred
# capacity runes: the 80,000 fits and the craft is 1,600 ticks. Four capstones
# are missing by now: phase X's own descent removed one t5 and one t4, and
# phase Y's arena clearing (the air fill over the widened floor) removed the
# other t4 on the -6 side and the t3 on the +4 side.
ctl command "execute in minecraft:the_end run setblock $((AX11 + 9)) $((ALTAR_Y - 4)) 0 neovitae:hellforged_block" >/dev/null
ctl command "execute in minecraft:the_end run setblock $((AX11 + 6)) $((ALTAR_Y + 2)) 6 neovitae:bloodstone_brick" >/dev/null
ctl command "execute in minecraft:the_end run setblock $((AX11 + 6)) $((ALTAR_Y + 2)) -6 neovitae:bloodstone_brick" >/dev/null
ctl command "execute in minecraft:the_end run setblock $((AX11 + 4)) $((ALTAR_Y + 1)) 0 neovitae:blood_stained_glass" >/dev/null
ctl wait 120 >/dev/null
info "$AX11" "$ALTAR_Y" 0
expect "the restored archmage tier" "$TIER" 4
expect "the restored archmage capacity" "$CAP" 210000
seal_output "$AX11" "$ALTAR_Y" 0
say "neovitae lp $AX11 $ALTAR_Y 0 80000"
settle
info "$AX11" "$ALTAR_Y" 0
expect "the tank before the archmage orb craft" "$LP" 80000
say "neovitae insert $AX11 $ALTAR_Y 0 neovitae:hellforged_block"
settle
ctl wait "$ARCHMAGE_CRAFT_TICKS" >/dev/null
info "$AX11" "$ALTAR_Y" 0
expect "the archmage orb" "$SLOT" "neovitae:blood_orb_archmage x1"
expect "the tank after the archmage orb" "$LP" 0
echo "  the hellforged block became an archmage orb, 80,000 LP spent in 1,600 ticks"

# The differential: one t5 capstone out -> the master (tier-3) ring. The same
# block insert must stay a block: the minTier-4 recipe does not match, so the
# altar draws nothing and makes no progress (a matched recipe would draw 50 a
# tick into the slot's replacement).
ctl command "execute in minecraft:the_end run setblock $((AX11 + 9)) $((ALTAR_Y - 4)) 0 minecraft:air" >/dev/null
ctl wait 120 >/dev/null
info "$AX11" "$ALTAR_Y" 0
expect "the tier-3 ring" "$TIER" 3
say "neovitae lp $AX11 $ALTAR_Y 0 80000"
settle
say "neovitae insert $AX11 $ALTAR_Y 0 neovitae:hellforged_block"
settle
ctl wait 100 >/dev/null
info "$AX11" "$ALTAR_Y" 0
expect "the tier-3 slot" "$SLOT" "neovitae:hellforged_block x1"
expect "the tier-3 progress" "$PROGRESS" 0
echo "  at tier 3 the same block stays a block: progress $PROGRESS"

if [ "$SELFTEST" = 1 ]; then
    # The hosted workflow accepts a non-zero inverted leg only when the log
    # carries this exact marker: a leg that fails elsewhere is retried, never
    # accepted.
    echo "(selftest, must fail) asserting the tier-3 altar crafted the orb"
    expect "the inverted tier-3 craft" "$SLOT" "neovitae:blood_orb_archmage x1"
fi

echo "PASS: an altar placed from its item is tier 0 with 10,000 LP, eight runes make it an apprentice altar whose four upgrade runes give 18,000 LP, a diamond goes into its slot, a creative orb fills its room, a survival orb pays exactly 200 LP for 2 health, the altar crafts the weak orb at 2,000 LP in 200 ticks, an empty hand takes the orb back, an orb out of range pays nothing, LP overflowed into the reserve moves back into the main tank, four speed runes finish the orb inside 130 ticks where the capacity ring is still working, the self-sacrifice runes raise the same orb click from 200 to 280 LP, a dry altar bleeds 2 progress a tick, one efficiency rune halves that drain to 1, a short tier-0 altar leeches only the nearby orbless player for whole 200-LP credits, a bucket fills the altar's input tank which the altar moves through its main tank into the output tank on its own tick period, acceleration runes shorten that period and dislocation runes widen each step, a bucket on a bare block stays in the hand, the charging rune stores LP into the altar's charging tank while it is idle, up to its cap, which a craft spends before the main tank, a comparator beside the altar reads the main tank into one dust's power and a lamp (0 at empty, 8 at half, 15 only at full), a completed craft pulses one dust beside an altar standing on a redstone lamp to power 15 for a tick and 0 after it while the same craft on stone never pulses, and the reinforced rune family registers all eight twins: four reinforced capacity runes make a 26,000 LP tank, four reinforced augmented ones 17,834, four reinforced speed runes finish the 2,000 LP orb inside 100 ticks (the base ring needs 112), and four reinforced self-sacrifice runes credit 360 LP for the same 2-health click, and the mage tier forms from twenty-four runes and four blood-stained-glass capstones (57,999 LP with 24 capacity runes) while the apprentice ring leaves its tier-2 recipe inert, and the master tier forms from fifty-two runes, the t3 capstones and four bloodstone-brick t4 capstones (113,999 LP with 52 capacity runes) with the layout descending 3/3 (one t4 capstone missing reads the mage's 2, one t3 as well the apprentice's 1), and the archmage tier forms from a hundred runes, the t3/t4 capstones and four hellforged-block t5 capstones (210,000 LP with 100 capacity runes) with its layout descending 4/4 (one t5 capstone missing reads the master's 3, one t4 as well the mage's 2), and the transcendent tier forms from a hundred and seventy-two runes, the t3/t4/t5 capstones, thirty-six optional pillar positions and four crystal-cluster t6 capstones (354,000 LP with 172 capacity runes) with its layout descending 5/5 (one t6 capstone missing reads the archmage's 4, one t5 as well the master's 3), and the transcendent orb recipe turns a crystal cluster into a transcendent orb at exactly 200,000 LP (2,000 ticks at 100 a tick, the tank at 0) on the tier-5 altar, where the tier-4 altar leaves the cluster working with no progress, and the bucket_life altar recipe turns an empty bucket into an Essentia Vitae bucket at exactly 1,000 LP (the tank at 0), whose use on the altar returns the 1,000 mB to the input tank, and the archmage orb recipe turns a hellforged block into an archmage orb at exactly 80,000 LP (1,600 ticks at 50 a tick, the tank at 0) on the tier-4 altar, where the master ring leaves the block working with no progress"
