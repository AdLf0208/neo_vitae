//! Game-side glue for Neo Vitae.
//!
//! [`crate::runtime`] is the pure truth: the altar's tiers and layouts, the LP tank and rune
//! arithmetic, the recipe table and the crafting loop, with its tests. This module is the only
//! place that reads the game and writes it back: the altar's block entity and its one slot, the
//! structure scan around it, the server tick, the two clicks, the orb and the readout commands.
//!
//! Upstream keeps the altar's state in its block entity's saved compound: the validated tier and
//! capacity multiplier, the main tank (`lp`), the reserve tank, the crafting progress and the
//! crafting cooldown. Its one slot (`Inv`) holds the input, or the finished output.
//!
//! Read from Neo Vitae 1.1.51 (`AraVitaeTile.tick`/`tickRecipeCrafting`/`calculateStats`/
//! `addSacrificeEV`, `AraVitaeBlock.useItemOn`, `BloodOrbItem.use`, `AltarUtil.getTier`/
//! `scanForRunes`); see `FINDINGS.md`. The mapping from the retired `.hnmod` hook helpers to the
//! typed hooks and Parts below is in `notes.md` under `## Migration to the SDK format`.

use std::collections::HashMap;
use std::sync::{Mutex, OnceLock};
use std::time::{Duration, Instant};

// The block-state facts service the spike trap's free-standing tick asks for
// (a Part impl gets it from the macro's own scope, a plain function does not).
use mod_api::HostBlockStates;
use mod_api::{
    BlockClick, BlockEntityPart, BlockEntityRef, BlockEntityTickEvent, BlockEntityTicksEvent,
    BlockPart, BlockSignalEvent, Command, CommandArgumentValue, CommandSource, Component,
    ComponentId, Compound, DataMapType, Direction, EnchantPowerBonusEvent, FLUIDS, Flow,
    FluidResource, FluidStack, GameMode, Hand, Host, HostSide, HostTransaction, Identifier,
    InteractionResult, IsSignalSourceEvent, ItemPart, ItemPlace, ItemResource, ItemStack, LevelRef,
    ModContainer, ModFluidTanks, PlayerRef, Registrar, RunModCommandEvent, ServerHost, Tag, Text,
    UseItemEvent, UseItemOnEvent, UseWithoutItemEvent,
};
// The lanterns' spawn warding: its hook events and the world reads it makes.
use mod_api::BlockKey;
use mod_api::{EntityPlaceEvent, FinalizeSpawnEvent, SectionData, SpawnReason};
// The spikes and spike trap Parts' hooks and the types they read.
use mod_api::{
    BlockUpdateFlags, EntityInsideEvent, EntityWrite, InsideEffect, LevelRandomHost,
    LevelWriteHost, LivingDamagePostEvent, NeighborChangedV2Event, StateForPlacementEvent,
    TickBlockEvent,
};

use crate::runtime::{
    self, ALTAR, Altar, AltarKey, Craft, Inserts, ORB_ALTAR_RANGE, ORB_SACRIFICE_HEALTH, Pending,
    RuneStats, SLOT, STRUCTURE_CHECK_INTERVAL, recipe_for, tier,
};

/// The damage type a sacrifice deals: the same `minecraft:magic` the retired
/// console command named, applied to the resolved entity through the typed hurt
/// path (the orb's click and the altar's leech share it).
const SACRIFICE_DAMAGE: &str = "minecraft:magic";

/// The altar's block entity type, in this mod's namespace (`neovitae:ara_vitae`).
const ALTAR_TYPE: &str = "ara_vitae";
/// The spike trap's block entity type (`neovitae:spike_trap`).
const SPIKE_TRAP_TYPE: &str = "spike_trap";
/// The registry the sacrifice data map is keyed by (`EntityType`).
const ENTITY_TYPE_REGISTRY: &str = "minecraft:entity_type";
/// The altar's own fluid, Essentia Vitae (`neovitae:essentia_vitae`).
const ESSENTIA_VITAE: &str = "neovitae:essentia_vitae";
/// The orb's tank, as the jar's `neovitae:orb_fluid` component
/// (`SimpleFluidContent`: `{id, amount}`).
const ORB_FLUID: &str = "neovitae:orb_fluid";
/// The orb's soul binding, as the jar's `neovitae:binding` component (`{uuid, name}`).
/// It gates the altar-slot orb filling (`AraVitaeTile.checkAction`) and names the
/// Anima network the port does not carry.
const ORB_BINDING: &str = "neovitae:binding";
/// The full Essentia Vitae bucket.
const ESSENTIA_VITAE_BUCKET: &str = "neovitae:essentia_vitae_bucket";
/// The vanilla empty bucket.
const BUCKET: &str = "minecraft:bucket";
/// The transcendent tier's capstone blocks: the two members of the jar's
/// `neovitae:altar/t6_capstones` tag.
const CRYSTAL_CLUSTER: &str = "neovitae:crystal_cluster";
const CRYSTAL_CLUSTER_BRICK: &str = "neovitae:crystal_cluster_brick";
/// The enchanting power one crystal capstone gives a nearby enchanting table
/// (`EnchantingPowerBlock.getEnchantPowerBonus`, 15 each).
const CRYSTAL_ENCHANT_POWER: f32 = 15.0;
/// One bucket, in millibuckets.
const BUCKET_MB: u32 = 1000;
/// The altar's input tank, the one an external vessel fills (upstream's handler index 1).
const INPUT_TANK: usize = 0;
/// The altar's output tank, the one an external vessel drains (upstream's handler index 2).
const OUTPUT_TANK: usize = 1;
/// The saved key of the engine's fluid list.
const KEY_FLUIDS: &str = "fluids";
/// The empty fluid name the engine writes for an empty tank.
const EMPTY_FLUID: &str = "minecraft:empty";
/// How long after an insert a take at the same altar is ignored: the engine's other-hand retry
/// must not undo what the first hand just put in.
const RETRY_GUARD: Duration = Duration::from_millis(500);

// Saved-compound keys (upstream's `saveAdditional`, shortened).
const KEY_TIER: &str = "tier";
const KEY_CAP: &str = "cap";
const KEY_CONSUMPTION: &str = "consumption";
const KEY_SELF_SACRIFICE: &str = "selfsacrifice";
const KEY_SACRIFICE: &str = "sacrifice";
const KEY_ORB_CAPACITY: &str = "orbcapacity";
const KEY_EFFICIENCY: &str = "efficiency";
const KEY_TICK_RATE: &str = "tickrate";
const KEY_DISLOCATION: &str = "dislocation";
const KEY_CHARGE_AMOUNT: &str = "chargeamount";
const KEY_CHARGE_CAPACITY: &str = "chargecap";
const KEY_LP: &str = "lp";
const KEY_RESERVE: &str = "reserve";
const KEY_CHARGING: &str = "charging";
const KEY_PROGRESS: &str = "progress";
const KEY_COOLDOWN: &str = "cooldown";
const KEY_RECIPE: &str = "recipe";
const KEY_CHECK: &str = "check";
/// The one-tick digital pulse (upstream's `signal`).
const KEY_SIGNAL: &str = "signal";
/// Harness counters: how many clicks reached each hook on this altar.
const KEY_USES: &str = "uses";
const KEY_RIGHT: &str = "right";

/// The slot number as the SDK's block entity helpers take it.
const SLOT_U32: u32 = SLOT as u32;
/// The player's inventory slots a plain give fills: the hotbar and main inventory.
const INVENTORY_SLOTS: u32 = 36;

// ---------------------------------------------------------------------------
// Declarations
// ---------------------------------------------------------------------------

/// What the game answers for the altar (`EntityBlock`, `RegisterCapabilitiesEvent` and
/// `Item.useItemOn`/`Item.use`): its block entity type, its one-slot container, the block Part that
/// takes the clicks and ticks, and the orb's item Part.
pub fn declare(r: &mut dyn Registrar) {
    let altar = r.block_key(ALTAR);
    // The altar's own fluid: a declared key is what lets the engine's
    // `horizon:fluids` capability name it (26.3 has no world fluid for it here)
    // and its bucket hold it.
    let _ = r.declare_fluid("essentia_vitae");
    let kind = r
        .block_entity_type(ALTAR_TYPE)
        .blocks(&[ALTAR_TYPE])
        .build();
    r.block_part(altar, AltarBlock);
    r.block_entity_part(&kind, AltarEntity)
        .expect("the altar's block-entity Part attaches to the type this mod just declared");
    r.block_container(&altar, container());
    r.block_fluids(&altar, altar_fluids());
    // Every Orb of Vitae has the tank Part; its capacity comes from the orb's
    // own `blood_orb_stats` row.
    for orb in runtime::ORB_STATS {
        let key = r.item_key(orb.id);
        r.item_part(key, Orb);
    }
    // The crystal capstones give an enchanting table 15 power each
    // (`EnchantingPowerBlock.getEnchantPowerBonus`).
    let crystal = r.block_key(CRYSTAL_CLUSTER);
    r.block_part(crystal, CrystalCluster);
    let crystal_brick = r.block_key(CRYSTAL_CLUSTER_BRICK);
    r.block_part(crystal_brick, CrystalClusterBrick);
    // The spikes block's own behaviour (`BlockSpikes`): what walks into it is
    // stuck and hurt, and it retracts when the block behind it is gone.
    let spikes = r.block_key(runtime::SPIKES);
    r.block_part(spikes, SpikesBlock);
    // The spike trap (`BlockSpikeTrap` + `SpikeTrapBlockEntity`): its own block
    // entity, whose tick keeps the ACTIVE state and the spikes in front.
    let trap = r.block_key(runtime::SPIKE_TRAP);
    let trap_kind = r
        .block_entity_type(SPIKE_TRAP_TYPE)
        .blocks(&[SPIKE_TRAP_TYPE])
        .build();
    r.block_part(trap, SpikeTrapBlock);
    r.block_entity_part(&trap_kind, SpikeTrapEntity)
        .expect("the spike trap's block-entity Part attaches to the type this mod just declares");
}

/// The item component types this mod registers (`RegisterEvent`): the orb's
/// Essentia Vitae tank, the jar's `neovitae:orb_fluid` (`SimpleFluidContent`), and
/// the orb's soul binding, `neovitae:binding`.
pub fn declare_components(types: &mut Vec<String>) {
    types.push(ORB_FLUID.to_owned());
    types.push(ORB_BINDING.to_owned());
}

/// The data map types this mod registers (`RegisterDataMapTypesEvent`): the
/// jar's entity sacrifice values, read from the carried
/// `data/neovitae/data_maps/entity_type/entity_sacrifice_value.json`.
pub fn declare_data_maps(types: &mut Vec<DataMapType>) {
    // `DataMapType` is non-exhaustive at this pin: `new` is the constructor
    // (server-only, replace-on-conflict, whole-entry removal, registry-id keys),
    // exactly the defaults the old struct literal spelled out.
    types.push(DataMapType::new(
        runtime::SACRIFICE_VALUE_MAP,
        ENTITY_TYPE_REGISTRY,
    ));
}

/// The altar's two I/O tanks, on every face: the input tank is fillable (a bucket,
/// a neighbour) and the output tank drainable. Their contents live in the block
/// entity's saved `fluids` list; the main tank is the altar's own `lp`, so it is
/// not a tank of the capability (upstream's handler also exposes it, read-only,
/// at index 0).
fn altar_fluids() -> ModFluidTanks {
    // `ModFluidTanks` is non-exhaustive: start from its default and set the four fields.
    let mut fluids = ModFluidTanks::default();
    fluids.tanks = vec![runtime::BASE_IO_MB, runtime::BASE_IO_MB];
    fluids.faces = std::array::from_fn(|_| vec![INPUT_TANK, OUTPUT_TANK]);
    fluids.inputs = vec![INPUT_TANK];
    fluids.outputs = vec![OUTPUT_TANK];
    fluids
}

/// The altar's one slot, reachable from every face, with no menu: a right click still reaches the
/// use hooks, as upstream's GUI-less `ItemStackHandler` does.
fn container() -> ModContainer {
    ModContainer {
        slots: SLOT + 1,
        faces: std::array::from_fn(|_| vec![SLOT]),
        inputs: vec![SLOT],
        outputs: vec![SLOT],
        menu: None,
    }
}

