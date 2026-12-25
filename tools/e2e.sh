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
#     block working (progress 0: the minTier-4 recipe does not match);
#  AB the apprentice orb recipe: a redstone block in the apprentice ring
#     holding 5,000 LP becomes an apprentice orb (1,000 ticks at 5 LP a tick)
#     with the tank at 0, and the same insert on the weak altar leaves the
#     block working (progress 0: the minTier-1 recipe does not match);
#  AC the magician orb recipe: a gold block (the c:storage_blocks/gold tag) in
#     the mage ring holding 25,000 LP becomes a magician orb (1,250 ticks at
#     20 LP a tick) with the tank at 0, and the same insert on the apprentice
#     ring leaves the block working (progress 0: the minTier-2 recipe does not
#     match);
#  AD the master orb recipe: a weak blood shard in the restored master ring
#     holding 40,000 LP becomes a master orb (1,334 ticks at 30 LP a tick) with
#     the tank at 0, and the same insert on the mage ring leaves the shard
#     working (progress 0: the minTier-3 recipe does not match);
#  AE the blood pearl recipe: an ender pearl in the apprentice ring holding
#     exactly 500 LP becomes a blood pearl (100 ticks at 5 LP a tick) with the
#     tank at 0, and the same insert with the same 500 LP on the weak altar
#     leaves the pearl working (progress 0: the minTier-1 recipe does not
#     match);
#  AF the alchemy flask recipe: a glass bottle in the apprentice ring holding
#     exactly 4,000 LP becomes an alchemy flask (800 ticks at 5 LP a tick) with
#     the tank at 0, and the same insert with the same 4,000 LP on the weak
#     altar leaves the bottle working (progress 0: the minTier-1 recipe does
#     not match);
#  AG the spikes recipe: an iron bars in the apprentice ring holding exactly
#     500 LP becomes spikes (100 ticks at 5 LP a tick) with the tank at 0,
#     and the same insert with the same 500 LP on the weak altar leaves the
#     bars working (progress 0: the minTier-1 recipe does not match); the
#     carried spikes block and item register (placed and read back, held and
#     read back).
#  AH the spikes block's own behaviour: a cow summoned inside it loses exactly
#     2 health on its first contact (10 -> 8) while the same cow on a stone
#     block keeps 10 (the differential); a dropped item on the spikes survives
#     and the same count reads 0 once the item is destroyed; and removing the block
#     behind the spikes retracts it while a backed one survives the update.
#  AI the spike trap: the trap block and item register; a powered trap reads
#     active=true and extends neovitae:spikes in front of it, and unpowered it
#     reads active=false and retracts them; a chicken dying on its spikes
#     credits the altar within 16 blocks 9 EV a hit ((int)(15 x 2.0 x 0.325),
#     two hits for its 4 health) while the same chicken's death credits
#     nothing with the trap inactive or absent (the in-run differential).
#  AJ the sacrifice runes raise that credit: four sacrifice runes on the ring
#     (sacrifice_mod 0.1 each) make addSacrificeEV(ev, true) credit
#     (int)(1.4 x 9) = 12 a hit, so the same chicken kill reads 24 LP where
#     the bare ring reads 18 (the in-run differential); the spike_trap item is
#     held and its loot table gives one.
#  AK the Orb Rune family and the orb's own tank: one orb rune reads
#     orb_capacity_mod 0.20, one reinforced 0.40 and four plain 0.80, with the
#     altar's LP tank unchanged (10,000); a full altar turns the creative orb
#     click into a fill of the orb's own 4,000 mB tank (blood_orb_stats.json's
#     fluidCapacity), /neovitae orb 0 empties it again, one survival click pays
#     200 mB into it, and a stick is refused by the readout.
#  AL the altar-slot orb filling: a bound orb in the altar's slot drains into
#     the main tank (fillRate * 10 = 20 mB a tick for the Novicius orb), where
#     an unbound orb in the same slot is left alone (the binding gate), and
#     the altar keeps crafting after the orb leaves (upstream's cached canFill
#     is never cleared on that path).
#  AM the Blood Lantern's carried output: a soul lantern in a tier-0 altar
#     holding exactly 1,500 LP becomes neovitae:blood_lantern (300 ticks at 5 a
#     tick) with the tank at 0, while the same insert on a dry altar keeps the
#     soul lantern and bleeds the progress it built at 2 a tick (the in-run
#     differential); the carried block places and reads back and the item
#     registers in the inventory.
#  AN the Blood Lantern's spawn warding: the same cow summon spawns with no
#     lantern, is refused 2 blocks from a placed one (the index's place
#     update), is still refused at exactly 16 Manhattan blocks, spawns 32 away,
#     a zombie inside still spawns, and after the lantern is broken (a
#     setblock the index never hears) the cow spawns again - the block is
#     re-read, not trusted from the index.
#  AO the Demon Lantern, the warding's second lantern: the same cow summon is
#     refused 2 blocks from an unpowered placed Demon Lantern, spawns once a
#     redstone block stands beside it (hasNeighborSignal), and is refused
#     again beside a Blood Lantern with that same redstone block (the Blood
#     Lantern has no power branch) - the in-run differentials.
#  AP the Sands of Vitae recipe: one soul sand in a fresh tier-0 altar holding
#     exactly 250 LP becomes neovitae:sands_of_vitae x1 with the tank at 0 after
#     50 ticks (5 a tick), while the same insert on a dry altar keeps the soul
#     sand and bleeds its progress at 1 a tick (drain 1) - the in-run differential.
#  AQ the Blood, Sweat and Tears disc: one cat music disc in the full
#     transcendent altar holding exactly 2,000 LP becomes
#     neovitae:blood_sweat_and_tears x1 with the tank at 0 after 400 ticks
#     (5 a tick), while the same insert on a tier-0 altar matches no recipe and
#     keeps the disc and the tank (the minTier differential); the crafted disc
#     then plays in a jukebox (has_record true and the comparator beside it
#     reads the carried song's comparator output 1).
#  AR the water_tool altar recipe: one lapis block (a c:storage_blocks/lapis
#     tag member) in a mage altar holding exactly 1,000 LP becomes the carried
#     neovitae:water_scribe_tool x1 with the tank at 0 after 200 ticks (5 a
#     tick), while the same insert on the apprentice ring leaves the lapis
#     block working with no progress (minTier 2) - the in-run differential;
#     the carried scribe tool registers in the inventory.
#  AS the earth_tool altar recipe: one obsidian (a c:obsidians tag member) in a
#     mage altar holding exactly 1,000 LP becomes the carried
#     neovitae:earth_scribe_tool x1 with the tank at 0 after 200 ticks (5 a
#     tick), while the same insert on the apprentice ring leaves the obsidian
#     working with no progress (minTier 2) - the in-run differential; the
#     carried scribe tool registers in the inventory.
#  AT the fire_tool altar recipe: one magma cream in a mage altar holding
#     exactly 1,000 LP becomes the carried neovitae:fire_scribe_tool x1 with
#     the tank at 0 after 200 ticks (5 a tick), while the same insert on the
#     apprentice ring leaves the magma cream working with no progress
#     (minTier 2) - the in-run differential; the carried scribe tool
#     registers in the inventory.
#  AU the air_tool altar recipe: one ghast tear in a mage altar holding
#     exactly 1,000 LP becomes the carried neovitae:air_scribe_tool x1 with
#     the tank at 0 after 200 ticks (5 a tick), while the same insert on the
#     apprentice ring leaves the ghast tear working with no progress
#     (minTier 2) - the in-run differential; the carried scribe tool
#     registers in the inventory.
#  AV the tenebrae_tool altar recipe: one coal block (the built-in
#     c:storage_blocks/coal tag) in a master altar holding exactly 2,000 LP
#     becomes the carried neovitae:tenebrae_scribe_tool x1 with the tank at 0
#     after 100 ticks (20 a tick), while the same insert on the mage ring
#     leaves the coal block working with no progress (minTier 3) - the in-run
#     differential; the carried scribe tool registers in the inventory.
#  AW the teleposer_focus altar recipe: one ender eye in a mage altar holding
#     exactly 2,000 LP becomes the carried neovitae:teleposer_focus x1 with the
#     tank at 0 after 200 ticks (10 a tick), while the same insert on the
#     apprentice ring leaves the ender eye working with no progress (minTier 2)
#     - the in-run differential; the carried focus item registers in the
#     inventory.
#  AX the enhanced_teleposer_focus altar recipe: one teleposer focus in a
#     master altar holding exactly 10,000 LP becomes the carried
#     neovitae:enhanced_teleposer_focus x1 with the tank at 0 after 500 ticks
#     (20 a tick), while the same insert on the mage altar leaves the plain
#     focus in the slot with progress 0 and 10,000 LP (minTier 3) - the in-run
#     differential; the carried enhanced focus item registers in the inventory.
#
# CONTROL_GAME=<an unmodified horizon-client> launches that instead and asserts
# the altar item and block are unknown there, so the phases above prove the mod.
#
# SELFTEST=1 flips AX's crafted slot (it must have been
# neovitae:enhanced_teleposer_focus x1; asserting the plain focus instead), so
# the inverted run must FAIL, proving the scenario can fail.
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
PIN_BIN=$CLONE/ports/_shared/bin/horizon-ee172b7
CTL=${CTL:-$PIN_BIN/horizon-ctl}
GAME=${GAME:-}
CONTROL_GAME=${CONTROL_GAME:-}
RES=${RES:-${HORIZON_RES:-/home/adlf/Desktop/horizon/.local/horizon-client/26.4.1}}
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
# The apprentice orb: 5,000 LP at 5 a tick is exactly 1,000 ticks (plus a
# readout margin).
APPRENTICE_CRAFT_TICKS=1020
# The magician orb: 25,000 LP at 20 a tick is exactly 1,250 ticks (plus a
# readout margin).
MAGICIAN_CRAFT_TICKS=1300
# The master orb: 40,000 LP at 30 a tick is 1,334 ticks (plus a readout margin).
MASTER_CRAFT_TICKS=1400
# The blood pearl: 500 LP at 5 a tick is exactly 100 ticks (plus a readout margin).
BLOOD_PEARL_CRAFT_TICKS=120
# The alchemy flask: 4,000 LP at 5 a tick is exactly 800 ticks (plus a readout margin).
ALCHEMY_FLASK_CRAFT_TICKS=820
# The spikes: 500 LP at 5 a tick is exactly 100 ticks (plus a readout margin).
SPIKES_CRAFT_TICKS=120
# The water scribe tool: 1,000 LP at 5 a tick is exactly 200 ticks (plus a
# readout margin).
SCRIBE_CRAFT_TICKS=220
# The Tenebrae scribe tool: 2,000 LP at 20 a tick is exactly 100 ticks (plus a
# readout margin).
TENEBRAE_CRAFT_TICKS=140
# The Teleposer Focus: 2,000 LP at 10 a tick is exactly 200 ticks (plus a
# readout margin).
TELEPOSER_FOCUS_CRAFT_TICKS=220
# The Enhanced Teleposer Focus: 10,000 LP at 20 a tick is exactly 500 ticks
# (plus a readout margin).
ENHANCED_TELEPOSER_FOCUS_CRAFT_TICKS=540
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
# Vision evidence: the hosted workflow passes SHOT_DIR (and uploads it as the
# e2e-shots artifact); a local run keeps its frames in the scratch home. The
# frames are read-open by the agent and never committed.
SHOT_DIR=${SHOT_DIR:-$SCRATCH/shots}
mkdir -p "$SHOT_DIR"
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

