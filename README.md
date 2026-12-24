# Neo Vitae for Horizon

A clean-room Horizon port of **Neo Vitae 1.1.51** (`breakinblocks/NeoVitae`,
MIT), Minecraft 26.4.1. So far it brings **the Ara Vitae blood altar** up as far as
the transcendent tier, with a growing family of altar runes, the altar's LP tank
and crafting loop, and the Novicius Orb of Vitae that fills it.

## What works

- **Ara Vitae** (`neovitae:ara_vitae`): a block entity with a 10,000 × capacity
  modifier LP tank (millibuckets), a 1,000 × modifier I/O tank and a × 20 reserve.
- **Structure tiers**: the altar alone is tier 0; the altar plus eight runes at
  `y-1` is tier 1 (apprentice); twenty-four runes (the eight at `y-1` and
  sixteen at `y-2`) plus four `blood_stained_glass` capstones at `y+1` is tier 2
  (mage); fifty-two runes (the mage's plus twenty-eight at `y-3`) plus four
  `bloodstone_brick` capstones at `y+2` is tier 3 (master); a hundred runes
  (the master's plus forty-eight at `y-4`) plus four `hellforged_block`
  capstones at `y-4` is tier 4 (archmage); a hundred and seventy-two runes
  (the archmage's plus seventy-two at `y-5`) plus four crystal-cluster
  capstones at `y+3` is tier 5 (transcendent). The tier is
  revalidated every 5 s, and every rune position of the matched layout is
  scanned, as upstream does: at mage, 24 capacity runes make a **57,999 LP**
  tank (10,000 × 5.8, the f32 sum truncating as upstream casts); at master, 52
  make **113,999 LP** (10,000 × 11.399995); at archmage, 100 make **210,000 LP**;
  at transcendent, 172 make **354,000 LP**.
- **Mage tier**: the first tier above apprentice - a blood-stained-glass
  capstone ring, the mage layout's optional pillar positions, and the jar's
  first `minTier` 2 recipe (a ghast tear into the altar draws 1,000 LP at 5 a
  tick; the apprentice altar leaves it inert).
- **Master tier**: the full ring - the mage's twenty-four runes and t3
  capstones, twenty-eight more runes at `y-3` and four `bloodstone_brick`
  capstones at `y+2`. One missing t4 capstone reads as the mage's tier 2, and
  one missing t3 capstone as well as the apprentice's 1.
- **Archmage tier**: the master's ring with its t3/t4 capstones, forty-eight
  more runes at `y-4` and four `hellforged_block` t5 capstones on the `y-4`
  axes. One missing t5 capstone reads as the master's tier 3, and one missing
  t4 capstone as well as the mage's 2.
- **Transcendent tier**: the archmage's ring with its t3/t4/t5 capstones,
  seventy-two more runes at `y-5`, twenty-eight more optional pillar positions
  and four crystal-cluster t6 capstones at `y+3` on the radius-twelve axes. One
  missing t6 capstone reads as the archmage's tier 4, and one missing t5
  capstone as well as the master's 3. The Crystal Cluster and Crystal Cluster
  Brick blocks are carried, and each gives an enchanting table 15 power.
- **Capacity Runes** (`neovitae:rune_capacity`, `neovitae:rune_capacity_augmented`):
  +0.2 additive and × 1.075 compounding capacity. Four capacity runes on an
  apprentice altar: **18,000 LP** (an altar with no runes: 10,000).
- **Speed Rune** (`neovitae:rune_speed`): +0.2 additive to the altar's crafting
  speed. Four speed runes draw `10 × 1.8 = 18` LP a tick, so the 2,000 LP orb is
  done in 112 ticks where it takes 200 without them.
- **Self-Sacrifice Rune** (`neovitae:rune_sacrifice_self`): +0.1 additive to the
  LP an orb's self-sacrifice credits. The same 2-health click pays 200 LP bare
  and 20 more a rune: 280 LP with four, each reinforced rune worth 0.2.
- **Sacrifice Rune** (`neovitae:rune_sacrifice`): +0.1 additive to the EV a
  spike-trap kill credits (`addSacrificeEV(ev, true)`), 0.2 for the reinforced
  rune. A chicken hit is 9 EV, so four runes make it 12 and its two-hit death
  credits **24 LP** where the bare altar credits 18.
- **Efficiency Rune** (`neovitae:rune_efficiency`): × 0.85 to the progress a dry
  altar bleeds back (× 0.7225 for the reinforced rune, compounding). A recipe
  with `drainSpeed` 2 loses 2 progress a tick bare and `(int)(2 × 0.85) = 1` with
  one efficiency rune.
- **Acceleration Rune** (`neovitae:rune_acceleration`): shortens the altar's
  operation period, `max(1, 20 − 1 a rune)` ticks (the reinforced rune is 2).
  Four runes make the 20-tick rhythm 16.
- **Dislocation Rune** (`neovitae:rune_dislocation`): multiplies the altar's fluid
  I/O step, `20 × 1.2` mB a rune compounding (1.44 for the reinforced one). Four
  runes move `(int)(20 × 2.0736) = 41` mB a step.
- **Charging Rune** (`neovitae:rune_charging`) and the altar's **charging tank**: while
  the altar is idle, every transfer period stores `10 × runes × (1 + speed/2)` LP from
  the main tank into a charging tank of `1,000 × max(0.5 × capacity, 1) × runes` mB
  (`AraVitaeTile.tickFluidTransfer`). A craft spends that tank before the main one, so
  pre-charged LP is transmuted instantly; four runes hold 4,000 mB and store 40 a step.
- **Fluid I/O** (`neovitae:essentia_vitae` and its bucket): the altar's block
  entity carries two fluid tanks in its saved `fluids` list, an input a vessel
  fills and an output it drains. Every tick period the altar moves the input into
  its LP main tank and the main tank into the output (`AraVitaeTile.tickFluidTransfer`).
  A full `essentia_vitae_bucket` used on the altar fills the input; an empty bucket
  drains the output; either is exchanged in the hand (a creative player keeps theirs).
- **Bootstrap leech**: while a tier-0 recipe is short of LP, the altar drains
  nearby players every 5 ticks (`AraVitaeTile.leechNearbyPlayers`): a survival
  player in its 4-block box, above 3 health and carrying no blood orb loses
  **1 health**, credited as `ceil(lost) × 100 × 2` LP (200 a point, raised by
  self-sacrifice runes). An orb holder or a player outside the box is untouched.
- **Crafting**: a right click puts one item in the altar's slot; the altar draws
  LP a tick up to the recipe's cost and leaves the result. The jar's own numbers:
  a diamond (`#c:gems/diamond`) becomes a **Novicius Orb of Vitae** for **2,000 LP**
  at 10 LP a tick (200 ticks), faster with speed runes; cobblestone becomes
  cobbled deepslate for 50 LP; a soul lantern becomes the carried **Blood
  Lantern** for **1,500 LP** at 5 a tick (300 ticks; its `drainSpeed` 2 bleeds
  progress back when the altar runs dry, slower with efficiency runes); an
  empty bucket becomes an **Essentia Vitae bucket** for
  **1,000 LP** at 5 a tick - the altar fills the bucket the fluid path otherwise
  only exchanges in the hand; a crystal cluster becomes a **Divinus Orb of
  Vitae** for **200,000 LP** at 100 a tick (2,000 ticks, `minTier` 5): the first
  recipe the transcendent altar alone can craft; a hellforged block becomes
  a **Dominus Orb of Vitae** for **80,000 LP** at 50 a tick (1,600 ticks,
  `minTier` 4): the first recipe the archmage altar alone can craft; and a
  redstone block (`#c:storage_blocks/redstone`) becomes a **Discipulus Orb of
  Vitae** for **5,000 LP** at 5 a tick (1,000 ticks, `minTier` 1) on the
  apprentice ring; and a gold block (`#c:storage_blocks/gold`) becomes a
  **Veneficus Orb of Vitae** for **25,000 LP** at 20 a tick (1,250 ticks,
  `minTier` 2) on the mage ring; and a weak blood shard becomes a **Magus Orb
  of Vitae** for **40,000 LP** at 30 a tick (1,334 ticks, `minTier` 3) on the
  master ring; and an ender pearl becomes a **Blood Pearl** for **500 LP** at
  5 a tick (100 ticks, `minTier` 1) on the apprentice ring - the first recipe
  whose input is a plain vanilla item; and a glass bottle becomes an
  **Alchemy Flask** for **4,000 LP** at 5 a tick (800 ticks, `minTier` 1) on
  the apprentice ring; and an iron bars becomes **Spikes** for **500 LP** at
  5 a tick (100 ticks, `minTier` 1) on the apprentice ring; and a soul sand
  becomes the **Sands of Vitae** for **250 LP** at 5 a tick (50 ticks,
  `minTier` 0).
- **The Spikes block** (`neovitae:spikes`): an entity walking into it is stuck
  (`0.55/0.20/0.55`) and hurt for **2**; a dropped item is skipped, as
  upstream's `EntityType.ITEM` return does. The hurt carries the pin's generic
  damage kind (an inside write cannot name a damage type). Removing the block
  behind the spikes retracts it.
- **The Blood Lantern** (`neovitae:blood_lantern`) and the **Demon Lantern**
  (`neovitae:demon_lantern`): the altar's soul-lantern recipe output (the Blood
  Lantern) and the warding's second lantern, both carried as lantern blocks (a
  `soul_lantern` template with their animated flame textures) and items. The
  Demon Lantern keeps the jar's light 0 (its glow is the model's own face
  light). The jar's warding handler is ported: a non-monster spawn within
  **Manhattan 16 blocks** of a Blood Lantern is refused (monsters,
  chunk-generation spawns and the mod's dungeon dimension excepted), and a
  Demon Lantern blocks the same spawns only while it is **unpowered** and its
  weak-power area is loaded (a redstone block beside it stops the warding),
  with the lantern index rebuilt from loaded chunks and updated on
  place/unload.
- **The Sands of Vitae** (`neovitae:sands_of_vitae`): the altar's soul-sand
  recipe output, carried as a block and item. Players collide with it as with a
  full block while every other entity passes through, as the jar's
  `SandsOfVitaeBlock.getCollisionShape` does (a `minecraft:stone` template with
  an entity-context collision table).
- **The Blood, Sweat and Tears record** (`neovitae:blood_sweat_and_tears`): the
  altar's tier-5 disc recipe output - any `minecraft:creeper_drop_music_discs`
  tag member becomes the record for **2,000 LP** at 5 a tick (400 ticks,
  `minTier` 5) - carried as an item with the jar's model and texture and a
  `minecraft:jukebox_playable` component naming the carried
  `jukebox_song/blood_sweat_and_tears.json` (206 s, comparator output 1), so a
  jukebox plays it.
- **The Inscription Tool: Water** (`neovitae:water_scribe_tool`): the mage
  altar's recipe output - one `c:storage_blocks/lapis` tag member (a lapis
  block) becomes the tool for **1,000 LP** at 5 a tick (200 ticks, `minTier` 2,
  drain 5) - carried as an item with the jar's model and texture. Its
  inscription behaviour (writing rune types into ritual stones) is not ported
  (the ritual-stone family is a gap).