/// `/neovitae altar|lp|insert`: the harness readouts and setters. Upstream has no commands; these
/// exist so a scenario can read and set an altar without a GUI (precedent `/charginggadgets
/// info|energy`).
pub fn declare_commands(commands: &mut Vec<Command>) {
    commands.push(Command::new("neovitae altar <pos:block_pos>"));
    commands.push(Command::op(
        "neovitae lp <pos:block_pos> <amount:integer>",
        2,
    ));
    // `text` is the greedy kind: an item id contains `:`, which a Brigadier
    // `word` ends at (the SDK's own note: a value with `:` needs `Greedy`).
    commands.push(Command::op(
        "neovitae insert <pos:block_pos> <item:text>",
        2,
    ));
    // Puts the held stack (components kept) into the altar's slot: a scenario
    // that needs the slot to hold an orb with its tank and binding, which the
    // item-id form cannot express.
    commands.push(Command::op("neovitae insertheld <pos:block_pos>", 2));
    commands.push(Command::op(
        "neovitae tank <pos:block_pos> <tank:integer> <amount:integer>",
        2,
    ));
    // The held orb's own tank: read it, or set it as upstream's `/neovitae
    // setorbfill <amount>` does.
    commands.push(Command::new("neovitae orb"));
    commands.push(Command::op("neovitae orb <amount:integer>", 2));
}

// ---------------------------------------------------------------------------
// The altar's Part
// ---------------------------------------------------------------------------

/// The altar's block Part: it ticks, and it answers the two clicks (`BlockBehaviour.useItemOn` and
/// `useWithoutItem`). Both are block hooks here, so they run only for the altar's own state.
pub struct AltarBlock;

#[mod_api::horizon_part]
impl BlockPart for AltarBlock {
    /// A right click with an item on the altar (`AraVitaeBlock.useItemOn`): one item goes into its
    /// slot. An occupied altar consumes the click, as upstream's `SUCCESS` does.
    fn use_item_on(
        &self,
        host: &mut dyn ServerHost,
        event: &mut UseItemOnEvent<'_>,
    ) -> Option<InteractionResult> {
        insert(host, event.click)
    }

    /// An empty-hand right click on the altar takes its stack back (upstream's second branch).
    fn use_without_item(
        &self,
        host: &mut dyn ServerHost,
        event: &mut UseWithoutItemEvent<'_>,
    ) -> Option<InteractionResult> {
        take(host, event.click)
    }

    /// A comparator asks the altar whether it reads one (`AraVitaeBlock.hasAnalogOutputSignal`).
    fn has_analog_output(
        &self,
        level: &dyn mod_api::LevelHost,
        event: &mut mod_api::HasAnalogOutputEvent,
    ) {
        if level.state_block(event.state) == Some(ALTAR) {
            event.output = true;
        }
    }

    /// The signal itself (`AraVitaeBlock.getAnalogOutputSignal` answers
    /// `AraVitaeTile.analogSignal`): the main tank's fill as the altar's tick mirrored it.
    fn analog_output(
        &self,
        level: &dyn mod_api::LevelHost,
        event: &mut mod_api::AnalogOutputEvent,
    ) {
        if level.state_block(event.state) == Some(ALTAR) {
            event.output = analog_at(
                event.dimension.key().id(),
                [event.pos.x, event.pos.y, event.pos.z],
            );
        }
    }

    /// Redstone wire connects to the altar (`AraVitaeBlock.isSignalSource`).
    fn is_signal_source(&self, level: &dyn mod_api::LevelHost, event: &mut IsSignalSourceEvent) {
        if level.state_block(event.state) == Some(ALTAR) {
            event.source = true;
        }
    }

    /// The altar's digital signal (`AraVitaeBlock.getSignal`): 15 while the
    /// one-tick pulse a completed craft set is alive, 0 otherwise, as the
    /// altar's tick mirrored it. Only the weak query is answered: upstream
    /// overrides `getSignal`, not `getDirectSignal`.
    fn block_signal(&self, level: &dyn mod_api::LevelHost, event: &mut BlockSignalEvent) {
        if level.state_block(event.state) != Some(ALTAR) || event.direct {
            return;
        }
        event.signal = runtime::digital_signal(signal_at(
            event.dimension.key().id(),
            [event.pos.x, event.pos.y, event.pos.z],
        ));
    }
}

/// The `crystal_cluster` capstone's block Part: the enchanting power it gives an
/// enchanting table (`EnchantingPowerBlock.getEnchantPowerBonus`).
pub struct CrystalCluster;

#[mod_api::horizon_part]
impl BlockPart for CrystalCluster {
    fn enchant_power_bonus(&self, _host: &dyn Host, event: &mut EnchantPowerBonusEvent) {
        event.power = CRYSTAL_ENCHANT_POWER;
    }
}

/// The `crystal_cluster_brick` capstone's block Part (the same 15 power; each
/// block id is attached its own part).
pub struct CrystalClusterBrick;

#[mod_api::horizon_part]
impl BlockPart for CrystalClusterBrick {
    fn enchant_power_bonus(&self, _host: &dyn Host, event: &mut EnchantPowerBonusEvent) {
        event.power = CRYSTAL_ENCHANT_POWER;
    }
}

/// The spikes block's Part (`BlockSpikes`): what walks into it is stuck and hurt,
/// and it retracts when the block behind it is gone.
pub struct SpikesBlock;

#[mod_api::horizon_part]
impl BlockPart for SpikesBlock {
    /// `BlockSpikes.entityInside`: an item entity is skipped, every other entity
    /// is stuck (0.55/0.20/0.55) and hurt for 2.0.
    ///
    /// The pin's inside-write `Hurt` carries no damage type (`EntityWrite::Hurt`
    /// has the source id and the amount): the game applies its generic kind, so
    /// the jar's `neovitae:spikes` type cannot be named here. A trap behind
    /// marks the contact for its kill credit.
    fn entity_inside(&self, level: &mut dyn LevelRandomHost, event: &mut EntityInsideEvent<'_>) {
        let Some(contact) = runtime::spike_contact(event.kind) else {
            return;
        };
        // Upstream calls makeStuckInBlock, then hurts; one slot keeps that order.
        event.run_after(InsideEffect::Freeze, EntityWrite::StuckIn(contact.stuck));
        event.run_after(
            InsideEffect::Freeze,
            EntityWrite::Hurt {
                source: None,
                amount: contact.damage,
            },
        );
        // The trap behind credits the altar for what its spikes kill, but only
        // for a living non-player entity whose hurt really took health
        // (`BlockSpikes.entityInside`'s checks). The hurt is only queued here,
        // so the contact is marked now and the landed hit's post hook turns it
        // into one credit.
        let Some(swept) = level.swept_entity() else {
            return;
        };
        if !swept.living || event.kind == "minecraft:player" {
            return;
        }
        let pos = [event.pos.x, event.pos.y, event.pos.z];
        let Some(trap) = active_trap_behind(level, event.state, pos) else {
            return;
        };
        credit_tally()
            .lock()
            .expect("the spike credit tally is only locked for one mark or drain")
            .contact(
                event.entity,
                runtime::SpikeCredit {
                    dimension: event.dimension.to_owned(),
                    trap,
                    kind: event.kind.to_owned(),
                },
            );
    }

    /// `BlockSpikes.neighborChanged`: the block behind the facing is air, so the
    /// spikes goes. At `ee172b7` the plain `neighbor_changed` host cannot write,
    /// so the immediate removal (as upstream's `setBlockAndUpdate(air)`) is the
    /// `neighbor_changed_v2` hook, whose `LevelWriteHost` may write blocks (the
    /// follow-up updates queue on the active `NeighborUpdater` and stay bounded).
    fn neighbor_changed_v2(
        &self,
        level: &mut dyn LevelWriteHost,
        event: &mut NeighborChangedV2Event,
    ) {
        let pos = [event.pos.x, event.pos.y, event.pos.z];
        if !anchor_gone(level, event.state, pos) {
            return;
        }
        if let Some(air) = level.block_state_id("minecraft:air") {
            level.set_block(
                pos,
                air,
                BlockUpdateFlags::NEIGHBORS | BlockUpdateFlags::CLIENTS,
            );
        }
    }

    /// The scheduled retract: the block behind is still air, so the spikes is
    /// removed as upstream's `setBlockAndUpdate(air)` does.
    fn tick_block(&self, level: &mut dyn LevelWriteHost, event: &mut TickBlockEvent) -> Flow {
        let pos = [event.pos.x, event.pos.y, event.pos.z];
        if !anchor_gone(level, event.state, pos) {
            return Flow::Continue;
        }
        if let Some(air) = level.block_state_id("minecraft:air") {
            level.set_block(
                pos,
                air,
                BlockUpdateFlags::NEIGHBORS | BlockUpdateFlags::CLIENTS,
            );
        }
        Flow::Cancel
    }
}

/// Whether the block behind the spikes at `pos` is air: `BlockSpikes`'s anchor,
/// `pos.relative(FACING.getOpposite())`, read from the level.
fn anchor_gone<L: mod_api::LevelHost + ?Sized>(
    level: &L,
    state: mod_api::BlockState,
    pos: [i32; 3],
) -> bool {
    let Some(facing) = level.state_property(state, "facing") else {
        return false;
    };
    let Some(behind) = runtime::spike_anchor(facing) else {
        return false;
    };
    let anchor = [pos[0] + behind[0], pos[1] + behind[1], pos[2] + behind[2]];
    level
        .block_state(anchor)
        .and_then(|anchor| level.state_block(anchor))
        .is_some_and(runtime::spike_retracts)
}

/// The active spike trap behind a spikes block at `pos`, if there is one:
/// upstream reads `pos.relative(FACING.getOpposite())` and credits only when
/// the anchor is a `BlockSpikeTrap` whose `ACTIVE` is set.
fn active_trap_behind<L: mod_api::LevelHost + ?Sized>(
    level: &L,
    state: mod_api::BlockState,
    pos: [i32; 3],
) -> Option<[i32; 3]> {
    let facing = level.state_property(state, "facing")?;
    let behind = runtime::spike_anchor(facing)?;
    let anchor = [pos[0] + behind[0], pos[1] + behind[1], pos[2] + behind[2]];
    let anchor_state = level.block_state(anchor)?;
    if level.state_block(anchor_state) != Some(runtime::SPIKE_TRAP) {
        return None;
    }
    (level.state_property(anchor_state, "active") == Some("true")).then_some(anchor)
}

/// The spike credits waiting for their altar: marked contacts, landed hits and
/// the altar's share, shared by the three hooks that touch them.
fn credit_tally() -> &'static Mutex<runtime::SpikeTally> {
    static TALLY: OnceLock<Mutex<runtime::SpikeTally>> = OnceLock::new();
    TALLY.get_or_init(|| Mutex::new(runtime::SpikeTally::default()))
}

/// The landed-hit half of the spike trap's credit (`living_damage_post`): a hit
/// that took health on an entity the spikes marked turns the mark into one
/// credit. The spikes' inside write is the game's generic hurt with no source,
/// so only that source is accepted.
pub fn damage_post(event: &mut LivingDamagePostEvent<'_>) {
    if event.source.damage_type != "minecraft:generic"
        || event.source.causing != 0
        || event.source.direct != 0
    {
        return;
    }
    credit_tally()
        .lock()
        .expect("the spike credit tally is only locked for one mark or drain")
        .landed(event.entity, event.container.health_damage());
}

/// The EV one spike hit on `kind` credits: the entity's sacrifice value from the
/// carried data map (25 a damage when it has none), capped, scaled by the trap's
/// multiplier (`SpikeTrapBlockEntity.onSpikeKill`).
fn spike_ev(host: &dyn Host, kind: &str) -> i32 {
    let (ev_per_damage, max_ev_per_hit) = sacrifice_value(host, kind);
    runtime::spike_trap_ev(ev_per_damage, max_ev_per_hit, runtime::SPIKES_DAMAGE)
}

/// An entity kind's `EntitySacrificeValue`: `ev_per_damage` and the optional
/// `max_ev_per_hit` from the jar's data map, or upstream's default.
fn sacrifice_value(host: &dyn Host, kind: &str) -> (i32, Option<i32>) {
    let Ok(Some(Tag::Compound(entry))) = mod_api::data_map_value(
        host,
        ENTITY_TYPE_REGISTRY,
        kind,
        runtime::SACRIFICE_VALUE_MAP,
    ) else {
        return (runtime::DEFAULT_EV_PER_DAMAGE, None);
    };
    let ev_per_damage = match entry.get(&"ev_per_damage".into()) {
        Some(Tag::Int(value)) => *value,
        _ => runtime::DEFAULT_EV_PER_DAMAGE,
    };
    let max_ev_per_hit = match entry.get(&"max_ev_per_hit".into()) {
        Some(Tag::Int(value)) => Some(*value),
        _ => None,
    };
    (ev_per_damage, max_ev_per_hit)
}

/// The spike trap's block Part (`BlockSpikeTrap`): placement takes the clicked
/// face as its `facing`, as upstream's `getStateForPlacement` does.
pub struct SpikeTrapBlock;

