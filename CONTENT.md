# `content/` — what is carried and what is written

> **0.2.36 (the water_tool altar recipe): `water_scribe_tool` is carried.** The
> jar's item model (111 B) and item texture (370 B) are carried byte-identical;
> a 26.3 item definition and a `horizon/item` registration (`minecraft:diamond`
> template, `max_stack_size` 1), the lang line ("Inscription Tool: Water") and
> the creative tab are written, plus the `c:storage_blocks/lapis` item tag
> (`minecraft:lapis_block`) the recipe's input names. The altar's `water_tool`
> recipe (a lapis-block tag member in, 1,000 LP at 5 a tick, drain 5, tier 2) is
> added to the runtime recipe table. The item's inscription behaviour (rune
> types on ritual stones) is not ported - the ritual-stone family is a gap -
> and the recipe's advancement is not carried.
>
> **0.2.35 (the Blood, Sweat and Tears disc): `blood_sweat_and_tears` is carried.** The
> jar's item model (115 B) and item texture (665 B) and its
> `jukebox_song/blood_sweat_and_tears.json` (202 B: sound_event
> `neovitae:bloodsweatandtears`, 206.0 s, comparator output 1) are carried
> byte-identical; a 26.3 item definition and a `horizon/item` registration
> (`minecraft:paper` template, `max_stack_size` 1, rarity rare, the
> `minecraft:jukebox_playable` component naming the song), the two lang lines
> ("Music Disc", "Saereth - Blood, Sweat & Tears") and the creative tab are
> written. The altar's `blood_sweat_and_tears_music` recipe (any
> `minecraft:creeper_drop_music_discs` member in, 2,000 LP at 5 a tick, drain 1,
> tier 5) is added to the runtime recipe table. The sound event has no ogg in
> the jar (and this port carries no sounds), and the recipe's advancement is
> not carried.
>
> **0.2.34 (the Sands of Vitae recipe): `sands_of_vitae` is carried.** The
> jar's blockstate, block model, item model and 743 B block texture are
> carried byte-identical; a 26.3 item definition and a `horizon/block`
> registration on the stone template (hardness 0.5, blast 0.5, soul sand
> sounds, MapColor red, no tool needed, its block item) with an
> entity-context collision table (a full block for players, empty for every
> other entity, as `SandsOfVitaeBlock.getCollisionShape`), a 26.3 loot table,
> the lang line ("Sands of Vitae") and the creative tab are written. The
> altar's `sands_of_vitae` recipe (soul sand in, 250 LP at 5 a tick, drain 1,
> tier 0) is added to the runtime recipe table. The jar's earthen-tag entry
> (the incense/tranquility family, not carried) and its advancement are not
> carried, and `isValidSpawn(false)` has no content key at this pin.
>
> **0.2.33 (the Demon Lantern): `demon_lantern` is carried.** The jar's
> blockstate, both block models, the item model, the animated block texture
> (438 B with its `.mcmeta`, frametime 8) and the item texture (233 B) are
> carried byte-identical; a 26.3 item definition and a `horizon/block`
> registration on the soul-lantern template (hardness 3.5, blast 3.5, light 0
> as upstream, tool required, lantern sounds, its block item), a 26.3 loot
> table, the lang line ("Demon Lantern"), the pickaxe tag and the creative tab
> are written. The spawn warding indexes it beside the Blood Lantern and
> accepts it only while unpowered with its weak-power area loaded. The jar's
> hellfire-forge recipe, advancement and guide entry are not carried, and the
> Demon Lantern's block entity (Anima upkeep, binding, monster amplification)
> is not ported.
>
> **0.2.32 (the Blood Lantern's spawn warding): no new content files.** The
> warding is code (`finalize_spawn` plus the lantern index); the
> `blood_lantern` block and item were carried at 0.2.31 and nothing in the
> jar's assets or data changes for it. The jar's demon lantern (the other
> lantern its handler wards with) is still not carried.
>
> **0.2.31 (the Blood Lantern's carried output): `blood_lantern` is carried.**
> The jar's blockstate (the hanging and standing variants), both block models,
> the item model, the animated block texture (461 B with its `.mcmeta`) and the
> item texture (231 B) are carried byte-identical; a 26.3 item definition and a
> `horizon/block` registration on the soul-lantern template (hardness 3.5,
> blast 3.5, tool required, lantern sounds, its block item), a 26.3 loot table,
> the lang line ("Blood Lantern"), the pickaxe tag and the creative tab are
> written. The altar's carried `blood_lantern` recipe (a soul lantern in,
> 1,500 LP at 5 a tick) can now land its output in the slot. The jar's warding
> spawn handler (passive/ambient spawns suppressed within 16 blocks) is not
> ported yet.
>
> **0.2.30 (the altar-slot orb filling and the soul binding): no new content
> files.** The `neovitae:binding` component is declared in `component_types`
> (code), like the orb's `neovitae:orb_fluid` tank; the orb's first use binds it
> and a bound orb in the altar's slot drains into its LP tank.
>
> **0.2.29 (the Orb Rune family and the orb tank): `rune_orb` is carried.** The
> jar's blockstate, block/item models and both textures (byte-identical) for the
> base rune, a 26.3 item definition, a `horizon/block` registration (the shared
> stone-bricks rune template), a 26.3 loot table, the lang lines ("Rune of the
> Orb", "Reinforced Rune of the Orb"), the pickaxe tag and the creative tab
> entries; `rune_2_orb` comes from `tools/gen_reinforced_runes.py` (`--check`
> clean, now 10 twins). Their `orb_capacity_mod` (0.2 a rune, 0.4 reinforced,
> additive) sizes an orb's Anima network capacity, which this port does not
> carry; the altar readout shows the summed modifier. The orb's own Essentia
> Vitae tank is code, not content: the `neovitae:orb_fluid` component declared in
> `component_types`.
>
> **0.2.28 (the Sacrifice Rune family): `rune_sacrifice` and `rune_2_sacrifice`
> are carried.** The jar's blockstates, block/item models and both textures
> (byte-identical) for the base rune, a 26.3 item definition, a `horizon/block`
> registration (the shared stone-bricks rune template), a 26.3 loot table, the
> lang lines ("Rune of Sacrifice", "Reinforced Rune of Sacrifice"), the pickaxe
> tag and the creative tab entries; `rune_2_sacrifice` comes from
> `tools/gen_reinforced_runes.py` (`--check` clean, now 9 twins). Their
> `sacrifice_mod` (0.1 a rune, 0.2 reinforced, additive) is applied to the spike
> trap's EV credit, `(int)((1 + mod) x ev)`.
>
> **0.2.27 (the spike trap): `spike_trap` is carried.** The jar's
> `blockstates/spike_trap.json` (six facing variants), `models/block/spike_trap.json`
> (`block/orientable`), `models/item/spike_trap.json`, the two textures it uses
> (`dungeon_polished.png` 789 B and `dungeon_spike_trap.png` 833 B, byte-identical
> to the jar's) and the entity sacrifice data map
> (`data_maps/entity_type/entity_sacrifice_value.json`, 4,955 B, byte-identical)
> are carried; a 26.3 item definition and a `horizon/block` registration on the
> stone template (with the trap's own `facing` enum and `active` boolean state
> properties, hardness 2 / blast 5 / stone sounds / tool required, its block
> item) are written, plus a lang line ("Spike Trap") and the creative tab. The
> jar's loot table is re-expressed in the 26.3 dialect (it drops itself). Its
> crafting recipe is **not** carried: it needs `neovitae:dungeon_stone`, which
> this port does not carry, so the trap has no in-game recipe yet.
>
> **0.2.26 (the spikes block's own behaviour): no new carried file.** The spikes
> block's Part now implements the jar's `BlockSpikes`: `entityInside` skips the
> item type, sticks (`0.55/0.20/0.55`) and hurts 2.0; `neighborChanged`'s
> retract is answered as the shape update's air state. The hurt carries the
> game's generic damage kind (the pin's inside write has no damage type), so
> `data/neovitae/damage_type/spikes.json` is still not carried - no ported code
> could name it - and the spike trap's kill credit needs the trap family.

> **0.2.25 (the spikes recipe): `spikes` is carried.** The jar's
> `recipe/ara_vitae/spikes.json` (an iron bars in; a `spikes` out, 500 LP,
> craftSpeed 5, drainSpeed 20, minTier 1) joins the altar's Rust recipe table,
> and the spikes block and item are carried so its output is a real block and
> item: the jar's multipart blockstate, `block/cross` block model, item model
> and 220 B texture (byte-identical to the jar's), a 26.3 item definition, a
> `horizon/block` registration on the end-rod template (the six-way `facing`
> state space the jar's blockstate names, the jar's six per-face shapes and
> collisions, hardness 2 / blast 5 / light 0 / non-occluding / iron-block
> sounds, its block item), a lang line ("Spikes") and the creative tab. The jar
> ships **no loot table and no tag** for spikes (every JSON entry searched), so
> neither is written; the block's own damage behaviour is not ported (a gap).

> **0.2.24 (the alchemy flask recipe): `alchemy_flask` is carried.** The jar's
> `recipe/ara_vitae/alchemy_flask.json` (a glass bottle in; an `alchemy_flask` out, 4,000 LP,
> craftSpeed 5, drainSpeed 5, minTier 1) joins the altar's Rust recipe table, and the flask
> item is carried so its output is a real item: the `horizon/item` registration (stack 1),
> the 26.3 item definition, the item model and its four layer textures (byte-identical to
> the jar's: 272 B model, 572/583/241/152 B textures), a lang line ("Alchemy Flask") and the
> creative tab. Its input is a vanilla item, so no convention tag is carried this slice, and
> the flask's potion behaviour is not ported (the Flask family is a gap).

> **0.2.23 (the blood pearl recipe): `blood_pearl` is carried.** The jar's
> `recipe/ara_vitae/blood_pearl.json` (an ender pearl in; a `blood_pearl` out, 500 LP,
> craftSpeed 5, drainSpeed 20, minTier 1) joins the altar's Rust recipe table, and the
> pearl item is carried so its output is a real item: the `horizon/item` registration, the
> 26.3 item definition, the item model and the texture (byte-identical to the jar's,
> 268 B), a lang line ("Blood Pearl") and the creative tab. Its input is a vanilla item,
> so no convention tag is carried this slice, and the jar's
> `blood_pearl` advancement is not carried (advancements are out of slice).

> **0.2.22 (the master orb recipe): `blood_orb_master` and `weak_blood_shard` are carried.**
> The jar's `recipe/ara_vitae/master_blood_orb.json` (a `weak_blood_shard` in; a
> `blood_orb_master` out, 40,000 LP, craftSpeed 30, drainSpeed 50, minTier 3) joins the
> altar's Rust recipe table, and both items are carried so the input exists and the output
> is a real item: the `horizon/item` registrations, the 26.3 item definitions, the item
> models and the textures (byte-identical to the jar's, 256 B and 389 B), lang lines
> ("Weak Blood Shard", "Magus Orb of Vitae") and the creative tab. The jar's
> `blood_orb_stats` data map file already ships (0.2.18) with the master entry; its type is
> not registered yet - the orb's fluid/anima tank is not ported, so nothing reads it.

> **0.2.21 (the magician orb recipe): `blood_orb_magician` is carried.**
> The jar's `recipe/ara_vitae/magician_blood_orb.json` (a gold block, the
> `c:storage_blocks/gold` tag, in; a `blood_orb_magician` out, 25,000 LP,
> craftSpeed 20, drainSpeed 20, minTier 2) joins the altar's Rust recipe table,
> and the orb item is carried so its output is a real item: the `horizon/item`
> registration, the 26.3 item definition, the item model and the texture
> (byte-identical to the jar's, 378 B), a lang line ("Veneficus Orb of Vitae")
> and the creative tab. The jar's `blood_orb_stats` data map file already ships
> (0.2.18) with the magician entry; its type is not registered yet - the orb's
> fluid/anima tank is not ported, so nothing reads it. The convention tag
> `c:storage_blocks/gold` is carried (`minecraft:gold_block`), as the jar's
> other three recipe tags are.

> **0.2.20 (the apprentice orb recipe): `blood_orb_apprentice` is carried.**
> The jar's `recipe/ara_vitae/apprentice_blood_orb.json` (a redstone block,
> the `c:storage_blocks/redstone` tag, in; a `blood_orb_apprentice` out,
> 5,000 LP, craftSpeed 5, drainSpeed 5, minTier 1) joins the altar's Rust
> recipe table, and the orb item is carried so its output is a real item:
> the `horizon/item` registration, the 26.3 item definition, the item model
> and the texture (byte-identical to the jar's), a lang line ("Discipulus
> Orb of Vitae") and the creative tab. The jar's `blood_orb_stats` data map
> file already ships (0.2.18) with the apprentice entry; its type is not
> registered yet - the orb's fluid/anima tank is not ported, so nothing
> reads it. The convention tag `c:storage_blocks/redstone` is carried
> (`minecraft:redstone_block`), as the jar's other two recipe tags are.

> **0.2.19 (the archmage orb recipe): `blood_orb_archmage` is carried.**
> The jar's `recipe/ara_vitae/archmage_blood_orb.json` (a `hellforged_block`
> in, a `blood_orb_archmage` out, 80,000 LP, craftSpeed 50, drainSpeed 100,
> minTier 4) joins the altar's Rust recipe table, and the orb item is carried
> so its output is a real item: the `horizon/item` registration, the 26.3 item
> definition, the item model and the texture (byte-identical to the jar's), a
> lang line ("Dominus Orb of Vitae") and the creative tab. The jar's
> `blood_orb_stats` data map file already ships (0.2.18) with the archmage
> entry; its type is not registered yet - the orb's fluid/anima tank is not
> ported, so nothing reads it.

> **0.2.18 (the transcendent orb recipe): `blood_orb_transcendent` is carried.**
> The jar's `recipe/ara_vitae/transcendent_blood_orb.json` (a `crystal_cluster`
> in, a `blood_orb_transcendent` out, 200,000 LP, craftSpeed 100, drainSpeed
> 200, minTier 5) joins the altar's Rust recipe table, and the orb item is
> carried so its output is a real item: the `horizon/item` registration, the
> 26.3 item definition, the item model and the texture (byte-identical to the
> jar's), a lang line and the creative tab. The jar's `blood_orb_stats` data
> map file (`data_maps/item/blood_orb_stats.json`) is carried byte-identical
> too; its type is not registered yet - the orb's fluid/anima tank is not
> ported, so nothing reads it (the file is the data the next orb slice needs).

> **0.2.17 (the bucket_life altar recipe): no new content.** The jar's
> `recipe/ara_vitae/bucket_life.json` (an empty `minecraft:bucket` in, a
> `neovitae:essentia_vitae_bucket` out, 1,000 LP, craftSpeed 5, minTier 0) joins
> the altar's Rust recipe table; the bucket item itself has been carried since
> 0.2.8 (`data/neovitae/horizon/item/essentia_vitae_bucket.json` and its model).

> **0.2.16 (the transcendent tier): `crystal_cluster` and `crystal_cluster_brick`
> are carried.** The transcendent layout's four required t6 capstones are the
> two members of the jar's `t6_capstones` tag: blockstate, block/item models and
> texture (byte-identical to the jar's), a 26.3 item definition, a
> `horizon/block` registration on the stone-bricks template (upstream's
> `rune_properties_src()`: hardness 2, blast resistance 5, light 10, pickaxe),
> a 26.3 loot table, a lang line, the pickaxe and needs-stone-tool tags and the
> creative tab. Both blocks answer the pin's `enchant_power_bonus` BlockPart
> with upstream's 15 (`EnchantingPowerBlock`).

> **0.2.15 (the archmage tier): `hellforged_block` is carried.** The archmage
> layout's four required t5 capstones are the one member of the jar's
> `t5_capstones` tag: blockstate, block/item models and texture (byte-identical
> to the jar's), a 26.3 item definition, a `horizon/block` registration on the
> iron-block template (upstream's metal-block properties: hardness 5, blast
> resistance 6, metal sound, requires a correct tool), a 26.3 loot table, a lang
> line, the pickaxe and needs-iron-tool tags and the creative tab.

> **0.2.14 (the master tier): `bloodstone_brick` is carried.** The master layout's
> four required t4 capstones are the one member of the jar's `t4_capstones` tag:
> blockstate, block/item models and texture (byte-identical to the jar's), a 26.3
> item definition, a `horizon/block` registration on the stone-bricks template
> (upstream's rounding-rune properties: hardness 2, blast resistance 5, light 10,
> pickaxe), a 26.3 loot table, a lang line, the pickaxe tag and the creative tab.

> **0.2.13 (the mage tier): `blood_stained_glass` is carried.** The mage layout's
> four required capstones are the one member of the jar's `t3_capstones` tag:
> blockstate, block/item models and texture (byte-identical to the jar's), a 26.3
> item definition, a `horizon/block` registration on the glass template, a
> silk-touch loot table in the 26.3 shape, a lang line and the creative tab. The
> mage layout's eight pillar positions need no block: the jar's `altar/pillars`
> tag is empty and upstream's optional wrapper accepts anything there.

> **0.2.12 (the reinforced rune family): the eight `rune_2_*` twins of the
> carried runes are carried.** `rune_2_capacity`, `rune_2_capacity_augmented`,
> `rune_2_speed`, `rune_2_sacrifice_self`, `rune_2_efficiency`,
> `rune_2_acceleration`, `rune_2_dislocation` and `rune_2_charging` join the
> family: blockstate, block/item models, both textures (byte-identical to the
> jar's), a 26.3 item definition, a `horizon/block` registration, a loot table
> in the 26.3 shape, a lang line, the pickaxe tag and the creative tab each. The
> brief that dispatched the slice named seven twins; `rune_2_capacity_augmented`
> is the eighth twin of a carried rune (`rune_capacity_augmented`), so the
> definition "every `rune_2_*` twin of a carried rune" covers it and it is
> carried too. The per-twin files are generated from the jar by
> `tools/gen_reinforced_runes.py` (`--check` clean); the lang, the pickaxe tag
> and the creative tab are edited by hand because they merge every family.

> **0.2.10 (the comparator output): nothing new is carried.** The altar's analog
> output is code only (`has_analog_output`/`analog_output` on the existing block
> Part plus its tick's mirror); no block, item, model, texture or lang line is
> added.
>
> **0.2.9 (the charging tank): `rune_charging` is carried.** The Charging Rune
> joins the rune family (blockstate, block/item models, both textures, 26.3 item
> definition, `horizon/block` registration, loot, lang, pickaxe tag and creative
> tab). No fluid or bucket changes this slice: the charging tank is the altar's
> own saved state, not a fluid capability.
>
> **0.2.8 (the altar's fluid I/O): two rune blocks and the Essentia Vitae
> bucket are carried.** `rune_acceleration` and `rune_dislocation` join the rune
> family (blockstate, block/item models, both textures each, 26.3 item
> definition, `horizon/block` registration, loot, lang, pickaxe tag and creative
> tab), and `essentia_vitae_bucket` is a plain item (item definition, a bucket
> model, `horizon/item` template `minecraft:bucket` at a stack of one, lang and
> tab). The fluid itself is declared in code (`declare_fluid`), not carried: 26.3
> has no world fluid for it here.

Built from the ATM10 jar `ports/_shared/licence-cache/neovitae-1.21.1-1.1.51.jar`
(SHA-256 `4f7c55e2e0aef1f341ba7b79596e419d49ec34ed948b724ead4a6508037047ec`,
12,348,069 B; **MIT**, read from `META-INF/neoforge.mods.toml`). The jar stays in
`licence-cache/` as the licence and asset evidence.

## Carried byte-for-byte from the jar

| File | Note |
|---|---|
| `assets/neovitae/blockstates/{ara_vitae,rune_blank,rune_capacity,rune_capacity_augmented,rune_speed,rune_sacrifice,rune_sacrifice_self,rune_efficiency,rune_acceleration,rune_dislocation,rune_charging,rune_orb}.json` | the jar's own, 1.21.1 variants still valid in 26.3 |
| `assets/neovitae/models/block/ara_vitae.json` | the Blockbench model (13 elements, 4 display transforms) |
| `assets/neovitae/models/block/rune_{blank,capacity,capacity_augmented,speed,sacrifice,sacrifice_self,efficiency,acceleration,dislocation,charging,orb}.json` | cube + glow overlay |
| `assets/neovitae/models/item/{ara_vitae,rune_*}.json` | parent = the block model |
| `assets/neovitae/textures/block/{altar,rune_blank,rune_capacity,rune_capacity_e,rune_capacity_augmented,rune_capacity_augmented_e,rune_speed,rune_speed_e,rune_sacrifice,rune_sacrifice_e,rune_sacrifice_self,rune_sacrifice_self_e,rune_efficiency,rune_efficiency_e,rune_acceleration,rune_acceleration_e,rune_dislocation,rune_dislocation_e,rune_charging,rune_charging_e,rune_orb,rune_orb_e}.png` | the twenty-two textures the models name |
| `assets/neovitae/textures/item/blood_orb_weak.png` | the orb sprite |
| `assets/neovitae/blockstates/blood_stained_glass.json`, `assets/neovitae/models/{block,item}/blood_stained_glass.json`, `assets/neovitae/textures/block/blood_stained_glass.png` | the mage capstone's own files |
| `assets/neovitae/blockstates/bloodstone_brick.json`, `assets/neovitae/models/{block,item}/bloodstone_brick.json`, `assets/neovitae/textures/block/bloodstone_brick.png` | the master capstone's own files |
| `assets/neovitae/blockstates/hellforged_block.json`, `assets/neovitae/models/{block,item}/hellforged_block.json`, `assets/neovitae/textures/block/hellforged_block.png` | the archmage capstone's own files |
| `assets/neovitae/blockstates/crystal_cluster{,_brick}.json`, `assets/neovitae/models/{block,item}/crystal_cluster{,_brick}.json`, `assets/neovitae/textures/block/crystal_cluster{,_brick}.png` | the transcendent capstones' own files |
| `assets/neovitae/blockstates/spikes.json`, `assets/neovitae/models/{block,item}/spikes.json`, `assets/neovitae/textures/block/dungeon/spikes.png` | the spikes block's own files (multipart facing blockstate, cross model, 220 B texture) |
| `data/neovitae/loot_table/blocks/ara_vitae.json` | already the 26.3 singular `condition` shape |
| `data/neovitae/loot_table/blocks/rune_{blank,capacity,capacity_augmented,speed,sacrifice,sacrifice_self,efficiency,acceleration,dislocation,charging,orb}.json` | written to the 26.3 shape from the jar's own tables |
| `assets/neovitae/lang/en_us.json` | the block/item strings, the creative-tab title and two action-bar messages |

## Written here (decisions, not upstream files)

| File | What and why |
|---|---|
| `horizon-mod.toml` | id `neovitae`, API 0.2, `side = both`, `registries` |
| `data/neovitae/horizon/block/*.json` | altar template **`minecraft:carved_pumpkin`**: a horizontal `facing` block with **no menu and no use**, so a right click reaches `use_item_on`/`right_click_block`. Upstream's `strength(2.0F, 5.0F)` → hardness 2 / blast 5, stone sounds, nothing occluded, 16×12×16 collision and outline (upstream's `BOX`). Runes use **`minecraft:stone_bricks`** (full cube, pickaxe); spikes use **`minecraft:end_rod`** (the six-way `facing` state space, with the jar's per-face shapes declared explicitly) |
| `assets/neovitae/items/*.json` | 26.3 item-model definitions pointing at `neovitae:item/*` |
| `data/neovitae/horizon/item/blood_orb_weak.json` | item template `minecraft:diamond`, `max_stack_size` 1 (upstream's `stacksTo(1)`) |
| `data/neovitae/horizon/item/essentia_vitae_bucket.json` | item template `minecraft:bucket`, `max_stack_size` 1 (upstream's `stacksTo(1)`) |
| `assets/neovitae/models/item/essentia_vitae_bucket.json` | parent `minecraft:item/bucket`: the jar's model is a NeoForge `fluid_container`, which 26.3 cannot load, and the jar ships no bucket texture of its own |
| `data/neovitae/horizon/creative_tab/neovitae.json` | the carried blocks and items |
| `data/minecraft/tags/block/mineable/pickaxe.json` | the altar and runes are pickaxe-mineable |
| `data/minecraft/tags/block/needs_iron_tool.json` | `hellforged_block` is upstream's iron-tool block (its `metal_block_properties_src` requires a correct tool) |
| `data/minecraft/tags/block/needs_stone_tool.json` | the two crystal capstones are upstream's stone-tool blocks (`rune_properties_src` requires a correct tool; the jar tags them `needs_stone_tool`) |
| `data/c/tags/item/gems/diamond.json`, `data/c/tags/item/cobblestones/normal.json`, `data/c/tags/item/storage_blocks/redstone.json` | the convention tags the jar's recipes name; the prepared root ships none, and an unknown tag is an empty ingredient |

## Deliberately not carried

- **The altar recipes as data.** They are a modded recipe type
  (`neovitae:ara_vitae_recipe`), which the content format cannot declare; the two
  carried ones live in the native half with the jar's numbers. The other 28 altar
  recipes need blocks outside the slice.
- **The crafting tree above the altar** (vitae stone, tabula chain, rune crafting,
  orb upgrades) and every other family's assets — see the gap list in `notes.md`.
- **The orb's fill variants** (`models/item/variant/blood_orb_weak_fill_*`): the
  fill level is the Anima/fluid state this slice does not implement, so the item
  has one model.
- **The guide book (Modonomicon) and advancements** — out of slice.
- **The rune glow light** (`neoforge_data.block_light` 15 in the rune models):
  carried in the model but Horizon draws it as an ordinary cutout layer; the
  emissive half is a gap.