launch() { # launch GAME WORLDDIRNAME [MODE]
    local game=$1 world=$2 mode=${3:---offscreen}
    rm -f "$SOCK"
    cd "$SCRATCH"
    local args=(--game "$game" --world "$world" --seed 20261105 --creative "$mode"
                --wait --resources "$RES")
    echo "  launch: $game ($mode: the shots need a rendered frame)" >&2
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

orb_info() { # read the held orb's tank through /neovitae orb
    say "neovitae orb"
    ctl wait 12 >/dev/null
    local line
    line=$(ctl messages 12 | jq -r '.chat[]' | grep -m1 '^Orb ' || true)
    [ -n "$line" ] || fail "no /neovitae orb reply"
    ORB=$(sed -nE 's/^Orb .*: ([0-9]+)\/([0-9]+).*/\1/p' <<<"$line")
    ORB_CAP=$(sed -nE 's/^Orb .*: ([0-9]+)\/([0-9]+).*/\2/p' <<<"$line")
    [ -n "$ORB" ] || fail "the orb line did not parse: $line"
    echo "  $line" >&2
}

hold() { # hold ITEM
    ctl command "item replace entity @s hotbar.0 with $1 1" >/dev/null
    ctl wait 4 >/dev/null
    ctl select 1 >/dev/null
    ctl wait 2 >/dev/null
}

bind() { # bind the held orb: upstream's first right click with an unbound IBindable is consumed
    ctl look 0 -90 >/dev/null
    ctl wait 2 >/dev/null
    ctl use-item >/dev/null
    ctl wait 8 >/dev/null
}

shot() { # shot NAME
    ctl screenshot "$SHOT_DIR/$1.png" >/dev/null 2>&1 || true
    echo "  screenshot: $1.png (read-open by the agent, never committed)" >&2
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
    launch "$CONTROL_GAME" "$CONTROL_WORLD" --headless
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
bind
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
bind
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
bind
ctl look 0 -90 >/dev/null
ctl wait 2 >/dev/null
ctl use-item >/dev/null
ctl wait 8 >/dev/null
info "$AX" "$ALTAR_Y" 0
expect "the tank" "$LP" 1000
echo "  the altar 28 blocks away still holds $LP LP"

echo "== I: the reserve refills the main tank =="
ctl command "execute in minecraft:the_end run tp @s $((AX - 2)).5 $ALTAR_Y 0.5" >/dev/null
# A hundred LP of room: the 2-health sacrifice's 200 LP puts 100 in the main
# tank and the other 100 in the reserve. (A full tank would instead fill the
# held orb, which phase AK proves.)
say "neovitae lp $AX $ALTAR_Y 0 $((CAPACITY_RUNED - 100))"
ctl wait 8 >/dev/null
ctl command "gamemode survival" >/dev/null
ctl command "effect give @s minecraft:instant_health 1 10" >/dev/null
ctl wait 20 >/dev/null
hold neovitae:blood_orb_weak
bind
ctl look 0 -90 >/dev/null
ctl wait 2 >/dev/null
ctl use-item >/dev/null
ctl wait 8 >/dev/null
info "$AX" "$ALTAR_Y" 0
expect "the tank" "$LP" "$CAPACITY_RUNED"
expect "the reserve" "$RESERVE" 100
orb_info
expect "the orb with altar room" "$ORB" 0
# Emptying the main tank must bring the 100 back on the next tick: without the
# reserve move the two reads below would be lp 0, reserve 100.
say "neovitae lp $AX $ALTAR_Y 0 0"
ctl wait 5 >/dev/null
info "$AX" "$ALTAR_Y" 0
expect "the tank" "$LP" 100
expect "the reserve" "$RESERVE" 0
echo "  the overflowed 100 LP moved from the reserve back into the main tank"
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
    bind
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
drain_span() { # drain_span NAME EXPECTED_PER_TICK [X Y Z]
    local name=$1 rate=$2 ax=${3:-$AX} ay=${4:-$ALTAR_Y} az=${5:-0}
    local lines first second p1 t1 p2 t2 span lost want
    say "neovitae altar $ax $ay $az"
    ctl wait 20 >/dev/null
    say "neovitae altar $ax $ay $az"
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
ctl wait 90 >/dev/null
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
ctl wait 90 >/dev/null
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
# The main tank is emptied first: with 0 LP no transfer period can refill the
# charge between these commands and the readout, so the "starts empty"
# assertion is deterministic (an offscreen run measured charge 40 here when
# the 4,000 LP was set first - one period had run).
say "neovitae lp $AX4 $ALTAR_Y 0 0"
settle
info "$AX4" "$ALTAR_Y" 0
expect "the charging capacity" "$CHARGE_CAP" "$WANT_CHARGE"
expect "the charging tank" "$CHARGE" 0
say "neovitae lp $AX4 $ALTAR_Y 0 4000"
settle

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
bind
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

# ---------------------------------------------------------------------------
# The apprentice orb recipe (AB)
# ---------------------------------------------------------------------------

echo "== AB: the apprentice orb recipe =="
# recipe/ara_vitae/apprentice_blood_orb.json: one redstone block (the
# c:storage_blocks/redstone tag) in, one apprentice orb out, 5,000 LP at 5 a
# tick, drain 5, tier 1. A fresh apprentice ring (four capacity upgrade runes,
# 18,000 LP) holds the 5,000; the craft is 1,000 ticks.
AX14=$((X0 + 140))
AX15=$((X0 + 148))
ctl command "execute in minecraft:the_end run tp @s $((AX14 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX14 - 14)) 100 -14 $((AX14 + 22)) 100 14 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX14 - 14)) 101 -14 $((AX14 + 22)) 108 14 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX14" "$ALTAR_Y" 0
ring "$AX14" "$ALTAR_Y" 0 neovitae:rune_capacity
info "$AX14" "$ALTAR_Y" 0
expect "the apprentice tier" "$TIER" 1
expect "the apprentice capacity" "$CAP" "$CAPACITY_RUNED"
reset_tanks "$AX14" "$ALTAR_Y" 0 0
seal_output "$AX14" "$ALTAR_Y" 0
say "neovitae lp $AX14 $ALTAR_Y 0 5000"
settle
info "$AX14" "$ALTAR_Y" 0
expect "the tank before the apprentice craft" "$LP" 5000
say "neovitae insert $AX14 $ALTAR_Y 0 minecraft:redstone_block"
settle
ctl wait "$APPRENTICE_CRAFT_TICKS" >/dev/null
info "$AX14" "$ALTAR_Y" 0
expect "the apprentice orb" "$SLOT" "neovitae:blood_orb_apprentice x1"
expect "the tank after the apprentice craft" "$LP" 0
echo "  the redstone block became an apprentice orb, 5,000 LP spent in 1,000 ticks"
# Vision evidence: in the same default leg, right after this phase's own
# readout so the chat overlay matches the framed altar.
ctl command "execute in minecraft:the_end run tp @s $((AX14 - 4)).5 $((ALTAR_Y + 2)) 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX14" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ab-apprentice

# The differential: the weak altar (tier 0) cannot craft it (minTier 1). The
# same redstone block insert must stay a block with no progress and no LP
# drawn: a matched recipe would draw 5 a tick.
place_altar "$AX15" "$ALTAR_Y" 0
reset_tanks "$AX15" "$ALTAR_Y" 0 0
seal_output "$AX15" "$ALTAR_Y" 0
say "neovitae lp $AX15 $ALTAR_Y 0 5000"
settle
say "neovitae insert $AX15 $ALTAR_Y 0 minecraft:redstone_block"
settle
ctl wait 100 >/dev/null
info "$AX15" "$ALTAR_Y" 0
expect "the weak slot" "$SLOT" "minecraft:redstone_block x1"
expect "the weak progress" "$PROGRESS" 0
expect "the weak tank" "$LP" 5000
echo "  at tier 0 the same block stays a block: progress $PROGRESS"
# Vision evidence: the differential's own readout, framed on the weak altar.
ctl command "execute in minecraft:the_end run tp @s $((AX15 - 4)).5 $((ALTAR_Y + 2)) 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX15" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ab-weak

# ---------------------------------------------------------------------------
# The magician orb recipe (AC)
# ---------------------------------------------------------------------------

echo "== AC: the magician orb recipe =="
# recipe/ara_vitae/magician_blood_orb.json: one gold block (the
# c:storage_blocks/gold tag) in, one magician orb out, 25,000 LP at 20 a tick,
# drain 20, tier 2. The mage altar at AX9 (24 capacity runes, 57,999 LP) is
# restored and holds the 25,000; the craft is 1,250 ticks.
seal_output "$AX9" "$ALTAR_Y" 6
# The slot holds phase V's ghast tear: take it out first (an occupied slot
# would consume the insert).
ctl command "execute in minecraft:the_end run tp @s $((AX9 - 2)).5 $ALTAR_Y 6.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl look-at-block "$AX9" "$ALTAR_Y" 6 up >/dev/null
ctl interact "$AX9" "$ALTAR_Y" 6 up >/dev/null || fail "ctl interact on the mage altar failed"
ctl wait 6 >/dev/null
info "$AX9" "$ALTAR_Y" 6
expect "the mage altar's slot before the magician craft" "$SLOT" empty
say "neovitae lp $AX9 $ALTAR_Y 6 25000"
settle
info "$AX9" "$ALTAR_Y" 6
expect "the tank before the magician craft" "$LP" 25000
say "neovitae insert $AX9 $ALTAR_Y 6 minecraft:gold_block"
settle
ctl wait "$MAGICIAN_CRAFT_TICKS" >/dev/null
info "$AX9" "$ALTAR_Y" 6
expect "the magician orb" "$SLOT" "neovitae:blood_orb_magician x1"
expect "the tank after the magician craft" "$LP" 0
echo "  the gold block became a magician orb, 25,000 LP spent in 1,250 ticks"
# Vision evidence: in the same default leg, right after this phase's readout.
ctl command "execute in minecraft:the_end run tp @s $((AX9 - 4)).5 $((ALTAR_Y + 2)) 6.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX9" "$ALTAR_Y" 6 up >/dev/null || true
ctl wait 10 >/dev/null
shot ac-magician

# The differential: the apprentice ring (tier 1) cannot craft it (minTier 2).
# The same gold block insert must stay a block with no progress and no LP
# drawn: a matched recipe would draw 20 a tick.
ctl command "execute in minecraft:the_end run tp @s $((AX14 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl look-at-block "$AX14" "$ALTAR_Y" 0 up >/dev/null
ctl interact "$AX14" "$ALTAR_Y" 0 up >/dev/null || fail "ctl interact on the apprentice altar failed"
ctl wait 6 >/dev/null
info "$AX14" "$ALTAR_Y" 0
expect "the apprentice altar's slot before the differential" "$SLOT" empty
seal_output "$AX14" "$ALTAR_Y" 0
say "neovitae lp $AX14 $ALTAR_Y 0 $CAPACITY_RUNED"
settle
say "neovitae insert $AX14 $ALTAR_Y 0 minecraft:gold_block"
settle
ctl wait 100 >/dev/null
info "$AX14" "$ALTAR_Y" 0
expect "the apprentice slot" "$SLOT" "minecraft:gold_block x1"
expect "the apprentice progress" "$PROGRESS" 0
expect "the apprentice tank" "$LP" "$CAPACITY_RUNED"
echo "  at tier 1 the same block stays a block: progress $PROGRESS"
# Vision evidence: the differential's own readout, framed on the apprentice altar.
ctl command "execute in minecraft:the_end run tp @s $((AX14 - 4)).5 $((ALTAR_Y + 2)) 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX14" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ac-apprentice

# ---------------------------------------------------------------------------
# The master orb recipe (AD)
# ---------------------------------------------------------------------------

echo "== AD: the master orb recipe =="
# recipe/ara_vitae/master_blood_orb.json: one weak blood shard in, one master
# orb out, 40,000 LP at 30 a tick, drain 50, tier 3. The master altar at AX10
# (52 capacity runes, 113,999 LP) is restored to tier 3 - phase W removed one
# t4 and one t3 capstone from it - and holds the 40,000: the craft is 1,334
# ticks.
ctl command "execute in minecraft:the_end run setblock $((AX10 + 6)) $((ALTAR_Y + 2)) 0 neovitae:bloodstone_brick" >/dev/null
ctl command "execute in minecraft:the_end run setblock $((AX10 + 4)) $((ALTAR_Y + 1)) -6 neovitae:blood_stained_glass" >/dev/null
ctl wait 120 >/dev/null
info "$AX10" "$ALTAR_Y" -6
expect "the restored master tier" "$TIER" 3
expect "the restored master capacity" "$CAP" 113999
seal_output "$AX10" "$ALTAR_Y" -6
say "neovitae lp $AX10 $ALTAR_Y -6 40000"
settle
info "$AX10" "$ALTAR_Y" -6
expect "the tank before the master orb craft" "$LP" 40000
say "neovitae insert $AX10 $ALTAR_Y -6 neovitae:weak_blood_shard"
settle
ctl wait "$MASTER_CRAFT_TICKS" >/dev/null
info "$AX10" "$ALTAR_Y" -6
expect "the master orb" "$SLOT" "neovitae:blood_orb_master x1"
expect "the tank after the master orb craft" "$LP" 0
echo "  the weak blood shard became a master orb, 40,000 LP spent in 1,334 ticks"
# Vision evidence: in the same default leg, right after this phase's readout.
ctl command "execute in minecraft:the_end run tp @s $((AX10 - 4)).5 $((ALTAR_Y + 2)) -6.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX10" "$ALTAR_Y" -6 up >/dev/null || true
ctl wait 10 >/dev/null
shot ad-master

# The differential: the mage ring (tier 2, AX9) cannot craft it (minTier 3).
# Its slot holds AC's magician orb: take it out first (an occupied slot would
# consume the insert). The same shard insert must stay a shard with no
# progress and no LP drawn: a matched recipe would draw 30 a tick.
ctl command "execute in minecraft:the_end run tp @s $((AX9 - 2)).5 $ALTAR_Y 6.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl look-at-block "$AX9" "$ALTAR_Y" 6 up >/dev/null
ctl interact "$AX9" "$ALTAR_Y" 6 up >/dev/null || fail "ctl interact on the mage altar failed"
ctl wait 6 >/dev/null
info "$AX9" "$ALTAR_Y" 6
expect "the mage altar's slot before the differential" "$SLOT" empty
seal_output "$AX9" "$ALTAR_Y" 6
say "neovitae lp $AX9 $ALTAR_Y 6 40000"
settle
say "neovitae insert $AX9 $ALTAR_Y 6 neovitae:weak_blood_shard"
settle
ctl wait 100 >/dev/null
info "$AX9" "$ALTAR_Y" 6
expect "the mage slot" "$SLOT" "neovitae:weak_blood_shard x1"
expect "the mage progress" "$PROGRESS" 0
expect "the mage tank" "$LP" 40000
echo "  at tier 2 the same shard stays a shard: progress $PROGRESS"
# Vision evidence: the differential's own readout, framed on the mage altar.
ctl command "execute in minecraft:the_end run tp @s $((AX9 - 4)).5 $((ALTAR_Y + 2)) 6.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX9" "$ALTAR_Y" 6 up >/dev/null || true
ctl wait 10 >/dev/null
shot ad-mage

# ---------------------------------------------------------------------------
# The blood pearl recipe (AE)
# ---------------------------------------------------------------------------

echo "== AE: the blood pearl recipe =="
# recipe/ara_vitae/blood_pearl.json: one ender pearl in, one blood pearl out,
# 500 LP at 5 a tick, drain 20, tier 1. The apprentice ring at AX14 holds the
# 500; the craft is 100 ticks.
reset_tanks "$AX14" "$ALTAR_Y" 0 0
seal_output "$AX14" "$ALTAR_Y" 0
# The slot holds AC's gold block: take it out first (an occupied slot would
# consume the insert).
ctl command "execute in minecraft:the_end run tp @s $((AX14 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl look-at-block "$AX14" "$ALTAR_Y" 0 up >/dev/null
ctl interact "$AX14" "$ALTAR_Y" 0 up >/dev/null || fail "ctl interact on the apprentice altar failed"
ctl wait 6 >/dev/null
info "$AX14" "$ALTAR_Y" 0
expect "the apprentice altar's slot before the blood pearl craft" "$SLOT" empty
say "neovitae lp $AX14 $ALTAR_Y 0 500"
settle
info "$AX14" "$ALTAR_Y" 0
expect "the tank before the blood pearl craft" "$LP" 500
say "neovitae insert $AX14 $ALTAR_Y 0 minecraft:ender_pearl"
settle
ctl wait "$BLOOD_PEARL_CRAFT_TICKS" >/dev/null
info "$AX14" "$ALTAR_Y" 0
expect "the blood pearl" "$SLOT" "neovitae:blood_pearl x1"
expect "the tank after the blood pearl craft" "$LP" 0
echo "  the ender pearl became a blood pearl, 500 LP spent in 100 ticks"
# Vision evidence: in the same default leg, right after this phase's readout.
ctl command "execute in minecraft:the_end run tp @s $((AX14 - 4)).5 $((ALTAR_Y + 2)) 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX14" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ae-apprentice

# The differential: the weak altar (tier 0) cannot craft it (minTier 1). The
# same ender pearl insert with the same 500 LP must stay a pearl with no
# progress and no LP drawn: a matched recipe would finish it in 100 ticks.
ctl command "execute in minecraft:the_end run tp @s $((AX15 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl look-at-block "$AX15" "$ALTAR_Y" 0 up >/dev/null
ctl interact "$AX15" "$ALTAR_Y" 0 up >/dev/null || fail "ctl interact on the weak altar failed"
ctl wait 6 >/dev/null
info "$AX15" "$ALTAR_Y" 0
expect "the weak altar's slot before the differential" "$SLOT" empty
reset_tanks "$AX15" "$ALTAR_Y" 0 0
seal_output "$AX15" "$ALTAR_Y" 0
say "neovitae lp $AX15 $ALTAR_Y 0 500"
settle
say "neovitae insert $AX15 $ALTAR_Y 0 minecraft:ender_pearl"
settle
ctl wait 100 >/dev/null
info "$AX15" "$ALTAR_Y" 0
expect "the tier-0 slot" "$SLOT" "minecraft:ender_pearl x1"
expect "the tier-0 progress" "$PROGRESS" 0
expect "the tier-0 tank" "$LP" 500
echo "  at tier 0 the same pearl stays a pearl: progress $PROGRESS"
# Vision evidence: the differential's own readout, framed on the weak altar.
ctl command "execute in minecraft:the_end run tp @s $((AX15 - 4)).5 $((ALTAR_Y + 2)) 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX15" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ae-weak

# ---------------------------------------------------------------------------
# The alchemy flask recipe (AF)
# ---------------------------------------------------------------------------

echo "== AF: the alchemy flask recipe =="
# recipe/ara_vitae/alchemy_flask.json: one glass bottle in, one alchemy flask
# out, 4,000 LP at 5 a tick, drain 5, tier 1. The apprentice ring at AX14 holds
# the 4,000; the craft is 800 ticks.
reset_tanks "$AX14" "$ALTAR_Y" 0 0
seal_output "$AX14" "$ALTAR_Y" 0
# The slot holds AE's blood pearl: take it out first (an occupied slot would
# consume the insert).
ctl command "execute in minecraft:the_end run tp @s $((AX14 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl look-at-block "$AX14" "$ALTAR_Y" 0 up >/dev/null
ctl interact "$AX14" "$ALTAR_Y" 0 up >/dev/null || fail "ctl interact on the apprentice altar failed"
ctl wait 6 >/dev/null
info "$AX14" "$ALTAR_Y" 0
expect "the apprentice altar's slot before the alchemy flask craft" "$SLOT" empty
say "neovitae lp $AX14 $ALTAR_Y 0 4000"
settle
info "$AX14" "$ALTAR_Y" 0
expect "the tank before the alchemy flask craft" "$LP" 4000
say "neovitae insert $AX14 $ALTAR_Y 0 minecraft:glass_bottle"
settle
ctl wait "$ALCHEMY_FLASK_CRAFT_TICKS" >/dev/null
info "$AX14" "$ALTAR_Y" 0
expect "the alchemy flask" "$SLOT" "neovitae:alchemy_flask x1"
expect "the tank after the alchemy flask craft" "$LP" 0
echo "  the glass bottle became an alchemy flask, 4,000 LP spent in 800 ticks"
# Vision evidence: in the same default leg, right after this phase's readout.
ctl command "execute in minecraft:the_end run tp @s $((AX14 - 4)).5 $((ALTAR_Y + 2)) 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX14" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot af-apprentice

# The differential: the weak altar (tier 0) cannot craft it (minTier 1). The
# same glass bottle insert with the same 4,000 LP must stay a bottle with no
# progress and no LP drawn: a matched recipe would finish it in 800 ticks.
ctl command "execute in minecraft:the_end run tp @s $((AX15 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl look-at-block "$AX15" "$ALTAR_Y" 0 up >/dev/null
ctl interact "$AX15" "$ALTAR_Y" 0 up >/dev/null || fail "ctl interact on the weak altar failed"
ctl wait 6 >/dev/null
info "$AX15" "$ALTAR_Y" 0
expect "the weak altar's slot before the differential" "$SLOT" empty
reset_tanks "$AX15" "$ALTAR_Y" 0 0
seal_output "$AX15" "$ALTAR_Y" 0
say "neovitae lp $AX15 $ALTAR_Y 0 4000"
settle
say "neovitae insert $AX15 $ALTAR_Y 0 minecraft:glass_bottle"
settle
ctl wait "$ALCHEMY_FLASK_CRAFT_TICKS" >/dev/null
info "$AX15" "$ALTAR_Y" 0
expect "the tier-0 slot" "$SLOT" "minecraft:glass_bottle x1"
expect "the tier-0 progress" "$PROGRESS" 0
expect "the tier-0 tank" "$LP" 4000
echo "  at tier 0 the same bottle stays a bottle: progress $PROGRESS"
# Vision evidence: the differential's own readout, framed on the weak altar.
ctl command "execute in minecraft:the_end run tp @s $((AX15 - 4)).5 $((ALTAR_Y + 2)) 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX15" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot af-weak

# ---------------------------------------------------------------------------
# The spikes recipe (AG)
# ---------------------------------------------------------------------------

echo "== AG: the spikes recipe =="
# recipe/ara_vitae/spikes.json: one iron bars in, one spikes out, 500 LP at
# 5 a tick, drain 20, tier 1. The apprentice ring at AX14 holds the 500; the
# craft is 100 ticks.
reset_tanks "$AX14" "$ALTAR_Y" 0 0
seal_output "$AX14" "$ALTAR_Y" 0
# The slot holds AF's alchemy flask: take it out first (an occupied slot would
# consume the insert).
ctl command "execute in minecraft:the_end run tp @s $((AX14 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl look-at-block "$AX14" "$ALTAR_Y" 0 up >/dev/null
ctl interact "$AX14" "$ALTAR_Y" 0 up >/dev/null || fail "ctl interact on the apprentice altar failed"
ctl wait 6 >/dev/null
info "$AX14" "$ALTAR_Y" 0
expect "the apprentice altar's slot before the spikes craft" "$SLOT" empty
say "neovitae lp $AX14 $ALTAR_Y 0 500"
settle
info "$AX14" "$ALTAR_Y" 0
expect "the tank before the spikes craft" "$LP" 500
say "neovitae insert $AX14 $ALTAR_Y 0 minecraft:iron_bars"
settle
ctl wait "$SPIKES_CRAFT_TICKS" >/dev/null
info "$AX14" "$ALTAR_Y" 0
expect "the spikes" "$SLOT" "neovitae:spikes x1"
expect "the tank after the spikes craft" "$LP" 0
echo "  the iron bars became spikes, 500 LP spent in 100 ticks"
# Vision evidence: in the same default leg, right after this phase's readout.
ctl command "execute in minecraft:the_end run tp @s $((AX14 - 4)).5 $((ALTAR_Y + 2)) 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX14" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ag-apprentice

# The spikes block and item register (the brief's content half): the block is
# placed and read back, the item is held and found in the inventory.
ctl command "execute in minecraft:the_end run setblock $((AX14 + 2)) $((ALTAR_Y + 2)) 0 neovitae:spikes" >/dev/null
ctl wait 4 >/dev/null
spikes_block=$(block_name $((AX14 + 2)) $((ALTAR_Y + 2)) 0)
[ "$spikes_block" = "neovitae:spikes" ] || fail "the spikes block did not place (got '$spikes_block')"
hold neovitae:spikes
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:spikes")] | length >= 1' >/dev/null \
    || fail "the spikes item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
echo "  neovitae:spikes registers as a block and an item"

# The differential: the weak altar (tier 0) cannot craft it (minTier 1). The
# same iron bars insert with the same 500 LP must stay bars with no progress
# and no LP drawn: a matched recipe would finish it in 100 ticks.
ctl command "execute in minecraft:the_end run tp @s $((AX15 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl look-at-block "$AX15" "$ALTAR_Y" 0 up >/dev/null
ctl interact "$AX15" "$ALTAR_Y" 0 up >/dev/null || fail "ctl interact on the weak altar failed"
ctl wait 6 >/dev/null
info "$AX15" "$ALTAR_Y" 0
expect "the weak altar's slot before the differential" "$SLOT" empty
reset_tanks "$AX15" "$ALTAR_Y" 0 0
seal_output "$AX15" "$ALTAR_Y" 0
say "neovitae lp $AX15 $ALTAR_Y 0 500"
settle
say "neovitae insert $AX15 $ALTAR_Y 0 minecraft:iron_bars"
settle
ctl wait "$SPIKES_CRAFT_TICKS" >/dev/null
info "$AX15" "$ALTAR_Y" 0
expect "the tier-0 slot" "$SLOT" "minecraft:iron_bars x1"
expect "the tier-0 progress" "$PROGRESS" 0
expect "the tier-0 tank" "$LP" 500
echo "  at tier 0 the same bars stay bars: progress $PROGRESS"
# Vision evidence: the differential's own readout, framed on the weak altar.
ctl command "execute in minecraft:the_end run tp @s $((AX15 - 4)).5 $((ALTAR_Y + 2)) 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX15" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ag-weak

# ---------------------------------------------------------------------------
# The spikes block's own behaviour (AH)
# ---------------------------------------------------------------------------

echo "== AH: the spikes block's own behaviour =="
# BlockSpikes.entityInside skips an item entity and otherwise does
# makeStuckInBlock(0.55/0.20/0.55) + a 2.0 hurt; BlockSpikes.neighborChanged
# retracts the spikes when the block behind its facing is air. The cow's first
# contact is exactly one 2.0 hurt (hurt invulnerability merges the next), so its
# first sampled drop is the assertion; the same cow on stone is the differential
# and the item count is shown to read 0 once the item is destroyed (the /damage
# counterfactual: the block contacts do not reach the item-hurt path at this pin).
AX16=$((X0 + 151))
SP=$AX16
ST=$((AX16 + 2))
RX=$((AX16 + 4))
RX2=$((AX16 + 6))
ITEM_NBT='{Item:{id:"minecraft:diamond",count:1}}'
ctl command "execute in minecraft:the_end run tp @s $((SP - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
# The AX14 fill already made this area a stone floor with clear air above.
ctl command "execute in minecraft:the_end run setblock $SP 101 0 neovitae:spikes" >/dev/null
ctl command "execute in minecraft:the_end run setblock $ST 101 0 minecraft:stone" >/dev/null
ctl wait 4 >/dev/null
expect "the spikes block" "$(block_name "$SP" 101 0)" "neovitae:spikes"

# A cow summoned inside the spikes starts at 10 health; its first contact hurts 2.
ctl command "execute in minecraft:the_end run summon minecraft:cow $SP.5 101 0.5" >/dev/null
ctl wait 1 >/dev/null
SPIKES_HEALTH=10
for _ in $(seq 1 40); do
    ctl wait 1 >/dev/null
    # The reply is a JSON float (8.0); normalize to the exact value as a string.
    cow_health=$(ctl entities 16 cow | jq -r '.entities[0].health // empty | (.*100|round)/100')
    [ -n "$cow_health" ] || fail "the cow on the spikes is not tracked"
    if [ "$cow_health" != 10 ]; then
        SPIKES_HEALTH=$cow_health
        break
    fi
done
expect "the cow on the spikes (first contact)" "$SPIKES_HEALTH" 8
echo "  a cow in the spikes: health 10 -> $SPIKES_HEALTH on its first contact"
# Vision evidence: in the same default leg, with the hurt cow still there.
ctl command "execute in minecraft:the_end run tp @s $((SP - 4)).5 $((ALTAR_Y + 2)) 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$SP" 101 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ah-spikes
ctl command "kill @e[type=minecraft:cow]" >/dev/null
ctl wait 4 >/dev/null
ctl command "execute in minecraft:the_end run tp @s $((SP - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null

# The differential: the same cow on a stone block keeps its health.
ctl command "execute in minecraft:the_end run summon minecraft:cow $ST.5 102 0.5" >/dev/null
ctl wait 20 >/dev/null
STONE_HEALTH=$(ctl entities 16 cow | jq -r '.entities[0].health // empty | (.*100|round)/100')
expect "the cow on stone" "$STONE_HEALTH" 10
echo "  the same cow on stone keeps its health: $STONE_HEALTH"
ctl command "kill @e[type=minecraft:cow]" >/dev/null
ctl wait 4 >/dev/null

# A dropped item is untouched by the spikes (upstream returns first for items)...
ctl command "kill @e[type=minecraft:item]" >/dev/null
ctl wait 4 >/dev/null
ctl command "execute in minecraft:the_end run summon minecraft:item $SP.5 101.2 0.5 $ITEM_NBT" >/dev/null
ctl wait 20 >/dev/null
ITEM_COUNT=$(ctl entities 16 item | jq '.entities | length')
expect "the item on the spikes" "$ITEM_COUNT" 1
echo "  a dropped item on the spikes is still there: $ITEM_COUNT"
# ...and the same count reads 0 once the item is destroyed: the assertion can
# fail. /damage is the pin's item-hurt path (the block contacts do not reach it).
ctl command "damage @e[type=minecraft:item,limit=1] 10 minecraft:generic" >/dev/null
ctl wait 4 >/dev/null
DAMAGED_COUNT=$(ctl entities 16 item | jq '.entities | length')
expect "the item after /damage" "$DAMAGED_COUNT" 0
echo "  the same item destroyed by /damage reads $DAMAGED_COUNT (the assertion can fail)"
ctl command "kill @e[type=minecraft:item]" >/dev/null
ctl wait 4 >/dev/null

# The retract: removing the block behind the facing retracts the spikes; a
# backed spikes survives the same kind of neighbour update.
ctl command "execute in minecraft:the_end run setblock $RX 101 0 neovitae:spikes" >/dev/null
ctl command "execute in minecraft:the_end run setblock $RX2 101 0 neovitae:spikes" >/dev/null
ctl wait 4 >/dev/null
expect "the backed spikes" "$(block_name "$RX" 101 0)" "neovitae:spikes"
ctl command "execute in minecraft:the_end run setblock $RX 100 0 minecraft:air" >/dev/null
ctl wait 4 >/dev/null
expect "the retracted spikes" "$(block_name "$RX" 101 0)" "minecraft:air"
ctl command "execute in minecraft:the_end run setblock $((RX2 + 1)) 101 0 minecraft:stone" >/dev/null
ctl wait 4 >/dev/null
expect "the backed spikes after the update" "$(block_name "$RX2" 101 0)" "neovitae:spikes"
echo "  the anchor removed retracts the spikes; the backed one stays"
ctl look-at-block "$RX2" 101 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ah-retract

# ---------------------------------------------------------------------------
# The spike trap (AI)
# ---------------------------------------------------------------------------

echo "== AI: the spike trap credits the altar for what the spikes kill =="
# SpikeTrapBlockEntity: a powered trap (ACTIVE) extends neovitae:spikes in
# front of it and retracts them when unpowered; every spike hit that takes
# health credits (int)(evPerDamage(kind) x 2.0 x 0.325) EV to an altar within
# 16 blocks (AraVitaeTile.addSacrificeEV). One altar and one pen, three legs:
# the active trap, the same trap inactive, and no trap - the in-run
# differential (a chicken is 15 EV a damage, so (int)(15 x 2.0 x 0.325) = 9).
AX17=$((X0 + 160))
TX=$((AX17 + 6))
ctl command "execute in minecraft:the_end run tp @s $((AX17 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX17 - 6)) 100 -8 $((TX + 8)) 100 8 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX17 - 6)) 101 -8 $((TX + 8)) 108 8 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX17" "$ALTAR_Y" 0
say "neovitae lp $AX17 $ALTAR_Y 0 0"
settle

# The pen over the spikes: walls three blocks high and a ceiling, so the
# hurt's knockback cannot take the mob off the spikes before it dies.
pen() { # pen X Y Z
    local x=$1 y=$2 z=$3 dy d
    for dy in 0 1 2; do
        for d in -1 1; do
            ctl command "execute in minecraft:the_end run setblock $((x + d)) $((y + dy)) $z minecraft:stone" >/dev/null
            ctl command "execute in minecraft:the_end run setblock $x $((y + dy)) $((z + d)) minecraft:stone" >/dev/null
        done
    done
    ctl command "execute in minecraft:the_end run setblock $x $((y + 3)) $z minecraft:stone" >/dev/null
}

# Summons one KIND in the pen and waits until it is gone, counting the health
# drops ctl reports (vanilla's own read, independent of the mod's credit): each
# accepted hurt is 2, so a chicken's 4 health is two. Sets MOB_HITS and MOB_DEAD.
mob_death() { # mob_death KIND
    local kind=$1 h prev hits=0
    ctl command "execute in minecraft:the_end run kill @e[type=minecraft:$kind]" >/dev/null
    ctl wait 30 >/dev/null
    ctl command "execute in minecraft:the_end run summon minecraft:$kind $((TX)).5 102 0.5" >/dev/null
    prev=""
    h=""
    for _ in $(seq 1 200); do
        ctl wait 1 >/dev/null
        h=$(ctl entities 16 "$kind" | jq -r '.entities[0].health // empty | (.*100|round)/100')
        [ -n "$h" ] || break
        if [ -n "$prev" ] && python3 -c "import sys; sys.exit(0 if float('$h') < float('$prev') else 1)"; then
            hits=$((hits + 1))
        fi
        prev=$h
    done
    # The fatal hit takes the last health away and the entity leaves the list
    # before a 0 can be sampled: count it.
    if [ -z "$h" ] && [ -n "$prev" ] \
        && python3 -c "import sys; sys.exit(0 if float('$prev') > 0 else 1)"; then
        hits=$((hits + 1))
    fi
    MOB_HITS=$hits
    if [ -z "$h" ]; then MOB_DEAD=1; else MOB_DEAD=0; fi
    echo "  $kind: $MOB_HITS hit(s), gone $MOB_DEAD" >&2
}

pen "$TX" 102 0
ctl command "execute in minecraft:the_end run setblock $TX 101 0 neovitae:spike_trap[facing=up]" >/dev/null
ctl wait 4 >/dev/null
TRAP_STATE=$(state_at "$TX" 101 0)
expect "the trap's block" "$(block_name "$TX" 101 0)" "neovitae:spike_trap"
expect "the unpowered trap's active property" "$(prop_of "$TRAP_STATE" active)" "false"
ctl command "execute in minecraft:the_end run setblock $((TX + 1)) 101 0 minecraft:redstone_block" >/dev/null
ctl wait 10 >/dev/null
TRAP_STATE=$(state_at "$TX" 101 0)
expect "the powered trap's active property" "$(prop_of "$TRAP_STATE" active)" "true"
expect "the extended spikes" "$(block_name "$TX" 102 0)" "neovitae:spikes"
echo "  the powered trap extended its spikes (active=true)"
mob_death chicken
ctl wait 20 >/dev/null
info "$AX17" "$ALTAR_Y" 0
ACTIVE_GAIN=$LP
expect "the chicken died" "$MOB_DEAD" 1
# A chicken is 15 EV a damage: (int)(15 x 2.0 x 0.325) = 9 a hit, two hits for
# its 4 health. The sampled drop count is logged only: a ctl round trip can
# span both hurts.
expect "the active trap's credit" "$ACTIVE_GAIN" 18
echo "  the active trap credited $ACTIVE_GAIN LP for $MOB_HITS hits"

# The same trap unpowered: it retracts the spikes. Facing north it leaves the
# spikes above it standing (its front is elsewhere) while it stays inactive.
ctl command "execute in minecraft:the_end run setblock $((TX + 1)) 101 0 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
expect "the retracted spikes" "$(block_name "$TX" 102 0)" "minecraft:air"
ctl command "execute in minecraft:the_end run setblock $TX 101 0 neovitae:spike_trap[facing=north]" >/dev/null
ctl wait 4 >/dev/null
TRAP_STATE=$(state_at "$TX" 101 0)
expect "the inactive trap's active property" "$(prop_of "$TRAP_STATE" active)" "false"
ctl command "execute in minecraft:the_end run setblock $TX 102 0 neovitae:spikes[facing=up]" >/dev/null
say "neovitae lp $AX17 $ALTAR_Y 0 0"
settle
mob_death chicken
ctl wait 20 >/dev/null
info "$AX17" "$ALTAR_Y" 0
INACTIVE_GAIN=$LP
expect "the chicken died (inactive)" "$MOB_DEAD" 1
expect "the inactive trap's credit" "$INACTIVE_GAIN" 0
echo "  the inactive trap credited nothing for the same $MOB_HITS hits"

# No trap at all: the same spikes on stone, the same hits, no credit.
ctl command "execute in minecraft:the_end run setblock $TX 101 0 minecraft:stone" >/dev/null
ctl wait 4 >/dev/null
expect "the spikes on stone" "$(block_name "$TX" 102 0)" "neovitae:spikes"
say "neovitae lp $AX17 $ALTAR_Y 0 0"
settle
mob_death chicken
ctl wait 20 >/dev/null
info "$AX17" "$ALTAR_Y" 0
expect "the chicken died (no trap)" "$MOB_DEAD" 1
expect "the absent trap's credit" "$LP" 0
echo "  without a trap the same $MOB_HITS hits credited nothing"
ctl command "execute in minecraft:the_end run tp @s $((AX17 - 4)).5 $((ALTAR_Y + 2)) 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX17" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ai-credit

# ---------------------------------------------------------------------------
# The Sacrifice Rune family (AJ)
# ---------------------------------------------------------------------------

echo "== AJ: the sacrifice runes raise the spike trap's credit =="
# AltarRuneModifiers.sacrificeMod is additive (0.1 a rune, 0.2 reinforced) and
# AraVitaeTile.addSacrificeEV(ev, true) applies (int)((1 + mod) x ev) to the
# spike trap's kill credit. A chicken hit is 9 EV, so four sacrifice runes
# turn the AI leg's 18 into 24 (12 a hit, two hits); the bare ring stays 18.
ctl command "execute in minecraft:the_end run tp @s $((AX17 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run setblock $TX 101 0 neovitae:spike_trap[facing=up]" >/dev/null
ctl command "execute in minecraft:the_end run setblock $TX 102 0 minecraft:air" >/dev/null
ctl command "execute in minecraft:the_end run setblock $((TX + 1)) 101 0 minecraft:redstone_block" >/dev/null
ctl wait 10 >/dev/null
expect "the re-powered trap's active property" "$(prop_of "$(state_at "$TX" 101 0)" active)" "true"
expect "the re-extended spikes" "$(block_name "$TX" 102 0)" "neovitae:spikes"
upgrade_ring "$AX17" "$ALTAR_Y" 0 4 neovitae:rune_sacrifice
say "neovitae lp $AX17 $ALTAR_Y 0 0"
settle
mob_death chicken
ctl wait 20 >/dev/null
info "$AX17" "$ALTAR_Y" 0
RUNED_GAIN=$LP
expect "the chicken died (sacrifice ring)" "$MOB_DEAD" 1
expect "the sacrifice-runed credit" "$RUNED_GAIN" 24
echo "  four sacrifice runes credited $RUNED_GAIN LP"
ctl command "execute in minecraft:the_end run tp @s $((AX17 - 4)).5 $((ALTAR_Y + 2)) 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX17" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot aj-sacrifice

# The differential: the same trap, pen and kill on the bare ring.
upgrade_ring "$AX17" "$ALTAR_Y" 0 0 neovitae:rune_sacrifice
say "neovitae lp $AX17 $ALTAR_Y 0 0"
settle
mob_death chicken
ctl wait 20 >/dev/null
info "$AX17" "$ALTAR_Y" 0
expect "the chicken died (bare ring)" "$MOB_DEAD" 1
expect "the bare-ring credit" "$LP" 18
echo "  the bare ring credited $LP LP for the same kill"
ctl command "execute in minecraft:the_end run tp @s $((AX17 - 4)).5 $((ALTAR_Y + 2)) 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX17" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot aj-bare

# The spike_trap item and its loot table ride along: held, then looted.
hold neovitae:spike_trap
ctl inventory | jq -e '([.hotbar[], .main[] | select(.item == "neovitae:spike_trap") | .count] | add // 0) >= 1' >/dev/null \
    || fail "the spike_trap item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
ctl command "loot give @s loot neovitae:blocks/spike_trap" >/dev/null
ctl wait 4 >/dev/null
ctl inventory | jq -e '([.hotbar[], .main[] | select(.item == "neovitae:spike_trap") | .count] | add // 0) >= 2' >/dev/null \
    || fail "the spike_trap loot table gave nothing: $(ctl inventory | jq -c '{hotbar,main}')"
echo "  neovitae:spike_trap is held and its loot table gives one"

# ---------------------------------------------------------------------------
# The Orb Rune family and the orb's own tank (AK)
# ---------------------------------------------------------------------------

echo "== AK: the orb runes and the orb's own tank =="
# orb_capacity_mod is additive (0.2 a rune, 0.4 reinforced) and sizes the orb's
# Anima network, which this port does not carry: the altar's readout is what
# proves the ring was scanned.
upgrade_ring "$AX17" "$ALTAR_Y" 0 1 neovitae:rune_orb
info "$AX17" "$ALTAR_Y" 0
expect "one orb rune" "$ORBCAP" "0.20"
upgrade_ring "$AX17" "$ALTAR_Y" 0 1 neovitae:rune_2_orb
info "$AX17" "$ALTAR_Y" 0
expect "one reinforced orb rune" "$ORBCAP" "0.40"
upgrade_ring "$AX17" "$ALTAR_Y" 0 4 neovitae:rune_orb
info "$AX17" "$ALTAR_Y" 0
expect "four orb runes" "$ORBCAP" "0.80"
expect capacity "$CAP" "$CAPACITY_BARE"
echo "  orb capacity modifier: $ORBCAP, altar tank still $CAP"

# The orb's own tank: blood_orb_stats.json's fluidCapacity (4,000 mB for the
# Novicius orb). A full altar leaves the sacrifice click nowhere to go, so
# BloodOrbItem.use fills the orb instead.
say "neovitae lp $AX17 $ALTAR_Y 0 $CAPACITY_BARE"
# Stand two blocks from AX17: from AJ's shot position an 11-cube scan reaches
# the AX16 altar too, and findAltar takes the first match.
ctl command "execute in minecraft:the_end run tp @s $((AX17 - 2)).5 $ALTAR_Y 0.5" >/dev/null
settle
hold neovitae:blood_orb_weak
# The first click binds this fresh orb (the readout then names its owner).
bind
# The command half (upstream's /neovitae setorbfill) proves the tank's write path
# before the click claims it:
say "neovitae orb 4000"
ctl wait 8 >/dev/null
orb_info
expect "the command fills the orb" "$ORB" 4000
say "neovitae orb 0"
ctl wait 8 >/dev/null
orb_info
expect "the command empties the orb" "$ORB" 0
ctl look 0 -90 >/dev/null
ctl wait 2 >/dev/null
ctl use-item >/dev/null
ctl wait 10 >/dev/null
orb_info
ORB_FILLED=$ORB
expect "the orb filled from a full altar" "$ORB_FILLED" 4000
expect "the orb's capacity" "$ORB_CAP" 4000
info "$AX17" "$ALTAR_Y" 0
expect "the altar stays full" "$LP" "$CAPACITY_BARE"
echo "  the full altar filled the orb: $ORB/$ORB_CAP mB"

# The same orb emptied through the command is the differential:
say "neovitae orb 0"
ctl wait 8 >/dev/null
orb_info
expect "the orb after /neovitae orb 0" "$ORB" 0

# A survival click pays 200 LP into the orb (2 health x 100) because the altar is full:
ctl command "gamemode survival" >/dev/null
ctl command "effect give @s minecraft:instant_health 1 10" >/dev/null
ctl wait 20 >/dev/null
hold neovitae:blood_orb_weak
bind
ctl look 0 -90 >/dev/null
ctl wait 2 >/dev/null
ctl use-item >/dev/null
ctl wait 12 >/dev/null
orb_info
expect "the orb after one survival click" "$ORB" 200
ctl command "gamemode creative" >/dev/null
ctl wait 4 >/dev/null

# Nothing but an orb answers the readout:
hold minecraft:stick
say "neovitae orb"
ctl wait 12 >/dev/null
ctl messages 12 | jq -r '.chat[]' | grep -q 'is not an Orb of Vitae' \
    || fail "a stick read as an orb: $(ctl messages 12 | jq -c '.chat')"

ctl command "execute in minecraft:the_end run tp @s $((AX17 - 4)).5 $((ALTAR_Y + 2)) 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX17" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ak-orb

# ---------------------------------------------------------------------------
# The altar-slot orb filling (AL)
# ---------------------------------------------------------------------------

echo "== AL: a bound orb in the altar's slot drains into its tank =="
# AraVitaeTile.tickOrbFilling: a bound orb with fluid drains into the main tank
# at fillRate * 10 * (1 + consumption) a tick while the altar has 1,000 mB of
# room; an unbound orb is left alone (checkAction's binding gate), and the
# Anima-network branches are not carried by this port.
ctl command "execute in minecraft:the_end run tp @s $((AX17 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
say "neovitae lp $AX17 $ALTAR_Y 0 0"
settle
info "$AX17" "$ALTAR_Y" 0
expect "the altar before the orb" "$LP" 0

# The differential first: a bare (unbound) orb with 4,000 mB in the same slot.
hold neovitae:blood_orb_weak
say "neovitae orb 4000"
ctl wait 8 >/dev/null
orb_info
expect "the bare orb's tank" "$ORB" 4000
ctl interact "$AX17" "$ALTAR_Y" 0 up >/dev/null || fail "the bare orb insert failed"
ctl wait 120 >/dev/null
info "$AX17" "$ALTAR_Y" 0
expect "the tank with a bare orb" "$LP" 0
ctl look-at-block "$AX17" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot al-bare
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl interact "$AX17" "$ALTAR_Y" 0 up >/dev/null || fail "the bare orb take failed"
ctl wait 6 >/dev/null
orb_info
expect "the bare orb after the take" "$ORB" 4000
echo "  the unbound orb kept its 4,000 mB and the altar its 0 LP"

# The bound orb: the first right click binds it to the player (IBindable) and
# is consumed; the altar's slot path then drains it at 2 x 10 mB a tick. The
# bind click is made away from every altar: the pin can carry a second use
# dispatch of the same click, and in creative that one would fill the altar.
hold neovitae:blood_orb_weak
say "neovitae orb 4000"
ctl wait 8 >/dev/null
ctl command "execute in minecraft:the_end run tp @s $((AX17 + 10)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
bind
orb_info
expect "the bound orb's tank" "$ORB" 4000
ctl messages 12 | jq -r '.chat[]' | grep -q '(bound to ' || fail "the bind click did not bind the orb"
# The slot takes the held stack through the harness command: a click on the
# altar also carries an air-use, whose bound-orb creative branch fills the tank.
say "neovitae insertheld $AX17 $ALTAR_Y 0"
ctl wait 228 >/dev/null
info "$AX17" "$ALTAR_Y" 0
BOUND_LP=$LP
expect "the tank from the bound orb" "$BOUND_LP" 4000
ctl command "execute in minecraft:the_end run tp @s $((AX17 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX17" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot al-bound
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl interact "$AX17" "$ALTAR_Y" 0 up >/dev/null || fail "the bound orb take failed"
ctl wait 6 >/dev/null
orb_info
expect "the bound orb after the drain" "$ORB" 0
echo "  the bound orb moved 4,000 mB into the altar's tank"

# Upstream caches canFill and never clears it on the empty-slot path, so its
# altar stops once a bound orb leaves; this port derives the state each tick,
# and a diamond must craft again (progress rises) right after the take.
hold minecraft:diamond
ctl interact "$AX17" "$ALTAR_Y" 0 up >/dev/null || fail "the diamond insert failed"
ctl wait 40 >/dev/null
info "$AX17" "$ALTAR_Y" 0
[ "$PROGRESS" -gt 0 ] || fail "the altar did not resume crafting after the orb left (progress $PROGRESS)"
echo "  a diamond crafts again after the orb left (progress $PROGRESS)"

# ---------------------------------------------------------------------------
# The Blood Lantern's carried output (AM)
# ---------------------------------------------------------------------------

echo "== AM: the Blood Lantern recipe crafts its carried output =="
# recipe/ara_vitae/blood_lantern.json: a soul lantern in, neovitae:blood_lantern
# out (count 1), 1,500 LP at 5 a tick - exactly 300 ticks - drain 2, tier 0.
# Phases M/N proved the drain while the output was uncarried; the block and the
# item are carried now, so the craft itself is asserted here.
AX18=$((X0 + 170))
ctl command "execute in minecraft:the_end run tp @s $((AX18 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX18 - 14)) 100 -14 $((AX18 + 22)) 100 14 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX18 - 14)) 101 -14 $((AX18 + 22)) 108 14 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX18" "$ALTAR_Y" 0
reset_tanks "$AX18" "$ALTAR_Y" 0 0
seal_output "$AX18" "$ALTAR_Y" 0
# The leech skips a creative player, so the dry differential stays dry.
ctl command "gamemode creative" >/dev/null
ctl wait 4 >/dev/null
say "neovitae lp $AX18 $ALTAR_Y 0 1500"
settle
info "$AX18" "$ALTAR_Y" 0
expect "the tank before the blood lantern craft" "$LP" 1500
say "neovitae insert $AX18 $ALTAR_Y 0 minecraft:soul_lantern"
settle
ctl wait 320 >/dev/null
info "$AX18" "$ALTAR_Y" 0
expect "the blood lantern" "$SLOT" "neovitae:blood_lantern x1"
expect "the tank after the blood lantern" "$LP" 0
echo "  the soul lantern became a blood lantern, 1,500 LP spent in 300 ticks"
ctl look-at-block "$AX18" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot am-craft

# The carried block and item register: place one and read it back, hold one.
ctl command "execute in minecraft:the_end run setblock $((AX18 + 2)) $((ALTAR_Y + 1)) 6 neovitae:blood_lantern" >/dev/null
ctl wait 4 >/dev/null
[ "$(block_name $((AX18 + 2)) $((ALTAR_Y + 1)) 6)" = "neovitae:blood_lantern" ] \
    || fail "the blood lantern block did not place: $(block_name $((AX18 + 2)) $((ALTAR_Y + 1)) 6)"
hold neovitae:blood_lantern
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:blood_lantern")] | length >= 1' >/dev/null \
    || fail "the blood lantern item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
echo "  the blood lantern block and item register"

# The differential: the same insert on a dry altar. It builds progress at 5 LP a
# tick from 500 LP, then with the tank emptied the progress bleeds back at
# drain 2 a tick and the soul lantern stays in the slot (the craft never lands).
AX19=$((X0 + 178))
ctl command "execute in minecraft:the_end run tp @s $((AX19 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX19" "$ALTAR_Y" 0
reset_tanks "$AX19" "$ALTAR_Y" 0 0
seal_output "$AX19" "$ALTAR_Y" 0
say "neovitae insert $AX19 $ALTAR_Y 0 minecraft:soul_lantern"
settle
say "neovitae lp $AX19 $ALTAR_Y 0 500"
ctl wait 40 >/dev/null
info "$AX19" "$ALTAR_Y" 0
[ "$PROGRESS" -gt 0 ] || fail "the dry altar built no progress (progress $PROGRESS)"
say "neovitae lp $AX19 $ALTAR_Y 0 0"
settle
drain_span "blood lantern drain" 2 "$AX19" "$ALTAR_Y" 0
info "$AX19" "$ALTAR_Y" 0
expect "the dry altar's slot" "$SLOT" "minecraft:soul_lantern x1"
ctl look-at-block "$AX19" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot am-dry

# ---------------------------------------------------------------------------
# The Blood Lantern's spawn warding (AN)
# ---------------------------------------------------------------------------

echo "== AN: the Blood Lantern wards non-monster spawns =="
# BloodLanternSpawnHandler.onFinalizeSpawn: a non-monster spawn within the
# Manhattan RADIUS 16 of a Blood Lantern is cancelled (a chunk-generation spawn
# and the dungeon dimension are skipped), and the lantern index is rebuilt from
# loaded chunks, updated on place and forgotten on unload. The control summon
# runs first at the same spot, so the chunk is scanned (and empty) before the
# player places the lantern: only the index's place update can make it block.
AX20=$((X0 + 196))
LX=$AX20
LY=$ALTAR_Y
ctl command "execute in minecraft:the_end run tp @s $((LX - 4)).5 101 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((LX - 12)) 100 -10 $((LX + 44)) 100 10 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((LX - 12)) 101 -10 $((LX + 44)) 108 10 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
# A zombie is a monster: peaceful would remove it again, so the phase runs at
# normal and restores peaceful at its end.
ctl command "difficulty normal" >/dev/null
ctl wait 2 >/dev/null
mobs() { ctl entities "$1" "$2" | jq '.entities | length'; }
clear_kind() { # clear_kind TYPE
    ctl command "execute in minecraft:the_end run kill @e[type=minecraft:$1]" >/dev/null
    ctl wait 4 >/dev/null
}

# The control: with no lantern the summon at the future lantern's side spawns.
ctl command "execute in minecraft:the_end run tp @s $((LX - 2)).5 101 0.5" >/dev/null
ctl wait 4 >/dev/null
ctl command "execute in minecraft:the_end run summon minecraft:cow $((LX + 2)).5 101 0.5" >/dev/null
ctl wait 4 >/dev/null
expect "a cow with no lantern" "$(mobs 8 cow)" 1
echo "  no lantern: the cow 2 blocks away spawns"
clear_kind cow

# The lantern, placed by the player (the index's place update).
hold neovitae:blood_lantern
ctl look-at-block "$LX" 100 0 up >/dev/null || fail "cannot aim at the floor under the lantern"
ctl place "$LX" "$LY" 0 --item neovitae:blood_lantern >/dev/null || fail "ctl place of the blood lantern failed"
ctl wait 6 >/dev/null
expect "the blood lantern" "$(block_name "$LX" "$LY" 0)" "neovitae:blood_lantern"
echo "  the blood lantern stands at $LX,$LY,0"

# The same summon at the same spot is now warded: the chunk was already
# scanned empty, so this proves the placement update.
ctl command "execute in minecraft:the_end run summon minecraft:cow $((LX + 2)).5 101 0.5" >/dev/null
ctl wait 4 >/dev/null
WARDED=$(mobs 8 cow)
expect "the cow 2 blocks from the lantern" "$WARDED" 0
echo "  with the lantern: the same cow does not exist"
clear_kind cow

# The radius is Manhattan and inclusive: exactly 16 blocks still wards.
ctl command "execute in minecraft:the_end run tp @s $((LX + 13)).5 101 0.5" >/dev/null
ctl wait 4 >/dev/null
ctl command "execute in minecraft:the_end run summon minecraft:cow $((LX + 16)).5 101 0.5" >/dev/null
ctl wait 4 >/dev/null
expect "the cow exactly 16 blocks away" "$(mobs 8 cow)" 0
echo "  exactly 16 blocks (Manhattan) away: still warded"
clear_kind cow

# ... and 32 blocks away spawns (the in-run differential) ...
ctl command "execute in minecraft:the_end run tp @s $((LX + 29)).5 101 0.5" >/dev/null
ctl wait 4 >/dev/null
ctl command "execute in minecraft:the_end run summon minecraft:cow $((LX + 32)).5 101 0.5" >/dev/null
ctl wait 4 >/dev/null
expect "the cow 32 blocks away" "$(mobs 8 cow)" 1
echo "  32 blocks away: the cow spawns"
clear_kind cow

# ... while a monster inside the radius still spawns ...
ctl command "execute in minecraft:the_end run tp @s $((LX - 2)).5 101 0.5" >/dev/null
ctl wait 4 >/dev/null
ctl command "execute in minecraft:the_end run summon minecraft:zombie $((LX + 2)).5 101 0.5" >/dev/null
ctl wait 4 >/dev/null
expect "the zombie 2 blocks from the lantern" "$(mobs 8 zombie)" 1
echo "  a monster 2 blocks away: still spawns"
clear_kind zombie

# The frame for the visual verdict: the lantern that does the warding.
ctl look-at-block "$LX" "$LY" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot an-warding

# The index is a candidate list, not the truth: a broken lantern (a setblock,
# so the index is never told) stops blocking because the block is re-read.
ctl command "execute in minecraft:the_end run setblock $LX $LY 0 minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl command "execute in minecraft:the_end run summon minecraft:cow $((LX + 2)).5 101 0.5" >/dev/null
ctl wait 4 >/dev/null
expect "the cow after the lantern broke" "$(mobs 8 cow)" 1
echo "  the lantern broken: the same cow spawns (the block is re-read)"
clear_kind cow
ctl command "difficulty peaceful" >/dev/null
ctl wait 2 >/dev/null

# ---------------------------------------------------------------------------
# The Demon Lantern (AO): the warding's second lantern
# ---------------------------------------------------------------------------

echo "== AO: the Demon Lantern wards only while unpowered =="
# BloodLanternSpawnHandler.hasBlockingLantern: a Demon Lantern is accepted
# only when its weak-power area is loaded and level.hasNeighborSignal is
# false; a Blood Lantern blocks whatever its power. The same pen, summon and
# window; only the lantern's kind and the redstone block beside it change.
AX21=$((X0 + 260))
DX=$AX21
DY=$ALTAR_Y
ctl command "execute in minecraft:the_end run tp @s $((DX - 4)).5 101 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((DX - 12)) 100 -10 $((DX + 44)) 100 10 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((DX - 12)) 101 -10 $((DX + 44)) 108 10 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
ctl command "difficulty normal" >/dev/null
ctl wait 2 >/dev/null
demon_cow() { # demon_cow: the AN cow summon at DX+2, counted
    ctl command "execute in minecraft:the_end run tp @s $((DX - 2)).5 101 0.5" >/dev/null
    ctl wait 4 >/dev/null
    ctl command "execute in minecraft:the_end run summon minecraft:cow $((DX + 2)).5 101 0.5" >/dev/null
    ctl wait 4 >/dev/null
    mobs 8 cow
}

expect "a cow with no lantern" "$(demon_cow)" 1
echo "  no lantern: the cow 2 blocks away spawns"
clear_kind cow

hold neovitae:demon_lantern
ctl look-at-block "$DX" 100 0 up >/dev/null || fail "cannot aim at the floor under the demon lantern"
ctl place "$DX" "$DY" 0 --item neovitae:demon_lantern >/dev/null || fail "ctl place of the demon lantern failed"
ctl wait 6 >/dev/null
expect "the demon lantern" "$(block_name "$DX" "$DY" 0)" "neovitae:demon_lantern"
echo "  the demon lantern stands at $DX,$DY,0"

expect "the cow 2 blocks from the unpowered demon lantern" "$(demon_cow)" 0
echo "  unpowered: the same cow does not exist"
clear_kind cow
ctl look-at-block "$DX" "$DY" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ao-demon

ctl command "execute in minecraft:the_end run setblock $((DX + 1)) $DY 0 minecraft:redstone_block" >/dev/null
ctl wait 4 >/dev/null
POWERED_COW=$(demon_cow)
expect "the cow 2 blocks from the powered demon lantern" "$POWERED_COW" 1
echo "  a redstone block beside it: the same cow spawns"
clear_kind cow

# The cross-check: a Blood Lantern in the same powered spot still wards.
ctl command "execute in minecraft:the_end run setblock $DX $DY 0 minecraft:air" >/dev/null
ctl wait 2 >/dev/null
hold neovitae:blood_lantern
ctl look-at-block "$DX" 100 0 up >/dev/null || fail "cannot aim at the floor under the blood lantern"
ctl place "$DX" "$DY" 0 --item neovitae:blood_lantern >/dev/null || fail "ctl place of the blood lantern failed"
ctl wait 6 >/dev/null
expect "the blood lantern" "$(block_name "$DX" "$DY" 0)" "neovitae:blood_lantern"
expect "the cow 2 blocks from the powered blood lantern" "$(demon_cow)" 0
echo "  the blood lantern beside the same redstone block: still warded"
clear_kind cow

ctl command "difficulty peaceful" >/dev/null
ctl wait 2 >/dev/null

# ---------------------------------------------------------------------------
# The Sands of Vitae recipe (AP)
# ---------------------------------------------------------------------------

echo "== AP: the Sands of Vitae recipe crafts from soul sand at 250 LP =="
# recipe/ara_vitae/sands_of_vitae.json: soul sand in, neovitae:sands_of_vitae
# out (count 1), 250 LP at 5 a tick - exactly 50 ticks - drain 1, tier 0. The
# leech skips a creative player, so the dry differential stays dry.
AX22=$((X0 + 330))
ctl command "execute in minecraft:the_end run tp @s $((AX22 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX22 - 14)) 100 -14 $((AX22 + 22)) 100 14 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX22 - 14)) 101 -14 $((AX22 + 22)) 108 14 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX22" "$ALTAR_Y" 0
reset_tanks "$AX22" "$ALTAR_Y" 0 0
seal_output "$AX22" "$ALTAR_Y" 0
ctl command "gamemode creative" >/dev/null
ctl wait 4 >/dev/null
say "neovitae lp $AX22 $ALTAR_Y 0 250"
settle
info "$AX22" "$ALTAR_Y" 0
expect "the tank before the sands craft" "$LP" 250
say "neovitae insert $AX22 $ALTAR_Y 0 minecraft:soul_sand"
settle
ctl wait 60 >/dev/null
info "$AX22" "$ALTAR_Y" 0
SANDS_SLOT=$SLOT
expect "the sands of vitae" "$SANDS_SLOT" "neovitae:sands_of_vitae x1"
expect "the tank after the sands craft" "$LP" 0
expect "the progress after the sands craft" "$PROGRESS" 0
echo "  the soul sand became Sands of Vitae, 250 LP spent in 50 ticks"

# The carried block and item register: place one and read it back, hold one.
ctl command "execute in minecraft:the_end run setblock $((AX22 + 2)) $((ALTAR_Y + 1)) 6 neovitae:sands_of_vitae" >/dev/null
ctl wait 4 >/dev/null
[ "$(block_name $((AX22 + 2)) $((ALTAR_Y + 1)) 6)" = "neovitae:sands_of_vitae" ] \
    || fail "the sands of vitae block did not place: $(block_name $((AX22 + 2)) $((ALTAR_Y + 1)) 6)"
hold neovitae:sands_of_vitae
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:sands_of_vitae")] | length >= 1' >/dev/null \
    || fail "the sands of vitae item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
echo "  the Sands of Vitae block and item register"
ctl look-at-block "$AX22" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ap-sands

# The differential: the same insert on a dry altar. 175 LP is 35 ticks of draws
# (progress + LP can never reach the 250 the craft needs), then the spent tank
# lets the progress bleed back at drain 1 a tick while the soul sand stays in
# the slot.
AX23=$((X0 + 338))
ctl command "execute in minecraft:the_end run tp @s $((AX23 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX23" "$ALTAR_Y" 0
reset_tanks "$AX23" "$ALTAR_Y" 0 0
seal_output "$AX23" "$ALTAR_Y" 0
say "neovitae lp $AX23 $ALTAR_Y 0 175"
settle
say "neovitae insert $AX23 $ALTAR_Y 0 minecraft:soul_sand"
settle
ctl wait 40 >/dev/null
info "$AX23" "$ALTAR_Y" 0
expect "the dry altar's tank" "$LP" 0
[ "$PROGRESS" -gt 60 ] || fail "the dry altar built no progress (progress $PROGRESS)"
drain_span "sands drain" 1 "$AX23" "$ALTAR_Y" 0
info "$AX23" "$ALTAR_Y" 0
expect "the dry altar's slot" "$SLOT" "minecraft:soul_sand x1"
ctl look-at-block "$AX23" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ap-dry

# ---------------------------------------------------------------------------
# The Blood, Sweat and Tears disc recipe (AQ)
# ---------------------------------------------------------------------------

echo "== AQ: the Blood, Sweat and Tears disc recipe =="
# recipe/ara_vitae/blood_sweat_and_tears_music.json: any
# minecraft:creeper_drop_music_discs tag member in, neovitae:blood_sweat_and_tears
# out (count 1), 2,000 LP at 5 a tick - exactly 400 ticks - drain 1, minTier 5.
# The altar is the full transcendent layout (Y's helpers) with blank runes, and
# the tank holds exactly the 2,000 the craft needs.
AX24=$((X0 + 370))
ctl command "execute in minecraft:the_end run tp @s $((AX24 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX24 - 14)) 100 -14 $((AX24 + 14)) 100 14 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX24 - 14)) 101 -14 $((AX24 + 14)) 108 14 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX24" "$ALTAR_Y" 0
transcendent_runes "$AX24" "$ALTAR_Y" 0 neovitae:rune_blank
mage_caps "$AX24" "$ALTAR_Y" 0 neovitae:blood_stained_glass
master_caps "$AX24" "$ALTAR_Y" 0 neovitae:bloodstone_brick
archmage_caps "$AX24" "$ALTAR_Y" 0 neovitae:hellforged_block
transcendent_caps "$AX24" "$ALTAR_Y" 0 neovitae:crystal_cluster
ctl wait 120 >/dev/null
info "$AX24" "$ALTAR_Y" 0
expect "the disc altar's tier" "$TIER" 5
reset_tanks "$AX24" "$ALTAR_Y" 0 0
seal_output "$AX24" "$ALTAR_Y" 0
say "neovitae lp $AX24 $ALTAR_Y 0 2000"
settle
info "$AX24" "$ALTAR_Y" 0
expect "the tank before the disc craft" "$LP" 2000
say "neovitae insert $AX24 $ALTAR_Y 0 minecraft:music_disc_cat"
settle
ctl wait 420 >/dev/null
info "$AX24" "$ALTAR_Y" 0
DISC_SLOT=$SLOT
expect "the crafted disc" "$DISC_SLOT" "neovitae:blood_sweat_and_tears x1"
expect "the tank after the disc craft" "$LP" 0
expect "the progress after the disc craft" "$PROGRESS" 0
echo "  the cat disc became Blood, Sweat and Tears, 2,000 LP spent in 400 ticks"
ctl look-at-block "$AX24" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot aq-craft

# The minTier differential: the same insert on a fresh tier-0 altar matches no
# recipe, so the disc stays in the slot and the 500 LP is never drawn.
AX25=$((X0 + 346))
ctl command "execute in minecraft:the_end run tp @s $((AX25 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX25 - 6)) 100 -6 $((AX25 + 6)) 100 6 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX25 - 6)) 101 -6 $((AX25 + 6)) 104 6 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX25" "$ALTAR_Y" 0
reset_tanks "$AX25" "$ALTAR_Y" 0 0
seal_output "$AX25" "$ALTAR_Y" 0
say "neovitae lp $AX25 $ALTAR_Y 0 500"
settle
say "neovitae insert $AX25 $ALTAR_Y 0 minecraft:music_disc_cat"
settle
ctl wait 40 >/dev/null
info "$AX25" "$ALTAR_Y" 0
expect "the weak altar's slot" "$SLOT" "minecraft:music_disc_cat x1"
expect "the weak altar's progress" "$PROGRESS" 0
expect "the weak altar's tank" "$LP" 500
echo "  at tier 0 the same disc stays a disc: progress $PROGRESS, lp $LP"

# The carried disc is a real record: a jukebox takes it and the carried
# jukebox_song plays - the comparator beside the jukebox reads the song's
# comparator_output (1); a disc whose song did not resolve would read 0.
JX=$((AX24 + 3))
ctl command "execute in minecraft:the_end run setblock $JX $ALTAR_Y 6 minecraft:jukebox" >/dev/null
ctl wait 4 >/dev/null
[ "$(block_name $JX $ALTAR_Y 6)" = "minecraft:jukebox" ] || fail "the jukebox did not place"
# Take the crafted disc out of the altar's slot, then hold a fresh one.
ctl command "item replace entity @s hotbar.0 with minecraft:air" >/dev/null
ctl wait 4 >/dev/null
ctl command "execute in minecraft:the_end run tp @s $((AX24 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block "$AX24" "$ALTAR_Y" 0 up >/dev/null
ctl interact "$AX24" "$ALTAR_Y" 0 up >/dev/null || fail "ctl interact (take the crafted disc) failed"
ctl wait 6 >/dev/null
info "$AX24" "$ALTAR_Y" 0
expect "the slot after the take" "$SLOT" empty
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:blood_sweat_and_tears")] | length >= 1' >/dev/null \
    || fail "the crafted disc is not in the player's inventory: $(ctl inventory | jq -c '{hotbar,main}')"
hold neovitae:blood_sweat_and_tears
ctl command "execute in minecraft:the_end run tp @s $((JX - 2)).5 $ALTAR_Y 6.5" >/dev/null
ctl wait 6 >/dev/null
ctl look-at-block $JX $ALTAR_Y 6 up >/dev/null
ctl interact $JX $ALTAR_Y 6 up >/dev/null || fail "cannot click the jukebox with the disc"
ctl wait 10 >/dev/null
JB=$(state_at $JX $ALTAR_Y 6)
expect "the jukebox's has_record" "$(prop_of "$JB" has_record)" true
ctl command "execute in minecraft:the_end run setblock $((JX + 1)) $ALTAR_Y 6 minecraft:comparator[facing=west]" >/dev/null
ctl command "execute in minecraft:the_end run setblock $((JX + 2)) $ALTAR_Y 6 minecraft:redstone_wire" >/dev/null
ctl wait 10 >/dev/null
SONG_POWER=$(prop_of "$(state_at $((JX + 2)) $ALTAR_Y 6)" power)
expect "the jukebox comparator's song output" "$SONG_POWER" 1
echo "  the jukebox plays the disc: $JB, comparator power $SONG_POWER"
ctl look-at-block $JX $ALTAR_Y 6 up >/dev/null || true
ctl wait 10 >/dev/null
shot aq-jukebox

# ---------------------------------------------------------------------------
# The water_tool altar recipe (AR)
# ---------------------------------------------------------------------------

echo "== AR: the Inscription Tool: Water recipe needs the mage tier =="
# recipe/ara_vitae/water_tool.json: a c:storage_blocks/lapis tag member in,
# neovitae:water_scribe_tool out (count 1), 1,000 LP at 5 a tick - exactly 200
# ticks - drain 5, minTier 2. A fresh mage altar (V's layout, blank runes and
# capstones), and the tank holds exactly the 1,000 the craft needs.
AX26=$((X0 + 400))
ctl command "execute in minecraft:the_end run tp @s $((AX26 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX26 - 14)) 100 -14 $((AX26 + 22)) 100 14 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX26 - 14)) 101 -14 $((AX26 + 22)) 108 14 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX26" "$ALTAR_Y" 0
mage_runes "$AX26" "$ALTAR_Y" 0 neovitae:rune_blank
mage_caps "$AX26" "$ALTAR_Y" 0 neovitae:blood_stained_glass
ctl wait 120 >/dev/null
info "$AX26" "$ALTAR_Y" 0
expect "the mage altar's tier" "$TIER" 2
reset_tanks "$AX26" "$ALTAR_Y" 0 0
seal_output "$AX26" "$ALTAR_Y" 0
ctl command "gamemode creative" >/dev/null
ctl wait 4 >/dev/null
say "neovitae lp $AX26 $ALTAR_Y 0 1000"
settle
info "$AX26" "$ALTAR_Y" 0
expect "the tank before the scribe craft" "$LP" 1000
say "neovitae insert $AX26 $ALTAR_Y 0 minecraft:lapis_block"
settle
ctl wait "$SCRIBE_CRAFT_TICKS" >/dev/null
info "$AX26" "$ALTAR_Y" 0
TOOL_SLOT=$SLOT
expect "the scribe tool" "$TOOL_SLOT" "neovitae:water_scribe_tool x1"
expect "the tank after the scribe craft" "$LP" 0
expect "the progress after the scribe craft" "$PROGRESS" 0
echo "  the lapis block became Inscription Tool: Water, 1,000 LP spent in 200 ticks"
# The carried item registers: hold one and find it in the inventory.
hold neovitae:water_scribe_tool
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:water_scribe_tool")] | length >= 1' >/dev/null \
    || fail "the water scribe tool item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
echo "  the Inscription Tool: Water registers"
ctl look-at-block "$AX26" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ar-tool

# The minTier differential: the same insert on the apprentice ring matches no
# recipe (minTier 2), so the lapis block stays in the slot and the 1,000 LP is
# never drawn.
AX27=$((X0 + 408))
ctl command "execute in minecraft:the_end run tp @s $((AX27 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX27" "$ALTAR_Y" 0
ring "$AX27" "$ALTAR_Y" 0 neovitae:rune_capacity
info "$AX27" "$ALTAR_Y" 0
expect "the apprentice ring's tier" "$TIER" 1
reset_tanks "$AX27" "$ALTAR_Y" 0 0
seal_output "$AX27" "$ALTAR_Y" 0
say "neovitae lp $AX27 $ALTAR_Y 0 1000"
settle
say "neovitae insert $AX27 $ALTAR_Y 0 minecraft:lapis_block"
settle
ctl wait 40 >/dev/null
info "$AX27" "$ALTAR_Y" 0
expect "the apprentice altar's slot" "$SLOT" "minecraft:lapis_block x1"
expect "the apprentice altar's progress" "$PROGRESS" 0
expect "the apprentice altar's tank" "$LP" 1000
echo "  at tier 1 the same lapis block stays a block: progress $PROGRESS, lp $LP"
ctl look-at-block "$AX27" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ar-apprentice

# ---------------------------------------------------------------------------
# The earth_tool altar recipe (AS)
# ---------------------------------------------------------------------------

echo "== AS: the Inscription Tool: Earth recipe needs the mage tier =="
# recipe/ara_vitae/earth_tool.json: a c:obsidians tag member in,
# neovitae:earth_scribe_tool out (count 1), 1,000 LP at 5 a tick - exactly 200
# ticks - drain 5, minTier 2. A fresh mage altar (V's layout, blank runes and
# capstones), and the tank holds exactly the 1,000 the craft needs.
AX28=$((X0 + 416))
ctl command "execute in minecraft:the_end run tp @s $((AX28 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX28 - 14)) 100 -14 $((AX28 + 22)) 100 14 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX28 - 14)) 101 -14 $((AX28 + 22)) 108 14 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX28" "$ALTAR_Y" 0
mage_runes "$AX28" "$ALTAR_Y" 0 neovitae:rune_blank
mage_caps "$AX28" "$ALTAR_Y" 0 neovitae:blood_stained_glass
ctl wait 120 >/dev/null
info "$AX28" "$ALTAR_Y" 0
expect "the mage altar's tier" "$TIER" 2
reset_tanks "$AX28" "$ALTAR_Y" 0 0
seal_output "$AX28" "$ALTAR_Y" 0
ctl command "gamemode creative" >/dev/null
ctl wait 4 >/dev/null
say "neovitae lp $AX28 $ALTAR_Y 0 1000"
settle
info "$AX28" "$ALTAR_Y" 0
expect "the tank before the earth scribe craft" "$LP" 1000
expect "the zero-obsidian control's slot" "$SLOT" empty
say "neovitae insert $AX28 $ALTAR_Y 0 minecraft:obsidian"
settle
ctl wait "$SCRIBE_CRAFT_TICKS" >/dev/null
info "$AX28" "$ALTAR_Y" 0
EARTH_TOOL_SLOT=$SLOT
expect "the earth scribe tool" "$EARTH_TOOL_SLOT" "neovitae:earth_scribe_tool x1"
expect "the tank after the earth scribe craft" "$LP" 0
expect "the progress after the earth scribe craft" "$PROGRESS" 0
echo "  the obsidian became Inscription Tool: Earth, 1,000 LP spent in 200 ticks"
# The carried item registers: hold one and find it in the inventory.
hold neovitae:earth_scribe_tool
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:earth_scribe_tool")] | length >= 1' >/dev/null \
    || fail "the earth scribe tool item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
echo "  the Inscription Tool: Earth registers"
ctl look-at-block "$AX28" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot as-tool

# The minTier differential: the same insert on the apprentice ring matches no
# recipe (minTier 2), so the obsidian stays in the slot and the 1,000 LP is
# never drawn.
AX29=$((X0 + 424))
ctl command "execute in minecraft:the_end run tp @s $((AX29 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX29" "$ALTAR_Y" 0
ring "$AX29" "$ALTAR_Y" 0 neovitae:rune_capacity
info "$AX29" "$ALTAR_Y" 0
expect "the apprentice ring's tier" "$TIER" 1
reset_tanks "$AX29" "$ALTAR_Y" 0 0
seal_output "$AX29" "$ALTAR_Y" 0
say "neovitae lp $AX29 $ALTAR_Y 0 1000"
settle
say "neovitae insert $AX29 $ALTAR_Y 0 minecraft:obsidian"
settle
ctl wait 40 >/dev/null
info "$AX29" "$ALTAR_Y" 0
expect "the apprentice altar's slot" "$SLOT" "minecraft:obsidian x1"
expect "the apprentice altar's progress" "$PROGRESS" 0
expect "the apprentice altar's tank" "$LP" 1000
echo "  at tier 1 the same obsidian stays a block: progress $PROGRESS, lp $LP"
ctl look-at-block "$AX29" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot as-apprentice

# ---------------------------------------------------------------------------
# The fire_tool altar recipe (AT)
# ---------------------------------------------------------------------------

echo "== AT: the Inscription Tool: Fire recipe needs the mage tier =="
# recipe/ara_vitae/fire_tool.json: one magma cream in,
# neovitae:fire_scribe_tool out (count 1), 1,000 LP at 5 a tick - exactly 200
# ticks - drain 5, minTier 2. A fresh mage altar, and the tank holds exactly
# the 1,000 the craft needs.
AX30=$((X0 + 432))
ctl command "execute in minecraft:the_end run tp @s $((AX30 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX30 - 14)) 100 -14 $((AX30 + 22)) 100 14 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX30 - 14)) 101 -14 $((AX30 + 22)) 108 14 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX30" "$ALTAR_Y" 0
mage_runes "$AX30" "$ALTAR_Y" 0 neovitae:rune_blank
mage_caps "$AX30" "$ALTAR_Y" 0 neovitae:blood_stained_glass
ctl wait 120 >/dev/null
info "$AX30" "$ALTAR_Y" 0
expect "the mage altar's tier" "$TIER" 2
reset_tanks "$AX30" "$ALTAR_Y" 0 0
seal_output "$AX30" "$ALTAR_Y" 0
ctl command "gamemode creative" >/dev/null
ctl wait 4 >/dev/null
say "neovitae lp $AX30 $ALTAR_Y 0 1000"
settle
info "$AX30" "$ALTAR_Y" 0
expect "the tank before the fire scribe craft" "$LP" 1000
expect "the zero-magma-cream control's slot" "$SLOT" empty
say "neovitae insert $AX30 $ALTAR_Y 0 minecraft:magma_cream"
settle
ctl wait "$SCRIBE_CRAFT_TICKS" >/dev/null
info "$AX30" "$ALTAR_Y" 0
FIRE_TOOL_SLOT=$SLOT
expect "the fire scribe tool" "$FIRE_TOOL_SLOT" "neovitae:fire_scribe_tool x1"
expect "the tank after the fire scribe craft" "$LP" 0
expect "the progress after the fire scribe craft" "$PROGRESS" 0
echo "  the magma cream became Inscription Tool: Fire, 1,000 LP spent in 200 ticks"
# The carried item registers: hold one and find it in the inventory.
hold neovitae:fire_scribe_tool
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:fire_scribe_tool")] | length >= 1' >/dev/null \
    || fail "the fire scribe tool item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
echo "  the Inscription Tool: Fire registers"
ctl look-at-block "$AX30" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot at-tool

# The minTier differential: the same insert on the apprentice ring matches no
# recipe (minTier 2), so the magma cream stays in the slot and the 1,000 LP is
# never drawn.
AX31=$((X0 + 440))
ctl command "execute in minecraft:the_end run tp @s $((AX31 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX31" "$ALTAR_Y" 0
ring "$AX31" "$ALTAR_Y" 0 neovitae:rune_capacity
info "$AX31" "$ALTAR_Y" 0
expect "the apprentice ring's tier" "$TIER" 1
reset_tanks "$AX31" "$ALTAR_Y" 0 0
seal_output "$AX31" "$ALTAR_Y" 0
say "neovitae lp $AX31 $ALTAR_Y 0 1000"
settle
say "neovitae insert $AX31 $ALTAR_Y 0 minecraft:magma_cream"
settle
ctl wait 40 >/dev/null
info "$AX31" "$ALTAR_Y" 0
expect "the apprentice altar's slot" "$SLOT" "minecraft:magma_cream x1"
expect "the apprentice altar's progress" "$PROGRESS" 0
expect "the apprentice altar's tank" "$LP" 1000
echo "  at tier 1 the same magma cream stays a block: progress $PROGRESS, lp $LP"
ctl look-at-block "$AX31" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot at-apprentice

# ---------------------------------------------------------------------------
# The air_tool altar recipe (AU)
# ---------------------------------------------------------------------------

echo "== AU: the Inscription Tool: Air recipe needs the mage tier =="
# recipe/ara_vitae/air_tool.json: one ghast tear in,
# neovitae:air_scribe_tool out (count 1), 1,000 LP at 5 a tick - exactly 200
# ticks - drain 5, minTier 2. A fresh mage altar, and the tank holds exactly
# the 1,000 the craft needs.
AX32=$((X0 + 448))
ctl command "execute in minecraft:the_end run tp @s $((AX32 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX32 - 14)) 100 -14 $((AX32 + 22)) 100 14 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX32 - 14)) 101 -14 $((AX32 + 22)) 108 14 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX32" "$ALTAR_Y" 0
mage_runes "$AX32" "$ALTAR_Y" 0 neovitae:rune_blank
mage_caps "$AX32" "$ALTAR_Y" 0 neovitae:blood_stained_glass
ctl wait 120 >/dev/null
info "$AX32" "$ALTAR_Y" 0
expect "the mage altar's tier" "$TIER" 2
reset_tanks "$AX32" "$ALTAR_Y" 0 0
seal_output "$AX32" "$ALTAR_Y" 0
ctl command "gamemode creative" >/dev/null
ctl wait 4 >/dev/null
say "neovitae lp $AX32 $ALTAR_Y 0 1000"
settle
info "$AX32" "$ALTAR_Y" 0
expect "the tank before the air scribe craft" "$LP" 1000
expect "the zero-ghast-tear control's slot" "$SLOT" empty
say "neovitae insert $AX32 $ALTAR_Y 0 minecraft:ghast_tear"
settle
ctl wait "$SCRIBE_CRAFT_TICKS" >/dev/null
info "$AX32" "$ALTAR_Y" 0
AIR_TOOL_SLOT=$SLOT
expect "the air scribe tool" "$AIR_TOOL_SLOT" "neovitae:air_scribe_tool x1"
expect "the tank after the air scribe craft" "$LP" 0
expect "the progress after the air scribe craft" "$PROGRESS" 0
echo "  the ghast tear became Inscription Tool: Air, 1,000 LP spent in 200 ticks"
# The carried item registers: hold one and find it in the inventory.
hold neovitae:air_scribe_tool
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:air_scribe_tool")] | length >= 1' >/dev/null \
    || fail "the air scribe tool item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
echo "  the Inscription Tool: Air registers"
ctl look-at-block "$AX32" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot au-tool

# The minTier differential: the same insert on the apprentice ring matches no
# recipe (minTier 2), so the ghast tear stays in the slot and the 1,000 LP is
# never drawn.
AX33=$((X0 + 456))
ctl command "execute in minecraft:the_end run tp @s $((AX33 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX33" "$ALTAR_Y" 0
ring "$AX33" "$ALTAR_Y" 0 neovitae:rune_capacity
info "$AX33" "$ALTAR_Y" 0
expect "the apprentice ring's tier" "$TIER" 1
reset_tanks "$AX33" "$ALTAR_Y" 0 0
seal_output "$AX33" "$ALTAR_Y" 0
say "neovitae lp $AX33 $ALTAR_Y 0 1000"
settle
say "neovitae insert $AX33 $ALTAR_Y 0 minecraft:ghast_tear"
settle
ctl wait 40 >/dev/null
info "$AX33" "$ALTAR_Y" 0
expect "the apprentice altar's slot" "$SLOT" "minecraft:ghast_tear x1"
expect "the apprentice altar's progress" "$PROGRESS" 0
expect "the apprentice altar's tank" "$LP" 1000
echo "  at tier 1 the same ghast tear stays an item: progress $PROGRESS, lp $LP"
ctl look-at-block "$AX33" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot au-apprentice

# ---------------------------------------------------------------------------
# The tenebrae_tool altar recipe (AV)
# ---------------------------------------------------------------------------

echo "== AV: the Inscription Tool: Tenebrae recipe needs the master tier =="
# recipe/ara_vitae/tenebrae_tool.json: the c:storage_blocks/coal tag in,
# neovitae:tenebrae_scribe_tool out (count 1), 2,000 LP at 20 a tick - exactly
# 100 ticks - drain 10, minTier 3. A fresh master altar, and the tank holds
# exactly the 2,000 the craft needs. The pin's built-in convention tag
# c:storage_blocks/coal resolves minecraft:coal_block (horizon-core/src/
# convention_tags.rs:44), which the craft itself proves.
AX34=$((X0 + 480))
ctl command "execute in minecraft:the_end run tp @s $((AX34 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX34 - 14)) 100 -14 $((AX34 + 22)) 100 14 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX34 - 14)) 101 -14 $((AX34 + 22)) 108 14 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX34" "$ALTAR_Y" 0
master_runes "$AX34" "$ALTAR_Y" 0 neovitae:rune_blank
mage_caps "$AX34" "$ALTAR_Y" 0 neovitae:blood_stained_glass
master_caps "$AX34" "$ALTAR_Y" 0 neovitae:bloodstone_brick
ctl wait 120 >/dev/null
info "$AX34" "$ALTAR_Y" 0
expect "the master altar's tier" "$TIER" 3
reset_tanks "$AX34" "$ALTAR_Y" 0 0
seal_output "$AX34" "$ALTAR_Y" 0
ctl command "gamemode creative" >/dev/null
ctl wait 4 >/dev/null
say "neovitae lp $AX34 $ALTAR_Y 0 2000"
settle
info "$AX34" "$ALTAR_Y" 0
expect "the tank before the tenebrae scribe craft" "$LP" 2000
expect "the zero-coal-block control's slot" "$SLOT" empty
say "neovitae insert $AX34 $ALTAR_Y 0 minecraft:coal_block"
settle
ctl wait "$TENEBRAE_CRAFT_TICKS" >/dev/null
info "$AX34" "$ALTAR_Y" 0
TENEBRAE_TOOL_SLOT=$SLOT
expect "the tenebrae scribe tool" "$TENEBRAE_TOOL_SLOT" "neovitae:tenebrae_scribe_tool x1"
expect "the tank after the tenebrae scribe craft" "$LP" 0
expect "the progress after the tenebrae scribe craft" "$PROGRESS" 0
echo "  the coal block became Inscription Tool: Tenebrae, 2,000 LP spent in 100 ticks"
# The carried item registers: hold one and find it in the inventory.
hold neovitae:tenebrae_scribe_tool
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:tenebrae_scribe_tool")] | length >= 1' >/dev/null \
    || fail "the tenebrae scribe tool item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
echo "  the Inscription Tool: Tenebrae registers"
ctl look-at-block "$AX34" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot av-tool

# The minTier differential: the same insert on the mage ring matches no
# recipe (minTier 3), so the coal block stays in the slot and the 2,000 LP is
# never drawn.
AX35=$((X0 + 500))
ctl command "execute in minecraft:the_end run tp @s $((AX35 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX35 - 14)) 100 -14 $((AX35 + 22)) 100 14 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX35 - 14)) 101 -14 $((AX35 + 22)) 108 14 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX35" "$ALTAR_Y" 0
mage_runes "$AX35" "$ALTAR_Y" 0 neovitae:rune_blank
mage_caps "$AX35" "$ALTAR_Y" 0 neovitae:blood_stained_glass
ctl wait 120 >/dev/null
info "$AX35" "$ALTAR_Y" 0
expect "the mage ring's tier" "$TIER" 2
reset_tanks "$AX35" "$ALTAR_Y" 0 0
seal_output "$AX35" "$ALTAR_Y" 0
say "neovitae lp $AX35 $ALTAR_Y 0 2000"
settle
say "neovitae insert $AX35 $ALTAR_Y 0 minecraft:coal_block"
settle
ctl wait 40 >/dev/null
info "$AX35" "$ALTAR_Y" 0
expect "the mage altar's slot" "$SLOT" "minecraft:coal_block x1"
expect "the mage altar's progress" "$PROGRESS" 0
expect "the mage altar's tank" "$LP" 2000
echo "  at tier 2 the same coal block stays a block: progress $PROGRESS, lp $LP"
ctl look-at-block "$AX35" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot av-mage

# ---------------------------------------------------------------------------
# The teleposer_focus altar recipe (AW)
# ---------------------------------------------------------------------------

echo "== AW: the Teleposer Focus recipe needs the mage tier =="
# recipe/ara_vitae/teleposer_focus.json: one ender eye in,
# neovitae:teleposer_focus out (count 1), 2,000 LP at 10 a tick - exactly 200
# ticks - drain 10, minTier 2. A fresh mage altar, and the tank holds exactly
# the 2,000 the craft needs.
AX36=$((X0 + 512))
ctl command "execute in minecraft:the_end run tp @s $((AX36 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX36 - 14)) 100 -14 $((AX36 + 22)) 100 14 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX36 - 14)) 101 -14 $((AX36 + 22)) 108 14 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX36" "$ALTAR_Y" 0
mage_runes "$AX36" "$ALTAR_Y" 0 neovitae:rune_blank
mage_caps "$AX36" "$ALTAR_Y" 0 neovitae:blood_stained_glass
ctl wait 120 >/dev/null
info "$AX36" "$ALTAR_Y" 0
expect "the mage altar's tier" "$TIER" 2
reset_tanks "$AX36" "$ALTAR_Y" 0 0
seal_output "$AX36" "$ALTAR_Y" 0
ctl command "gamemode creative" >/dev/null
ctl wait 4 >/dev/null
say "neovitae lp $AX36 $ALTAR_Y 0 2000"
settle
info "$AX36" "$ALTAR_Y" 0
expect "the tank before the teleposer focus craft" "$LP" 2000
expect "the zero-ender-eye control's slot" "$SLOT" empty
say "neovitae insert $AX36 $ALTAR_Y 0 minecraft:ender_eye"
settle
ctl wait "$TELEPOSER_FOCUS_CRAFT_TICKS" >/dev/null
info "$AX36" "$ALTAR_Y" 0
TELEPOSER_FOCUS_SLOT=$SLOT
expect "the teleposer focus" "$TELEPOSER_FOCUS_SLOT" "neovitae:teleposer_focus x1"
expect "the tank after the teleposer focus craft" "$LP" 0
expect "the progress after the teleposer focus craft" "$PROGRESS" 0
echo "  the ender eye became a Teleposer Focus, 2,000 LP spent in 200 ticks"
# The carried item registers: hold one and find it in the inventory.
hold neovitae:teleposer_focus
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:teleposer_focus")] | length >= 1' >/dev/null \
    || fail "the teleposer focus item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
echo "  the Teleposer Focus registers"
ctl look-at-block "$AX36" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot aw-focus

# The minTier differential: the same insert on the apprentice ring matches no
# recipe (minTier 2), so the ender eye stays in the slot and the 2,000 LP is
# never drawn.
AX37=$((X0 + 528))
ctl command "execute in minecraft:the_end run tp @s $((AX37 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX37" "$ALTAR_Y" 0
ring "$AX37" "$ALTAR_Y" 0 neovitae:rune_capacity
info "$AX37" "$ALTAR_Y" 0
expect "the apprentice ring's tier" "$TIER" 1
reset_tanks "$AX37" "$ALTAR_Y" 0 0
seal_output "$AX37" "$ALTAR_Y" 0
say "neovitae lp $AX37 $ALTAR_Y 0 2000"
settle
say "neovitae insert $AX37 $ALTAR_Y 0 minecraft:ender_eye"
settle
ctl wait 40 >/dev/null
info "$AX37" "$ALTAR_Y" 0
expect "the apprentice altar's slot" "$SLOT" "minecraft:ender_eye x1"
expect "the apprentice altar's progress" "$PROGRESS" 0
expect "the apprentice altar's tank" "$LP" 2000
echo "  at tier 1 the same ender eye stays an item: progress $PROGRESS, lp $LP"
ctl look-at-block "$AX37" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot aw-apprentice

# ---------------------------------------------------------------------------
# The enhanced_teleposer_focus altar recipe (AX)
# ---------------------------------------------------------------------------

echo "== AX: the Enhanced Teleposer Focus recipe needs the master tier =="
# recipe/ara_vitae/enhanced_teleposer_focus.json: one teleposer focus in,
# neovitae:enhanced_teleposer_focus out (count 1), 10,000 LP at 20 a tick -
# exactly 500 ticks - drain 10, minTier 3. A fresh master altar, and the tank
# holds exactly the 10,000 the craft needs.
AX38=$((X0 + 544))
AX39=$((X0 + 560))
ctl command "execute in minecraft:the_end run tp @s $((AX38 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX38 - 14)) 100 -14 $((AX39 + 22)) 100 14 minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run fill $((AX38 - 14)) 101 -14 $((AX39 + 22)) 108 14 minecraft:air" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX38" "$ALTAR_Y" 0
master_runes "$AX38" "$ALTAR_Y" 0 neovitae:rune_blank
mage_caps "$AX38" "$ALTAR_Y" 0 neovitae:blood_stained_glass
master_caps "$AX38" "$ALTAR_Y" 0 neovitae:bloodstone_brick
ctl wait 120 >/dev/null
info "$AX38" "$ALTAR_Y" 0
expect "the master altar's tier" "$TIER" 3
reset_tanks "$AX38" "$ALTAR_Y" 0 0
seal_output "$AX38" "$ALTAR_Y" 0
ctl command "gamemode creative" >/dev/null
ctl wait 4 >/dev/null
say "neovitae lp $AX38 $ALTAR_Y 0 10000"
settle
info "$AX38" "$ALTAR_Y" 0
expect "the tank before the enhanced teleposer focus craft" "$LP" 10000
expect "the zero-teleposer-focus control's slot" "$SLOT" empty
hold neovitae:teleposer_focus
say "neovitae insert $AX38 $ALTAR_Y 0 neovitae:teleposer_focus"
settle
ctl wait "$ENHANCED_TELEPOSER_FOCUS_CRAFT_TICKS" >/dev/null
info "$AX38" "$ALTAR_Y" 0
ENHANCED_TELEPOSER_FOCUS_SLOT=$SLOT
expect "the enhanced teleposer focus" "$ENHANCED_TELEPOSER_FOCUS_SLOT" "neovitae:enhanced_teleposer_focus x1"
expect "the tank after the enhanced teleposer focus craft" "$LP" 0
expect "the progress after the enhanced teleposer focus craft" "$PROGRESS" 0
echo "  the teleposer focus became an Enhanced Teleposer Focus, 10,000 LP spent in 500 ticks"
# The carried item registers: hold one and find it in the inventory.
hold neovitae:enhanced_teleposer_focus
ctl inventory | jq -e '[.hotbar[], .main[] | select(.item == "neovitae:enhanced_teleposer_focus")] | length >= 1' >/dev/null \
    || fail "the enhanced teleposer focus item did not register: $(ctl inventory | jq -c '{hotbar,main}')"
echo "  the Enhanced Teleposer Focus registers"
ctl look-at-block "$AX38" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ax-focus

# The minTier differential: the same insert on the mage altar matches no
# recipe (minTier 3), so the plain focus stays in the slot and the 10,000 LP
# is never drawn.
ctl command "execute in minecraft:the_end run tp @s $((AX39 - 2)).5 $ALTAR_Y 0.5" >/dev/null
ctl wait 6 >/dev/null
place_altar "$AX39" "$ALTAR_Y" 0
mage_runes "$AX39" "$ALTAR_Y" 0 neovitae:rune_blank
mage_caps "$AX39" "$ALTAR_Y" 0 neovitae:blood_stained_glass
ctl wait 120 >/dev/null
info "$AX39" "$ALTAR_Y" 0
expect "the mage altar's tier" "$TIER" 2
reset_tanks "$AX39" "$ALTAR_Y" 0 0
seal_output "$AX39" "$ALTAR_Y" 0
say "neovitae lp $AX39 $ALTAR_Y 0 10000"
settle
hold neovitae:teleposer_focus
say "neovitae insert $AX39 $ALTAR_Y 0 neovitae:teleposer_focus"
settle
ctl wait 40 >/dev/null
info "$AX39" "$ALTAR_Y" 0
expect "the mage altar's slot" "$SLOT" "neovitae:teleposer_focus x1"
expect "the mage altar's progress" "$PROGRESS" 0
expect "the mage altar's tank" "$LP" 10000
echo "  at tier 2 the same focus stays an item: progress $PROGRESS, lp $LP"
ctl look-at-block "$AX39" "$ALTAR_Y" 0 up >/dev/null || true
ctl wait 10 >/dev/null
shot ax-mage

if [ "$SELFTEST" = 1 ]; then
    # The hosted workflow accepts a non-zero inverted leg only when the log
    # carries this exact marker: a leg that fails elsewhere is retried, never
    # accepted.
    echo "(selftest, must fail) asserting the Enhanced Teleposer Focus craft never landed"
    expect "the inverted enhanced teleposer focus slot" "$ENHANCED_TELEPOSER_FOCUS_SLOT" "neovitae:teleposer_focus x1"
fi

echo "PASS: an altar placed from its item is tier 0 with 10,000 LP, eight runes make it an apprentice altar whose four upgrade runes give 18,000 LP, a diamond goes into its slot, a creative orb fills its room, a survival orb pays exactly 200 LP for 2 health, the altar crafts the weak orb at 2,000 LP in 200 ticks, an empty hand takes the orb back, an orb out of range pays nothing, LP overflowed into the reserve moves back into the main tank, four speed runes finish the orb inside 130 ticks where the capacity ring is still working, the self-sacrifice runes raise the same orb click from 200 to 280 LP, a dry altar bleeds 2 progress a tick, one efficiency rune halves that drain to 1, a short tier-0 altar leeches only the nearby orbless player for whole 200-LP credits, a bucket fills the altar's input tank which the altar moves through its main tank into the output tank on its own tick period, acceleration runes shorten that period and dislocation runes widen each step, a bucket on a bare block stays in the hand, the charging rune stores LP into the altar's charging tank while it is idle, up to its cap, which a craft spends before the main tank, a comparator beside the altar reads the main tank into one dust's power and a lamp (0 at empty, 8 at half, 15 only at full), a completed craft pulses one dust beside an altar standing on a redstone lamp to power 15 for a tick and 0 after it while the same craft on stone never pulses, and the reinforced rune family registers all eight twins: four reinforced capacity runes make a 26,000 LP tank, four reinforced augmented ones 17,834, four reinforced speed runes finish the 2,000 LP orb inside 100 ticks (the base ring needs 112), and four reinforced self-sacrifice runes credit 360 LP for the same 2-health click, and the mage tier forms from twenty-four runes and four blood-stained-glass capstones (57,999 LP with 24 capacity runes) while the apprentice ring leaves its tier-2 recipe inert, and the master tier forms from fifty-two runes, the t3 capstones and four bloodstone-brick t4 capstones (113,999 LP with 52 capacity runes) with the layout descending 3/3 (one t4 capstone missing reads the mage's 2, one t3 as well the apprentice's 1), and the archmage tier forms from a hundred runes, the t3/t4 capstones and four hellforged-block t5 capstones (210,000 LP with 100 capacity runes) with its layout descending 4/4 (one t5 capstone missing reads the master's 3, one t4 as well the mage's 2), and the transcendent tier forms from a hundred and seventy-two runes, the t3/t4/t5 capstones, thirty-six optional pillar positions and four crystal-cluster t6 capstones (354,000 LP with 172 capacity runes) with its layout descending 5/5 (one t6 capstone missing reads the archmage's 4, one t5 as well the master's 3), and the transcendent orb recipe turns a crystal cluster into a transcendent orb at exactly 200,000 LP (2,000 ticks at 100 a tick, the tank at 0) on the tier-5 altar, where the tier-4 altar leaves the cluster working with no progress, and the bucket_life altar recipe turns an empty bucket into an Essentia Vitae bucket at exactly 1,000 LP (the tank at 0), whose use on the altar returns the 1,000 mB to the input tank, and the archmage orb recipe turns a hellforged block into an archmage orb at exactly 80,000 LP (1,600 ticks at 50 a tick, the tank at 0) on the tier-4 altar, where the master ring leaves the block working with no progress, and the apprentice orb recipe turns a redstone block into an apprentice orb at exactly 5,000 LP (1,000 ticks at 5 a tick, the tank at 0) on the apprentice ring, where the weak altar leaves the block working with no progress, and the magician orb recipe turns a gold block into a magician orb at exactly 25,000 LP (1,250 ticks at 20 a tick, the tank at 0) on the mage altar, where the apprentice ring leaves the block working with no progress, and the master orb recipe turns a weak blood shard into a master orb at exactly 40,000 LP (1,334 ticks at 30 a tick, the tank at 0) on the master altar, where the mage ring leaves the shard working with no progress, and the blood pearl recipe turns an ender pearl into a blood pearl at exactly 500 LP (100 ticks at 5 a tick, the tank at 0) on the apprentice ring, where the weak altar leaves the pearl working with no progress, and the alchemy flask recipe turns a glass bottle into an alchemy flask at exactly 4,000 LP (800 ticks at 5 a tick, the tank at 0) on the apprentice ring, where the weak altar leaves the bottle working with no progress, and the spikes recipe turns an iron bars into spikes at exactly 500 LP (100 ticks at 5 a tick, the tank at 0) on the apprentice ring, where the weak altar leaves the bars working with no progress, and the spikes block and item register (placed and read back, held and read back), and the spikes block sticks and hurts what stands in it (a cow's first contact drops it from 10 to exactly 8 health) while the same cow on stone keeps its 10, skips dropped items (and the count reads 0 once one is destroyed), and retracts when the block behind it is removed while a backed one stays, and the spike trap extends spikes when powered and retracts them when not, and a chicken killed on its spikes credits the altar within 16 blocks 9 EV a hit (18 for its two hits) while the same death credits nothing with the trap inactive or absent, and four sacrifice runes raise that chicken kill from 18 to 24 LP (12 a hit) while the bare ring stays 18, and the spike_trap item is held and its loot table gives one, and the orb runes raise the orb capacity modifier (0.2 a rune, 0.4 reinforced, four plain runes 0.8) without touching the altar's LP tank, and a full altar fills a carried Novicius orb to its 4,000 mB capacity (an emptied orb reads 0, one survival click pays 200) while a stick is refused by the orb readout, and a bound orb in the altar's slot drains its 4,000 mB into the altar's tank while an unbound orb in the same slot keeps both, and the altar crafts again after the orb left, and the Blood Lantern recipe turns a soul lantern into the carried Blood Lantern at 1,500 LP (300 ticks at 5 a tick, the tank at 0) while the same insert on a dry altar keeps the soul lantern and bleeds its progress at 2 a tick, and the carried Blood Lantern block places and reads back and its item registers, and a Blood Lantern wards a cow's summon 2 and exactly 16 Manhattan blocks away while the same summon with no lantern, 32 blocks away, a zombie at 2 blocks, or after the lantern broke spawns, and a Demon Lantern wards a cow's summon 2 blocks away only while unpowered: a redstone block beside it lets the same cow spawn, while a Blood Lantern beside that same redstone block still wards it, and the Sands of Vitae recipe turns one soul sand into one Sands of Vitae at exactly 250 LP (50 ticks at 5 a tick, the tank at 0) on a fresh tier-0 altar, while the same insert on a dry altar keeps the soul sand and bleeds its progress at 1 a tick, and the carried Sands of Vitae block places and reads back and its item registers, and the Blood, Sweat and Tears recipe turns one cat music disc into the carried disc at exactly 2,000 LP (400 ticks at 5 a tick, the tank at 0) on the tier-5 altar, while the same insert on a tier-0 altar keeps the disc and its 500 LP (minTier 5), and the crafted disc plays in a jukebox (has_record true, the comparator beside it reading the carried song's comparator output 1), and the water_tool altar recipe turns one lapis block into the carried Inscription Tool: Water at exactly 1,000 LP (200 ticks at 5 a tick, the tank at 0) on the mage altar, while the same insert on the apprentice ring keeps the lapis block and its 1,000 LP (minTier 2), and the earth_tool altar recipe turns one obsidian into the carried Inscription Tool: Earth at exactly 1,000 LP (200 ticks at 5 a tick, the tank at 0) on the mage altar, while the same insert on the apprentice ring keeps the obsidian and its 1,000 LP (minTier 2), and the fire_tool altar recipe turns one magma cream into the carried Inscription Tool: Fire at exactly 1,000 LP (200 ticks at 5 a tick, the tank at 0) on the mage altar, while the same insert on the apprentice ring keeps the magma cream and its 1,000 LP (minTier 2), and the air_tool altar recipe turns one ghast tear into the carried Inscription Tool: Air at exactly 1,000 LP (200 ticks at 5 a tick, the tank at 0) on the mage altar, while the same insert on the apprentice ring keeps the ghast tear and its 1,000 LP (minTier 2), and the tenebrae_tool altar recipe turns one coal block (the pin's built-in c:storage_blocks/coal tag) into the carried Inscription Tool: Tenebrae at exactly 2,000 LP (100 ticks at 20 a tick, the tank at 0) on the master altar, while the same insert on the mage ring keeps the coal block and its 2,000 LP (minTier 3), and the teleposer_focus altar recipe turns one ender eye into the carried Teleposer Focus at exactly 2,000 LP (200 ticks at 10 a tick, the tank at 0) on the mage altar, while the same insert on the apprentice ring keeps the ender eye and its 2,000 LP (minTier 2), and the enhanced_teleposer_focus altar recipe turns one Teleposer Focus into the carried Enhanced Teleposer Focus at exactly 10,000 LP (500 ticks at 20 a tick, the tank at 0) on the master altar, while the same insert on the mage altar keeps the plain focus with progress 0 and its 10,000 LP (minTier 3)"