#[mod_api::horizon_part]
impl BlockPart for SpikeTrapBlock {
    fn state_for_placement(
        &self,
        level: &dyn mod_api::LevelHost,
        event: &mut StateForPlacementEvent<'_>,
    ) -> Option<Option<mod_api::BlockState>> {
        if level.state_block(event.state) != Some(runtime::SPIKE_TRAP) {
            return None;
        }
        let facing = direction_name(event.context.face);
        let state = level.state_with_property(event.state, "facing", facing)?;
        Some(Some(state))
    }
}

/// The `facing` value of a direction, as a block state property spells it.
fn direction_name(direction: Direction) -> &'static str {
    match direction {
        Direction::Down => "down",
        Direction::Up => "up",
        Direction::North => "north",
        Direction::South => "south",
        Direction::West => "west",
        Direction::East => "east",
    }
}

/// The spike trap's block-entity Part (`SpikeTrapBlockEntity`): it ticks, and
/// one tick keeps the block's ACTIVE state and the spikes in front of it.
pub struct SpikeTrapEntity;

#[mod_api::horizon_part]
impl BlockPart for SpikeTrapEntity {}

#[mod_api::horizon_part]
impl BlockEntityPart for SpikeTrapEntity {
    /// The trap ticks on the server (`EntityBlock.getTicker`).
    fn block_entity_ticks(&self, _host: &dyn Host, event: &mut BlockEntityTicksEvent<'_>) {
        event.ticks = true;
    }

    /// One server tick (`BlockSpikeTrap` + `SpikeTrapBlockEntity.tick`).
    fn block_entity_tick(&self, host: &mut dyn ServerHost, event: &mut BlockEntityTickEvent<'_>) {
        spike_trap_tick(host, event.pos);
    }
}

/// One server tick of the spike trap: the ACTIVE state follows the redstone
/// signal (upstream's `updatePoweredState`, one tick later here), and an active
/// trap extends `neovitae:spikes` into the block it faces while an inactive one
/// retracts them (`extendSpikes`/`retractSpikes`).
fn spike_trap_tick(host: &mut dyn ServerHost, pos: [i32; 3]) {
    let Some(level) = level_in_place(host) else {
        return;
    };
    if block_id(&*host, level, pos).as_deref() != Some(runtime::SPIKE_TRAP) {
        return;
    }
    let Some(facing) = level.block_property(&*host, pos, "facing") else {
        return;
    };
    // `level.hasNeighborSignal(pos)`, then `setValue(ACTIVE, powered)`.
    let powered = level.has_neighbor_signal(&*host, pos);
    let active = level.block_property(&*host, pos, "active").as_deref() == Some("true");
    if powered != active {
        let value = if powered { "true" } else { "false" };
        let _ = host.set_block_property(pos, "active", value);
    }
    let Some(front) = runtime::trap_front(&facing) else {
        return;
    };
    let front = add(pos, front);
    let Some(front_id) = block_id(&*host, level, front) else {
        return;
    };
    let flags = BlockUpdateFlags::NEIGHBORS | BlockUpdateFlags::CLIENTS;
    if powered {
        let replaceable = level
            .block_state(&*host, front)
            .and_then(|state| host.block_states().replaceable(state))
            .unwrap_or(false);
        let open = runtime::spike_retracts(&front_id) || replaceable;
        let spikes = format!("{}[facing={facing}]", runtime::SPIKES);
        if open && let Some(state) = host.block_state_id(&spikes) {
            let _ = level.set_block(host, front, state, flags);
        }
        return;
    }
    if front_id == runtime::SPIKES
        && let Some(air) = host.block_state_id("minecraft:air")
    {
        let _ = level.set_block(host, front, air, flags);
    }
}

/// The altar's block-entity Part. It is a **separate type** from the block Part: the engine refuses
/// one part type attached to a block id twice, and a block-entity part is registered against the
/// block it belongs to.
pub struct AltarEntity;

#[mod_api::horizon_part]
impl BlockPart for AltarEntity {}

#[mod_api::horizon_part]
impl BlockEntityPart for AltarEntity {
    /// The altar ticks on the server (`EntityBlock.getTicker`).
    fn block_entity_ticks(&self, _host: &dyn Host, event: &mut BlockEntityTicksEvent<'_>) {
        event.ticks = true;
    }

    /// One server tick: settle a queued click, pay a queued sacrifice, revalidate the structure
    /// every five seconds, then run the crafting loop (`AraVitaeTile.tick`).
    fn block_entity_tick(&self, host: &mut dyn ServerHost, event: &mut BlockEntityTickEvent<'_>) {
        tick(host, event);
    }
}

// ---------------------------------------------------------------------------
// The clicks
// ---------------------------------------------------------------------------

/// A right click with an item on the altar puts one item in its slot (`AraVitaeBlock.useItemOn`).
///
/// The slot move itself is queued for the altar's next tick: 0.1.0 measured that a block entity's
/// item slots written inside a use hook are not kept at this pin's predecessor, while the
/// altar's own tick persists them; a player cannot see the one-tick difference. The item is
/// reserved now — taken out of the clicked hand, components and all — so a request that is
/// replaced or cannot commit is given back instead of dropped.
fn insert(host: &mut dyn ServerHost, click: &BlockClick<'_>) -> Option<InteractionResult> {
    if let Some(answer) = use_bucket(host, click) {
        return Some(answer);
    }
    let Some(stack) = click.stack.filter(|stack| stack.count() > 0) else {
        // An empty hand: an altar has nothing to put in, so the click goes on to
        // `use_without_item`, which is where the take lives.
        return Some(InteractionResult::TryWithEmptyHand);
    };
    let level = host.level(click.dimension.key().id())?;
    let pos = click.pos;
    count_click(host, level, pos, KEY_USES);
    let Some(key) = altar_key(&*host, level, pos) else {
        return Some(InteractionResult::Success);
    };
    // A missing block entity is treated as occupied, as 0.1.0's `unwrap_or(true)` did: nothing goes
    // into an altar whose storage the game does not hold yet.
    let Some(entity) = altar_entity(&*host, level, pos) else {
        return Some(InteractionResult::Success);
    };
    if entity.item_slot(&*host, SLOT_U32).ok().flatten().is_some() {
        // Upstream consumes the click: an occupied altar takes nothing more.
        return Some(InteractionResult::Success);
    }
    let resource = ItemResource::of(stack);
    let Some(one) = resource.to_stack(1) else {
        return Some(InteractionResult::Success);
    };
    let hand = ItemPlace::PlayerHand {
        player: click.player,
        hand: click.hand,
    };
    // A creative player's hand gives without losing any.
    let taken = host
        .transaction(|host, tx| Ok::<u32, ()>(hand.extract(host, tx, &resource, 1)))
        .unwrap_or(0);
    if taken == 0 {
        return Some(InteractionResult::Success);
    }
    let request = Request::Insert {
        stack: one,
        player: click.player,
        hand: click.hand,
    };
    if let Some(replaced) = queue(request, key.clone()) {
        refund(host, &key, replaced);
    }
    mark_insert(key);
    Some(InteractionResult::Success)
}

/// An empty-hand right click on the altar takes its stack back, applied by the altar's next tick
/// exactly as the insert is.
fn take(host: &mut dyn ServerHost, click: &BlockClick<'_>) -> Option<InteractionResult> {
    if click.stack.is_some_and(|stack| stack.count() > 0) {
        return None;
    }
    let level = host.level(click.dimension.key().id())?;
    let pos = click.pos;
    count_click(host, level, pos, KEY_RIGHT);
    let key = altar_key(&*host, level, pos)?;
    // The engine asks again for the other hand of one click; that retry must not undo the insert
    // it just asked for (upstream's insert answers SUCCESS, so no retry follows there).
    if inserted_recently(&key) {
        return None;
    }
    slot_stack(&*host, level, pos)?;
    let request = Request::Take {
        player: click.player,
        hand: click.hand,
    };
    if let Some(replaced) = queue(request, key.clone()) {
        refund(host, &key, replaced);
    }
    Some(InteractionResult::Success)
}

/// Puts the acting player's held stack (its components kept) into the altar's slot:
/// the `/neovitae insertheld` half, for a scenario that needs an orb with its tank and
/// binding in the slot, which the item-id form cannot express.
fn insert_held(host: &mut dyn ServerHost, level: LevelRef, pos: [i32; 3], uuid: u128) -> bool {
    let place = ItemPlace::PlayerHand {
        player: uuid,
        hand: Hand::Main,
    };
    let held = place.resource(host).and_then(|held| held.to_stack(1));
    let (Some(stack), Some(entity)) = (held, altar_entity(&*host, level, pos)) else {
        return false;
    };
    host.transaction(|host, tx| {
        entity
            .set_item_slot(host, tx, SLOT_U32, Some(stack))
            .map_err(|_| ())
    })
    .is_ok()
}

/// One click that reached a hook on the altar, for the readout.
fn count_click(host: &mut dyn ServerHost, level: LevelRef, pos: [i32; 3], key: &str) {
    let Some(entity) = altar_entity(&*host, level, pos) else {
        return;
    };
    let Some(mut data) = entity.data(&*host) else {
        return;
    };
    let count = read_int(&data, key).wrapping_add(1);
    write_int(&mut data, key, count);
    let _ = entity.merge_data(host, data);
}

/// The bucket's exchange with the altar's I/O tanks (NeoForge's
/// `FluidUtil.interactWithFluidHandler`): a full Essentia Vitae bucket fills the
/// input tank, an empty bucket drains the output tank, and the clicked hand's
/// bucket becomes the other one. `None` for any other item, or when the tanks
/// take nothing, so the altar's slot click still runs as upstream's block does.
fn use_bucket(host: &mut dyn ServerHost, click: &BlockClick<'_>) -> Option<InteractionResult> {
    let stack = click.stack.filter(|stack| stack.count() > 0)?;
    let id = stack.item().id(&*host);
    let filling = id == ESSENTIA_VITAE_BUCKET;
    if !filling && id != BUCKET {
        return None;
    }
    let level = host.level(click.dimension.key().id())?;
    let pos = click.pos;
    let key = altar_key(&*host, level, pos)?;
    let fluid = host.fluid_key(ESSENTIA_VITAE)?;
    let resource = FluidResource::of(&FluidStack::new(fluid, 1));
    let tank = if filling { INPUT_TANK } else { OUTPUT_TANK };
    let to = if filling {
        BUCKET
    } else {
        ESSENTIA_VITAE_BUCKET
    };
    // The move and the hand's exchange are one transaction: a tank that takes
    // less than a bucket (or a hand that cannot be exchanged) changes nothing.
    let moved = host
        .transaction(|host, tx| -> Result<(), ()> {
            let taken = {
                let Some(tanks) = level.capability(host, &FLUIDS, pos, None) else {
                    return Err(());
                };
                let room = tanks
                    .capacity(host, tank, &resource)
                    .saturating_sub(tanks.amount(host, tank));
                if room < BUCKET_MB {
                    return Err(());
                }
                if filling {
                    tanks.insert(host, tx, tank, &resource, BUCKET_MB)
                } else {
                    tanks.extract(host, tx, tank, &resource, BUCKET_MB)
                }
            };
            if taken < BUCKET_MB {
                return Err(());
            }
            if !exchange_in_hand(host, click, to) {
                return Err(());
            }
            Ok(())
        })
        .is_ok();
    if !moved {
        return None;
    }
    mark_insert(key);
    Some(InteractionResult::Success)
}

/// Swaps the clicked hand's one bucket for `to`; a creative player keeps theirs,
/// as vanilla's buckets do. Answers whether the hand now holds it.
fn exchange_in_hand(host: &mut dyn ServerHost, click: &BlockClick<'_>, to: &str) -> bool {
    if host
        .player(click.player)
        .and_then(|player| player.game_mode(&*host))
        == Some(GameMode::Creative)
    {
        return true;
    }
    let Some(stack) = item_stack(&*host, to, 1) else {
        return false;
    };
    let place = ItemPlace::PlayerHand {
        player: click.player,
        hand: click.hand,
    };
    let resource = ItemResource::of(&stack);
    let mut done = false;
    let _ = host.transaction(|host, tx| {
        done = place.exchange(host, tx, &resource, 1) == 1;
        Ok::<(), ()>(())
    });
    done
}

// ---------------------------------------------------------------------------
// The orb
// ---------------------------------------------------------------------------

/// An Orb of Vitae's item Part: `BloodOrbItem.use`. Near an altar it trades health for LP. In
/// creative it fills the altar's room, as upstream's `instabuild` branch does, and a full altar
/// leaves the sacrifice to the orb's own tank; in survival the sacrifice is queued and settled by
/// the altar's next tick, because a player's health is not written from inside their own item use.
pub struct Orb;