- **The Spike Trap** (`neovitae:spike_trap`): a block entity with a `facing` and
  an `active` state. It follows the redstone signal (`active = hasNeighborSignal`)
  and, while active, extends `neovitae:spikes` into the block it faces; unpowered
  it retracts them. A spikes kill in front of an active trap credits the EV to
  an Ara Vitae within **16 blocks** (`SpikeTrapBlockEntity.onSpikeKill` →
  `AraVitaeTile.addSacrificeEV`): a chicken's two hits credit **9 LP each**
  (`(int)(15 × 2.0 × 0.325)`), the sacrifice values coming from the carried
  `entity_sacrifice_value` data map (25 a damage for an entity it does not name).
- **The orb**: right-click it within 5 blocks of an altar. The first right click
  binds it to you (the jar's `neovitae:binding` component on `IBindable` items),
  and `/neovitae orb` then names its owner. Creative fills the
  altar's remaining room; survival pays **200 LP for 2 health** (the jar's
  `self_sacrifice_conversion` of 100). Every Orb of Vitae also has its own
  Essentia Vitae tank from the jar's `blood_orb_stats.json` (`fluidCapacity`:
  4,000 mB for the Novicius, 14,000 for the Divinus): when the altar is full the
  sacrifice goes into the orb instead, up to its capacity. `/neovitae orb`
  reads the held orb's tank and `/neovitae orb <amount>` sets it (upstream's
  `/neovitae setorbfill`). In the altar's slot a **bound** orb drains back into
  the altar's main tank at `fillRate × 10` mB a tick (20 for the Novicius)
  while the altar has 1,000 mB of room, as `AraVitaeTile.tickOrbFilling` does;
  an unbound orb is left alone. The Anima network the orbs also bind to is not
  ported (below).
