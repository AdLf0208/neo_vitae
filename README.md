# Neo Vitae for Horizon

A clean-room Horizon port of **Neo Vitae 1.1.51** (`breakinblocks/NeoVitae`,
MIT), Minecraft 26.3. So far it brings **the Ara Vitae blood altar** up as far as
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
  cobbled deepslate for 50 LP; a soul lantern starts the Blood Lantern (1,500 LP,
  its `drainSpeed` 2 bleeding progress back when the altar runs dry, slower with
  efficiency runes); an empty bucket becomes an **Essentia Vitae bucket** for
  **1,000 LP** at 5 a tick - the altar fills the bucket the fluid path otherwise
  only exchanges in the hand; a crystal cluster becomes a **Divinus Orb of
  Vitae** for **200,000 LP** at 100 a tick (2,000 ticks, `minTier` 5): the first
  recipe the transcendent altar alone can craft; and a hellforged block becomes
  a **Dominus Orb of Vitae** for **80,000 LP** at 50 a tick (1,600 ticks,
  `minTier` 4): the first recipe the archmage altar alone can craft.
- **The orb**: right-click it within 5 blocks of an altar. Creative fills the
  altar's remaining room; survival pays **200 LP for 2 health** (the jar's
  `self_sacrifice_conversion` of 100). The Divinus and Dominus Orbs are carried
  as their recipes' outputs; their own fluid/anima tank is a gap (below).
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
- **Harness readouts**: `/neovitae altar|lp|insert|tank` (upstream has no commands).

## Installing

The one deliverable is `neovitae.hmod` — a native Horizon mod for
**api 0.2**, code **and** content in one flat package: `horizon-mod.toml`,
`Cargo.toml`, `src/` (the `impl mod_api::Hooks` and the pure `runtime`), and the
carried `assets/` and `data/`. Build it with
`cargo horizon-mod build` against the SDK the manifest pins
(`7ec3f5b46c2cd06bff377e8080bffef3e7edff19`, mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3), after which
`cargo horizon-mod check neovitae.hmod` and
`cargo horizon-mod fits neovitae.hmod --build nightly` are the package checks.
The launcher compiles the native source against its own copy of the same build;
nothing else is installed.

## Package layout

| Path | What it is |
|---|---|
| `horizon-mod.toml` | the only manifest and identity (`id`, `version = 0.2.19`, `api = "0.2"`, `side`, `capabilities`, `[native]` pins) |
| `Cargo.toml` | one crate; its only dependency is `horizon-mod-api` from the fetched `.horizon/sdk/` |
| `src/lib.rs` | the one `#[mod_api::horizon_mod] impl Hooks` |
| `src/support.rs` | the glue: the altar's block entity, its slot, both clicks, the tick, the orb, the commands |
| `src/runtime.rs` | the pure logic and its tests (the altar, tank, rune and crafting rules) |
| `assets/`, `data/` | the carried content (blockstates, models, textures, items, blocks, loot, tags, lang, creative tab, licence copies) |
| `tools/e2e.sh`, `tools/parse_info.py` | the in-game scenario and its readout parser (needs a launcher-built game) |
| `notes.md`, `FINDINGS.md`, `CONTENT.md`, `VALIDATION.md` | the port's record, the upstream behaviour, what was carried, and the ladder |

## Not in this slice

The orb and sacrifice runes, Anima/soul networks, rituals, sigils, Sentient
gear, the Athanor, Alchemy Table, Hellfire Forge and the crafting tree above
the altar. `notes.md` carries the full gap list; the slice is submitted
deliberately so the community can continue it.

## Licence

The original mod is MIT (`breakinblocks/NeoVitae`); this port keeps the MIT terms
and the upstream copyright. See `LICENSE` and `LICENSE-NOTICE.md` (both inside
the package) and `CONTENT.md` for what was carried.