#[mod_api::horizon_part]
impl ItemPart for Orb {
    fn use_item(
        &self,
        host: HostSide<'_>,
        event: &mut UseItemEvent<'_>,
    ) -> Option<InteractionResult> {
        let HostSide::Server(server) = host else {
            return None;
        };
        // IBindable's first right click binds the orb to its player
        // (`CommonEventHandler.onInteract`): the click is consumed, as upstream cancels it
        // for a BloodOrbItem. The Anima network it names is not carried.
        if event.stack.get(&OrbBinding).is_none() {
            let name = server
                .player(event.player)?
                .name(&*server)
                .unwrap_or_default();
            let binding = Binding {
                uuid: format!("{:032x}", event.player),
                name,
            };
            let place = ItemPlace::PlayerHand {
                player: event.player,
                hand: event.hand,
            };
            let bound = write_binding(&mut *server, &place, binding);
            return bound.then_some(InteractionResult::SuccessServer);
        }
        let stats = runtime::orb_stats(&event.stack.item().id(&*server))?;
        let player = server.player(event.player)?;
        let level = player.level(&*server)?;
        let at = player.entity().position(&*server)?;
        let at = [
            at[0].floor() as i32,
            at[1].floor() as i32,
            at[2].floor() as i32,
        ];
        let altar_pos = find_altar(&*server, level, at)?;
        let entity = altar_entity(&*server, level, altar_pos)?;
        let mut data = entity.data(&*server)?;
        let mut altar = read_altar(&data);
        let room = (altar.capacity() - altar.lp).max(0);
        if player.game_mode(&*server) == Some(GameMode::Creative) {
            // Upstream: a creative player pays nothing and fills the room; a
            // full altar sends it into the orb's tank instead.
            if room > 0 {
                altar.add_lp(room);
                let check = read_int(&data, KEY_CHECK);
                write_altar(&mut data, &altar, check);
                let _ = entity.merge_data(server, data);
                return Some(InteractionResult::SuccessServer);
            }
            let filled =
                fill_hand_orb(&mut *server, event.player, event.hand, stats.fluid_capacity);
            return (filled > 0).then_some(InteractionResult::SuccessServer);
        }
        let (_, held, capacity) = hand_orb(&mut *server, event.player, event.hand)?;
        if room <= 0 && held >= capacity {
            // Nowhere to put the sacrifice: upstream answers FAIL and pays nothing.
            return None;
        }
        let key = altar_key(&*server, level, altar_pos)?;
        queue_sacrifice(event.player, event.hand, key, room <= 0);
        Some(InteractionResult::SuccessServer)
    }
}

/// The component id of the orb's tank.
fn orb_component() -> ComponentId {
    ComponentId::new(ORB_FLUID).expect("the orb component id is namespaced")
}

/// The Essentia Vitae amount in an orb-tank component value, 0 for anything else.
fn tank_amount(value: &Tag) -> i32 {
    let Tag::Compound(content) = value else {
        return 0;
    };
    let id = match content.get(&"id".into()) {
        Some(Tag::String(id)) => id.to_string_lossy(),
        _ => return 0,
    };
    let amount = match content.get(&"amount".into()) {
        Some(&Tag::Int(amount)) => amount.max(0),
        _ => return 0,
    };
    if id == ESSENTIA_VITAE { amount } else { 0 }
}

/// The orb-tank component for `amount` mB of Essentia Vitae (upstream's `SimpleFluidContent`).
fn tank_tag(amount: i32) -> Tag {
    let mut content = Compound::new();
    content.insert("id".into(), Tag::String(ESSENTIA_VITAE.into()));
    content.insert("amount".into(), Tag::Int(amount));
    Tag::Compound(content)
}

/// The orb tank's component descriptor: `{id: neovitae:essentia_vitae, amount}`.
struct OrbTank;

impl Component for OrbTank {
    type Value = i32;
    fn id(&self) -> &str {
        ORB_FLUID
    }
    fn decode(&self, value: &Tag) -> Option<i32> {
        Some(tank_amount(value))
    }
    fn encode(&self, amount: i32) -> Tag {
        tank_tag(amount)
    }
}

/// An orb's soul binding, as the jar's `neovitae:binding` component holds it: the
/// owner's uuid and name. The Anima network (the uuid's only upstream consumer) is
/// not carried; this port reads it as the altar-slot filling's gate.
#[derive(Clone, Debug, PartialEq, Eq)]
struct Binding {
    uuid: String,
    name: String,
}

/// The binding component's descriptor: `{uuid, name}`.
struct OrbBinding;

impl Component for OrbBinding {
    type Value = Binding;
    fn id(&self) -> &str {
        ORB_BINDING
    }
    fn decode(&self, value: &Tag) -> Option<Binding> {
        let Tag::Compound(content) = value else {
            return None;
        };
        let uuid = match content.get(&"uuid".into()) {
            Some(Tag::String(uuid)) => uuid.to_string_lossy(),
            _ => return None,
        };
        let name = match content.get(&"name".into()) {
            Some(Tag::String(name)) => name.to_string_lossy(),
            _ => String::new(),
        };
        (!uuid.is_empty()).then_some(Binding { uuid, name })
    }
    fn encode(&self, binding: Binding) -> Tag {
        let mut content = Compound::new();
        content.insert("uuid".into(), Tag::String(binding.uuid.as_str().into()));
        content.insert("name".into(), Tag::String(binding.name.as_str().into()));
        Tag::Compound(content)
    }
}

/// The binding component id, for an [`ItemResource`] read.
fn binding_component() -> ComponentId {
    ComponentId::new(ORB_BINDING).expect("the binding component id is namespaced")
}

/// The binding of the orb in `resource`, decoded, `None` for an unbound orb.
fn binding_of_resource(host: &dyn Host, resource: &ItemResource) -> Option<Binding> {
    let value = resource.value(host, &binding_component())?;
    OrbBinding.decode(&value)
}

/// Writes the orb's binding on the live stack at `place` (the same
/// `ItemPlace::edit` route as the tank write).
fn write_binding(host: &mut dyn ServerHost, place: &ItemPlace, binding: Binding) -> bool {
    let outcome = host.transaction(|host, tx| -> Result<(), ()> {
        let wrote = place.edit(host, tx, |stack| {
            let _ = stack.set(&OrbBinding, binding.clone());
        });
        if wrote { Ok(()) } else { Err(()) }
    });
    outcome.is_ok()
}

/// Writes the orb's tank on the live stack at `place`: `ItemPlace::edit` updates a held
/// stack's components in place (an exchange would take and re-insert the whole item).
fn write_orb_tank(host: &mut dyn ServerHost, place: &ItemPlace, amount: i32) -> bool {
    let outcome = host.transaction(|host, tx| -> Result<(), ()> {
        let wrote = place.edit(host, tx, |stack| {
            if amount > 0 {
                let _ = stack.set(&OrbTank, amount);
            } else {
                stack.remove(&OrbTank);
            }
        });
        if wrote { Ok(()) } else { Err(()) }
    });
    outcome.is_ok()
}

/// The orb in `hand`: its id, its tank's amount and its capacity. `None` when the
/// hand holds no Orb of Vitae.
fn hand_orb(host: &mut dyn ServerHost, player: u128, hand: Hand) -> Option<(String, i32, i32)> {
    let place = ItemPlace::PlayerHand { player, hand };
    let resource = place.resource(host)?;
    let id = resource.item().id(&*host);
    let stats = runtime::orb_stats(&id)?;
    let amount = resource
        .value(&*host, &orb_component())
        .as_ref()
        .map_or(0, tank_amount);
    Some((id, amount, stats.fluid_capacity))
}

/// Adds up to `amount` LP of Essentia Vitae to the orb in `hand`, through the
/// hand's own item place (the write goes to the inventory slot). Answers what was
/// added: `OrbFluidHandler.fillInternal`.
fn fill_hand_orb(host: &mut dyn ServerHost, player: u128, hand: Hand, amount: i32) -> i32 {
    let place = ItemPlace::PlayerHand { player, hand };
    let Some(resource) = place.resource(host) else {
        return 0;
    };
    let id = resource.item().id(&*host);
    let Some(stats) = runtime::orb_stats(&id) else {
        return 0;
    };
    let held = resource
        .value(&*host, &orb_component())
        .and_then(|value| OrbTank.decode(&value))
        .unwrap_or(0);
    let filled = runtime::orb_fill(held, stats.fluid_capacity, amount);
    if filled <= 0 {
        return 0;
    }
    if write_orb_tank(host, &place, held + filled) {
        filled
    } else {
        0
    }
}

/// The altar within `ORB_ALTAR_RANGE` of `at`, as `AltarUtil.findAltar` scans.
fn find_altar(host: &dyn Host, level: LevelRef, at: [i32; 3]) -> Option<[i32; 3]> {
    let altar = host.block_key(ALTAR)?;
    for dx in -ORB_ALTAR_RANGE..=ORB_ALTAR_RANGE {
        for dy in -ORB_ALTAR_RANGE..=ORB_ALTAR_RANGE {
            for dz in -ORB_ALTAR_RANGE..=ORB_ALTAR_RANGE {
                let pos = [at[0] + dx, at[1] + dy, at[2] + dz];
                if level.block(host, pos) == Some(altar) {
                    return Some(pos);
                }
            }
        }
    }
    None
}

// ---------------------------------------------------------------------------
// One server tick of the altar
// ---------------------------------------------------------------------------

/// One server tick (`AraVitaeTile.tick`): settle a queued click, pay a queued self-sacrifice,
/// revalidate the structure every five seconds, run the crafting loop, then store the result.
fn tick(host: &mut dyn ServerHost, event: &mut BlockEntityTickEvent<'_>) {
    let Some(level) = level_in_place(host) else {
        return;
    };
    let Some(key) = altar_key(&*host, level, event.pos) else {
        return;
    };
    if event.entity.items.is_empty() {
        event.entity.items.resize(SLOT + 1, None);
    }
    settle_request(host, &key, &mut event.entity.items);
    let mut altar = read_altar(&event.entity.nbt);
    // Upstream clears the one-tick signal at the top of every tick
    // (`AraVitaeTile.tick`); a completed craft below sets it again.
    altar.signal = false;
    settle_sacrifice(host, &key, &mut altar);
    // The spike trap's landed hits credit this altar when the trap that made
    // them is inside its 16-block box (`SpikeTrapBlockEntity.onSpikeKill` ->
    // `AraVitaeTile.addSacrificeEV`).
    if let Some(dimension) = level.dimension().id(&*host) {
        let credits = credit_tally()
            .lock()
            .expect("the spike credit tally is only locked for one mark or drain")
            .drain_near(&dimension, event.pos);
        for credit in credits {
            let ev = spike_ev(&*host, &credit.kind);
            if ev > 0 {
                altar.add_sacrifice(ev);
            }
        }
    }
    let check = read_int(&event.entity.nbt, KEY_CHECK).wrapping_add(1);
    if check % STRUCTURE_CHECK_INTERVAL == 0 || altar.tier < 0 {
        let (found, stats) = scan(&*host, level, event.pos);
        altar.set_structure(found, stats);
    }
    // The slot's orb, when it is a bound Orb of Vitae: upstream's `canFill`
    // (`AraVitaeTile.checkAction`), which takes the slot over from the recipe loop.
    let held = event.entity.items[SLOT].clone();
    let can_fill = held.as_ref().is_some_and(|stack| {
        runtime::is_blood_orb(&stack.item().id(&*host)) && stack.get(&OrbBinding).is_some()
    });
    // The slot's recipe, matched once: it is also the altar's busy state for the
    // fluid step (`isActive` upstream: a matched recipe or orb filling). A
    // cooldown altar is not active.
    let recipe = held.as_ref().and_then(|stack| {
        recipe_for(&stack.item().id(&*host), altar.tier, |tag, item| {
            in_tag(&*host, item, tag)
        })
    });
    let active = altar.cooldown == 0 && (recipe.is_some() || can_fill);
    // Every `tick_rate` ticks the altar moves its I/O fluid: input -> main ->
    // output, and while it is idle the main tank -> the charging tank
    // (`AraVitaeTile.tick` calls `tickFluidTransfer` on that period).
    if altar.fluid_due(check) {
        altar.transfer_fluids(active);
    }
    // The reserve tops the main tank back up every tick, before the crafting
    // loop reads it (`AraVitaeTile.tick` calls `tickReserve` first).
    altar.move_reserve();
    if altar.cooldown > 0 {
        altar.cooldown -= 1;
    }
    if altar.cooldown == 0 {
        if can_fill {
            if let Some(mut stack) = held {
                // `tickOrbFilling`: the bound orb's fluid drains into the main tank.
                // The Anima-network branches (no altar room, an empty orb) are not
                // carried: this port has no Anima network.
                if let Some(stats) = runtime::orb_stats(&stack.item().id(&*host)) {
                    let amount = stack.get(&OrbTank).unwrap_or(0);
                    let drained = altar.fill_from_orb(amount, stats.fill_rate);
                    if drained > 0 {
                        let left = amount - drained;
                        if left > 0 {
                            let _ = stack.set(&OrbTank, left);
                        } else {
                            stack.remove(&OrbTank);
                        }
                        event.entity.items[SLOT] = Some(stack);
                    }
                }
            }
        } else if let Some(stack) = held {
            let count = i32::try_from(stack.count()).unwrap_or(1);
            // The tier-0 bootstrap leech: a tier-0 recipe short of LP drains the
            // nearby players every fifth tick (`AraVitaeTile.tickRecipeCrafting`).
            if let Some(recipe) = recipe
                && recipe.min_tier == 0
                && runtime::leech_due(check)
                && altar.short_of_lp(recipe, count)
            {
                leech_nearby_players(host, event.pos, &mut altar);
            }
            if altar.craft_tick(recipe, count) == Craft::Done {
                if let Some(recipe) = recipe
                    && let Some(output) = item_stack(&*host, recipe.output, stack.count())
                {
                    event.entity.items[SLOT] = Some(output);
                }
                // `completeCrafting`: a craft on an altar standing on a
                // PULSE_ON_CRAFTING block (a redstone lamp or a note block) sets
                // the one-tick signal the block answers.
                let below = [event.pos[0], event.pos[1] - 1, event.pos[2]];
                if let Some(block) = block_id(&*host, level, below) {
                    altar.signal = runtime::pulse_on_crafting(&block);
                }
            }
        }
    }
    write_altar(&mut event.entity.nbt, &altar, check);
    publish_analog(host, level, event.pos, altar.analog_signal());
    publish_signal(host, level, event.pos, altar.signal);
}