- **Taking the result**: an empty-hand right click takes the stack back.
- **Comparator output**: a comparator beside the altar reads the main tank as
  `Mth.lerpDiscrete(main / capacity, 0, 15)` (`AraVitaeTile.analogSignal`,
  `AraVitaeBlock.getAnalogOutputSignal`): 0 at empty, 8 at half, 15 only at full,
  through the `has_analog_output`/`analog_output` BlockPart hooks.
- **Digital redstone signal**: the altar is a redstone signal source
  (`AraVitaeBlock.isSignalSource`), and a completed craft pulses a 15 signal for
  one tick when the block below is in the jar's `PULSE_ON_CRAFTING` tag (a
  redstone lamp or a note block), answered through the
  `is_signal_source`/`block_signal` BlockPart hooks; a dust beside the altar
  reads 15 on that tick and 0 after it.
- **Reinforced runes** (`neovitae:rune_2_*`): every carried rune's reinforced twin is
  a registered block and item of its own, and its stat is the base rune's doubled
  (or, for the multipliers, squared). Four reinforced capacity runes make a
  **26,000 LP** tank (`10,000 × (1 + 4 × 0.4)`), four reinforced augmented capacity
  runes 17,834, four reinforced speed runes finish the 2,000 LP orb in **77 ticks**
  (the base ring needs 112), and four reinforced self-sacrifice runes credit
  **360 LP** for the same 2-health click (the base ring 280).