// ---------------------------------------------------------------------------
// The comparator mirror
// ---------------------------------------------------------------------------

/// The comparator strength each altar last published, keyed by dimension and position.
/// The `analog_output` hook is handed a `LevelHost` only, which cannot reach a block
/// entity, so the altar's tick mirrors its own answer here (the `actuallyadditions`
/// pattern).
type AnalogCache = std::collections::HashMap<(String, [i32; 3]), i32>;

fn analog_cache() -> &'static Mutex<AnalogCache> {
    static ANALOG: OnceLock<Mutex<AnalogCache>> = OnceLock::new();
    ANALOG.get_or_init(|| Mutex::new(std::collections::HashMap::new()))
}

/// The strength a comparator at `pos` reads from the altar in `dimension`, 0..15.
fn analog_at(dimension: &str, pos: [i32; 3]) -> i32 {
    analog_cache()
        .lock()
        .unwrap_or_else(std::sync::PoisonError::into_inner)
        .get(&(dimension.to_owned(), pos))
        .copied()
        .unwrap_or(0)
        .clamp(0, 15)
}

/// Publish the altar's comparator strength. A change wakes the comparators beside it
/// (`Level.updateNeighbourForOutputSignal`): without it a signal that changed while the
/// block state did not would never be re-read.
fn publish_analog(host: &mut dyn ServerHost, level: LevelRef, pos: [i32; 3], strength: i32) {
    let dimension = level.dimension().id(&*host).unwrap_or_default();
    let changed = {
        let mut map = analog_cache()
            .lock()
            .unwrap_or_else(std::sync::PoisonError::into_inner);
        map.insert((dimension, pos), strength) != Some(strength)
    };
    let update = mod_api::NeighbourUpdate::OutputSignal;
    if changed && let Some(state) = level.block_state(&*host, pos) {
        let _ = level.update_neighbors(host, pos, state, update);
    }
}

/// The one-tick pulse each altar last published, keyed like [`AnalogCache`]: the
/// `block_signal` hook is handed a `LevelHost` only, so the altar's tick mirrors
/// its own answer instead of reading the block entity (upstream reads
/// `altar.isSignaling()` live).
type SignalCache = std::collections::HashMap<(String, [i32; 3]), bool>;

fn signal_cache() -> &'static Mutex<SignalCache> {
    static SIGNAL: OnceLock<Mutex<SignalCache>> = OnceLock::new();
    SIGNAL.get_or_init(|| Mutex::new(std::collections::HashMap::new()))
}

/// Whether the altar in `dimension` at `pos` is pulsing right now.
fn signal_at(dimension: &str, pos: [i32; 3]) -> bool {
    signal_cache()
        .lock()
        .unwrap_or_else(std::sync::PoisonError::into_inner)
        .get(&(dimension.to_owned(), pos))
        .copied()
        .unwrap_or(false)
}

/// Publish the altar's pulse and, on a change, wake its neighbours: upstream's
/// `setSignaling` calls `updateNeighborsAt`, and without it the dust would keep
/// the old power (the block state does not change).
fn publish_signal(host: &mut dyn ServerHost, level: LevelRef, pos: [i32; 3], signaling: bool) {
    let dimension = level.dimension().id(&*host).unwrap_or_default();
    let changed = {
        let mut map = signal_cache()
            .lock()
            .unwrap_or_else(std::sync::PoisonError::into_inner);
        map.insert((dimension, pos), signaling) != Some(signaling)
    };
    let update = mod_api::NeighbourUpdate::Neighbours;
    if changed && let Some(state) = level.block_state(&*host, pos) {
        let _ = level.update_neighbors(host, pos, state, update);
    }
}

/// The altar's tier and the runes' modifiers at its layout's `upgrade` positions
/// (`AltarUtil.getTier` + `scanForRunes` + `calculateStats`).
fn scan(host: &dyn Host, level: LevelRef, pos: [i32; 3]) -> (i32, RuneStats) {
    let found = tier(|offset| block_id(host, level, add(pos, offset)));
    let Ok(index) = usize::try_from(found) else {
        return (found, RuneStats::NONE);
    };
    let Some(layout) = runtime::TIERS.get(index).copied() else {
        return (found, RuneStats::NONE);
    };
    let runes: Vec<String> = layout
        .iter()
        .filter(|component| component.upgrade)
        .filter_map(|component| block_id(host, level, add(pos, component.offset)))
        .collect();
    let borrowed: Vec<&str> = runes.iter().map(String::as_str).collect();
    (found, RuneStats::of(&borrowed))
}

/// The level the server is ticking now: the one a block-entity tick runs in.
fn level_in_place(host: &dyn ServerHost) -> Option<LevelRef> {
    host.levels()
        .list_levels()
        .into_iter()
        .find(|&level| level.in_place(host))
}

// ---------------------------------------------------------------------------
// Queued click work
// ---------------------------------------------------------------------------

/// A slot move a click asked for, applied by the altar's next tick.
enum Request {
    /// This one-item stack into the free slot, for this player (who is given it back if the slot
    /// is filled before the tick).
    Insert {
        stack: ItemStack,
        player: u128,
        hand: Hand,
    },
    /// The slot's stack into this player's hand.
    Take { player: u128, hand: Hand },
}

fn requests() -> &'static Mutex<Pending<Request>> {
    static REQUESTS: OnceLock<Mutex<Pending<Request>>> = OnceLock::new();
    REQUESTS.get_or_init(|| Mutex::new(Pending::default()))
}

fn queue(request: Request, key: AltarKey) -> Option<Request> {
    let mut waiting = requests()
        .lock()
        .expect("the altar's request queue is only locked for one push or take");
    waiting.push(key, request)
}

/// Gives back what an insert request had reserved: the item goes back into the clicked hand, then
/// into the player's inventory, or — when it does not fit, or the request recorded no player —
/// back into the altar's queue, so the next tick tries again. A take reserved nothing.
fn refund(host: &mut dyn ServerHost, key: &AltarKey, request: Request) {
    let Request::Insert {
        stack,
        player,
        hand,
    } = request
    else {
        return;
    };
    let leftover = if player == 0 {
        Some(stack)
    } else {
        give_back(host, player, hand, stack)
    };
    if let Some(stack) = leftover {
        let mut waiting = requests()
            .lock()
            .expect("the altar's request queue is only locked for one push or take");
        waiting.push(
            key.clone(),
            Request::Insert {
                stack,
                player,
                hand,
            },
        );
    }
}

/// Applies a queued insert or take for `key`'s altar (`AraVitaeBlock.useItemOn`'s slot moves).
fn settle_request(host: &mut dyn ServerHost, key: &AltarKey, items: &mut [Option<ItemStack>]) {
    let request = {
        let mut waiting = requests()
            .lock()
            .expect("the altar's request queue is only locked for one push or take");
        waiting.take(key)
    };
    let Some(request) = request else {
        return;
    };
    match request {
        Request::Insert {
            stack,
            player,
            hand,
        } => {
            if items[SLOT].is_none() {
                items[SLOT] = Some(stack);
            } else {
                // Another click filled the slot first: the reservation goes back to the player who
                // made it (or to this altar's next tick), never into nothing.
                refund(
                    host,
                    key,
                    Request::Insert {
                        stack,
                        player,
                        hand,
                    },
                );
            }
        }
        Request::Take { player, hand } => {
            let Some(stack) = items[SLOT].take() else {
                return;
            };
            if let Some(left) = give_back(host, player, hand, stack) {
                items[SLOT] = Some(left);
            }
        }
    }
}

/// Puts `stack` back with `player`: into the hand that clicked, then into the inventory. What does
/// not fit comes back for the caller to keep.
fn give_back(
    host: &mut dyn ServerHost,
    player: u128,
    hand: Hand,
    stack: ItemStack,
) -> Option<ItemStack> {
    let resource = ItemResource::of(&stack);
    let count = stack.count();
    let in_hand = host
        .transaction(|host, tx| {
            let place = ItemPlace::PlayerHand { player, hand };
            Ok::<u32, ()>(place.insert(host, tx, &resource, count))
        })
        .unwrap_or(0);
    if in_hand == count {
        return None;
    }
    give_inventory(host, player, resource.to_stack(count - in_hand)?)
}

/// Fills a player's inventory with `stack`: the stacks of the same item first, then the empty
/// slots. What does not fit comes back.
fn give_inventory(host: &mut dyn ServerHost, uuid: u128, stack: ItemStack) -> Option<ItemStack> {
    let player = host.player(uuid)?;
    let max = host.max_stack_size(stack.item()).unwrap_or(64).max(1);
    let mut left = stack;
    let mut taken: Vec<u32> = Vec::new();
    for (slot, here) in player.inventory_slots(&*host).unwrap_or_default() {
        taken.push(slot);
        if left.count() == 0 {
            break;
        }
        if !here.is_stackable_with(&left) {
            continue;
        }
        let room = max.saturating_sub(here.count());
        if room == 0 {
            continue;
        }
        let moved = room.min(left.count());
        let mut grown = here.clone();
        if grown.grow(moved).is_err() {
            continue;
        }
        if player.set_inventory_slot(host, slot, Some(grown)).is_err() {
            continue;
        }
        left = left.shrink(moved)?;
    }
    for slot in 0..INVENTORY_SLOTS {
        if left.count() == 0 {
            break;
        }
        if taken.contains(&slot) {
            continue;
        }
        let moved = max.min(left.count());
        let put = ItemResource::of(&left).to_stack(moved)?;
        if player.set_inventory_slot(host, slot, Some(put)).is_err() {
            continue;
        }
        left = left.shrink(moved)?;
    }
    Some(left)
}

// ---------------------------------------------------------------------------
// A queued self-sacrifice
// ---------------------------------------------------------------------------

/// A queued orb click: who clicked, which hand held the orb, and where the LP goes.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
struct Sacrifice {
    player: u128,
    hand: Hand,
    /// true: the LP goes into the clicked orb's tank; false: into the altar.
    orb: bool,
}

fn sacrifices() -> &'static Mutex<Pending<Sacrifice>> {
    static SACRIFICES: OnceLock<Mutex<Pending<Sacrifice>>> = OnceLock::new();
    SACRIFICES.get_or_init(|| Mutex::new(Pending::default()))
}

fn queue_sacrifice(player: u128, hand: Hand, key: AltarKey, orb: bool) {
    let mut waiting = sacrifices()
        .lock()
        .expect("the sacrifice queue is only locked for one push or take");
    // A second orb click before the tick replaces the first; the replaced click committed nothing,
    // so nothing has to be given back.
    let _replaced = waiting.push(key, Sacrifice { player, hand, orb });
}

/// Pays a queued sacrifice: the typed hurt of `BloodOrbItem.use`, then credit the health actually
/// lost (upstream's `takeSacrifice` measures the same) to the altar or to the orb's tank.
fn settle_sacrifice(host: &mut dyn ServerHost, key: &AltarKey, altar: &mut Altar) {
    let entry = {
        let mut waiting = sacrifices()
            .lock()
            .expect("the sacrifice queue is only locked for one push or take");
        waiting.take(key)
    };
    let Some(request) = entry else {
        return;
    };
    let Some(player) = host.player(request.player) else {
        return;
    };
    // Address the resolved player entity, never a name interpolated into a command: a name from
    // an offline-mode login may carry selector punctuation (`@e`, `@a`), which would let one
    // player redirect the console-level damage to someone else. `LivingRef::hurt` is the typed
    // path the engine's own hurt takes (damage type, armour, cooldown and hurt hooks kept).
    let lost = take_sacrifice(host, player, ORB_SACRIFICE_HEALTH as f32).unwrap_or(0.0);
    let credit = lost.round() as i32;
    if request.orb {
        // Upstream fills the orb with the raw conversion; the altar's
        // self-sacrifice runes apply only when the altar takes the credit.
        fill_hand_orb(
            host,
            request.player,
            request.hand,
            runtime::sacrifice_lp(credit),
        );
    } else {
        altar.add_self_sacrifice(credit);
    }
}

fn health_of(host: &dyn Host, player: PlayerRef) -> Option<f32> {
    let living = host.living(player.entity())?;
    living.health(host)
}

// ---------------------------------------------------------------------------
// The tier-0 bootstrap leech
// ---------------------------------------------------------------------------

/// Drains the nearby players a short tier-0 altar needs (`AraVitaeTile.leechNearbyPlayers`):
/// every survival player in the altar's 4-block box, above three health and carrying no blood
/// orb loses one health, and the health actually lost is credited as LP (the self-sacrifice
/// runes included, as upstream's `addSacrificeEV`).
fn leech_nearby_players(host: &mut dyn ServerHost, pos: [i32; 3], altar: &mut Altar) {
    for player in host.players().server_players() {
        if player
            .game_mode(&*host)
            .is_some_and(|mode| matches!(mode, GameMode::Creative | GameMode::Spectator))
        {
            continue;
        }
        if player.entity().permanently_invulnerable(&*host) == Some(true) {
            continue;
        }
        let Some(at) = player.entity().position(&*host) else {
            continue;
        };
        if !runtime::in_leech_range(pos, at) {
            continue;
        }
        let Some(living) = host.living(player.entity()) else {
            continue;
        };
        let Some(health) = living.health(&*host) else {
            continue;
        };
        if health <= runtime::BOOTSTRAP_LEECH_FLOOR || has_blood_orb(&*host, player) {
            continue;
        }
        let Some(lost) = take_sacrifice(host, player, runtime::BOOTSTRAP_LEECH_HP) else {
            continue;
        };
        if lost <= 0.0 {
            continue;
        }
        let lp = altar.leech_lp(lost);
        altar.add_lp(lp);
    }
}

/// Whether the player carries a blood orb anywhere in their inventory
/// (`hasBloodOrb`): any orb of the mod's family blocks the leech.
fn has_blood_orb(host: &dyn Host, player: PlayerRef) -> bool {
    player
        .inventory_slots(host)
        .unwrap_or_default()
        .iter()
        .any(|(_, stack)| runtime::is_blood_orb(&stack.item().id(host)))
}

/// Upstream's `AltarUtil.takeSacrifice`: lift the absorption shield, clear the hurt cooldown,
/// hurt for `amount`, put the shield back; answers the health actually lost.
fn take_sacrifice(host: &mut dyn ServerHost, player: PlayerRef, amount: f32) -> Option<f32> {
    let living = host.living(player.entity())?;
    let before = living.health(&*host)?;
    let shield = living.absorption(&*host).unwrap_or(0.0);
    if shield > 0.0 {
        let _ = living.set_absorption(host, 0.0);
    }
    let _ = player.entity().set_invulnerable_time(host, 0);
    let _ = player
        .entity()
        .hurt(host, SACRIFICE_DAMAGE, amount, None, None);
    if shield > 0.0 {
        let _ = living.set_absorption(host, shield);
    }
    let after = health_of(&*host, player).unwrap_or(before);
    Some((before - after).max(0.0))
}

// ---------------------------------------------------------------------------
// The `/neovitae` harness controls
// ---------------------------------------------------------------------------

/// `/neovitae altar|lp|insert` (`Hooks::run_mod_command`). Upstream has no commands; the readout
/// text is kept byte-identical to 0.1.0's.
pub fn run_command(host: &mut dyn ServerHost, event: &mut RunModCommandEvent<'_>) -> Flow {
    let invocation = event.command;
    let Some(root) = invocation.literals.first().map(String::as_str) else {
        return Flow::Continue;
    };
    if root != "neovitae" {
        return Flow::Continue;
    }
    let sub = invocation.literals.get(1).map(String::as_str);
    let level = invocation
        .dimension
        .id(&*host)
        .and_then(|id| host.level(&id));
    match sub {
        Some("altar") => {
            let Some(pos) = block_pos(invocation, "pos") else {
                say(host, "usage: /neovitae altar <x> <y> <z>");
                return Flow::Cancel;
            };
            let line = match level {
                Some(level) => readout(host, level, pos),
                None => format!("{pos:?} is not a mod block entity."),
            };
            say(host, &line);
        }
        Some("lp") => {
            let (Some(pos), Some(amount)) =
                (block_pos(invocation, "pos"), integer(invocation, "amount"))
            else {
                say(host, "usage: /neovitae lp <x> <y> <z> <amount>");
                return Flow::Cancel;
            };
            let Some(level) = level else {
                say(host, &format!("{pos:?} is not an Ara Vitae."));
                return Flow::Cancel;
            };
            let Some(entity) = altar_entity(&*host, level, pos) else {
                say(host, &format!("{pos:?} is not an Ara Vitae."));
                return Flow::Cancel;
            };
            let Some(mut data) = entity.data(&*host) else {
                say(host, &format!("{pos:?} is not an Ara Vitae."));
                return Flow::Cancel;
            };
            let mut altar = read_altar(&data);
            let capacity = altar.capacity();
            let wanted = amount.clamp(0, capacity);
            altar.lp = wanted;
            let check = read_int(&data, KEY_CHECK);
            write_altar(&mut data, &altar, check);
            // `merge_data` answers `Ok(false)` for data the entity already held, which is a
            // successful no-op; 0.1.0 reported the entity being ours, so only a refused write is
            // "not an Ara Vitae".
            let wrote = entity.merge_data(host, data).is_ok();
            let line = if wrote {
                format!("Ara Vitae at {pos:?}: main tank set to {wanted}/{capacity}.")
            } else {
                format!("{pos:?} is not an Ara Vitae.")
            };
            say(host, &line);
        }
        Some("insert") => {
            let (Some(pos), Some(item)) = (block_pos(invocation, "pos"), text(invocation, "item"))
            else {
                say(host, "usage: /neovitae insert <x> <y> <z> <item>");
                return Flow::Cancel;
            };
            let placed = level
                .and_then(|level| {
                    let entity = altar_entity(&*host, level, pos)?;
                    let stack = item_stack(&*host, item, 1)?;
                    host.transaction(|host, tx| {
                        entity
                            .set_item_slot(host, tx, SLOT_U32, Some(stack))
                            .map_err(|_| ())
                    })
                    .ok()
                })
                .unwrap_or(false);
            say(
                host,
                &format!("Ara Vitae at {pos:?}: insert {item} -> {placed}"),
            );
        }
        Some("insertheld") => {
            let Some(pos) = block_pos(invocation, "pos") else {
                say(host, "usage: /neovitae insertheld <x> <y> <z>");
                return Flow::Cancel;
            };
            let uuid = match event.source {
                CommandSource::Player { player, .. } => Some(player.uuid()),
                _ => None,
            };
            let placed = match (uuid, level) {
                (Some(uuid), Some(level)) => insert_held(host, level, pos, uuid),
                _ => false,
            };
            say(
                host,
                &format!("Ara Vitae at {pos:?}: insert held -> {placed}"),
            );
        }
        Some("tank") => {
            let (Some(pos), Some(tank), Some(amount)) = (
                block_pos(invocation, "pos"),
                integer(invocation, "tank"),
                integer(invocation, "amount"),
            ) else {
                say(host, "usage: /neovitae tank <x> <y> <z> <tank> <amount>");
                return Flow::Cancel;
            };
            let Some(level) = level else {
                say(host, &format!("{pos:?} is not an Ara Vitae."));
                return Flow::Cancel;
            };
            let Some(entity) = altar_entity(&*host, level, pos) else {
                say(host, &format!("{pos:?} is not an Ara Vitae."));
                return Flow::Cancel;
            };
            let Some(mut data) = entity.data(&*host) else {
                say(host, &format!("{pos:?} is not an Ara Vitae."));
                return Flow::Cancel;
            };
            let mut altar = read_altar(&data);
            let wanted = match tank {
                0 | 1 => amount.clamp(0, altar.io_capacity()),
                2 => amount.clamp(0, altar.charging_capacity()),
                _ => {
                    say(
                        host,
                        "usage: /neovitae tank <x> <y> <z> <tank: 0 input, 1 output, 2 charging> <amount>",
                    );
                    return Flow::Cancel;
                }
            };
            match tank {
                0 => altar.input = wanted,
                1 => altar.output = wanted,
                _ => altar.charging = wanted,
            }
            let capacity = if tank == 2 {
                altar.charging_capacity()
            } else {
                altar.io_capacity()
            };
            let check = read_int(&data, KEY_CHECK);
            write_altar(&mut data, &altar, check);
            let wrote = entity.merge_data(host, data).is_ok();
            let line = if wrote {
                format!("Ara Vitae at {pos:?}: tank {tank} set to {wanted}/{capacity}.")
            } else {
                format!("{pos:?} is not an Ara Vitae.")
            };
            say(host, &line);
        }
        Some("orb") => {
            let uuid = match event.source {
                CommandSource::Player { player, .. } => Some(player.uuid()),
                _ => None,
            };
            let Some(uuid) = uuid else {
                say(host, "Only a player holds an orb.");
                return Flow::Cancel;
            };
            let place = ItemPlace::PlayerHand {
                player: uuid,
                hand: Hand::Main,
            };
            let Some(resource) = place.resource(host) else {
                say(host, "The main hand is empty.");
                return Flow::Cancel;
            };
            let id = resource.item().id(&*host);
            let Some(stats) = runtime::orb_stats(&id) else {
                say(host, &format!("{id} is not an Orb of Vitae."));
                return Flow::Cancel;
            };
            let capacity = stats.fluid_capacity;
            match integer(invocation, "amount") {
                Some(amount) => {
                    let wanted = amount.clamp(0, capacity);
                    let wrote = write_orb_tank(host, &place, wanted);
                    let line = if wrote {
                        format!("Orb {id}: {wanted}/{capacity}.")
                    } else {
                        format!("Orb {id}: the tank refused the write.")
                    };
                    say(host, &line);
                }
                None => {
                    let held = resource
                        .value(&*host, &orb_component())
                        .as_ref()
                        .map_or(0, tank_amount);
                    let owner = binding_of_resource(&*host, &resource)
                        .map(|binding| binding.name)
                        .unwrap_or_default();
                    let suffix = if owner.is_empty() {
                        String::new()
                    } else {
                        format!(" (bound to {owner})")
                    };
                    say(host, &format!("Orb {id}: {held}/{capacity}{suffix}."));
                }
            }
        }
        _ => say(
            host,
            "usage: /neovitae altar|lp|insert|insertheld|tank|orb ...",
        ),
    }
    Flow::Cancel
}

/// One feedback line to the command's source, vanilla's silence and track-output rules included.
fn say(host: &mut dyn ServerHost, line: &str) {
    let _ = host.commands().feedback(Text::literal(line));
}

/// The `pos` block-position argument.
fn block_pos(invocation: &mod_api::CommandInvocation, name: &str) -> Option<[i32; 3]> {
    match invocation.argument(name)? {
        CommandArgumentValue::BlockPos(pos) => Some(*pos),
        _ => None,
    }
}

/// A `word` or greedy `text` argument.
fn text<'a>(invocation: &'a mod_api::CommandInvocation, name: &str) -> Option<&'a str> {
    match invocation.argument(name)? {
        CommandArgumentValue::String(word) => Some(word.as_str()),
        _ => None,
    }
}

/// An `integer` argument.
fn integer(invocation: &mod_api::CommandInvocation, name: &str) -> Option<i32> {
    match invocation.argument(name)? {
        CommandArgumentValue::Integer(value) => Some(*value),
        _ => None,
    }
}