- **Orb Rune** (`neovitae:rune_orb`): +0.2 to the orb's Anima capacity (0.4 for the
  reinforced rune), summed. The Anima network it sizes is not ported yet, so the
  stat is read out by `/neovitae altar` and nothing consumes it.
- **Harness readouts**: `/neovitae altar|lp|insert|insertheld|tank|orb` (upstream has only the
  `/neovitae setorbfill` half of the orb one).

## Installing

The one deliverable is `neovitae.hmod` — a native Horizon mod for
**api 0.2**, code **and** content in one flat package: `horizon-mod.toml`,
`Cargo.toml`, `src/` (the `impl mod_api::Hooks` and the pure `runtime`), and the
carried `assets/` and `data/`. Build it with
`cargo horizon-mod build` against the SDK the manifest pins
(`ee172b7b26ebc080a62d0914363e5e3c4de68c84`, mixins
`4b21053b491513f3991272cca1898e39889de06c`, game 26.4.1), after which
`cargo horizon-mod check neovitae.hmod` and
`cargo horizon-mod fits neovitae.hmod --build nightly` are the package checks.
The launcher compiles the native source against its own copy of the same build;
nothing else is installed.

## Package layout

| Path | What it is |
|---|---|
| `horizon-mod.toml` | the only manifest and identity (`id`, `version = 0.2.39`, `api = "0.2"`, `side`, `capabilities`, `[native]` pins) |
| `Cargo.toml` | one crate; its only dependency is `horizon-mod-api` from the fetched `.horizon/sdk/` |
| `src/lib.rs` | the one `#[mod_api::horizon_mod] impl Hooks` |
| `src/support.rs` | the glue: the altar's block entity, its slot, both clicks, the tick, the orb, the commands, the spikes block's Part and the spike trap's block and block entity |
| `src/runtime.rs` | the pure logic and its tests (the altar, tank, rune and crafting rules) |
| `assets/`, `data/` | the carried content (blockstates, models, textures, items, blocks, loot, tags, lang, creative tab, licence copies) |
| `tools/e2e.sh`, `tools/parse_info.py` | the in-game scenario and its readout parser (needs a launcher-built game) |
| `notes.md`, `FINDINGS.md`, `CONTENT.md`, `VALIDATION.md` | the port's record, the upstream behaviour, what was carried, and the ladder |

## Not in this slice

Anima/soul networks, rituals, sigils, Sentient
gear, the Athanor, Alchemy Table, Hellfire Forge and the crafting tree above
the altar. `notes.md` carries the full gap list; the slice is submitted
deliberately so the community can continue it.

## Licence

The original mod is MIT (`breakinblocks/NeoVitae`); this port keeps the MIT terms
and the upstream copyright. See `LICENSE` and `LICENSE-NOTICE.md` (both inside
the package) and `CONTENT.md` for what was carried.