/// The altar's state, as `/neovitae altar` prints it (0.1.0's line, field for field).
fn readout(host: &mut dyn ServerHost, level: LevelRef, pos: [i32; 3]) -> String {
    let is_altar = host
        .block_key(ALTAR)
        .is_some_and(|altar| level.block(&*host, pos) == Some(altar));
    if !is_altar {
        return match host.block_entity(level, pos) {
            Some(_) => format!("{pos:?} is not an Ara Vitae."),
            None => format!("{pos:?} is not a mod block entity."),
        };
    }
    let Some(entity) = host.block_entity(level, pos) else {
        return format!("{pos:?} is not a mod block entity.");
    };
    let Some(data) = entity.data(&*host) else {
        return format!("{pos:?} is not a mod block entity.");
    };
    let altar = read_altar(&data);
    let slots = entity.item_slot(&*host, SLOT_U32).ok().flatten();
    let slot = match slots {
        Some(stack) => format!("{} x{}", stack.item().id(&*host), stack.count()),
        None => "empty".to_owned(),
    };
    let time = level.game_time(&*host).unwrap_or(0);
    format!(
        "Ara Vitae at {pos:?}: tier {}, lp {}/{}, reserve {}, progress {}, slots {}, slot {}, clicks {}/{}, in {}/{}, out {}/{}, charge {}/{}, orb {:.2}, t={}",
        altar.tier,
        altar.lp,
        altar.capacity(),
        altar.reserve,
        altar.progress,
        container().slots,
        slot,
        read_int(&data, KEY_USES),
        read_int(&data, KEY_RIGHT),
        altar.input,
        altar.io_capacity(),
        altar.output,
        altar.io_capacity(),
        altar.charging,
        altar.charging_capacity(),
        altar.orb_capacity_mod,
        time
    )
}

// ---------------------------------------------------------------------------
// The altar's place in the world
// ---------------------------------------------------------------------------

/// The altar's key: the level it stands in and its position, so two altars at the same
/// coordinates in different dimensions never share queued work.
fn altar_key(host: &dyn Host, level: LevelRef, pos: [i32; 3]) -> Option<AltarKey> {
    let dimension = level.dimension().id(host)?;
    Some(AltarKey::new(&dimension, pos))
}

/// The mod block entity at `pos`, when the block there is the altar.
fn altar_entity(host: &dyn Host, level: LevelRef, pos: [i32; 3]) -> Option<BlockEntityRef> {
    let altar = host.block_key(ALTAR)?;
    if level.block(host, pos) != Some(altar) {
        return None;
    }
    host.block_entity(level, pos)
}

/// The altar's slot, read straight from its block entity.
fn slot_stack(host: &dyn Host, level: LevelRef, pos: [i32; 3]) -> Option<ItemStack> {
    let entity = altar_entity(host, level, pos)?;
    entity.item_slot(host, SLOT_U32).ok().flatten()
}

/// The id of the block at `pos`, or `None` when that position is not loaded.
fn block_id(host: &dyn Host, level: LevelRef, pos: [i32; 3]) -> Option<String> {
    level.block(host, pos).map(|key| key.id(host))
}

/// A fresh stack of `id`, or `None` for an id this game does not know.
fn item_stack(host: &dyn Host, id: &str, count: u32) -> Option<ItemStack> {
    let id = Identifier::parse(id).ok()?;
    let key = host.item_key(&id)?;
    ItemStack::new(key, count)
}

/// Whether `item` is in the world's item tag `tag` (`TagTools.hasTag`).
fn in_tag(host: &dyn Host, item: &str, tag: &str) -> bool {
    let Ok(tag) = Identifier::parse(tag) else {
        return false;
    };
    let Some(tag) = host.tags().key(&tag) else {
        return false;
    };
    let Ok(item) = Identifier::parse(item) else {
        return false;
    };
    let Some(item) = host.item_key(&item) else {
        return false;
    };
    host.tags().is_in_tag(item, tag).unwrap_or(false)
}

fn add(pos: [i32; 3], offset: [i32; 3]) -> [i32; 3] {
    [pos[0] + offset[0], pos[1] + offset[1], pos[2] + offset[2]]
}

// ---------------------------------------------------------------------------
// The retry guard
// ---------------------------------------------------------------------------

/// When an item last went into an altar from a click (for the other-hand retry guard).
fn recent_inserts() -> &'static Mutex<Inserts> {
    static INSERTS: OnceLock<Mutex<Inserts>> = OnceLock::new();
    INSERTS.get_or_init(|| Mutex::new(Inserts::default()))
}

/// Records an insert for the other-hand retry guard (bounded: one live record per altar).
fn mark_insert(key: AltarKey) {
    let now = Instant::now();
    let mut inserts = recent_inserts()
        .lock()
        .expect("the insert guard is only locked for one push or read");
    inserts.note(key, now, RETRY_GUARD);
}

fn inserted_recently(key: &AltarKey) -> bool {
    let now = Instant::now();
    let mut inserts = recent_inserts()
        .lock()
        .expect("the insert guard is only locked for one push or read");
    inserts.recent(key, now, RETRY_GUARD)
}

// ---------------------------------------------------------------------------
// Saved-compound reads
// ---------------------------------------------------------------------------

/// The altar's saved state, as the block entity's compound holds it.
fn read_altar(nbt: &Compound) -> Altar {
    let (input, output) = read_tanks(nbt);
    let saved_tick = read_int_or(nbt, KEY_TICK_RATE, runtime::BASE_TICK_RATE);
    let tick_rate = if saved_tick < runtime::MIN_TICK_RATE {
        runtime::BASE_TICK_RATE
    } else {
        saved_tick
    };
    let mut altar = Altar {
        tier: read_int(nbt, KEY_TIER),
        capacity_mod: read_float(nbt, KEY_CAP, 1.0).max(0.0),
        consumption_mod: read_float(nbt, KEY_CONSUMPTION, 0.0).max(0.0),
        self_sacrifice_mod: read_float(nbt, KEY_SELF_SACRIFICE, 0.0).max(0.0),
        sacrifice_mod: read_float(nbt, KEY_SACRIFICE, 0.0).max(0.0),
        orb_capacity_mod: read_float(nbt, KEY_ORB_CAPACITY, 0.0).max(0.0),
        efficiency_mod: read_float(nbt, KEY_EFFICIENCY, 1.0).max(0.0),
        tick_rate,
        dislocation: read_float(nbt, KEY_DISLOCATION, 1.0).max(0.0),
        charge_amount_mod: read_float(nbt, KEY_CHARGE_AMOUNT, 0.0).max(0.0),
        charge_capacity_mod: read_float(nbt, KEY_CHARGE_CAPACITY, 0.0).max(0.0),
        lp: read_int(nbt, KEY_LP),
        reserve: read_int(nbt, KEY_RESERVE),
        input,
        output,
        charging: read_int(nbt, KEY_CHARGING),
        progress: read_int(nbt, KEY_PROGRESS),
        cooldown: read_int(nbt, KEY_COOLDOWN),
        recipe: recipe_id(nbt),
        signal: read_bool(nbt, KEY_SIGNAL),
    };
    altar.input = altar.input.clamp(0, altar.io_capacity());
    altar.output = altar.output.clamp(0, altar.io_capacity());
    altar
}

/// Writes the altar's state back into the block entity's compound.
fn write_altar(nbt: &mut Compound, altar: &Altar, check: i32) {
    write_int(nbt, KEY_TIER, altar.tier);
    write_float(nbt, KEY_CAP, altar.capacity_mod);
    write_float(nbt, KEY_CONSUMPTION, altar.consumption_mod);
    write_float(nbt, KEY_SELF_SACRIFICE, altar.self_sacrifice_mod);
    write_float(nbt, KEY_SACRIFICE, altar.sacrifice_mod);
    write_float(nbt, KEY_ORB_CAPACITY, altar.orb_capacity_mod);
    write_float(nbt, KEY_EFFICIENCY, altar.efficiency_mod);
    write_int(nbt, KEY_TICK_RATE, altar.tick_rate);
    write_float(nbt, KEY_DISLOCATION, altar.dislocation);
    write_float(nbt, KEY_CHARGE_AMOUNT, altar.charge_amount_mod);
    write_float(nbt, KEY_CHARGE_CAPACITY, altar.charge_capacity_mod);
    write_int(nbt, KEY_LP, altar.lp);
    write_int(nbt, KEY_RESERVE, altar.reserve);
    write_int(nbt, KEY_CHARGING, altar.charging);
    write_int(nbt, KEY_PROGRESS, altar.progress);
    write_int(nbt, KEY_COOLDOWN, altar.cooldown);
    write_bool(nbt, KEY_SIGNAL, altar.signal);
    write_tanks(nbt, altar.input, altar.output);
    match altar.recipe {
        Some(id) => {
            nbt.insert(KEY_RECIPE.into(), Tag::String(id.into()));
        }
        None => {
            nbt.remove(&KEY_RECIPE.into());
        }
    }
    write_int(nbt, KEY_CHECK, check);
}

/// The recipe in progress, matched back to the table (`Altar.recipe` is a borrowed id upstream
/// too: a renamed recipe just resets the progress).
fn recipe_id(nbt: &Compound) -> Option<&'static str> {
    let Tag::String(id) = nbt.get(&KEY_RECIPE.into())? else {
        return None;
    };
    let id = id.to_string_lossy();
    runtime::RECIPES
        .iter()
        .find(|recipe| recipe.id == id)
        .map(|recipe| recipe.id)
}

fn read_int(nbt: &Compound, key: &str) -> i32 {
    read_int_or(nbt, key, 0)
}

/// A Java `boolean` in the compound is a byte (1 true, 0 false).
fn read_bool(nbt: &Compound, key: &str) -> bool {
    matches!(nbt.get(&key.into()), Some(Tag::Byte(value)) if *value != 0)
}

fn write_bool(nbt: &mut Compound, key: &str, value: bool) {
    nbt.insert(key.into(), Tag::Byte(i8::from(value)));
}

fn read_int_or(nbt: &Compound, key: &str, default: i32) -> i32 {
    match nbt.get(&key.into()) {
        Some(Tag::Int(value)) => *value,
        _ => default,
    }
}

/// The altar's two I/O tanks from its saved `fluids` list: the pin's shape, one
/// `{Fluid, Amount}` compound per tank in declaration order (input, output).
fn read_tanks(nbt: &Compound) -> (i32, i32) {
    let Some(Tag::List(entries)) = nbt.get(&KEY_FLUIDS.into()) else {
        return (0, 0);
    };
    let amount = |index: usize| match entries.get(index) {
        Some(Tag::Compound(entry)) => match entry.get(&"Amount".into()) {
            Some(Tag::Int(amount)) => (*amount).max(0),
            _ => 0,
        },
        _ => 0,
    };
    (amount(INPUT_TANK), amount(OUTPUT_TANK))
}

/// Both I/O tanks back in the pin's shape. The engine writes the list itself on a
/// capability insert or extract; this writer is for the altar's own moves and the
/// harness command.
fn write_tanks(nbt: &mut Compound, input: i32, output: i32) {
    let entry = |amount: i32| {
        let mut entry = Compound::new();
        let fluid = if amount > 0 {
            ESSENTIA_VITAE.into()
        } else {
            EMPTY_FLUID.into()
        };
        entry.insert("Fluid".into(), Tag::String(fluid));
        entry.insert("Amount".into(), Tag::Int(amount));
        Tag::Compound(entry)
    };
    nbt.insert(
        KEY_FLUIDS.into(),
        Tag::List(vec![entry(input), entry(output)]),
    );
}

fn read_float(nbt: &Compound, key: &str, default: f32) -> f32 {
    match nbt.get(&key.into()) {
        Some(Tag::Float(bits)) => f32::from_bits(*bits),
        _ => default,
    }
}

fn write_int(nbt: &mut Compound, key: &str, value: i32) {
    nbt.insert(key.into(), Tag::Int(value));
}

fn write_float(nbt: &mut Compound, key: &str, value: f32) {
    nbt.insert(key.into(), Tag::Float(value.to_bits()));
}

// ---------------------------------------------------------------------------
// The Blood Lantern's spawn warding
// ---------------------------------------------------------------------------

/// The mod's own dungeon dimension (`DungeonDimensionHelper.DUNGEON_DIMENSION`),
/// where the warding is skipped. This port carries no dungeon dimension, so the
/// check is inert here, but the rule is kept.
const DUNGEON_DIMENSION: &str = "neovitae:dungeon";

/// The per-dimension lantern indexes (`BloodLanternSpawnHandler.INDICES`, one
/// `LanternIndex` per level, keyed by the dimension's id).
fn lantern_indexes() -> &'static Mutex<HashMap<String, runtime::LanternIndex>> {
    static INDEXES: OnceLock<Mutex<HashMap<String, runtime::LanternIndex>>> = OnceLock::new();
    INDEXES.get_or_init(|| Mutex::new(HashMap::new()))
}

/// A chunk came or left the world (`ChunkEvent.Load`/`Unload`): forget its scan,
/// its blocks may have changed while it was away.
pub fn forget_chunk(dimension: &str, chunk: [i32; 2]) {
    let mut indexes = lantern_indexes()
        .lock()
        .expect("the lantern index is only locked for one update");
    if let Some(index) = indexes.get_mut(dimension) {
        index.invalidate(chunk);
    }
}

/// A level closed (`LevelEvent.Unload`): drop its index.
pub fn forget_level(dimension: &str) {
    lantern_indexes()
        .lock()
        .expect("the lantern index is only locked for one update")
        .remove(dimension);
}

/// A block was placed (`BlockEvent.EntityPlaceEvent`): a lantern joins its
/// chunk's index at once, so a chunk scanned before the placement still finds
/// it.
pub fn block_placed(host: &mut dyn ServerHost, event: &EntityPlaceEvent) {
    let id = event.state.block().id(host);
    if runtime::lantern_kind(&id).is_none() {
        return;
    }
    let Some(level) = level_in_place(host) else {
        return;
    };
    let Some(dimension) = level.dimension().id(host) else {
        return;
    };
    let pos = [event.pos.x, event.pos.y, event.pos.z];
    lantern_indexes()
        .lock()
        .expect("the lantern index is only locked for one update")
        .entry(dimension)
        .or_default()
        .add(pos);
}

/// `FinalizeSpawnEvent` (`BloodLanternSpawnHandler.onFinalizeSpawn`): a
/// non-monster spawn within the Manhattan radius of a lantern is
/// cancelled - not a chunk-generation spawn, not in the dungeon dimension.
pub fn finalize_spawn(host: &dyn Host, event: &mut FinalizeSpawnEvent<'_>) -> Flow {
    if event.dimension == DUNGEON_DIMENSION {
        return Flow::Continue;
    }
    // The category check: the pin has no host-facing `MobCategory` read for a
    // type name (`entity_type_classification` is backend-only, the moreoverlays
    // gate records it), so the closest supported classification is Enemy - the
    // exact category except the three monster-category types whose class is no
    // Enemy (the zombie horse, camel husk and zombie nautilus), which this port
    // wards where upstream would not. Documented in notes.md.
    let monster = host.entity_type_is_enemy(event.kind);
    let chunk_generation = event.reason == SpawnReason::ChunkGeneration;
    let center = [
        event.pos[0].floor() as i32,
        event.pos[1].floor() as i32,
        event.pos[2].floor() as i32,
    ];
    // A skipped spawn never touches the chunk index, as upstream returns before
    // its own index work; the rule itself is `spawn_warded` (unit-tested).
    let lanterns = if monster || chunk_generation {
        Vec::new()
    } else {
        blocking_lanterns(host, event.dimension, center)
    };
    if runtime::spawn_warded(monster, chunk_generation, center, lanterns) {
        event.spawn_cancelled = true;
    }
    Flow::Continue
}

/// The lantern positions within the radius of `center` that really block a
/// spawn (`LanternIndex.hasBlockingLantern`): the loaded chunks around it are
/// scanned once, then every indexed candidate is re-read from the world, so a
/// broken lantern stops blocking before its chunk is rescanned.
fn blocking_lanterns(host: &dyn Host, dimension: &str, center: [i32; 3]) -> Vec<[i32; 3]> {
    let Some(level) = host.level(dimension) else {
        return Vec::new();
    };
    let Some(blood) = host.block_key(runtime::BLOOD_LANTERN) else {
        return Vec::new();
    };
    let mut lanterns = vec![blood];
    lanterns.extend(host.block_key(runtime::DEMON_LANTERN));
    let mut indexes = lantern_indexes()
        .lock()
        .expect("the lantern index is only locked for one update");
    let index = indexes.entry(dimension.to_owned()).or_default();
    index_loaded_chunks(host, level, &lanterns, index, center);
    index
        .near(center, runtime::LANTERN_WARD_RADIUS)
        .into_iter()
        .filter(|&pos| blocks_spawn(host, level, pos))
        .collect()
}

/// Whether the block at `pos` blocks a spawn (`hasBlockingLantern`'s
/// per-candidate branch): a Blood Lantern always; a Demon Lantern only while
/// its weak-power area is loaded and it carries no neighbour signal.
fn blocks_spawn(host: &dyn Host, level: LevelRef, pos: [i32; 3]) -> bool {
    let block = block_id(host, level, pos);
    let Some(kind) = block.as_deref().and_then(runtime::lantern_kind) else {
        return false;
    };
    if kind == runtime::LanternKind::Blood {
        return true;
    }
    runtime::lantern_blocks(
        kind,
        has_loaded_signal_area(host, level, pos),
        level.has_neighbor_signal(host, pos),
    )
}

/// Whether every chunk a weak-power check may read around `pos` is loaded
/// (`LanternIndex.hasLoadedSignalArea`): the check reads the block's neighbours
/// and the blocks around them, so the chunks of `pos ± 2` must all be loaded -
/// and none is loaded on demand, because a spawn check may not pull chunks in.
fn has_loaded_signal_area(host: &dyn Host, level: LevelRef, pos: [i32; 3]) -> bool {
    for x in (pos[0] - 2) >> 4..=(pos[0] + 2) >> 4 {
        for z in (pos[2] - 2) >> 4..=(pos[2] + 2) >> 4 {
            let Some(chunk) = level.chunk_ref(host, [x, z]) else {
                return false;
            };
            if !chunk.loaded(host) {
                return false;
            }
        }
    }
    true
}

/// Scans the loaded chunks in the 3x3 around `center` that are not indexed yet
/// (`LanternIndex.ensureLoadedChunks`): a chunk's palette says which sections
/// may hold a lantern, and only those sections' 4096 blocks are walked.
fn index_loaded_chunks(
    host: &dyn Host,
    level: LevelRef,
    lanterns: &[BlockKey],
    index: &mut runtime::LanternIndex,
    center: [i32; 3],
) {
    let ids: Vec<String> = lanterns.iter().map(|lantern| lantern.id(host)).collect();
    let [cx, cz] = runtime::LanternIndex::chunk_of(center);
    for x in cx - 1..=cx + 1 {
        for z in cz - 1..=cz + 1 {
            let chunk = [x, z];
            if index.indexed(chunk) {
                continue;
            }
            let Some(handle) = level.chunk_ref(host, chunk) else {
                continue;
            };
            if !handle.loaded(host) {
                continue;
            }
            let mut sections = Vec::new();
            let mut readable = true;
            for lantern in lanterns {
                match handle.sections_with_block(host, *lantern) {
                    Some(found) => sections.extend(found),
                    None => {
                        readable = false;
                        break;
                    }
                }
            }
            if !readable {
                continue;
            }
            sections.sort_unstable();
            sections.dedup();
            let mut positions = Vec::new();
            if !sections.is_empty() {
                let Some(data) = handle.sections(host) else {
                    continue;
                };
                for section in data.iter().filter(|section| sections.contains(&section.y)) {
                    positions.extend(lantern_positions_in_section(chunk, section, &ids));
                }
            }
            index.put_chunk(chunk, positions);
        }
    }
}

/// The lantern positions in one chunk section, read from its palette and its
/// 4096 block indexes (`LevelChunkSection.getBlockState` loop).
fn lantern_positions_in_section(
    chunk: [i32; 2],
    section: &SectionData,
    lanterns: &[String],
) -> Vec<[i32; 3]> {
    let palette: Vec<u16> = section
        .block_palette
        .iter()
        .enumerate()
        .filter(|(_, state)| {
            lanterns
                .iter()
                .any(|lantern| block_state_block(state.as_str()) == lantern.as_str())
        })
        .map(|(index, _)| index as u16)
        .collect();
    if palette.is_empty() {
        return Vec::new();
    }
    section
        .blocks
        .iter()
        .enumerate()
        .filter(|&(_, state)| palette.contains(state))
        .map(|(cell, _)| {
            [
                chunk[0] * 16 + (cell & 15) as i32,
                section.y * 16 + (cell >> 8) as i32,
                chunk[1] * 16 + ((cell >> 4) & 15) as i32,
            ]
        })
        .collect()
}

/// The block id of a serialized block state
/// (`neovitae:blood_lantern[hanging=false,waterlogged=false]`).
fn block_state_block(state: &str) -> &str {
    state.split('[').next().unwrap_or(state)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_altar_declares_one_slot_on_every_face_and_no_menu() {
        let container = container();
        assert_eq!(container.slots, 1);
        assert_eq!(
            container.faces,
            std::array::from_fn::<_, 6, _>(|_| vec![SLOT])
        );
        assert_eq!(container.inputs, vec![SLOT]);
        assert_eq!(container.outputs, vec![SLOT]);
        assert_eq!(container.menu, None);
    }

    #[test]
    fn the_commands_are_the_four_this_port_documents() {
        let mut commands = Vec::new();
        declare_commands(&mut commands);
        let usages: Vec<(&str, u8)> = commands
            .iter()
            .map(|command| (command.usage.as_str(), command.level))
            .collect();
        assert_eq!(
            usages,
            vec![
                ("neovitae altar <pos:block_pos>", 0),
                ("neovitae lp <pos:block_pos> <amount:integer>", 2),
                ("neovitae insert <pos:block_pos> <item:text>", 2),
                ("neovitae insertheld <pos:block_pos>", 2),
                (
                    "neovitae tank <pos:block_pos> <tank:integer> <amount:integer>",
                    2
                ),
                ("neovitae orb", 0),
                ("neovitae orb <amount:integer>", 2),
            ]
        );
    }

    #[test]
    fn an_altar_round_trips_through_its_saved_compound() {
        let altar = Altar {
            tier: 1,
            capacity_mod: 1.8,
            consumption_mod: 0.4,
            self_sacrifice_mod: 0.2,
            sacrifice_mod: 0.3,
            efficiency_mod: 0.7225,
            tick_rate: 16,
            dislocation: 1.44,
            charge_amount_mod: 14.0,
            charge_capacity_mod: 4.0,
            orb_capacity_mod: 0.6,
            lp: 12_345,
            reserve: 4_000,
            input: 500,
            output: 250,
            charging: 2_000,
            progress: 200,
            cooldown: 17,
            recipe: Some("weak_blood_orb"),
            signal: true,
        };
        let mut nbt = Compound::new();
        write_altar(&mut nbt, &altar, 42);
        assert_eq!(read_altar(&nbt), altar);
        assert_eq!(read_int(&nbt, KEY_CHECK), 42);
        assert_eq!(read_int(&nbt, KEY_TIER), 1);
    }

    #[test]
    fn the_io_tanks_round_trip_through_the_altars_saved_compound() {
        let mut nbt = Compound::new();
        write_altar(
            &mut nbt,
            &Altar {
                input: 750,
                output: 250,
                ..Altar::new()
            },
            0,
        );
        assert_eq!(read_tanks(&nbt), (750, 250));
        let altar = read_altar(&nbt);
        assert_eq!((altar.input, altar.output), (750, 250));
        assert_eq!(
            read_tanks(&Compound::new()),
            (0, 0),
            "a fresh altar has no fluid"
        );
    }

    #[test]
    fn a_finished_recipe_leaves_no_recipe_key_behind() {
        let mut nbt = Compound::new();
        write_altar(&mut nbt, &Altar::new(), 0);
        assert!(!nbt.contains_key(&KEY_RECIPE.into()));
        assert_eq!(read_altar(&nbt).recipe, None);
    }

    #[test]
    fn a_fresh_compound_reads_as_the_weak_altar() {
        // A declared block entity starts with an empty compound: `tier` reads 0 (weak, the value
        // the first structure check confirms), and the absent capacity multiplier defaults to 1.
        let fresh = read_altar(&Compound::new());
        assert_eq!(fresh.tier, 0);
        assert_eq!(fresh.capacity(), 10_000);
        assert_eq!(fresh.lp, 0);
        assert_eq!(fresh.recipe, None);
    }

    #[test]
    fn a_recipe_id_that_is_not_in_the_table_is_dropped() {
        let mut nbt = Compound::new();
        nbt.insert(KEY_RECIPE.into(), Tag::String("no_such_recipe".into()));
        assert_eq!(read_altar(&nbt).recipe, None);
    }

    #[test]
    fn a_click_at_the_altar_is_keyed_by_its_dimension_and_position() {
        // The two altars at one position in two dimensions are two keys, as 0.1.0's repair asked.
        let overworld = AltarKey::new("minecraft:overworld", [1, 2, 3]);
        let end = AltarKey::new("minecraft:the_end", [1, 2, 3]);
        assert_ne!(overworld, end);
    }

    #[test]
    fn an_orbs_binding_round_trips_through_its_component() {
        let binding = Binding {
            uuid: "00000000000000000000000000000001".to_owned(),
            name: "Player001".to_owned(),
        };
        let tag = OrbBinding.encode(binding.clone());
        assert_eq!(OrbBinding.decode(&tag), Some(binding));
        assert_eq!(
            OrbBinding.decode(&Tag::Int(7)),
            None,
            "a non-compound is empty"
        );
        let mut empty = Compound::new();
        empty.insert("name".into(), Tag::String("no uuid".into()));
        assert_eq!(OrbBinding.decode(&Tag::Compound(empty)), None);
    }
}
