// NeoVitae slice 1 — the Ara Vitae altar, the Capacity Rune family and the
// Novicius Orb of Vitae, as pure rules.
//
// Every number here was read from the mod, not invented: the tank sizes and
// constants from `common/blockentity/AraVitaeTile.java` and `AltarConstants.java`,
// the rune bonuses from `data/neovitae/data_maps/block/altar_rune_stats.json`,
// the layouts from `data/neovitae/neovitae/altar_tier/{weak,apprentice,mage,master,archmage,transcendent}.json`
// and the recipes from `data/neovitae/recipe/ara_vitae/*.json` (all in the
// 1.1.51 jar; see `FINDINGS.md`).

use std::collections::{BTreeMap, BTreeSet};

/// The altar block.
pub const ALTAR: &str = "neovitae:ara_vitae";
/// The mage tier's capstone: the one member of the jar's
/// `neovitae:altar/t3_capstones` tag (`blood_stained_glass`).
pub const CAPSTONE: &str = "neovitae:blood_stained_glass";
/// The master tier's capstone: the one member of the jar's
/// `neovitae:altar/t4_capstones` tag (`bloodstone_brick`).
pub const CAPSTONE_T4: &str = "neovitae:bloodstone_brick";
/// The archmage tier's capstone: the one member of the jar's
/// `neovitae:altar/t5_capstones` tag (`hellforged_block`).
pub const CAPSTONE_T5: &str = "neovitae:hellforged_block";
/// The transcendent tier's capstones: the two members of the jar's
/// `neovitae:altar/t6_capstones` tag (`crystal_cluster`, `crystal_cluster_brick`).
pub const CAPSTONE_T6: [&str; 2] = ["neovitae:crystal_cluster", "neovitae:crystal_cluster_brick"];
/// The jar's `neovitae:altar/pillars` tag. The 1.1.51 data ships no members, so
/// the mage-and-up layouts' pillar positions are optional and accept any block.
pub const PILLARS: [&str; 0] = [];
/// The Novicius Orb of Vitae.
pub const BLOOD_ORB_WEAK: &str = "neovitae:blood_orb_weak";
/// The Divinus Orb of Vitae: the t5 altar recipe's output.
pub const BLOOD_ORB_TRANSCENDENT: &str = "neovitae:blood_orb_transcendent";
/// The Dominus Orb of Vitae: the archmage altar recipe's output.
pub const BLOOD_ORB_ARCHMAGE: &str = "neovitae:blood_orb_archmage";
/// The Discipulus Orb of Vitae: the apprentice altar recipe's output.
pub const BLOOD_ORB_APPRENTICE: &str = "neovitae:blood_orb_apprentice";
/// The Veneficus Orb of Vitae: the mage altar recipe's output.
pub const BLOOD_ORB_MAGICIAN: &str = "neovitae:blood_orb_magician";
/// The Magus Orb of Vitae: the master altar recipe's output.
pub const BLOOD_ORB_MASTER: &str = "neovitae:blood_orb_master";
/// The Blood Pearl: the apprentice altar's ender-pearl recipe output.
pub const BLOOD_PEARL: &str = "neovitae:blood_pearl";
/// The Alchemy Flask: the apprentice altar's glass-bottle recipe output.
pub const ALCHEMY_FLASK: &str = "neovitae:alchemy_flask";
/// The Spikes block and item: the apprentice altar's iron-bars recipe output.
pub const SPIKES: &str = "neovitae:spikes";
/// The Blood Lantern block and item: the altar's soul-lantern recipe output.
pub const BLOOD_LANTERN: &str = "neovitae:blood_lantern";
/// The Demon Lantern block and item: the warding's second lantern.
pub const DEMON_LANTERN: &str = "neovitae:demon_lantern";
/// The Sands of Vitae block and item: the altar's soul-sand recipe output.
pub const SANDS_OF_VITAE: &str = "neovitae:sands_of_vitae";
/// The Blood, Sweat and Tears music disc: the altar's tier-5 disc recipe output.
pub const BLOOD_SWEAT_AND_TEARS: &str = "neovitae:blood_sweat_and_tears";
/// The Inscription Tool: Water: the mage altar's lapis-block recipe output.
pub const WATER_SCRIBE_TOOL: &str = "neovitae:water_scribe_tool";
/// The Inscription Tool: Earth: the mage altar's obsidian recipe output.
pub const EARTH_SCRIBE_TOOL: &str = "neovitae:earth_scribe_tool";
/// The Inscription Tool: Fire: the mage altar's magma-cream recipe output.
pub const FIRE_SCRIBE_TOOL: &str = "neovitae:fire_scribe_tool";
/// The Inscription Tool: Air: the mage altar's ghast-tear recipe output.
pub const AIR_SCRIBE_TOOL: &str = "neovitae:air_scribe_tool";
/// The Inscription Tool: Tenebrae: the master altar's coal-block recipe output.
pub const TENEBRAE_SCRIBE_TOOL: &str = "neovitae:tenebrae_scribe_tool";
/// The Teleposer Focus: the mage altar's ender-eye recipe output.
pub const TELEPOSER_FOCUS: &str = "neovitae:teleposer_focus";
/// The Enhanced Teleposer Focus: the master altar's focus recipe output.
pub const ENHANCED_TELEPOSER_FOCUS: &str = "neovitae:enhanced_teleposer_focus";
/// The blank rune (the Capacity family's crafting base).
#[allow(
    dead_code,
    reason = "the crafting tree is the next slice; the tests name it"
)]
pub const RUNE_BLANK: &str = "neovitae:rune_blank";
/// Capacity Rune: `capacity_mod` +0.2, additive.
pub const RUNE_CAPACITY: &str = "neovitae:rune_capacity";
/// Reinforced Capacity Rune: `capacity_mod` +0.4, additive (twice its lesser kin).
pub const RUNE_CAPACITY_REINFORCED: &str = "neovitae:rune_2_capacity";
/// Augmented Capacity Rune: `augmented_capacity_power` 1.075, multiplies.
pub const RUNE_CAPACITY_AUGMENTED: &str = "neovitae:rune_capacity_augmented";
/// Reinforced Augmented Capacity Rune: `augmented_capacity_power` 1.155625
/// (1.075 squared, the guide's +15%), multiplies.
pub const RUNE_CAPACITY_AUGMENTED_REINFORCED: &str = "neovitae:rune_2_capacity_augmented";
/// Speed Rune: `consumption_mod` +0.2, additive (the crafting speed).
pub const RUNE_SPEED: &str = "neovitae:rune_speed";
/// Augmented Speed Rune: `consumption_mod` +0.4, additive.
pub const RUNE_SPEED_AUGMENTED: &str = "neovitae:rune_2_speed";
/// Self-Sacrifice Rune: `self_sacrifice_mod` +0.1, additive (the orb's LP credit).
pub const RUNE_SACRIFICE_SELF: &str = "neovitae:rune_sacrifice_self";
/// Augmented Self-Sacrifice Rune: `self_sacrifice_mod` +0.2, additive.
pub const RUNE_SACRIFICE_SELF_AUGMENTED: &str = "neovitae:rune_2_sacrifice_self";
/// Sacrifice Rune: `sacrifice_mod` +0.1, additive (the spike trap's EV credit).
pub const RUNE_SACRIFICE: &str = "neovitae:rune_sacrifice";
/// Reinforced Sacrifice Rune: `sacrifice_mod` +0.2, additive.
pub const RUNE_SACRIFICE_AUGMENTED: &str = "neovitae:rune_2_sacrifice";
/// Efficiency Rune: `efficiency_power` 0.85, multiplied (the drain-back).
pub const RUNE_EFFICIENCY: &str = "neovitae:rune_efficiency";
/// Augmented Efficiency Rune: `efficiency_power` 0.7225, multiplied.
pub const RUNE_EFFICIENCY_AUGMENTED: &str = "neovitae:rune_2_efficiency";
/// Acceleration Rune: `acceleration_mod` 1, additive (the altar's tick period).
pub const RUNE_ACCELERATION: &str = "neovitae:rune_acceleration";
/// Augmented Acceleration Rune: `acceleration_mod` 2, additive.
pub const RUNE_ACCELERATION_AUGMENTED: &str = "neovitae:rune_2_acceleration";
/// Dislocation Rune: `dislocation_power` 1.2, multiplied (the fluid I/O rate).
pub const RUNE_DISLOCATION: &str = "neovitae:rune_dislocation";
/// Augmented Dislocation Rune: `dislocation_power` 1.44, multiplied.
pub const RUNE_DISLOCATION_AUGMENTED: &str = "neovitae:rune_2_dislocation";
/// Charging Rune: `charge_amount_mod` 10, additive (the altar's charging tank).
pub const RUNE_CHARGING: &str = "neovitae:rune_charging";
/// Reinforced Charging Rune: `charge_amount_mod` 20, additive.
pub const RUNE_CHARGING_AUGMENTED: &str = "neovitae:rune_2_charging";
/// Orb Rune: `orb_capacity_mod` +0.2, additive (the orb's Anima capacity).
pub const RUNE_ORB: &str = "neovitae:rune_orb";
/// Reinforced Orb Rune: `orb_capacity_mod` +0.4, additive.
pub const RUNE_ORB_AUGMENTED: &str = "neovitae:rune_2_orb";

/// The altar's item slot count (upstream's `Inv`, one slot).
pub const SLOT: usize = 0;

/// `AltarConstants`: one capacity rune adds 0.2 of the base tank.
pub const CAPACITY_PER_RUNE: f32 = 0.2;
/// `altar_rune_stats.json`: rune_2_capacity's `capacity_mod` (twice the base rune).
pub const REINFORCED_CAPACITY_PER_RUNE: f32 = 0.4;
/// `AltarConstants`: each augmented rune multiplies the capacity by 1.075.
pub const AUGMENTED_CAPACITY_POWER: f32 = 1.075;
/// `altar_rune_stats.json`: rune_2_capacity_augmented's
/// `augmented_capacity_power` (1.075 squared).
pub const REINFORCED_AUGMENTED_CAPACITY_POWER: f32 = 1.155625;
/// `altar_rune_stats.json`: rune_speed's `consumption_mod`.
pub const CONSUMPTION_PER_RUNE: f32 = 0.2;
/// `altar_rune_stats.json`: rune_2_speed's `consumption_mod`.
pub const AUGMENTED_CONSUMPTION_PER_RUNE: f32 = 0.4;
/// `altar_rune_stats.json`: rune_sacrifice_self's `self_sacrifice_mod`.
pub const SELF_SACRIFICE_PER_RUNE: f32 = 0.1;
/// `altar_rune_stats.json`: rune_2_sacrifice_self's `self_sacrifice_mod`.
pub const AUGMENTED_SELF_SACRIFICE_PER_RUNE: f32 = 0.2;
/// `altar_rune_stats.json`: rune_sacrifice's `sacrifice_mod`.
pub const SACRIFICE_PER_RUNE: f32 = 0.1;
/// `altar_rune_stats.json`: rune_2_sacrifice's `sacrifice_mod`.
pub const AUGMENTED_SACRIFICE_PER_RUNE: f32 = 0.2;
/// `altar_rune_stats.json`: rune_efficiency's `efficiency_power`.
pub const EFFICIENCY_POWER: f32 = 0.85;
/// `altar_rune_stats.json`: rune_2_efficiency's `efficiency_power` (0.85 squared).
pub const AUGMENTED_EFFICIENCY_POWER: f32 = 0.7225;
/// `altar_rune_stats.json`: rune_acceleration's `acceleration_mod`.
pub const ACCELERATION_PER_RUNE: i32 = 1;
/// `altar_rune_stats.json`: rune_2_acceleration's `acceleration_mod`.
pub const AUGMENTED_ACCELERATION_PER_RUNE: i32 = 2;
/// `altar_rune_stats.json`: rune_dislocation's `dislocation_power`.
pub const DISLOCATION_POWER: f32 = 1.2;
/// `altar_rune_stats.json`: rune_2_dislocation's `dislocation_power` (1.2 squared).
pub const AUGMENTED_DISLOCATION_POWER: f32 = 1.44;
/// `altar_rune_stats.json`: rune_charging's `charge_amount_mod`.
pub const CHARGE_AMOUNT_PER_RUNE: i32 = 10;
/// `altar_rune_stats.json`: rune_2_charging's `charge_amount_mod`.
pub const AUGMENTED_CHARGE_AMOUNT_PER_RUNE: i32 = 20;
/// `altar_rune_stats.json`: rune_orb's `orb_capacity_mod`.
pub const ORB_CAPACITY_PER_RUNE: f32 = 0.2;
/// `altar_rune_stats.json`: rune_2_orb's `orb_capacity_mod`.
pub const AUGMENTED_ORB_CAPACITY_PER_RUNE: f32 = 0.4;
/// `AltarConstants.CHARGE_CAPACITY_MIN_FACTOR`: the charging tank is 1,000 mB a
/// charging rune, and more once the altar's capacity passes 20,000 LP.
pub const CHARGE_CAPACITY_MIN_FACTOR: f32 = 0.5;
/// `AraVitaeTile.getMainCapacity`: `BUCKET_VOLUME * 10 * capacityMod`.
pub const BASE_CAPACITY_MB: i32 = 10_000;
/// `AraVitaeTile.getIOCapacity`: `BUCKET_VOLUME * 1 * capacityMod`.
pub const BASE_IO_MB: i32 = 1_000;
/// `AltarConstants.RESERVE_CAPACITY_FACTOR`: the reserve holds 20 altars.
pub const RESERVE_CAPACITY_FACTOR: i32 = 20;
/// `AltarConstants.BASE_TICK_RATE`.
pub const BASE_TICK_RATE: i32 = 20;
/// `AltarConstants.MIN_TICK_RATE`: acceleration never reaches zero.
pub const MIN_TICK_RATE: i32 = 1;
/// `AltarConstants.BASE_IO_RATE`: millibuckets one fluid transfer step moves.
pub const BASE_IO_RATE: i32 = 20;
/// `AltarConstants.STRUCTURE_CHECK_INTERVAL` (5 s).
pub const STRUCTURE_CHECK_INTERVAL: i32 = 100;
/// `AltarConstants.CRAFTING_COOLDOWN_TICKS`.
pub const CRAFTING_COOLDOWN_TICKS: i32 = 30;
/// `ServerConfig.SELF_SACRIFICE_CONVERSION` default: LP per health point.
pub const SELF_SACRIFICE_CONVERSION: i32 = 100;
/// `BloodOrbItem.use`: one right click gives up two health (a heart).
pub const ORB_SACRIFICE_HEALTH: i32 = 2;
/// `BloodOrbItem.ORB_ALTAR_RANGE`: the altar an orb reaches.
pub const ORB_ALTAR_RANGE: i32 = 5;
/// `AraVitaeTile.BOOTSTRAP_LEECH_INTERVAL`: the leech runs every fifth tick.
pub const BOOTSTRAP_LEECH_INTERVAL: i32 = 5;
/// `AraVitaeTile.BOOTSTRAP_LEECH_RADIUS`: the altar's box grows by four.
pub const BOOTSTRAP_LEECH_RADIUS: f64 = 4.0;
/// `AraVitaeTile.BOOTSTRAP_LEECH_FLOOR`: a player at or below three health is left alone.
pub const BOOTSTRAP_LEECH_FLOOR: f32 = 3.0;
/// `AraVitaeTile.BOOTSTRAP_LEECH_HP`: the health one leech takes.
pub const BOOTSTRAP_LEECH_HP: f32 = 1.0;
/// `AraVitaeTile.BOOTSTRAP_LEECH_EFFICIENCY`: the LP multiplier on the sacrifice.
pub const BOOTSTRAP_LEECH_EFFICIENCY: f64 = 2.0;
/// `AraVitaeTile.tickOrbFilling`: the altar room below which a slotted orb's fluid goes
/// to the Anima network instead of the main tank (`altarRoom >= 1000`).
pub const ORB_FILL_MIN_ROOM: i32 = 1_000;

/// Whether the bootstrap leech runs this tick (`getTicks() % 5 == 0`).
#[must_use]
pub fn leech_due(tick: i32) -> bool {
    tick % BOOTSTRAP_LEECH_INTERVAL == 0
}

/// Whether `at` (a player's feet) is inside the altar's leech box: the block's
/// bounding box grown by four (`new AABB(worldPosition).inflate(4.0)`). Upstream
/// tests the player's bounding box against it; the feet position is the port's
/// stand-in, so only a player exactly on the boundary could differ.
#[must_use]
pub fn in_leech_range(altar: [i32; 3], at: [f64; 3]) -> bool {
    (0..3).all(|axis| {
        let min = altar[axis] as f64 - BOOTSTRAP_LEECH_RADIUS;
        let max = altar[axis] as f64 + 1.0 + BOOTSTRAP_LEECH_RADIUS;
        at[axis] >= min && at[axis] <= max
    })
}

/// Whether an item is one of the mod's orbs (`hasBloodOrb`: any `BloodOrbItem`
/// blocks the leech). Every orb is `neovitae:blood_orb_<tier>`.
#[must_use]
pub fn is_blood_orb(item: &str) -> bool {
    item.starts_with("neovitae:blood_orb_")
}

/// One Orb of Vitae's row of the jar's `blood_orb_stats.json` data map.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct OrbStats {
    pub id: &'static str,
    /// `fluidCapacity`: the orb's own Essentia Vitae tank.
    pub fluid_capacity: i32,
    /// `animaCapacity`: the soul network's tank (not carried: no Anima network).
    pub anima_capacity: i32,
    /// `fillRate`: the transfer rate in and out.
    pub fill_rate: i32,
    /// `tier`.
    pub tier: i32,
}

/// The six orbs' rows, from `data_maps/item/blood_orb_stats.json` (1.1.51).
pub const ORB_STATS: [OrbStats; 6] = [
    OrbStats {
        id: BLOOD_ORB_WEAK,
        fluid_capacity: 4_000,
        anima_capacity: 5_000,
        fill_rate: 2,
        tier: 0,
    },
    OrbStats {
        id: BLOOD_ORB_APPRENTICE,
        fluid_capacity: 6_000,
        anima_capacity: 25_000,
        fill_rate: 5,
        tier: 1,
    },
    OrbStats {
        id: BLOOD_ORB_MAGICIAN,
        fluid_capacity: 8_000,
        anima_capacity: 150_000,
        fill_rate: 15,
        tier: 2,
    },
    OrbStats {
        id: BLOOD_ORB_MASTER,
        fluid_capacity: 10_000,
        anima_capacity: 1_000_000,
        fill_rate: 25,
        tier: 3,
    },
    OrbStats {
        id: BLOOD_ORB_ARCHMAGE,
        fluid_capacity: 12_000,
        anima_capacity: 5_000_000,
        fill_rate: 50,
        tier: 4,
    },
    OrbStats {
        id: BLOOD_ORB_TRANSCENDENT,
        fluid_capacity: 14_000,
        anima_capacity: 10_000_000,
        fill_rate: 160,
        tier: 5,
    },
];

/// The stats of the orb `id`, or `None` for anything else.
#[must_use]
pub fn orb_stats(id: &str) -> Option<&'static OrbStats> {
    ORB_STATS.iter().find(|orb| orb.id == id)
}

/// What one sacrifice adds to an orb holding `held` of `capacity`: the amount,
/// clamped to the room left (`OrbFluidHandler.fillInternal`).
#[must_use]
pub fn orb_fill(held: i32, capacity: i32, amount: i32) -> i32 {
    amount.clamp(0, (capacity - held).max(0))
}

/// The orb's Anima capacity, what the Orb Rune actually scales:
/// `(int)(animaCapacity * (1 + orbCapacityMod))` (`AraVitaeTile:863`). The
/// Anima network itself is not carried; the formula is pinned for the record.
#[must_use]
pub fn anima_capacity(orb: &OrbStats, orb_capacity_mod: f32) -> i32 {
    (orb.anima_capacity as f32 * (1.0 + orb_capacity_mod)) as i32
}

/// Every block in `neovitae:altar/runes` at 1.1.51 (the tag a tier's rune
/// positions accept). Only the Capacity family is carried by this slice.
pub const ALTAR_RUNES: [&str; 21] = [
    "neovitae:rune_blank",
    "neovitae:rune_efficiency",
    "neovitae:rune_sacrifice",
    "neovitae:rune_sacrifice_self",
    "neovitae:rune_speed",
    "neovitae:rune_acceleration",
    "neovitae:rune_dislocation",
    "neovitae:rune_capacity",
    "neovitae:rune_capacity_augmented",
    "neovitae:rune_orb",
    "neovitae:rune_charging",
    "neovitae:rune_2_efficiency",
    "neovitae:rune_2_sacrifice",
    "neovitae:rune_2_sacrifice_self",
    "neovitae:rune_2_speed",
    "neovitae:rune_2_acceleration",
    "neovitae:rune_2_dislocation",
    "neovitae:rune_2_capacity",
    "neovitae:rune_2_capacity_augmented",
    "neovitae:rune_2_orb",
    "neovitae:rune_2_charging",
];

/// Whether `block` is one of the altar's runes.
pub fn is_altar_rune(block: &str) -> bool {
    ALTAR_RUNES.contains(&block)
}

// ---------------------------------------------------------------------------
// The spikes block (`BlockSpikes`)
// ---------------------------------------------------------------------------

/// `BlockSpikes.entityInside`'s stuck multiplier:
/// `makeStuckInBlock(state, new Vec3(0.55D, 0.20D, 0.55D))`.
pub const SPIKES_STUCK: [f64; 3] = [0.55, 0.20, 0.55];
/// `BlockSpikes.entityInside`'s damage: `float damage = 2.0F`.
pub const SPIKES_DAMAGE: f32 = 2.0;

/// What `BlockSpikes.entityInside` does to one entity, minus the game: the
/// movement scale it is stuck with and the damage it takes.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct SpikeContact {
    /// `makeStuckInBlock`'s multiplier.
    pub stuck: [f64; 3],
    /// The hurt's amount.
    pub damage: f32,
}

/// The contact `BlockSpikes.entityInside` gives an entity of `kind`: an item
/// entity is skipped (`entity.getType() == EntityType.ITEM` returns first);
/// every other kind is stuck and hurt.
#[must_use]
pub fn spike_contact(kind: &str) -> Option<SpikeContact> {
    if kind == "minecraft:item" {
        return None;
    }
    Some(SpikeContact {
        stuck: SPIKES_STUCK,
        damage: SPIKES_DAMAGE,
    })
}

/// The offset from a spikes block to the block behind it: the one its `facing`
/// points away from (`pos.relative(state.getValue(FACING).getOpposite())`).
/// None for a facing the block does not have.
#[must_use]
pub fn spike_anchor(facing: &str) -> Option<[i32; 3]> {
    Some(match facing {
        "up" => [0, -1, 0],
        "down" => [0, 1, 0],
        "north" => [0, 0, 1],
        "south" => [0, 0, -1],
        "east" => [-1, 0, 0],
        "west" => [1, 0, 0],
        _ => return None,
    })
}

/// `BlockState.isAir` for the block behind the spikes: `air`, `cave_air` and
/// `void_air` all retract it, as upstream's `isAir()` does.
#[must_use]
pub fn spike_retracts(anchor: &str) -> bool {
    ["minecraft:air", "minecraft:cave_air", "minecraft:void_air"].contains(&anchor)
}

// ---------------------------------------------------------------------------
// The spike trap (`BlockSpikeTrap` + `SpikeTrapBlockEntity`)
// ---------------------------------------------------------------------------

/// The spike trap block.
pub const SPIKE_TRAP: &str = "neovitae:spike_trap";
/// `SpikeTrapBlockEntity.EV_MULTIPLIER`: the share of a sacrifice's EV one spike
/// hit credits to the altar.
pub const SPIKE_TRAP_EV_MULTIPLIER: f64 = 0.325;
/// `SpikeTrapBlockEntity.BABY_MODIFIER`: a baby entity's EV is halved.
pub const SPIKE_TRAP_BABY_MODIFIER: f64 = 0.5;
/// `SpikeTrapBlockEntity.ALTAR_SEARCH_RADIUS`: the trap credits an altar in
/// this box, `betweenClosed(offset(-16), offset(16))` (16 included).
pub const SPIKE_TRAP_RANGE: i32 = 16;
/// `EntitySacrificeValue.DEFAULT_EV_PER_DAMAGE`: the EV a damage for an entity
/// the data map does not name.
pub const DEFAULT_EV_PER_DAMAGE: i32 = 25;
/// The jar's entity sacrifice data map (`EntitySacrificeValue`), whose values
/// the port carries at
/// `data/neovitae/data_maps/entity_type/entity_sacrifice_value.json`.
pub const SACRIFICE_VALUE_MAP: &str = "neovitae:entity_sacrifice_value";

/// The offset from a spike trap to the block it extends spikes into:
/// `pos.relative(FACING)`, the facing itself ([`spike_anchor`] is its
/// opposite). None for a facing the block does not have.
#[must_use]
pub fn trap_front(facing: &str) -> Option<[i32; 3]> {
    let anchor = spike_anchor(facing)?;
    Some([-anchor[0], -anchor[1], -anchor[2]])
}

/// The EV one spike hit credits (`SpikeTrapBlockEntity.onSpikeKill`):
/// `EntitySacrificeHelper.calculateEV` first - `(int)(ev_per_damage * damage)`,
/// capped by `max_ev_per_hit` - then `(int)(ev * EV_MULTIPLIER)`.
#[must_use]
pub fn spike_trap_ev(ev_per_damage: i32, max_ev_per_hit: Option<i32>, damage: f32) -> i32 {
    // calculateEV: `(int)(evPerDamage * damage)`, then the cap.
    let base = (ev_per_damage as f32 * damage) as i32;
    let capped = max_ev_per_hit.map_or(base, |cap| base.min(cap));
    // Then `(int)(ev * EV_MULTIPLIER)`, in double as Java's int * double is.
    (capped as f64 * SPIKE_TRAP_EV_MULTIPLIER) as i32
}

/// Whether `trap` is inside the box an altar at `altar` credits:
/// `BlockPos.betweenClosed(offset(-16), offset(16))` includes 16, so every axis
/// differs by at most [`SPIKE_TRAP_RANGE`].
#[must_use]
pub fn in_trap_range(altar: [i32; 3], trap: [i32; 3]) -> bool {
    altar
        .into_iter()
        .zip(trap)
        .all(|(altar, trap)| (altar - trap).abs() <= SPIKE_TRAP_RANGE)
}

/// A spike contact that may become one credit: the trap whose state was
/// active, the level it happened in and the entity kind it hurt.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct SpikeCredit {
    pub dimension: String,
    pub trap: [i32; 3],
    pub kind: String,
}

/// The bridge between the spikes' inside hook, where the hurt is only queued,
/// and the altar, where the EV lands: a contact is marked while the spikes are
/// inside an active trap, and becomes one credit when the game reports that the
/// hurt took health (`living_damage_post`). Upstream reads `healthBefore`
/// around its own hurt; the pin splits those moments, so the mark is kept until
/// the landed hit.
#[derive(Debug, Default)]
pub struct SpikeTally {
    pending: std::collections::BTreeMap<i32, SpikeCredit>,
    credits: Vec<SpikeCredit>,
}

impl SpikeTally {
    /// At most this many unsettled credits are kept: a nearby altar takes them
    /// every tick, so a backlog only means none is (yet), and an unbounded list
    /// would grow with every kill far from one.
    pub const MAX_CREDITS: usize = 64;

    /// Marks a contact on `entity`; the last contact before the hit wins.
    pub fn contact(&mut self, entity: i32, contact: SpikeCredit) {
        self.pending.insert(entity, contact);
    }

    /// The game reported a hit on `entity` taking `health_damage`: when it took
    /// health and a contact was marked, that contact becomes one credit and
    /// this answers true. A hit that took nothing credits nothing.
    pub fn landed(&mut self, entity: i32, health_damage: f32) -> bool {
        if health_damage <= 0.0 {
            return false;
        }
        let Some(contact) = self.pending.remove(&entity) else {
            return false;
        };
        self.credits.push(contact);
        if self.credits.len() > Self::MAX_CREDITS {
            let excess = self.credits.len() - Self::MAX_CREDITS;
            self.credits.drain(..excess);
        }
        true
    }

    /// How many credits wait for an altar.
    #[must_use]
    pub fn queued(&self) -> usize {
        self.credits.len()
    }

    /// Takes the credits an altar at `pos` in `dimension` may claim - the ones
    /// from a trap inside [`SPIKE_TRAP_RANGE`] - leaving the rest queued.
    pub fn drain_near(&mut self, dimension: &str, pos: [i32; 3]) -> Vec<SpikeCredit> {
        let mut taken = Vec::new();
        let mut kept = Vec::new();
        for credit in self.credits.drain(..) {
            if credit.dimension == dimension && in_trap_range(pos, credit.trap) {
                taken.push(credit);
            } else {
                kept.push(credit);
            }
        }
        self.credits = kept;
        taken
    }
}

/// What a layout position accepts (the jar's `valid`).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Valid {
    /// `neovitae:ara_vitae`.
    Altar,
    /// `#neovitae:altar/runes`.
    Rune,
    /// `#neovitae:altar/t3_capstones`, the mage tier's four required capstones.
    Capstone,
    /// `#neovitae:altar/t4_capstones`, the master tier's four required
    /// capstones (`bloodstone_brick`).
    CapstoneT4,
    /// `#neovitae:altar/t5_capstones`, the archmage tier's four required
    /// capstones (`hellforged_block`).
    CapstoneT5,
    /// `#neovitae:altar/t6_capstones`, the transcendent tier's four required
    /// capstones (`crystal_cluster` or `crystal_cluster_brick`).
    CapstoneT6,
    /// `#neovitae:altar/pillars`, the mage-and-up tiers' optional pillars.
    Pillar,
}

/// One position a tier's layout requires, relative to the altar.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Component {
    pub offset: [i32; 3],
    /// `upgrade` in the jar: only these positions are scanned for rune stats.
    pub upgrade: bool,
    /// `optional` in the jar: the position passes when it is air (upstream also
    /// accepts a fluid or a non-occluding block) even if its predicate fails.
    pub optional: bool,
    pub valid: Valid,
}

const fn altar(offset: [i32; 3]) -> Component {
    Component {
        offset,
        upgrade: false,
        optional: false,
        valid: Valid::Altar,
    }
}

const fn rune(offset: [i32; 3], upgrade: bool) -> Component {
    Component {
        offset,
        upgrade,
        optional: false,
        valid: Valid::Rune,
    }
}

const fn capstone(offset: [i32; 3]) -> Component {
    Component {
        offset,
        upgrade: false,
        optional: false,
        valid: Valid::Capstone,
    }
}

const fn capstone_t4(offset: [i32; 3]) -> Component {
    Component {
        offset,
        upgrade: false,
        optional: false,
        valid: Valid::CapstoneT4,
    }
}

const fn capstone_t5(offset: [i32; 3]) -> Component {
    Component {
        offset,
        upgrade: false,
        optional: false,
        valid: Valid::CapstoneT5,
    }
}

const fn capstone_t6(offset: [i32; 3]) -> Component {
    Component {
        offset,
        upgrade: false,
        optional: false,
        valid: Valid::CapstoneT6,
    }
}

const fn pillar(offset: [i32; 3]) -> Component {
    Component {
        offset,
        upgrade: false,
        optional: true,
        valid: Valid::Pillar,
    }
}

/// `altar_tier/weak.json`: the altar alone.
pub const WEAK: [Component; 1] = [altar([0, 0, 0])];

/// `altar_tier/apprentice.json`: the altar plus eight runes at `y - 1`, of
/// which the four orthogonal ones are the `upgrade` positions.
pub const APPRENTICE: [Component; 9] = [
    altar([0, 0, 0]),
    rune([1, -1, 0], true),
    rune([0, -1, 1], true),
    rune([-1, -1, 0], true),
    rune([0, -1, -1], true),
    rune([1, -1, 1], false),
    rune([1, -1, -1], false),
    rune([-1, -1, 1], false),
    rune([-1, -1, -1], false),
];

/// `altar_tier/mage.json`: the altar, twenty-four runes (the eight of the
/// apprentice ring at `y - 1` plus sixteen more at `y - 2`, every one an
/// `upgrade` position), eight optional pillar positions and four required
/// `blood_stained_glass` capstones at `y + 1`.
pub const MAGE: [Component; 37] = [
    altar([0, 0, 0]),
    // y - 1: the apprentice ring, all eight now upgrade positions.
    rune([-1, -1, -1], true),
    rune([-1, -1, 0], true),
    rune([-1, -1, 1], true),
    rune([0, -1, -1], true),
    rune([0, -1, 1], true),
    rune([1, -1, -1], true),
    rune([1, -1, 0], true),
    rune([1, -1, 1], true),
    // y - 2: the wider sixteen-position ring.
    rune([-3, -2, -1], true),
    rune([-3, -2, 0], true),
    rune([-3, -2, 1], true),
    rune([-2, -2, -2], true),
    rune([-2, -2, 2], true),
    rune([-1, -2, -3], true),
    rune([-1, -2, 3], true),
    rune([0, -2, -3], true),
    rune([0, -2, 3], true),
    rune([1, -2, -3], true),
    rune([1, -2, 3], true),
    rune([2, -2, -2], true),
    rune([2, -2, 2], true),
    rune([3, -2, -1], true),
    rune([3, -2, 0], true),
    rune([3, -2, 1], true),
    // The eight optional pillar positions (the jar's tag is empty).
    pillar([4, -1, 0]),
    pillar([4, 0, 0]),
    pillar([-4, -1, 0]),
    pillar([-4, 0, 0]),
    pillar([0, -1, 4]),
    pillar([0, 0, 4]),
    pillar([0, -1, -4]),
    pillar([0, 0, -4]),
    // The four required capstones.
    capstone([4, 1, 0]),
    capstone([-4, 1, 0]),
    capstone([0, 1, 4]),
    capstone([0, 1, -4]),
];

/// `altar_tier/master.json`: the altar, fifty-two runes (the mage's
/// twenty-four plus twenty-eight more at `y - 3`, every one an `upgrade`
/// position), the same eight optional pillar positions, the four
/// `blood_stained_glass` capstones at `y + 1` and four `bloodstone_brick`
/// capstones at `y + 2`.
pub const MASTER: [Component; 69] = [
    altar([0, 0, 0]),
    // y - 1: the eight of the apprentice ring, all upgrade positions.
    rune([-1, -1, -1], true),
    rune([-1, -1, 0], true),
    rune([-1, -1, 1], true),
    rune([0, -1, -1], true),
    rune([0, -1, 1], true),
    rune([1, -1, -1], true),
    rune([1, -1, 0], true),
    rune([1, -1, 1], true),
    // y - 2: the wider sixteen-position ring.
    rune([-3, -2, -1], true),
    rune([-3, -2, 0], true),
    rune([-3, -2, 1], true),
    rune([-2, -2, -2], true),
    rune([-2, -2, 2], true),
    rune([-1, -2, -3], true),
    rune([-1, -2, 3], true),
    rune([0, -2, -3], true),
    rune([0, -2, 3], true),
    rune([1, -2, -3], true),
    rune([1, -2, 3], true),
    rune([2, -2, -2], true),
    rune([2, -2, 2], true),
    rune([3, -2, -1], true),
    rune([3, -2, 0], true),
    rune([3, -2, 1], true),
    // The eight optional pillar positions (the jar's tag is empty).
    pillar([4, -1, 0]),
    pillar([4, 0, 0]),
    pillar([-4, -1, 0]),
    pillar([-4, 0, 0]),
    pillar([0, -1, 4]),
    pillar([0, 0, 4]),
    pillar([0, -1, -4]),
    pillar([0, 0, -4]),
    // The four t3 capstones.
    capstone([4, 1, 0]),
    capstone([-4, 1, 0]),
    capstone([0, 1, 4]),
    capstone([0, 1, -4]),
    // y - 3: the outermost ring, twenty-eight positions.
    rune([-5, -3, -2], true),
    rune([-5, -3, -1], true),
    rune([-5, -3, 0], true),
    rune([-5, -3, 1], true),
    rune([-5, -3, 2], true),
    rune([-4, -3, -3], true),
    rune([-4, -3, 3], true),
    rune([-3, -3, -4], true),
    rune([-3, -3, 4], true),
    rune([-2, -3, -5], true),
    rune([-2, -3, 5], true),
    rune([-1, -3, -5], true),
    rune([-1, -3, 5], true),
    rune([0, -3, -5], true),
    rune([0, -3, 5], true),
    rune([1, -3, -5], true),
    rune([1, -3, 5], true),
    rune([2, -3, -5], true),
    rune([2, -3, 5], true),
    rune([3, -3, -4], true),
    rune([3, -3, 4], true),
    rune([4, -3, -3], true),
    rune([4, -3, 3], true),
    rune([5, -3, -2], true),
    rune([5, -3, -1], true),
    rune([5, -3, 0], true),
    rune([5, -3, 1], true),
    rune([5, -3, 2], true),
    // The four t4 capstones.
    capstone_t4([6, 2, 6]),
    capstone_t4([-6, 2, 6]),
    capstone_t4([6, 2, -6]),
    capstone_t4([-6, 2, -6]),
];

/// `altar_tier/archmage.json`: the altar, a hundred runes (the master's
/// fifty-two plus forty-eight more at `y - 4`, every one an `upgrade`
/// position), the same eight optional pillar positions, the four
/// `blood_stained_glass` capstones at `y + 1`, four `bloodstone_brick`
/// capstones at `y + 2` and four `hellforged_block` capstones at `y - 4` on
/// the radius-nine axes.
pub const ARCHMAGE: [Component; 121] = [
    altar([0, 0, 0]),
    // y - 1: the apprentice ring, all eight upgrade positions.
    rune([-1, -1, -1], true),
    rune([-1, -1, 0], true),
    rune([-1, -1, 1], true),
    rune([0, -1, -1], true),
    rune([0, -1, 1], true),
    rune([1, -1, -1], true),
    rune([1, -1, 0], true),
    rune([1, -1, 1], true),
    // y - 2: the wider sixteen-position ring.
    rune([-3, -2, -1], true),
    rune([-3, -2, 0], true),
    rune([-3, -2, 1], true),
    rune([-2, -2, -2], true),
    rune([-2, -2, 2], true),
    rune([-1, -2, -3], true),
    rune([-1, -2, 3], true),
    rune([0, -2, -3], true),
    rune([0, -2, 3], true),
    rune([1, -2, -3], true),
    rune([1, -2, 3], true),
    rune([2, -2, -2], true),
    rune([2, -2, 2], true),
    rune([3, -2, -1], true),
    rune([3, -2, 0], true),
    rune([3, -2, 1], true),
    // The eight optional pillar positions (the jar's tag is empty).
    pillar([4, -1, 0]),
    pillar([4, 0, 0]),
    pillar([-4, -1, 0]),
    pillar([-4, 0, 0]),
    pillar([0, -1, 4]),
    pillar([0, 0, 4]),
    pillar([0, -1, -4]),
    pillar([0, 0, -4]),
    // The four t3 capstones.
    capstone([4, 1, 0]),
    capstone([-4, 1, 0]),
    capstone([0, 1, 4]),
    capstone([0, 1, -4]),
    // y - 3: the master ring, twenty-eight positions.
    rune([-5, -3, -2], true),
    rune([-5, -3, -1], true),
    rune([-5, -3, 0], true),
    rune([-5, -3, 1], true),
    rune([-5, -3, 2], true),
    rune([-4, -3, -3], true),
    rune([-4, -3, 3], true),
    rune([-3, -3, -4], true),
    rune([-3, -3, 4], true),
    rune([-2, -3, -5], true),
    rune([-2, -3, 5], true),
    rune([-1, -3, -5], true),
    rune([-1, -3, 5], true),
    rune([0, -3, -5], true),
    rune([0, -3, 5], true),
    rune([1, -3, -5], true),
    rune([1, -3, 5], true),
    rune([2, -3, -5], true),
    rune([2, -3, 5], true),
    rune([3, -3, -4], true),
    rune([3, -3, 4], true),
    rune([4, -3, -3], true),
    rune([4, -3, 3], true),
    rune([5, -3, -2], true),
    rune([5, -3, -1], true),
    rune([5, -3, 0], true),
    rune([5, -3, 1], true),
    rune([5, -3, 2], true),
    // The four t4 capstones.
    capstone_t4([6, 2, 6]),
    capstone_t4([-6, 2, 6]),
    capstone_t4([6, 2, -6]),
    capstone_t4([-6, 2, -6]),
    // y - 4: the archmage ring, forty-eight positions at radius eight.
    rune([-8, -4, -2], true),
    rune([-8, -4, -1], true),
    rune([-8, -4, 0], true),
    rune([-8, -4, 1], true),
    rune([-8, -4, 2], true),
    rune([-7, -4, -4], true),
    rune([-7, -4, -3], true),
    rune([-7, -4, 3], true),
    rune([-7, -4, 4], true),
    rune([-6, -4, -6], true),
    rune([-6, -4, -5], true),
    rune([-6, -4, 5], true),
    rune([-6, -4, 6], true),
    rune([-5, -4, -6], true),
    rune([-5, -4, 6], true),
    rune([-4, -4, -7], true),
    rune([-4, -4, 7], true),
    rune([-3, -4, -7], true),
    rune([-3, -4, 7], true),
    rune([-2, -4, -8], true),
    rune([-2, -4, 8], true),
    rune([-1, -4, -8], true),
    rune([-1, -4, 8], true),
    rune([0, -4, -8], true),
    rune([0, -4, 8], true),
    rune([1, -4, -8], true),
    rune([1, -4, 8], true),
    rune([2, -4, -8], true),
    rune([2, -4, 8], true),
    rune([3, -4, -7], true),
    rune([3, -4, 7], true),
    rune([4, -4, -7], true),
    rune([4, -4, 7], true),
    rune([5, -4, -6], true),
    rune([5, -4, 6], true),
    rune([6, -4, -6], true),
    rune([6, -4, -5], true),
    rune([6, -4, 5], true),
    rune([6, -4, 6], true),
    rune([7, -4, -4], true),
    rune([7, -4, -3], true),
    rune([7, -4, 3], true),
    rune([7, -4, 4], true),
    rune([8, -4, -2], true),
    rune([8, -4, -1], true),
    rune([8, -4, 0], true),
    rune([8, -4, 1], true),
    rune([8, -4, 2], true),
    // The four t5 capstones at y - 4 (the radius-nine axes).
    capstone_t5([9, -4, 0]),
    capstone_t5([-9, -4, 0]),
    capstone_t5([0, -4, 9]),
    capstone_t5([0, -4, -9]),
];

/// `altar_tier/transcendent.json`: the altar, a hundred and seventy-two runes
/// (the archmage's hundred plus seventy-two more at `y - 5`, every one an
/// `upgrade` position), thirty-six optional pillar positions, the four
/// `blood_stained_glass` capstones at `y + 1`, four `bloodstone_brick`
/// capstones at `y + 2`, four `hellforged_block` capstones at `y - 4` on the
/// radius-nine axes and four `crystal_cluster`-tagged capstones at `y + 3` on
/// the radius-twelve axes.
pub const TRANSCENDENT: [Component; 225] = [
    // The altar.
    altar([0, 0, 0]),
    // y - 1: the apprentice ring, all eight upgrade positions.
    rune([-1, -1, -1], true),
    rune([-1, -1, 0], true),
    rune([-1, -1, 1], true),
    rune([0, -1, -1], true),
    rune([0, -1, 1], true),
    rune([1, -1, -1], true),
    rune([1, -1, 0], true),
    rune([1, -1, 1], true),
    // y - 2: the wider sixteen-position ring.
    rune([-3, -2, -1], true),
    rune([-3, -2, 0], true),
    rune([-3, -2, 1], true),
    rune([-2, -2, -2], true),
    rune([-2, -2, 2], true),
    rune([-1, -2, -3], true),
    rune([-1, -2, 3], true),
    rune([0, -2, -3], true),
    rune([0, -2, 3], true),
    rune([1, -2, -3], true),
    rune([1, -2, 3], true),
    rune([2, -2, -2], true),
    rune([2, -2, 2], true),
    rune([3, -2, -1], true),
    rune([3, -2, 0], true),
    rune([3, -2, 1], true),
    // The mage's eight optional pillar positions (the jar's tag is empty).
    pillar([4, -1, 0]),
    pillar([4, 0, 0]),
    pillar([-4, -1, 0]),
    pillar([-4, 0, 0]),
    pillar([0, -1, 4]),
    pillar([0, 0, 4]),
    pillar([0, -1, -4]),
    pillar([0, 0, -4]),
    // The four t3 capstones.
    capstone([4, 1, 0]),
    capstone([-4, 1, 0]),
    capstone([0, 1, 4]),
    capstone([0, 1, -4]),
    // y - 3: the master ring, twenty-eight positions.
    rune([-5, -3, -2], true),
    rune([-5, -3, -1], true),
    rune([-5, -3, 0], true),
    rune([-5, -3, 1], true),
    rune([-5, -3, 2], true),
    rune([-4, -3, -3], true),
    rune([-4, -3, 3], true),
    rune([-3, -3, -4], true),
    rune([-3, -3, 4], true),
    rune([-2, -3, -5], true),
    rune([-2, -3, 5], true),
    rune([-1, -3, -5], true),
    rune([-1, -3, 5], true),
    rune([0, -3, -5], true),
    rune([0, -3, 5], true),
    rune([1, -3, -5], true),
    rune([1, -3, 5], true),
    rune([2, -3, -5], true),
    rune([2, -3, 5], true),
    rune([3, -3, -4], true),
    rune([3, -3, 4], true),
    rune([4, -3, -3], true),
    rune([4, -3, 3], true),
    rune([5, -3, -2], true),
    rune([5, -3, -1], true),
    rune([5, -3, 0], true),
    rune([5, -3, 1], true),
    rune([5, -3, 2], true),
    // The four t4 capstones.
    capstone_t4([6, 2, 6]),
    capstone_t4([-6, 2, 6]),
    capstone_t4([6, 2, -6]),
    capstone_t4([-6, 2, -6]),
    // y - 4: the archmage ring, forty-eight positions at radius eight.
    rune([-8, -4, -2], true),
    rune([-8, -4, -1], true),
    rune([-8, -4, 0], true),
    rune([-8, -4, 1], true),
    rune([-8, -4, 2], true),
    rune([-7, -4, -4], true),
    rune([-7, -4, -3], true),
    rune([-7, -4, 3], true),
    rune([-7, -4, 4], true),
    rune([-6, -4, -6], true),
    rune([-6, -4, -5], true),
    rune([-6, -4, 5], true),
    rune([-6, -4, 6], true),
    rune([-5, -4, -6], true),
    rune([-5, -4, 6], true),
    rune([-4, -4, -7], true),
    rune([-4, -4, 7], true),
    rune([-3, -4, -7], true),
    rune([-3, -4, 7], true),
    rune([-2, -4, -8], true),
    rune([-2, -4, 8], true),
    rune([-1, -4, -8], true),
    rune([-1, -4, 8], true),
    rune([0, -4, -8], true),
    rune([0, -4, 8], true),
    rune([1, -4, -8], true),
    rune([1, -4, 8], true),
    rune([2, -4, -8], true),
    rune([2, -4, 8], true),
    rune([3, -4, -7], true),
    rune([3, -4, 7], true),
    rune([4, -4, -7], true),
    rune([4, -4, 7], true),
    rune([5, -4, -6], true),
    rune([5, -4, 6], true),
    rune([6, -4, -6], true),
    rune([6, -4, -5], true),
    rune([6, -4, 5], true),
    rune([6, -4, 6], true),
    rune([7, -4, -4], true),
    rune([7, -4, -3], true),
    rune([7, -4, 3], true),
    rune([7, -4, 4], true),
    rune([8, -4, -2], true),
    rune([8, -4, -1], true),
    rune([8, -4, 0], true),
    rune([8, -4, 1], true),
    rune([8, -4, 2], true),
    // The four t5 capstones on the radius-nine axes.
    capstone_t5([9, -4, 0]),
    capstone_t5([-9, -4, 0]),
    capstone_t5([0, -4, 9]),
    capstone_t5([0, -4, -9]),
    // y - 5: the transcendent ring, seventy-two positions at radius eleven.
    rune([-11, -5, -3], true),
    rune([-11, -5, -2], true),
    rune([-11, -5, -1], true),
    rune([-11, -5, 0], true),
    rune([-11, -5, 1], true),
    rune([-11, -5, 2], true),
    rune([-11, -5, 3], true),
    rune([-10, -5, -5], true),
    rune([-10, -5, -4], true),
    rune([-10, -5, 4], true),
    rune([-10, -5, 5], true),
    rune([-9, -5, -7], true),
    rune([-9, -5, -6], true),
    rune([-9, -5, 6], true),
    rune([-9, -5, 7], true),
    rune([-8, -5, -8], true),
    rune([-8, -5, -7], true),
    rune([-8, -5, 7], true),
    rune([-8, -5, 8], true),
    rune([-7, -5, -9], true),
    rune([-7, -5, -8], true),
    rune([-7, -5, 8], true),
    rune([-7, -5, 9], true),
    rune([-6, -5, -9], true),
    rune([-6, -5, 9], true),
    rune([-5, -5, -10], true),
    rune([-5, -5, 10], true),
    rune([-4, -5, -10], true),
    rune([-4, -5, 10], true),
    rune([-3, -5, -11], true),
    rune([-3, -5, 11], true),
    rune([-2, -5, -11], true),
    rune([-2, -5, 11], true),
    rune([-1, -5, -11], true),
    rune([-1, -5, 11], true),
    rune([0, -5, -11], true),
    rune([0, -5, 11], true),
    rune([1, -5, -11], true),
    rune([1, -5, 11], true),
    rune([2, -5, -11], true),
    rune([2, -5, 11], true),
    rune([3, -5, -11], true),
    rune([3, -5, 11], true),
    rune([4, -5, -10], true),
    rune([4, -5, 10], true),
    rune([5, -5, -10], true),
    rune([5, -5, 10], true),
    rune([6, -5, -9], true),
    rune([6, -5, 9], true),
    rune([7, -5, -9], true),
    rune([7, -5, -8], true),
    rune([7, -5, 8], true),
    rune([7, -5, 9], true),
    rune([8, -5, -8], true),
    rune([8, -5, -7], true),
    rune([8, -5, 7], true),
    rune([8, -5, 8], true),
    rune([9, -5, -7], true),
    rune([9, -5, -6], true),
    rune([9, -5, 6], true),
    rune([9, -5, 7], true),
    rune([10, -5, -5], true),
    rune([10, -5, -4], true),
    rune([10, -5, 4], true),
    rune([10, -5, 5], true),
    rune([11, -5, -3], true),
    rune([11, -5, -2], true),
    rune([11, -5, -1], true),
    rune([11, -5, 0], true),
    rune([11, -5, 1], true),
    rune([11, -5, 2], true),
    rune([11, -5, 3], true),
    // The outer twenty-eight optional pillar positions: the four radius-twelve
    // axes, from y - 4 to y + 2 (the jar's tag is empty).
    pillar([12, -4, 0]),
    pillar([12, -3, 0]),
    pillar([12, -2, 0]),
    pillar([12, -1, 0]),
    pillar([12, 0, 0]),
    pillar([12, 1, 0]),
    pillar([12, 2, 0]),
    pillar([-12, -4, 0]),
    pillar([-12, -3, 0]),
    pillar([-12, -2, 0]),
    pillar([-12, -1, 0]),
    pillar([-12, 0, 0]),
    pillar([-12, 1, 0]),
    pillar([-12, 2, 0]),
    pillar([0, -4, 12]),
    pillar([0, -3, 12]),
    pillar([0, -2, 12]),
    pillar([0, -1, 12]),
    pillar([0, 0, 12]),
    pillar([0, 1, 12]),
    pillar([0, 2, 12]),
    pillar([0, -4, -12]),
    pillar([0, -3, -12]),
    pillar([0, -2, -12]),
    pillar([0, -1, -12]),
    pillar([0, 0, -12]),
    pillar([0, 1, -12]),
    pillar([0, 2, -12]),
    // The four t6 capstones at y + 3 on the radius-twelve axes.
    capstone_t6([12, 3, 0]),
    capstone_t6([-12, 3, 0]),
    capstone_t6([0, 3, 12]),
    capstone_t6([0, 3, -12]),
];

/// The tiers this slice validates, lowest first (the layout list of
/// `NVMultiblock.TIER_VALIDATORS`).
pub const TIERS: [&[Component]; 6] = [&WEAK, &APPRENTICE, &MAGE, &MASTER, &ARCHMAGE, &TRANSCENDENT];

/// The altar's tier: the highest layout that matches, `-1` when none does
/// (`AltarUtil.getTier`). `block_at` answers the block at a world position
/// relative to the altar, or `None` when that position is not loaded.
pub fn tier(mut block_at: impl FnMut([i32; 3]) -> Option<String>) -> i32 {
    let mut found = -1;
    for (index, layout) in TIERS.iter().enumerate() {
        let matches = layout.iter().all(|component| {
            let Some(block) = block_at(component.offset) else {
                return false;
            };
            component_matches(component, &block)
        });
        if matches {
            found = index as i32;
        }
    }
    found
}

/// One layout position against the block standing there. The optional wrapper
/// is the jar's (`NVMultiblock.onServerStarted`): a position passes when it is
/// air, holds a fluid, is non-occluding, or matches its predicate. The port
/// reads neither fluid nor occlusion state, so a non-air block is taken as
/// occluding; with the jar's empty pillars tag the wrapper accepts every
/// block, exactly as upstream.
fn component_matches(component: &Component, block: &str) -> bool {
    let required = match component.valid {
        Valid::Altar => block == ALTAR,
        Valid::Rune => is_altar_rune(block),
        Valid::Capstone => block == CAPSTONE,
        Valid::CapstoneT4 => block == CAPSTONE_T4,
        Valid::CapstoneT5 => block == CAPSTONE_T5,
        Valid::CapstoneT6 => CAPSTONE_T6.contains(&block),
        Valid::Pillar => PILLARS.contains(&block),
    };
    required || (component.optional && (is_air(block) || PILLARS.is_empty()))
}

/// The three air states a position can read as.
fn is_air(block: &str) -> bool {
    matches!(
        block,
        "minecraft:air" | "minecraft:cave_air" | "minecraft:void_air"
    )
}

/// The capacity multiplier the runes at a tier's `upgrade` positions give:
/// additive capacity runes, multiplied by every augmented rune
/// (`AraVitaeTile.calculateStats`).
pub fn capacity_mod(runes: &[&str]) -> f32 {
    let mut additive = 0.0_f32;
    let mut multiplier = 1.0_f32;
    for rune in runes {
        match *rune {
            RUNE_CAPACITY => additive += CAPACITY_PER_RUNE,
            RUNE_CAPACITY_REINFORCED => additive += REINFORCED_CAPACITY_PER_RUNE,
            RUNE_CAPACITY_AUGMENTED => multiplier *= AUGMENTED_CAPACITY_POWER,
            RUNE_CAPACITY_AUGMENTED_REINFORCED => {
                multiplier *= REINFORCED_AUGMENTED_CAPACITY_POWER;
            }
            _ => {}
        }
    }
    (1.0 + additive) * multiplier
}

/// The altar's main tank, for a capacity multiplier.
pub fn capacity_mb(modifier: f32) -> i32 {
    (BASE_CAPACITY_MB as f32 * modifier) as i32
}

/// The comparator strength a main tank of `main` in an altar of `capacity` gives
/// (`AraVitaeTile.analogSignal`): `Mth.lerpDiscrete(main / capacity, 0, 15)`, which
/// vanilla defines as `floor(alpha * (end - start - 1)) + (alpha > 0 ? 1 : 0)`
/// (the pin's `hud_layout::lerp_discrete`). 0 at empty, 8 at half, 15 only at full.
/// The fill is clamped to `[0, 1]`; no capacity answers 0 instead of dividing by zero.
#[must_use]
pub fn analog_signal(main: i32, capacity: i32) -> i32 {
    if capacity <= 0 {
        return 0;
    }
    let alpha = (main as f32 / capacity as f32).clamp(0.0, 1.0);
    (alpha * 14.0).floor() as i32 + i32::from(alpha > 0.0)
}

/// Whether a completed craft turns the altar's one-tick signal on: the block
/// below is in the jar's `neovitae:altar/pulse_on_crafting` tag
/// (`AraVitaeTile.completeCrafting`). The tag holds vanilla's redstone lamp and
/// note block; the port carries its members as constants, like the altar tiers.
#[must_use]
pub fn pulse_on_crafting(block: &str) -> bool {
    matches!(block, "minecraft:redstone_lamp" | "minecraft:note_block")
}

/// The digital signal the altar answers (`AraVitaeBlock.getSignal`):
/// `altar.isSignaling() ? 15 : 0`.
#[must_use]
pub fn digital_signal(signaling: bool) -> i32 {
    if signaling { 15 } else { 0 }
}

/// The crafting-speed bonus the runes give: every rune's `consumption_mod`, summed
/// (`AltarRuneModifiers.addConsumptionMod`; the data map has speed 0.2, augmented speed 0.4).
pub fn consumption_mod(runes: &[&str]) -> f32 {
    runes
        .iter()
        .map(|rune| match *rune {
            RUNE_SPEED => CONSUMPTION_PER_RUNE,
            RUNE_SPEED_AUGMENTED => AUGMENTED_CONSUMPTION_PER_RUNE,
            _ => 0.0,
        })
        .sum()
}

/// The self-sacrifice LP bonus the runes give: every rune's `self_sacrifice_mod`,
/// summed (`AltarRuneModifiers.addSelfSacrificeMod`; the data map has 0.1 a rune and
/// 0.2 for the reinforced twin).
pub fn self_sacrifice_mod(runes: &[&str]) -> f32 {
    runes
        .iter()
        .map(|rune| match *rune {
            RUNE_SACRIFICE_SELF => SELF_SACRIFICE_PER_RUNE,
            RUNE_SACRIFICE_SELF_AUGMENTED => AUGMENTED_SELF_SACRIFICE_PER_RUNE,
            _ => 0.0,
        })
        .sum()
}

/// The sacrifice LP bonus the runes give: every rune's `sacrifice_mod`, summed
/// (`AltarRuneModifiers.addSacrificeMod`; the data map has 0.1 a rune and 0.2 for
/// the reinforced twin). It raises the spike trap's kill credit, not the orb's.
pub fn sacrifice_mod(runes: &[&str]) -> f32 {
    runes
        .iter()
        .map(|rune| match *rune {
            RUNE_SACRIFICE => SACRIFICE_PER_RUNE,
            RUNE_SACRIFICE_AUGMENTED => AUGMENTED_SACRIFICE_PER_RUNE,
            _ => 0.0,
        })
        .sum()
}

/// The Anima-capacity bonus the runes give: every rune's `orb_capacity_mod`,
/// summed (`AltarRuneModifiers.addOrbCapacityMod`; the data map has 0.2 a rune and
/// 0.4 for the reinforced twin). It sizes the orb's Anima network, not its tank.
pub fn orb_capacity_mod(runes: &[&str]) -> f32 {
    runes
        .iter()
        .map(|rune| match *rune {
            RUNE_ORB => ORB_CAPACITY_PER_RUNE,
            RUNE_ORB_AUGMENTED => AUGMENTED_ORB_CAPACITY_PER_RUNE,
            _ => 0.0,
        })
        .sum()
}

/// The drain multiplier the runes give: every rune's `efficiency_power`,
/// multiplied (`AltarRuneModifiers.addEfficiencyMod`; the data map has 0.85 a rune
/// and 0.7225 for the reinforced twin).
pub fn efficiency_mod(runes: &[&str]) -> f32 {
    runes
        .iter()
        .map(|rune| match *rune {
            RUNE_EFFICIENCY => EFFICIENCY_POWER,
            RUNE_EFFICIENCY_AUGMENTED => AUGMENTED_EFFICIENCY_POWER,
            _ => 1.0,
        })
        .product()
}

/// The tick-period shortening the runes give: every rune's `acceleration_mod`,
/// summed (`AltarRuneModifiers.addAccelerationMod`; the data map has 1 a rune and 2
/// for the reinforced twin).
pub fn acceleration_mod(runes: &[&str]) -> i32 {
    runes
        .iter()
        .map(|rune| match *rune {
            RUNE_ACCELERATION => ACCELERATION_PER_RUNE,
            RUNE_ACCELERATION_AUGMENTED => AUGMENTED_ACCELERATION_PER_RUNE,
            _ => 0,
        })
        .sum()
}

/// The I/O-rate multiplier the runes give: every rune's `dislocation_power`,
/// multiplied (`AltarRuneModifiers.addDislocationMod`; the data map has 1.2 a rune
/// and 1.44 for the reinforced twin).
pub fn dislocation_mod(runes: &[&str]) -> f32 {
    runes
        .iter()
        .map(|rune| match *rune {
            RUNE_DISLOCATION => DISLOCATION_POWER,
            RUNE_DISLOCATION_AUGMENTED => AUGMENTED_DISLOCATION_POWER,
            _ => 1.0,
        })
        .product()
}

/// The altar's tick period for an acceleration total: `BASE_TICK_RATE - total`,
/// never below one (`AraVitaeTile.calculateStats`, `AltarConstants`).
pub fn tick_rate(acceleration: i32) -> i32 {
    (BASE_TICK_RATE - acceleration).max(MIN_TICK_RATE)
}

/// The millibuckets one fluid transfer step moves for a dislocation multiplier:
/// `BASE_IO_RATE * dislocation`, truncated as upstream's `(int)` cast is.
pub fn io_rate(dislocation: f32) -> i32 {
    (BASE_IO_RATE as f32 * dislocation) as i32
}

/// The raw charge total the runes give: every rune's `charge_amount_mod`, summed
/// (`AltarRuneModifiers.addChargeAmountMod`; the data map has 10 a rune and 20 for
/// the reinforced twin).
pub fn charge_amount(runes: &[&str]) -> i32 {
    runes
        .iter()
        .map(|rune| match *rune {
            RUNE_CHARGING => CHARGE_AMOUNT_PER_RUNE,
            RUNE_CHARGING_AUGMENTED => AUGMENTED_CHARGE_AMOUNT_PER_RUNE,
            _ => 0,
        })
        .sum()
}

/// How many runes carry a `charge_amount_mod` (`calculateStats` counts them to
/// size the charging tank).
pub fn charge_rune_count(runes: &[&str]) -> i32 {
    runes
        .iter()
        .filter(|rune| matches!(**rune, RUNE_CHARGING | RUNE_CHARGING_AUGMENTED))
        .count() as i32
}

/// The LP one step stores: the summed `charge_amount_mod` raised by the speed
/// runes, `total * (1 + consumption / 2)` (`AraVitaeTile.calculateStats`).
pub fn charge_amount_mod(runes: &[&str]) -> f32 {
    charge_amount(runes) as f32 * (1.0 + consumption_mod(runes) / 2.0)
}

/// The charging tank's multiplier for an altar capacity multiplier and a
/// charging-rune count: `max(0.5 * capacityMod, 1)` a rune
/// (`AraVitaeTile.calculateStats`, `AltarConstants.CHARGE_CAPACITY_MIN_FACTOR`).
pub fn charge_capacity_mod(capacity: f32, runes: i32) -> f32 {
    (CHARGE_CAPACITY_MIN_FACTOR * capacity).max(1.0) * runes as f32
}

/// The charging tank in millibuckets, `BUCKET_VOLUME * chargeCapacityMod`
/// (`AraVitaeTile.getChargingCapacity`; `BASE_IO_MB` is one bucket).
pub fn charge_capacity_mb(modifier: f32) -> i32 {
    (BASE_IO_MB as f32 * modifier) as i32
}

/// Every modifier the runes at a structure's `upgrade` positions give
/// (`AltarRuneModifiers`), as far as this port applies them.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct RuneStats {
    /// The tank multiplier (`capacity_mod`).
    pub capacity: f32,
    /// The crafting-speed bonus (`consumption_mod`), additive.
    pub consumption: f32,
    /// The orb's LP bonus (`self_sacrifice_mod`), additive.
    pub self_sacrifice: f32,
    /// The spike trap's LP bonus (`sacrifice_mod`), additive.
    pub sacrifice: f32,
    /// The Anima-capacity bonus (`orb_capacity_mod`), additive.
    pub orb_capacity: f32,
    /// The drain multiplier (`efficiency_mod`), multiplicative.
    pub efficiency: f32,
    /// The tick-period shortening (`acceleration_mod`), additive.
    pub acceleration: i32,
    /// The I/O-rate multiplier (`dislocation_power`), multiplicative.
    pub dislocation: f32,
    /// The charging rate (`chargeAmountMod`), the summed amount raised by the speed runes.
    pub charge_amount: f32,
    /// The charging tank's multiplier (`chargeCapacityMod`).
    pub charge_capacity: f32,
}

impl RuneStats {
    /// No runes: the bare altar.
    pub const NONE: RuneStats = RuneStats {
        capacity: 1.0,
        consumption: 0.0,
        self_sacrifice: 0.0,
        sacrifice: 0.0,
        orb_capacity: 0.0,
        efficiency: 1.0,
        acceleration: 0,
        dislocation: 1.0,
        charge_amount: 0.0,
        charge_capacity: 0.0,
    };

    /// The modifiers of `runes` (`AraVitaeTile.calculateStats`).
    #[must_use]
    pub fn of(runes: &[&str]) -> Self {
        let capacity = capacity_mod(runes);
        Self {
            capacity,
            consumption: consumption_mod(runes),
            self_sacrifice: self_sacrifice_mod(runes),
            sacrifice: sacrifice_mod(runes),
            orb_capacity: orb_capacity_mod(runes),
            efficiency: efficiency_mod(runes),
            acceleration: acceleration_mod(runes),
            dislocation: dislocation_mod(runes),
            charge_amount: charge_amount_mod(runes),
            charge_capacity: charge_capacity_mod(capacity, charge_rune_count(runes)),
        }
    }
}

/// The altar's I/O tank, for a capacity multiplier.
pub fn io_capacity_mb(modifier: f32) -> i32 {
    (BASE_IO_MB as f32 * modifier) as i32
}

/// The reserve tank's size, for a capacity multiplier.
pub fn reserve_capacity_mb(modifier: f32) -> i32 {
    capacity_mb(modifier).saturating_mul(RESERVE_CAPACITY_FACTOR)
}

/// The LP one self-sacrifice of `health` points pays.
pub fn sacrifice_lp(health: i32) -> i32 {
    health.max(0) * SELF_SACRIFICE_CONVERSION
}

/// What a recipe's input accepts.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Ingredient {
    /// An exact item id (the jar's `{"item": …}` form).
    Item(&'static str),
    /// An item tag (the jar's `{"tag": …}` form).
    Tag(&'static str),
}

/// One `neovitae:ara_vitae_recipe`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Recipe {
    /// The jar's file name, for the record.
    pub id: &'static str,
    pub input: Ingredient,
    pub output: &'static str,
    /// `bloodNeeded`: LP per crafted item.
    pub lp: i32,
    /// `craftSpeed`: LP drawn from the main tank a tick.
    pub craft_speed: i32,
    /// `drainSpeed`: progress lost a tick with no LP to draw.
    pub drain_speed: i32,
    /// `minTier`: the altar tier the recipe needs.
    pub min_tier: i32,
}

/// The altar recipes this slice carries, with their jar numbers.
pub const RECIPES: [Recipe; 21] = [
    Recipe {
        id: "weak_blood_orb",
        input: Ingredient::Tag("c:gems/diamond"),
        output: BLOOD_ORB_WEAK,
        lp: 2_000,
        craft_speed: 10,
        drain_speed: 0,
        min_tier: 0,
    },
    Recipe {
        id: "cobbled_deepslate",
        input: Ingredient::Tag("c:cobblestones/normal"),
        output: "minecraft:cobbled_deepslate",
        lp: 50,
        craft_speed: 5,
        drain_speed: 0,
        min_tier: 0,
    },
    Recipe {
        id: "blood_lantern",
        input: Ingredient::Item("minecraft:soul_lantern"),
        output: BLOOD_LANTERN,
        lp: 1_500,
        craft_speed: 5,
        drain_speed: 2,
        min_tier: 0,
    },
    // The mage tier's operation proof: the first recipe the jar gates above the
    // apprentice tier (`air_tool.json`: a ghast tear, 1,000 LP, 5 a tick).
    Recipe {
        id: "air_tool",
        input: Ingredient::Item("minecraft:ghast_tear"),
        output: AIR_SCRIBE_TOOL,
        lp: 1_000,
        craft_speed: 5,
        drain_speed: 5,
        min_tier: 2,
    },
    // `bucket_life.json`: an empty bucket becomes a full Essentia Vitae
    // bucket, 1,000 LP at 5 a tick, tier 0.
    Recipe {
        id: "bucket_life",
        input: Ingredient::Item("minecraft:bucket"),
        output: "neovitae:essentia_vitae_bucket",
        lp: 1_000,
        craft_speed: 5,
        drain_speed: 0,
        min_tier: 0,
    },
    // `transcendent_blood_orb.json`: the t6 capstone becomes the transcendent
    // orb, 200,000 LP at 100 a tick, the first tier-5 recipe.
    Recipe {
        id: "transcendent_blood_orb",
        input: Ingredient::Item("neovitae:crystal_cluster"),
        output: BLOOD_ORB_TRANSCENDENT,
        lp: 200_000,
        craft_speed: 100,
        drain_speed: 200,
        min_tier: 5,
    },
    // `archmage_blood_orb.json`: the t5 capstone becomes the archmage orb,
    // 80,000 LP at 50 a tick, the first tier-4 recipe.
    Recipe {
        id: "archmage_blood_orb",
        input: Ingredient::Item("neovitae:hellforged_block"),
        output: BLOOD_ORB_ARCHMAGE,
        lp: 80_000,
        craft_speed: 50,
        drain_speed: 100,
        min_tier: 4,
    },
    // `apprentice_blood_orb.json`: a redstone block (the
    // `c:storage_blocks/redstone` tag) becomes the apprentice orb, 5,000 LP at
    // 5 a tick, the first tier-1 recipe.
    Recipe {
        id: "apprentice_blood_orb",
        input: Ingredient::Tag("c:storage_blocks/redstone"),
        output: BLOOD_ORB_APPRENTICE,
        lp: 5_000,
        craft_speed: 5,
        drain_speed: 5,
        min_tier: 1,
    },
    // `magician_blood_orb.json`: a gold block (the `c:storage_blocks/gold`
    // tag) becomes the magician orb, 25,000 LP at 20 a tick, tier 2.
    Recipe {
        id: "magician_blood_orb",
        input: Ingredient::Tag("c:storage_blocks/gold"),
        output: BLOOD_ORB_MAGICIAN,
        lp: 25_000,
        craft_speed: 20,
        drain_speed: 20,
        min_tier: 2,
    },
    // `master_blood_orb.json`: a weak blood shard becomes the master orb,
    // 40,000 LP at 30 a tick, tier 3.
    Recipe {
        id: "master_blood_orb",
        input: Ingredient::Item("neovitae:weak_blood_shard"),
        output: BLOOD_ORB_MASTER,
        lp: 40_000,
        craft_speed: 30,
        drain_speed: 50,
        min_tier: 3,
    },
    // `blood_pearl.json`: an ender pearl becomes a blood pearl, 500 LP at 5 a
    // tick, tier 1 - the first recipe whose input is a plain vanilla item.
    Recipe {
        id: "blood_pearl",
        input: Ingredient::Item("minecraft:ender_pearl"),
        output: BLOOD_PEARL,
        lp: 500,
        craft_speed: 5,
        drain_speed: 20,
        min_tier: 1,
    },
    // `alchemy_flask.json`: a glass bottle becomes an alchemy flask, 4,000 LP
    // at 5 a tick, drain 5, tier 1.
    Recipe {
        id: "alchemy_flask",
        input: Ingredient::Item("minecraft:glass_bottle"),
        output: ALCHEMY_FLASK,
        lp: 4_000,
        craft_speed: 5,
        drain_speed: 5,
        min_tier: 1,
    },
    // `spikes.json`: an iron bars becomes spikes, 500 LP at 5 a tick,
    // drain 20, tier 1.
    Recipe {
        id: "spikes",
        input: Ingredient::Item("minecraft:iron_bars"),
        output: SPIKES,
        lp: 500,
        craft_speed: 5,
        drain_speed: 20,
        min_tier: 1,
    },
    // `sands_of_vitae.json`: soul sand becomes the Sands of Vitae block,
    // 250 LP at 5 a tick, drain 1, tier 0.
    Recipe {
        id: "sands_of_vitae",
        input: Ingredient::Item("minecraft:soul_sand"),
        output: SANDS_OF_VITAE,
        lp: 250,
        craft_speed: 5,
        drain_speed: 1,
        min_tier: 0,
    },
    // `blood_sweat_and_tears_music.json`: any creeper-drop music disc becomes
    // the Blood, Sweat and Tears record, 2,000 LP at 5 a tick, drain 1, tier 5.
    Recipe {
        id: "blood_sweat_and_tears_music",
        input: Ingredient::Tag("minecraft:creeper_drop_music_discs"),
        output: BLOOD_SWEAT_AND_TEARS,
        lp: 2_000,
        craft_speed: 5,
        drain_speed: 1,
        min_tier: 5,
    },
    // `water_tool.json`: a `c:storage_blocks/lapis` tag member becomes the
    // Inscription Tool: Water, 1,000 LP at 5 a tick, drain 5, tier 2.
    Recipe {
        id: "water_tool",
        input: Ingredient::Tag("c:storage_blocks/lapis"),
        output: WATER_SCRIBE_TOOL,
        lp: 1_000,
        craft_speed: 5,
        drain_speed: 5,
        min_tier: 2,
    },
    // `earth_tool.json`: a `c:obsidians` tag member becomes the Inscription
    // Tool: Earth, 1,000 LP at 5 a tick, drain 5, tier 2.
    Recipe {
        id: "earth_tool",
        input: Ingredient::Tag("c:obsidians"),
        output: EARTH_SCRIBE_TOOL,
        lp: 1_000,
        craft_speed: 5,
        drain_speed: 5,
        min_tier: 2,
    },
    // `fire_tool.json`: one magma cream becomes the Inscription Tool: Fire,
    // 1,000 LP at 5 a tick, drain 5, tier 2.
    Recipe {
        id: "fire_tool",
        input: Ingredient::Item("minecraft:magma_cream"),
        output: FIRE_SCRIBE_TOOL,
        lp: 1_000,
        craft_speed: 5,
        drain_speed: 5,
        min_tier: 2,
    },
    // `tenebrae_tool.json`: one c:storage_blocks/coal block becomes the
    // Inscription Tool: Tenebrae, 2,000 LP at 20 a tick, drain 10, tier 3.
    Recipe {
        id: "tenebrae_tool",
        input: Ingredient::Tag("c:storage_blocks/coal"),
        output: TENEBRAE_SCRIBE_TOOL,
        lp: 2_000,
        craft_speed: 20,
        drain_speed: 10,
        min_tier: 3,
    },
    // `teleposer_focus.json`: one ender eye becomes the Teleposer Focus,
    // 2,000 LP at 10 a tick, drain 10, tier 2.
    Recipe {
        id: "teleposer_focus",
        input: Ingredient::Item("minecraft:ender_eye"),
        output: TELEPOSER_FOCUS,
        lp: 2_000,
        craft_speed: 10,
        drain_speed: 10,
        min_tier: 2,
    },
    // `enhanced_teleposer_focus.json`: one Teleposer Focus becomes the
    // Enhanced Teleposer Focus, 10,000 LP at 20 a tick, drain 10, tier 3.
    Recipe {
        id: "enhanced_teleposer_focus",
        input: Ingredient::Item(TELEPOSER_FOCUS),
        output: ENHANCED_TELEPOSER_FOCUS,
        lp: 10_000,
        craft_speed: 20,
        drain_speed: 10,
        min_tier: 3,
    },
];

/// The recipe `item` matches at `tier`, if any. `in_tag` answers the item
/// tags of the world (the glue's tag table; tests pass their own).
pub fn recipe_for(
    item: &str,
    tier: i32,
    in_tag: impl Fn(&str, &str) -> bool,
) -> Option<&'static Recipe> {
    RECIPES.iter().find(|recipe| {
        recipe.min_tier <= tier
            && match recipe.input {
                Ingredient::Item(wanted) => wanted == item,
                Ingredient::Tag(tag) => in_tag(tag, item),
            }
    })
}

/// What one altar tick did.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Craft {
    /// No input, or an input no recipe matches.
    Idle,
    /// LP was drawn (or progress bled) but the output is not ready.
    Working,
    /// The recipe finished this tick.
    Done,
}

/// The altar's saved state: the tank, the reserve, the crafting progress, the
/// structure it last validated, the fluid I/O tanks and the rune pacing.
#[derive(Clone, Debug, PartialEq)]
pub struct Altar {
    pub tier: i32,
    pub capacity_mod: f32,
    /// The crafting-speed bonus of the structure's runes (`AltarRuneModifiers.consumptionMod`).
    pub consumption_mod: f32,
    /// The orb's LP bonus of the structure's runes (`AltarRuneModifiers.selfSacrificeMod`).
    pub self_sacrifice_mod: f32,
    /// The spike trap's LP bonus of the structure's runes (`AltarRuneModifiers.sacrificeMod`).
    pub sacrifice_mod: f32,
    /// The Anima-capacity bonus of the structure's runes (`AltarRuneModifiers.orbCapacityMod`).
    pub orb_capacity_mod: f32,
    /// The drain multiplier of the structure's runes (`AltarRuneModifiers.efficiencyMod`).
    pub efficiency_mod: f32,
    /// Ticks between altar operations (`AltarRuneModifiers.tickRate`).
    pub tick_rate: i32,
    /// The fluid I/O rate multiplier (`AltarRuneModifiers.dislocationMod`).
    pub dislocation: f32,
    /// The LP one step stores in the charging tank (`AltarRuneModifiers.chargeAmountMod`).
    pub charge_amount_mod: f32,
    /// The charging tank's multiplier (`AltarRuneModifiers.chargeCapacityMod`).
    pub charge_capacity_mod: f32,
    pub lp: i32,
    pub reserve: i32,
    /// The input tank: what an external vessel (a bucket, a pipe) filled.
    pub input: i32,
    /// The output tank: what the main tank has given for an external vessel.
    pub output: i32,
    /// The charging tank: LP stored while idle, which a craft spends first.
    pub charging: i32,
    pub progress: i32,
    pub cooldown: i32,
    /// The recipe in progress, so a different input resets the progress.
    pub recipe: Option<&'static str>,
    /// The one-tick digital pulse (`AraVitaeTile.isSignaling`): set by a
    /// completed craft on an altar standing on a `PULSE_ON_CRAFTING` block,
    /// cleared at the top of the next tick.
    pub signal: bool,
}

impl Altar {
    pub fn new() -> Self {
        Self {
            tier: -1,
            capacity_mod: 1.0,
            consumption_mod: 0.0,
            self_sacrifice_mod: 0.0,
            sacrifice_mod: 0.0,
            orb_capacity_mod: 0.0,
            efficiency_mod: 1.0,
            tick_rate: BASE_TICK_RATE,
            dislocation: 1.0,
            charge_amount_mod: 0.0,
            charge_capacity_mod: 0.0,
            lp: 0,
            reserve: 0,
            input: 0,
            output: 0,
            charging: 0,
            progress: 0,
            cooldown: 0,
            recipe: None,
            signal: false,
        }
    }

    /// Applies a validated structure: its tier and its runes' modifiers.
    pub fn set_structure(&mut self, tier: i32, stats: RuneStats) {
        self.tier = tier;
        self.capacity_mod = stats.capacity;
        self.consumption_mod = stats.consumption;
        self.self_sacrifice_mod = stats.self_sacrifice;
        self.sacrifice_mod = stats.sacrifice;
        self.orb_capacity_mod = stats.orb_capacity;
        self.efficiency_mod = stats.efficiency;
        self.tick_rate = tick_rate(stats.acceleration);
        self.dislocation = stats.dislocation;
        self.charge_amount_mod = stats.charge_amount;
        self.charge_capacity_mod = stats.charge_capacity;
        self.lp = self.lp.min(self.capacity());
        self.reserve = self.reserve.min(self.reserve_capacity());
        self.input = self.input.min(self.io_capacity());
        self.output = self.output.min(self.io_capacity());
        self.charging = self.charging.min(self.charging_capacity());
    }

    pub fn capacity(&self) -> i32 {
        capacity_mb(self.capacity_mod)
    }

    pub fn io_capacity(&self) -> i32 {
        io_capacity_mb(self.capacity_mod)
    }

    pub fn reserve_capacity(&self) -> i32 {
        reserve_capacity_mb(self.capacity_mod)
    }

    /// The charging tank's size (`AraVitaeTile.getChargingCapacity`).
    pub fn charging_capacity(&self) -> i32 {
        charge_capacity_mb(self.charge_capacity_mod)
    }

    /// The comparator strength this altar answers (`AraVitaeTile.analogSignal`), read
    /// from the main tank. Upstream's orb-filled Anima branch is a gap here (no Anima
    /// network in this port), so the main-tank formula is the whole answer.
    #[must_use]
    pub fn analog_signal(&self) -> i32 {
        analog_signal(self.lp, self.capacity())
    }

    /// The millibuckets one fluid transfer step moves (see [`io_rate`]).
    pub fn io_rate(&self) -> i32 {
        io_rate(self.dislocation)
    }

    /// Whether the fluid transfer runs this tick (`AraVitaeTile.tick`:
    /// `ticks % max(tickRate, 1) == 0`).
    pub fn fluid_due(&self, tick: i32) -> bool {
        tick % self.tick_rate.max(1) == 0
    }

    /// One fluid transfer step (`AraVitaeTile.tickFluidTransfer`): up to the I/O
    /// rate from the input tank into the main tank, then up to it from the main
    /// tank into the output tank. `active` is the altar's busy state (a matched
    /// recipe); when it is not busy the same step also stores LP in the charging
    /// tank, up to the charge rate and the tank's room.
    pub fn transfer_fluids(&mut self, active: bool) {
        let rate = self.io_rate();
        let into_main = self.input.min(rate).min((self.capacity() - self.lp).max(0));
        self.input -= into_main;
        self.lp += into_main;
        let into_output = self
            .lp
            .min(rate)
            .min((self.io_capacity() - self.output).max(0));
        self.lp -= into_output;
        self.output += into_output;
        if !active {
            let charge = ((self.lp as f32).min(self.charge_amount_mod)) as i32;
            let charge = charge.min((self.charging_capacity() - self.charging).max(0));
            self.lp -= charge;
            self.charging += charge;
        }
    }

    /// Credits LP to the main tank, the overflow to the reserve
    /// (`AraVitaeTile.addSacrificeEV`). Answers what was credited in all.
    pub fn add_lp(&mut self, lp: i32) -> i32 {
        let room = (self.capacity() - self.lp).max(0);
        let to_main = lp.clamp(0, room);
        self.lp += to_main;
        let overflow = (lp - to_main).max(0);
        let reserve_room = (self.reserve_capacity() - self.reserve).max(0);
        let to_reserve = overflow.min(reserve_room);
        self.reserve += to_reserve;
        to_main + to_reserve
    }

    /// Credits one orb self-sacrifice of `health` points: the base conversion
    /// raised by the runes' `self_sacrifice_mod`, truncated as upstream's
    /// `(int)` cast is (`AraVitaeTile.addSacrificeEV`), then put in the tank.
    /// Answers what `add_lp` credited.
    pub fn add_self_sacrifice(&mut self, health: i32) -> i32 {
        let total = ((1.0 + self.self_sacrifice_mod) * sacrifice_lp(health) as f32) as i32;
        self.add_lp(total)
    }

    /// Credits one spike-trap sacrifice of `ev`: `addSacrificeEV(ev, true)`,
    /// which raises the EV by the Sacrifice Rune's modifier -
    /// `(int)((1 + mod) * ev)`, upstream's truncating cast - and puts it in the
    /// tank, the overflow in the reserve. Answers what [`Self::add_lp`] credited.
    pub fn add_sacrifice(&mut self, ev: i32) -> i32 {
        let total = ((1.0 + self.sacrifice_mod) * ev as f32) as i32;
        self.add_lp(total)
    }

    /// Moves LP from the reserve back into the main tank, answering how much
    /// moved (`AraVitaeTile.tickReserve`): the reserve only holds what
    /// overflowed a full main tank, so every tick it tops the main tank up.
    pub fn move_reserve(&mut self) -> i32 {
        if self.reserve <= 0 {
            return 0;
        }
        let moved = self.reserve.min((self.capacity() - self.lp).max(0));
        if moved <= 0 {
            return 0;
        }
        self.reserve -= moved;
        self.lp += moved;
        moved
    }

    /// One tick of the crafting loop (`tickRecipeCrafting`): `count` is the
    /// input stack's size, the whole stack is crafted at once. The charging tank
    /// pays first, then the main tank; progress only bleeds back on a tick where
    /// neither paid.
    pub fn craft_tick(&mut self, recipe: Option<&Recipe>, count: i32) -> Craft {
        let Some(recipe) = recipe else {
            self.recipe = None;
            self.progress = 0;
            return Craft::Idle;
        };
        if self.recipe != Some(recipe.id) {
            self.recipe = Some(recipe.id);
            self.progress = 0;
        }
        let total = recipe.lp * count.max(1);
        let mut operated = false;
        if self.charging > 0 {
            let drained = (total - self.progress).min(self.charging).max(0);
            self.charging -= drained;
            self.progress += drained;
            operated = true;
        }
        if self.lp > 0 {
            let drawn = self
                .lp
                .min(self.consumption_rate(recipe))
                .min((total - self.progress).max(0));
            self.lp -= drawn;
            self.progress += drawn;
            operated = true;
        } else if !operated && self.progress > 0 {
            self.progress = (self.progress - self.drain_rate(recipe)).max(0);
            return Craft::Working;
        }
        if operated && self.progress >= total {
            self.progress = 0;
            self.recipe = None;
            self.cooldown = CRAFTING_COOLDOWN_TICKS;
            return Craft::Done;
        }
        Craft::Working
    }

    /// The LP one tick draws for `recipe`: `craftSpeed * (1 + consumption)`,
    /// truncated as upstream's `(int)` cast is (`tickRecipeCrafting`).
    #[must_use]
    pub fn consumption_rate(&self, recipe: &Recipe) -> i32 {
        (recipe.craft_speed as f32 * (1.0 + self.consumption_mod)) as i32
    }

    /// The progress one tick bleeds back for `recipe` when the altar is dry:
    /// `drainSpeed * efficiency`, truncated as upstream's `(int)` cast is
    /// (`tickRecipeCrafting`).
    #[must_use]
    pub fn drain_rate(&self, recipe: &Recipe) -> i32 {
        (recipe.drain_speed as f32 * self.efficiency_mod) as i32
    }

    /// Whether the altar is short of LP for the whole craft, the leech's trigger:
    /// `main + charging < totalRequired - progress` (`tickRecipeCrafting`).
    #[must_use]
    pub fn short_of_lp(&self, recipe: &Recipe, count: i32) -> bool {
        self.lp + self.charging < recipe.lp * count.max(1) - self.progress
    }

    /// The LP one leeched health pays (`leechNearbyPlayers`): the sacrifice's
    /// conversion at the bootstrap's 2x efficiency, then raised by the
    /// self-sacrifice runes and truncated as `addSacrificeEV` does.
    #[must_use]
    pub fn leech_lp(&self, health_lost: f32) -> i32 {
        let health = (health_lost.ceil() as i32).max(1);
        let base = (sacrifice_lp(health) as f64 * BOOTSTRAP_LEECH_EFFICIENCY) as i32;
        ((1.0 + self.self_sacrifice_mod) * base as f32) as i32
    }

    /// The slotted orb's transfer rate: `fillRate * 10 * (1 + consumption)`,
    /// truncated as upstream's `(int)` cast is (`AraVitaeTile.tickOrbFilling`).
    #[must_use]
    pub fn orb_fill_rate(&self, fill_rate: i32) -> i32 {
        (fill_rate as f32 * 10.0 * (1.0 + self.consumption_mod)) as i32
    }

    /// One tick of the altar-slot orb filling's main-tank branch (`tickOrbFilling`):
    /// drains up to [`Self::orb_fill_rate`] from an orb holding `orb_amount` mB,
    /// capped by the altar's room, and credits it to the main tank. Answers the
    /// drained amount. Under [`ORB_FILL_MIN_ROOM`] of room upstream sends the orb's
    /// fluid into the Anima network instead; this port carries no network, so
    /// nothing moves and the branch is the recorded gap.
    pub fn fill_from_orb(&mut self, orb_amount: i32, fill_rate: i32) -> i32 {
        let room = (self.capacity() - self.lp).max(0);
        if room < ORB_FILL_MIN_ROOM {
            return 0;
        }
        let drained = self
            .orb_fill_rate(fill_rate)
            .min(orb_amount)
            .min(room)
            .max(0);
        self.lp += drained;
        drained
    }
}

impl Default for Altar {
    fn default() -> Self {
        Self::new()
    }
}

// ---------------------------------------------------------------------------
// Queued click work
// ---------------------------------------------------------------------------

/// The altar a queued operation belongs to: its dimension and its position.
///
/// A click hook and the altar's tick are separate calls, so a move is queued
/// between them. Keying that queue by the position alone let two altars at the
/// same coordinates in different dimensions eat each other's work; the
/// dimension is part of the key so each altar settles only its own.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct AltarKey {
    pub dimension: String,
    pub pos: [i32; 3],
}

impl AltarKey {
    #[must_use]
    pub fn new(dimension: &str, pos: [i32; 3]) -> Self {
        Self {
            dimension: dimension.to_owned(),
            pos,
        }
    }
}

/// Work waiting for the next tick, at most one entry per altar.
/// A second click before the tick replaces the first: [`Pending::push`] hands
/// the replaced entry back, so the caller can return whatever the replaced
/// request had already reserved (an item taken from the player's hand, say)
/// instead of dropping it.
#[derive(Debug)]
pub struct Pending<R> {
    entries: Vec<(AltarKey, R)>,
}

/// The other-hand retry guard: when an item last went into each altar.
///
/// The guard is process-wide, so it must not grow with play: an insert replaces that altar's
/// record and prunes the expired ones, leaving at most one live record per altar — the reviewer's
/// "keep only the latest record per altar". Before this rule only the read path pruned, so
/// insert-only play grew the vector without bound.
#[derive(Debug, Default)]
pub struct Inserts {
    entries: Vec<(AltarKey, std::time::Instant)>,
}

impl Inserts {
    /// Records an insert for `key` at `now`, dropping expired records first.
    pub fn note(&mut self, key: AltarKey, now: std::time::Instant, guard: std::time::Duration) {
        self.entries
            .retain(|(_, when)| now.saturating_duration_since(*when) < guard);
        if let Some(index) = self.entries.iter().position(|(other, _)| *other == key) {
            self.entries.swap_remove(index);
        }
        self.entries.push((key, now));
    }

    /// Whether `key` was inserted within `guard` of `now`.
    pub fn recent(
        &mut self,
        key: &AltarKey,
        now: std::time::Instant,
        guard: std::time::Duration,
    ) -> bool {
        self.entries
            .retain(|(_, when)| now.saturating_duration_since(*when) < guard);
        self.entries.iter().any(|(other, _)| other == key)
    }

    #[must_use]
    pub fn len(&self) -> usize {
        self.entries.len()
    }

    #[must_use]
    pub fn is_empty(&self) -> bool {
        self.entries.is_empty()
    }
}

impl<R> Default for Pending<R> {
    /// Empty, whatever the payload is: the queue is per request type, and a
    /// payload need not have a default value of its own.
    fn default() -> Self {
        Self {
            entries: Vec::new(),
        }
    }
}

impl<R> Pending<R> {
    /// Queues `request` for `key`, returning the entry it replaced.
    pub fn push(&mut self, key: AltarKey, request: R) -> Option<R> {
        if let Some(index) = self.entries.iter().position(|(other, _)| *other == key) {
            let (_, replaced) = self.entries.swap_remove(index);
            self.entries.push((key, request));
            return Some(replaced);
        }
        self.entries.push((key, request));
        None
    }

    /// Takes the entry queued for `key`, if any.
    pub fn take(&mut self, key: &AltarKey) -> Option<R> {
        let index = self.entries.iter().position(|(other, _)| other == key)?;
        Some(self.entries.swap_remove(index).1)
    }

    #[must_use]
    pub fn len(&self) -> usize {
        self.entries.len()
    }

    #[must_use]
    pub fn is_empty(&self) -> bool {
        self.entries.is_empty()
    }
}

// ---------------------------------------------------------------------------
// The Blood Lantern's spawn warding
// ---------------------------------------------------------------------------

/// The Blood Lantern's spawn-warding radius, in blocks: Manhattan distance 16
/// (`BloodLanternSpawnHandler.RADIUS`).
pub const LANTERN_WARD_RADIUS: i32 = 16;

/// The Manhattan distance between two block positions (`|dx| + |dy| + |dz|`,
/// how `BloodLanternSpawnHandler.hasBlockingLantern` measures).
#[must_use]
pub fn manhattan(a: [i32; 3], b: [i32; 3]) -> i32 {
    (a[0] - b[0]).abs() + (a[1] - b[1]).abs() + (a[2] - b[2]).abs()
}

/// Whether a spawn is warded by a Blood Lantern
/// (`BloodLanternSpawnHandler.onFinalizeSpawn`): a chunk-generation spawn and a
/// monster are never warded, anything else only within [`LANTERN_WARD_RADIUS`]
/// Manhattan blocks of a lantern.
#[must_use]
pub fn spawn_warded(
    monster: bool,
    chunk_generation: bool,
    spawn: [i32; 3],
    lanterns: impl IntoIterator<Item = [i32; 3]>,
) -> bool {
    if monster || chunk_generation {
        return false;
    }
    lanterns
        .into_iter()
        .any(|lantern| manhattan(lantern, spawn) <= LANTERN_WARD_RADIUS)
}

/// The two lantern blocks `BloodLanternSpawnHandler.isLantern` names.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum LanternKind {
    /// `neovitae:blood_lantern`: blocks unconditionally.
    Blood,
    /// `neovitae:demon_lantern`: blocks only while unpowered in a loaded area.
    Demon,
}

/// The lantern a block id is, if any (`BloodLanternSpawnHandler.isLantern`).
#[must_use]
pub fn lantern_kind(block: &str) -> Option<LanternKind> {
    match block {
        BLOOD_LANTERN => Some(LanternKind::Blood),
        DEMON_LANTERN => Some(LanternKind::Demon),
        _ => None,
    }
}

/// Whether a lantern blocks a spawn (`LanternIndex.hasBlockingLantern`'s
/// per-lantern branch): a Blood Lantern always; a Demon Lantern only when its
/// weak-power area is loaded and no neighbour powers it
/// (`!level.hasNeighborSignal`).
#[must_use]
pub fn lantern_blocks(kind: LanternKind, signal_area_loaded: bool, powered: bool) -> bool {
    match kind {
        LanternKind::Blood => true,
        LanternKind::Demon => signal_area_loaded && !powered,
    }
}

/// The Blood Lantern index (`BloodLanternSpawnHandler.LanternIndex`): the
/// lantern positions of every scanned chunk, and which chunks are scanned. A
/// chunk load or unload forgets its chunk; a placed lantern joins at once.
#[derive(Debug, Default)]
pub struct LanternIndex {
    indexed: BTreeSet<[i32; 2]>,
    positions: BTreeMap<[i32; 2], Vec<[i32; 3]>>,
}

impl LanternIndex {
    #[must_use]
    pub fn new() -> Self {
        Self::default()
    }

    /// The chunk a block position is in (`ChunkPos` of the position).
    #[must_use]
    pub fn chunk_of(pos: [i32; 3]) -> [i32; 2] {
        [pos[0] >> 4, pos[2] >> 4]
    }

    /// Whether `chunk` has been scanned already.
    #[must_use]
    pub fn indexed(&self, chunk: [i32; 2]) -> bool {
        self.indexed.contains(&chunk)
    }

    /// Records a scanned chunk (an empty list is a chunk with no lantern).
    pub fn put_chunk(&mut self, chunk: [i32; 2], lanterns: Vec<[i32; 3]>) {
        self.indexed.insert(chunk);
        if lanterns.is_empty() {
            self.positions.remove(&chunk);
        } else {
            self.positions.insert(chunk, lanterns);
        }
    }

    /// Forgets a chunk, so its next spawn check scans it again (a chunk load
    /// or unload).
    pub fn invalidate(&mut self, chunk: [i32; 2]) {
        self.indexed.remove(&chunk);
        self.positions.remove(&chunk);
    }

    /// Adds a lantern placed in the world, even in a chunk not scanned yet.
    pub fn add(&mut self, pos: [i32; 3]) {
        let entries = self.positions.entry(Self::chunk_of(pos)).or_default();
        if !entries.contains(&pos) {
            entries.push(pos);
        }
    }

    /// The lantern positions in the 3x3 chunks around `center` within `radius`
    /// Manhattan blocks (`hasBlockingLantern`'s candidate list).
    #[must_use]
    pub fn near(&self, center: [i32; 3], radius: i32) -> Vec<[i32; 3]> {
        let [cx, cz] = Self::chunk_of(center);
        let mut found = Vec::new();
        for x in cx - 1..=cx + 1 {
            for z in cz - 1..=cz + 1 {
                let Some(entries) = self.positions.get(&[x, z]) else {
                    continue;
                };
                found.extend(
                    entries
                        .iter()
                        .copied()
                        .filter(|&pos| manhattan(pos, center) <= radius),
                );
            }
        }
        found
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn world<'a>(blocks: &'a [([i32; 3], &'a str)]) -> impl FnMut([i32; 3]) -> Option<String> + 'a {
        move |pos| {
            Some(
                blocks
                    .iter()
                    .find(|(at, _)| *at == pos)
                    .map_or("minecraft:air", |(_, block)| *block)
                    .to_owned(),
            )
        }
    }

    fn apprentice_ring(blocks: &mut Vec<([i32; 3], &'static str)>, rune: &'static str) {
        for offset in [[1, -1, 0], [0, -1, 1], [-1, -1, 0], [0, -1, -1]] {
            blocks.push((offset, rune));
        }
        for offset in [[1, -1, 1], [1, -1, -1], [-1, -1, 1], [-1, -1, -1]] {
            blocks.push((offset, RUNE_BLANK));
        }
    }

    /// Every required position of the mage layout (the pillar positions are
    /// optional and left to the caller).
    fn mage_ring(blocks: &mut Vec<([i32; 3], &'static str)>) {
        for component in MAGE.iter() {
            match component.valid {
                Valid::Altar
                | Valid::Pillar
                | Valid::CapstoneT4
                | Valid::CapstoneT5
                | Valid::CapstoneT6 => {}
                Valid::Rune => blocks.push((component.offset, RUNE_BLANK)),
                Valid::Capstone => blocks.push((component.offset, CAPSTONE)),
            }
        }
    }

    #[test]
    fn the_altar_alone_is_tier_0() {
        let blocks = [([0, 0, 0], ALTAR)];
        assert_eq!(tier(world(&blocks)), 0);
    }

    #[test]
    fn no_altar_is_no_tier() {
        let blocks = [([0, 0, 0], "minecraft:stone")];
        assert_eq!(tier(world(&blocks)), -1);
    }

    #[test]
    fn only_the_four_orthogonal_runes_of_the_apprentice_ring_count() {
        let upgrades: Vec<&str> = APPRENTICE
            .iter()
            .filter(|component| component.upgrade)
            .map(|_| RUNE_CAPACITY)
            .collect();
        assert_eq!(
            upgrades.len(),
            4,
            "apprentice.json marks four upgrade positions"
        );
        assert_eq!(
            capacity_mb(capacity_mod(&upgrades)),
            18_000,
            "four capacity runes: 10,000 * (1 + 4 * 0.2)"
        );
    }

    #[test]
    fn eight_runes_make_the_apprentice_tier() {
        let mut blocks = vec![([0, 0, 0], ALTAR)];
        apprentice_ring(&mut blocks, RUNE_CAPACITY);
        assert_eq!(tier(world(&blocks)), 1);
    }

    #[test]
    fn seven_runes_are_still_the_weak_altar() {
        let mut blocks = vec![([0, 0, 0], ALTAR)];
        apprentice_ring(&mut blocks, RUNE_CAPACITY);
        blocks.retain(|(at, _)| *at != [1, -1, 1]);
        assert_eq!(tier(world(&blocks)), 0);
    }

    #[test]
    fn a_non_rune_in_a_rune_slot_breaks_the_apprentice_tier() {
        let mut blocks = vec![([0, 0, 0], ALTAR)];
        apprentice_ring(&mut blocks, RUNE_CAPACITY);
        blocks.retain(|(at, _)| *at != [0, -1, -1]);
        blocks.push(([0, -1, -1], "minecraft:stone"));
        assert_eq!(tier(world(&blocks)), 0);
    }

    #[test]
    fn the_mage_layout_is_the_jars_altar_tier() {
        assert_eq!(
            MAGE.len(),
            37,
            "mage.json: altar + 24 runes + 8 optional pillars + 4 capstones"
        );
        assert_eq!(MAGE.iter().filter(|c| c.valid == Valid::Altar).count(), 1);
        assert_eq!(MAGE.iter().filter(|c| c.upgrade).count(), 24);
        assert_eq!(
            MAGE.iter().filter(|c| c.valid == Valid::Capstone).count(),
            4
        );
        assert_eq!(MAGE.iter().filter(|c| c.optional).count(), 8);
    }

    #[test]
    fn the_mage_ring_is_tier_two() {
        let mut blocks = vec![([0, 0, 0], ALTAR)];
        mage_ring(&mut blocks);
        assert_eq!(tier(world(&blocks)), 2);
    }

    #[test]
    fn a_missing_capstone_drops_the_mage_to_apprentice() {
        let mut blocks = vec![([0, 0, 0], ALTAR)];
        mage_ring(&mut blocks);
        blocks.retain(|(at, _)| *at != [4, 1, 0]);
        assert_eq!(
            tier(world(&blocks)),
            1,
            "three of four capstones is no mage"
        );
    }

    #[test]
    fn a_missing_outer_rune_drops_the_mage_to_apprentice() {
        let mut blocks = vec![([0, 0, 0], ALTAR)];
        mage_ring(&mut blocks);
        blocks.retain(|(at, _)| *at != [0, -2, 3]);
        assert_eq!(tier(world(&blocks)), 1);
    }

    #[test]
    fn the_optional_pillar_positions_take_any_block() {
        let mut blocks = vec![([0, 0, 0], ALTAR)];
        mage_ring(&mut blocks);
        for offset in [[4, 0, 0], [-4, -1, 0], [0, 0, 4], [0, -1, -4]] {
            blocks.push((offset, "minecraft:stone_bricks"));
        }
        assert_eq!(tier(world(&blocks)), 2, "an optional position never breaks");
        blocks.push(([4, -1, 0], "minecraft:oak_planks"));
        assert_eq!(tier(world(&blocks)), 2);
    }

    /// Every required position of the master layout (the pillar positions are
    /// optional and left to the caller).
    fn master_ring(blocks: &mut Vec<([i32; 3], &'static str)>) {
        for component in MASTER.iter() {
            match component.valid {
                Valid::Altar | Valid::Pillar | Valid::CapstoneT5 | Valid::CapstoneT6 => {}
                Valid::Rune => blocks.push((component.offset, RUNE_BLANK)),
                Valid::Capstone => blocks.push((component.offset, CAPSTONE)),
                Valid::CapstoneT4 => blocks.push((component.offset, CAPSTONE_T4)),
            }
        }
    }

    /// Every required position of the archmage layout (the pillar positions are
    /// optional and left to the caller).
    fn archmage_ring(blocks: &mut Vec<([i32; 3], &'static str)>) {
        for component in ARCHMAGE.iter() {
            match component.valid {
                Valid::Altar | Valid::Pillar | Valid::CapstoneT6 => {}
                Valid::Rune => blocks.push((component.offset, RUNE_BLANK)),
                Valid::Capstone => blocks.push((component.offset, CAPSTONE)),
                Valid::CapstoneT4 => blocks.push((component.offset, CAPSTONE_T4)),
                Valid::CapstoneT5 => blocks.push((component.offset, CAPSTONE_T5)),
            }
        }
    }

    /// Every required position of the transcendent layout (the pillar
    /// positions are optional and left to the caller).
    fn transcendent_ring(blocks: &mut Vec<([i32; 3], &'static str)>) {
        for component in TRANSCENDENT.iter() {
            match component.valid {
                Valid::Altar | Valid::Pillar => {}
                Valid::Rune => blocks.push((component.offset, RUNE_BLANK)),
                Valid::Capstone => blocks.push((component.offset, CAPSTONE)),
                Valid::CapstoneT4 => blocks.push((component.offset, CAPSTONE_T4)),
                Valid::CapstoneT5 => blocks.push((component.offset, CAPSTONE_T5)),
                Valid::CapstoneT6 => blocks.push((component.offset, CAPSTONE_T6[0])),
            }
        }
    }

    #[test]
    fn the_master_layout_is_the_jars_altar_tier() {
        assert_eq!(
            MASTER.len(),
            69,
            "master.json: altar + 52 runes + 8 optional pillars + 4 t3 capstones + 4 t4 capstones"
        );
        assert_eq!(MASTER.iter().filter(|c| c.valid == Valid::Altar).count(), 1);
        assert_eq!(MASTER.iter().filter(|c| c.upgrade).count(), 52);
        assert_eq!(
            MASTER.iter().filter(|c| c.valid == Valid::Capstone).count(),
            4
        );
        assert_eq!(
            MASTER
                .iter()
                .filter(|c| c.valid == Valid::CapstoneT4)
                .count(),
            4
        );
        assert_eq!(MASTER.iter().filter(|c| c.optional).count(), 8);
        let mut offsets: Vec<[i32; 3]> = MASTER.iter().map(|c| c.offset).collect();
        offsets.sort();
        offsets.dedup();
        assert_eq!(offsets.len(), MASTER.len(), "no duplicate positions");
    }

    #[test]
    fn the_master_layout_contains_the_mage_layout() {
        for component in MAGE.iter() {
            assert!(
                MASTER.contains(component),
                "master.json keeps every mage position: {component:?}"
            );
        }
    }

    #[test]
    fn the_master_ring_is_tier_three() {
        let mut blocks = vec![([0, 0, 0], ALTAR)];
        master_ring(&mut blocks);
        assert_eq!(tier(world(&blocks)), 3);
    }

    #[test]
    fn a_missing_t4_capstone_drops_the_master_to_mage() {
        let mut blocks = vec![([0, 0, 0], ALTAR)];
        master_ring(&mut blocks);
        blocks.retain(|(at, _)| *at != [6, 2, 6]);
        assert_eq!(
            tier(world(&blocks)),
            2,
            "three of four t4 capstones is no master"
        );
    }

    #[test]
    fn a_missing_t3_capstone_drops_the_master_to_apprentice() {
        let mut blocks = vec![([0, 0, 0], ALTAR)];
        master_ring(&mut blocks);
        blocks.retain(|(at, _)| *at != [6, 2, 6] && *at != [4, 1, 0]);
        assert_eq!(
            tier(world(&blocks)),
            1,
            "without the t4 and one t3 capstone only the apprentice ring matches"
        );
    }

    #[test]
    fn the_master_tier_counts_all_fifty_two_upgrade_runes() {
        let upgrades: Vec<&str> = MASTER
            .iter()
            .filter(|component| component.upgrade)
            .map(|_| RUNE_CAPACITY)
            .collect();
        assert_eq!(
            upgrades.len(),
            52,
            "master.json marks fifty-two upgrade positions"
        );
        assert_eq!(
            capacity_mb(capacity_mod(&upgrades)),
            113_999,
            "fifty-two capacity runes: 10,000 * (1 + 52 * 0.2), whose f32 sum is 11.399995 and truncates to 113,999 - the same cast upstream does"
        );
    }

    #[test]
    fn the_archmage_layout_is_the_jars_altar_tier() {
        assert_eq!(
            ARCHMAGE.len(),
            121,
            "archmage.json: altar + 100 runes + 8 optional pillars + 4 t3 + 4 t4 + 4 t5 capstones"
        );
        assert_eq!(
            ARCHMAGE.iter().filter(|c| c.valid == Valid::Altar).count(),
            1
        );
        assert_eq!(ARCHMAGE.iter().filter(|c| c.upgrade).count(), 100);
        assert_eq!(
            ARCHMAGE
                .iter()
                .filter(|c| c.valid == Valid::Capstone)
                .count(),
            4
        );
        assert_eq!(
            ARCHMAGE
                .iter()
                .filter(|c| c.valid == Valid::CapstoneT4)
                .count(),
            4
        );
        assert_eq!(
            ARCHMAGE
                .iter()
                .filter(|c| c.valid == Valid::CapstoneT5)
                .count(),
            4
        );
        assert_eq!(ARCHMAGE.iter().filter(|c| c.optional).count(), 8);
        let mut offsets: Vec<[i32; 3]> = ARCHMAGE.iter().map(|c| c.offset).collect();
        offsets.sort();
        offsets.dedup();
        assert_eq!(offsets.len(), ARCHMAGE.len(), "no duplicate positions");
    }

    #[test]
    fn the_archmage_layout_contains_the_master_layout() {
        for component in MASTER.iter() {
            assert!(
                ARCHMAGE.contains(component),
                "archmage.json keeps every master position: {component:?}"
            );
        }
    }

    #[test]
    fn the_archmage_ring_is_tier_four() {
        let mut blocks = vec![([0, 0, 0], ALTAR)];
        archmage_ring(&mut blocks);
        assert_eq!(tier(world(&blocks)), 4);
    }

    #[test]
    fn a_missing_t5_capstone_drops_the_archmage_to_master() {
        let mut blocks = vec![([0, 0, 0], ALTAR)];
        archmage_ring(&mut blocks);
        blocks.retain(|(at, _)| *at != [9, -4, 0]);
        assert_eq!(
            tier(world(&blocks)),
            3,
            "three of four t5 capstones is no archmage"
        );
    }

    #[test]
    fn a_missing_t4_capstone_drops_the_archmage_to_mage() {
        let mut blocks = vec![([0, 0, 0], ALTAR)];
        archmage_ring(&mut blocks);
        blocks.retain(|(at, _)| *at != [9, -4, 0] && *at != [6, 2, 6]);
        assert_eq!(
            tier(world(&blocks)),
            2,
            "without one t5 and one t4 capstone only the mage ring matches"
        );
    }

    #[test]
    fn the_archmage_tier_counts_all_hundred_upgrade_runes() {
        let upgrades: Vec<&str> = ARCHMAGE
            .iter()
            .filter(|component| component.upgrade)
            .map(|_| RUNE_CAPACITY)
            .collect();
        assert_eq!(
            upgrades.len(),
            100,
            "archmage.json marks a hundred upgrade positions"
        );
        assert_eq!(
            capacity_mb(capacity_mod(&upgrades)),
            210_000,
            "a hundred capacity runes: 10,000 * (1 + 100 * 0.2), whose f32 sum is 20.000004 and truncates to 210,000 - the same cast upstream does"
        );
    }

    #[test]
    fn the_transcendent_layout_is_the_jars_altar_tier() {
        assert_eq!(
            TRANSCENDENT.len(),
            225,
            "transcendent.json: altar + 172 runes + 36 optional pillars + 4 t3 + 4 t4 + 4 t5 + 4 t6 capstones"
        );
        assert_eq!(
            TRANSCENDENT
                .iter()
                .filter(|c| c.valid == Valid::Altar)
                .count(),
            1
        );
        assert_eq!(TRANSCENDENT.iter().filter(|c| c.upgrade).count(), 172);
        assert_eq!(
            TRANSCENDENT
                .iter()
                .filter(|c| c.valid == Valid::Capstone)
                .count(),
            4
        );
        assert_eq!(
            TRANSCENDENT
                .iter()
                .filter(|c| c.valid == Valid::CapstoneT4)
                .count(),
            4
        );
        assert_eq!(
            TRANSCENDENT
                .iter()
                .filter(|c| c.valid == Valid::CapstoneT5)
                .count(),
            4
        );
        assert_eq!(
            TRANSCENDENT
                .iter()
                .filter(|c| c.valid == Valid::CapstoneT6)
                .count(),
            4
        );
        assert_eq!(TRANSCENDENT.iter().filter(|c| c.optional).count(), 36);
        let mut offsets: Vec<[i32; 3]> = TRANSCENDENT.iter().map(|c| c.offset).collect();
        offsets.sort();
        offsets.dedup();
        assert_eq!(offsets.len(), TRANSCENDENT.len(), "no duplicate positions");
    }

    #[test]
    fn the_transcendent_layout_contains_the_archmage_layout() {
        for component in ARCHMAGE.iter() {
            assert!(
                TRANSCENDENT.contains(component),
                "transcendent.json keeps every archmage position: {component:?}"
            );
        }
    }

    #[test]
    fn either_crystal_block_is_a_t6_capstone() {
        let mut blocks = vec![([0, 0, 0], ALTAR)];
        transcendent_ring(&mut blocks);
        // The tag has two members: the other one passes the same position.
        blocks.retain(|(at, _)| *at != [12, 3, 0]);
        blocks.push(([12, 3, 0], CAPSTONE_T6[1]));
        assert_eq!(tier(world(&blocks)), 5);
        // A block outside the tag does not.
        blocks.retain(|(at, _)| *at != [12, 3, 0]);
        blocks.push(([12, 3, 0], CAPSTONE_T5));
        assert_eq!(
            tier(world(&blocks)),
            4,
            "hellforged_block is no t6 capstone"
        );
    }

    #[test]
    fn the_transcendent_ring_is_tier_five() {
        let mut blocks = vec![([0, 0, 0], ALTAR)];
        transcendent_ring(&mut blocks);
        assert_eq!(tier(world(&blocks)), 5);
    }

    #[test]
    fn a_missing_t6_capstone_drops_the_transcendent_to_archmage() {
        let mut blocks = vec![([0, 0, 0], ALTAR)];
        transcendent_ring(&mut blocks);
        blocks.retain(|(at, _)| *at != [12, 3, 0]);
        assert_eq!(
            tier(world(&blocks)),
            4,
            "three of four t6 capstones is no transcendent"
        );
    }

    #[test]
    fn a_missing_t5_capstone_drops_the_transcendent_to_master() {
        let mut blocks = vec![([0, 0, 0], ALTAR)];
        transcendent_ring(&mut blocks);
        blocks.retain(|(at, _)| *at != [12, 3, 0] && *at != [9, -4, 0]);
        assert_eq!(
            tier(world(&blocks)),
            3,
            "without one t6 and one t5 capstone only the master ring matches"
        );
    }

    #[test]
    fn the_transcendent_tier_counts_all_hundred_and_seventy_two_upgrade_runes() {
        let upgrades: Vec<&str> = TRANSCENDENT
            .iter()
            .filter(|component| component.upgrade)
            .map(|_| RUNE_CAPACITY)
            .collect();
        assert_eq!(
            upgrades.len(),
            172,
            "transcendent.json marks a hundred and seventy-two upgrade positions"
        );
        assert_eq!(
            capacity_mb(capacity_mod(&upgrades)),
            354_000,
            "172 capacity runes: 10,000 * (1 + 172 * 0.2), whose f32 sum is 34.400059 and truncates to 354,000 - the same cast upstream does"
        );
    }

    #[test]
    fn the_mage_tier_counts_all_twenty_four_upgrade_runes() {
        let upgrades: Vec<&str> = MAGE
            .iter()
            .filter(|component| component.upgrade)
            .map(|_| RUNE_CAPACITY)
            .collect();
        assert_eq!(
            upgrades.len(),
            24,
            "mage.json marks twenty-four upgrade positions"
        );
        assert_eq!(
            capacity_mb(capacity_mod(&upgrades)),
            57_999,
            "twenty-four capacity runes: 10,000 * (1 + 24 * 0.2), whose f32 sum is 5.7999997 and truncates to 57,999 - the same cast upstream does"
        );
    }

    #[test]
    fn a_capacity_rune_adds_a_fifth_of_the_tank() {
        assert_eq!(capacity_mb(capacity_mod(&[])), 10_000);
        assert_eq!(capacity_mb(capacity_mod(&[RUNE_CAPACITY])), 12_000);
        assert_eq!(
            capacity_mb(capacity_mod(&[RUNE_CAPACITY; 8])),
            26_000,
            "eight capacity runes: 10,000 * (1 + 8 * 0.2)"
        );
    }

    #[test]
    fn the_augmented_rune_multiplies_and_compounds() {
        let one = capacity_mod(&[RUNE_CAPACITY_AUGMENTED]);
        assert!((one - 1.075).abs() < 1e-6);
        let three = capacity_mod(&[RUNE_CAPACITY_AUGMENTED; 3]);
        assert!((three - 1.075_f32.powi(3)).abs() < 1e-6);
        let mixed = capacity_mod(&[RUNE_CAPACITY, RUNE_CAPACITY_AUGMENTED]);
        assert!((mixed - 1.2 * 1.075).abs() < 1e-5);
        assert_eq!(capacity_mb(mixed), 12_900);
    }

    #[test]
    fn the_reinforced_capacity_runes_compound() {
        assert_eq!(
            capacity_mb(capacity_mod(&[RUNE_CAPACITY_REINFORCED; 4])),
            26_000,
            "four reinforced capacity runes: 10,000 * (1 + 4 * 0.4)"
        );
        assert_eq!(
            capacity_mb(capacity_mod(&[RUNE_CAPACITY_AUGMENTED_REINFORCED; 4])),
            17_834,
            "four reinforced augmented runes: 10,000 * 1.155625^4"
        );
    }

    #[test]
    fn the_reinforced_twins_compound_their_base_runes() {
        assert!((consumption_mod(&[RUNE_SPEED_AUGMENTED; 4]) - 1.6).abs() < 1e-6);
        assert!((self_sacrifice_mod(&[RUNE_SACRIFICE_SELF_AUGMENTED; 4]) - 0.8).abs() < 1e-6);
        assert!(
            (efficiency_mod(&[RUNE_EFFICIENCY_AUGMENTED; 4]) - 0.7225_f32.powi(4)).abs() < 1e-6
        );
        assert_eq!(acceleration_mod(&[RUNE_ACCELERATION_AUGMENTED; 4]), 8);
        assert!(
            (dislocation_mod(&[RUNE_DISLOCATION_AUGMENTED; 4]) - 1.44_f32.powi(4)).abs() < 1e-6
        );
        assert_eq!(charge_amount(&[RUNE_CHARGING_AUGMENTED; 4]), 80);
        let charging = charge_capacity_mod(
            capacity_mod(&[RUNE_CAPACITY_REINFORCED; 4]),
            charge_rune_count(&[RUNE_CHARGING_AUGMENTED; 4]),
        );
        assert_eq!(charge_capacity_mb(charging), 5_200);
    }

    #[test]
    fn a_speed_rune_adds_a_fifth_of_the_craft_speed() {
        assert_eq!(consumption_mod(&[]), 0.0);
        assert!((consumption_mod(&[RUNE_SPEED]) - 0.2).abs() < 1e-6);
        assert!((consumption_mod(&[RUNE_SPEED; 4]) - 0.8).abs() < 1e-6);
        assert!((consumption_mod(&[RUNE_SPEED_AUGMENTED]) - 0.4).abs() < 1e-6);
        assert!((consumption_mod(&[RUNE_SPEED, RUNE_SPEED_AUGMENTED]) - 0.6).abs() < 1e-6);
    }

    #[test]
    fn the_speed_runes_quicken_the_craft() {
        let recipe = recipe_for("minecraft:diamond", 0, |_, _| true).unwrap();
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        altar.add_lp(4_000);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 1_000),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 200, "2,000 LP at the base 10 a tick");

        // Four speed runes: 10 * (1 + 0.8) = 18 a tick, so 111 x 18 = 1,998
        // and the 112th tick draws the last 2.
        altar.set_structure(
            0,
            RuneStats {
                capacity: 1.0,
                consumption: consumption_mod(&[RUNE_SPEED; 4]),
                ..RuneStats::NONE
            },
        );
        altar.lp = 4_000;
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 1_000),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 112, "2,000 LP at 18 a tick");
        assert_eq!(altar.lp, 2_000);

        // Four reinforced speed runes: 10 * (1 + 1.6) = 26 a tick, so
        // 76 x 26 = 1,976 and the 77th tick draws the last 24.
        altar.set_structure(
            0,
            RuneStats {
                capacity: 1.0,
                consumption: consumption_mod(&[RUNE_SPEED_AUGMENTED; 4]),
                ..RuneStats::NONE
            },
        );
        altar.lp = 4_000;
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 1_000),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 77, "2,000 LP at 26 a tick");
        assert_eq!(altar.lp, 2_000);
    }

    #[test]
    fn a_self_sacrifice_rune_adds_a_tenth_of_the_credit() {
        assert_eq!(self_sacrifice_mod(&[]), 0.0);
        assert!((self_sacrifice_mod(&[RUNE_SACRIFICE_SELF]) - 0.1).abs() < 1e-6);
        assert!((self_sacrifice_mod(&[RUNE_SACRIFICE_SELF; 4]) - 0.4).abs() < 1e-6);
        assert!((self_sacrifice_mod(&[RUNE_SACRIFICE_SELF_AUGMENTED]) - 0.2).abs() < 1e-6);
        assert!(
            (self_sacrifice_mod(&[RUNE_SACRIFICE_SELF, RUNE_SACRIFICE_SELF_AUGMENTED]) - 0.3).abs()
                < 1e-6
        );
    }

    #[test]
    fn the_self_sacrifice_runes_raise_the_orb_credit() {
        let orb = ORB_SACRIFICE_HEALTH;
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        assert_eq!(altar.add_self_sacrifice(orb), 200, "the bare altar");
        for (runes, want) in [(1, 220), (2, 240), (3, 260), (4, 280)] {
            altar.lp = 0;
            let ring = vec![RUNE_SACRIFICE_SELF; runes];
            altar.set_structure(
                0,
                RuneStats {
                    self_sacrifice: self_sacrifice_mod(&ring),
                    ..RuneStats::NONE
                },
            );
            assert_eq!(
                altar.add_self_sacrifice(orb),
                want,
                "{runes} self-sacrifice runes"
            );
        }
        altar.lp = 0;
        altar.set_structure(
            0,
            RuneStats {
                self_sacrifice: self_sacrifice_mod(&[RUNE_SACRIFICE_SELF_AUGMENTED; 2]),
                ..RuneStats::NONE
            },
        );
        assert_eq!(
            altar.add_self_sacrifice(orb),
            280,
            "two reinforced runes are the same 0.4 as four plain ones"
        );
        altar.lp = 0;
        altar.set_structure(
            0,
            RuneStats {
                self_sacrifice: self_sacrifice_mod(&[RUNE_SACRIFICE_SELF_AUGMENTED; 4]),
                ..RuneStats::NONE
            },
        );
        assert_eq!(
            altar.add_self_sacrifice(orb),
            360,
            "four reinforced runes: (int)((1 + 0.8) * 200)"
        );
    }

    #[test]
    fn a_sacrifice_rune_adds_a_tenth_of_the_ev() {
        assert_eq!(sacrifice_mod(&[]), 0.0);
        assert!((sacrifice_mod(&[RUNE_SACRIFICE]) - 0.1).abs() < 1e-6);
        assert!((sacrifice_mod(&[RUNE_SACRIFICE; 4]) - 0.4).abs() < 1e-6);
        assert!((sacrifice_mod(&[RUNE_SACRIFICE_AUGMENTED]) - 0.2).abs() < 1e-6);
        assert!((sacrifice_mod(&[RUNE_SACRIFICE, RUNE_SACRIFICE_AUGMENTED]) - 0.3).abs() < 1e-6);
    }

    #[test]
    fn the_sacrifice_runes_raise_the_spike_credit() {
        // A chicken's spike hit is 9 EV ((int)(15 x 2.0 x 0.325)); the trap
        // credits it with addSacrificeEV(ev, true), so four sacrifice runes
        // make it (int)((1 + 0.4) x 9) = 12 a hit.
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        assert_eq!(altar.add_sacrifice(9), 9, "the bare altar");
        for (runes, want) in [(1, 9), (2, 10), (3, 11), (4, 12)] {
            altar.lp = 0;
            let ring = vec![RUNE_SACRIFICE; runes];
            altar.set_structure(
                0,
                RuneStats {
                    sacrifice: sacrifice_mod(&ring),
                    ..RuneStats::NONE
                },
            );
            assert_eq!(altar.add_sacrifice(9), want, "{runes} sacrifice runes");
        }
        altar.lp = 0;
        altar.set_structure(
            0,
            RuneStats {
                sacrifice: sacrifice_mod(&[RUNE_SACRIFICE_AUGMENTED; 2]),
                ..RuneStats::NONE
            },
        );
        assert_eq!(
            altar.add_sacrifice(9),
            12,
            "two reinforced runes are the same 0.4 as four plain ones"
        );
    }

    #[test]
    fn the_two_sacrifice_modifiers_stay_apart() {
        // The spike trap's credit reads sacrifice_mod; the orb's and the
        // leech's read self_sacrifice_mod (addSacrificeEV's isSacrifice flag).
        let mut altar = Altar::new();
        altar.set_structure(
            0,
            RuneStats {
                sacrifice: 0.4,
                ..RuneStats::NONE
            },
        );
        assert_eq!(
            altar.add_self_sacrifice(ORB_SACRIFICE_HEALTH),
            200,
            "sacrifice runes do not raise the orb's credit"
        );
        altar.lp = 0;
        altar.set_structure(
            0,
            RuneStats {
                self_sacrifice: 0.4,
                ..RuneStats::NONE
            },
        );
        assert_eq!(
            altar.add_sacrifice(9),
            9,
            "self-sacrifice runes do not raise the trap's credit"
        );
    }

    #[test]
    fn an_orb_rune_adds_a_fifth_of_the_orb_capacity() {
        assert_eq!(orb_capacity_mod(&[]), 0.0);
        assert!((orb_capacity_mod(&[RUNE_ORB]) - ORB_CAPACITY_PER_RUNE).abs() < 1e-6);
        assert!((orb_capacity_mod(&[RUNE_ORB; 4]) - 0.8).abs() < 1e-6);
        assert!((orb_capacity_mod(&[RUNE_ORB, RUNE_ORB_AUGMENTED]) - 0.6).abs() < 1e-6);
        assert_eq!(orb_capacity_mod(&[RUNE_CAPACITY]), 0.0, "another family");
    }

    #[test]
    fn the_orb_capacity_rune_does_not_touch_the_altar_tank() {
        let bare = RuneStats::of(&[]);
        let runed = RuneStats::of(&[RUNE_ORB, RUNE_ORB_AUGMENTED]);
        assert_eq!(runed.capacity, bare.capacity);
        assert!((runed.orb_capacity - 0.6).abs() < 1e-6, "its own stat");
    }

    #[test]
    fn the_orb_stats_are_the_jars() {
        let weak = orb_stats(BLOOD_ORB_WEAK).expect("the Novicius orb is in the data map");
        assert_eq!(
            (
                weak.fluid_capacity,
                weak.anima_capacity,
                weak.fill_rate,
                weak.tier
            ),
            (4_000, 5_000, 2, 0)
        );
        let top = orb_stats(BLOOD_ORB_TRANSCENDENT).expect("the Divinus orb is in the data map");
        assert_eq!(top.fluid_capacity, 14_000);
        assert_eq!(orb_stats("neovitae:ara_vitae"), None);
    }

    #[test]
    fn a_sacrifice_fills_an_orb_only_to_its_capacity() {
        assert_eq!(orb_fill(0, 4_000, 200), 200);
        assert_eq!(orb_fill(3_900, 4_000, 200), 100);
        assert_eq!(orb_fill(4_000, 4_000, 200), 0);
        assert_eq!(orb_fill(0, 4_000, -200), 0);
        assert_eq!(orb_fill(0, 0, 200), 0);
    }

    #[test]
    fn the_orb_runes_raise_the_anima_capacity() {
        // The anima network is a gap here: the formula (AraVitaeTile:863,
        // `(int)(orb.animaCapacity() * (1 + orbCapacityMod))`) is pinned, the
        // network it sizes is not carried.
        let weak = orb_stats(BLOOD_ORB_WEAK).expect("the Novicius orb is in the data map");
        assert_eq!(anima_capacity(weak, 0.0), 5_000);
        assert_eq!(anima_capacity(weak, 0.6), 8_000);
    }

    #[test]
    fn the_orb_fill_rate_is_ten_times_the_fill_rate() {
        // AraVitaeTile.tickOrbFilling: transferRate = fillRate * 10 * (1 + consumption).
        let mut altar = Altar::new();
        assert_eq!(altar.orb_fill_rate(2), 20);
        altar.consumption_mod = 0.5;
        assert_eq!(altar.orb_fill_rate(2), 30);
    }

    #[test]
    fn the_orb_fills_the_altar_at_ten_times_its_fill_rate() {
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        assert_eq!(altar.fill_from_orb(4_000, 2), 20);
        assert_eq!(altar.lp, 20);
    }

    #[test]
    fn a_speed_rune_quickens_the_orb_fill() {
        let mut altar = Altar::new();
        altar.consumption_mod = 0.2;
        assert_eq!(altar.fill_from_orb(4_000, 2), 24);
    }

    #[test]
    fn the_orbs_content_caps_the_orb_fill() {
        let mut altar = Altar::new();
        assert_eq!(altar.fill_from_orb(7, 2), 7);
        assert_eq!(altar.lp, 7);
        assert_eq!(altar.fill_from_orb(0, 2), 0, "an empty orb fills nothing");
    }

    #[test]
    fn the_altars_room_caps_the_orb_fill() {
        let mut altar = Altar::new();
        altar.lp = altar.capacity() - 1_000;
        assert_eq!(altar.fill_from_orb(4_000, 160), 1_000);
        assert_eq!(altar.lp, altar.capacity());
    }

    #[test]
    fn under_a_thousand_room_the_orb_fill_is_the_network_branch() {
        // Upstream sends the orb's fluid into the Anima network when the altar
        // has less than 1,000 mB of room; this port carries no network, so the
        // branch moves nothing (the recorded gap).
        let mut altar = Altar::new();
        altar.lp = altar.capacity() - (ORB_FILL_MIN_ROOM - 1);
        assert_eq!(altar.fill_from_orb(4_000, 2), 0);
        assert_eq!(altar.lp, altar.capacity() - (ORB_FILL_MIN_ROOM - 1));
    }

    #[test]
    fn the_io_and_reserve_tanks_follow_the_capacity() {
        let modifier = capacity_mod(&[RUNE_CAPACITY; 8]);
        assert_eq!(capacity_mb(modifier), 26_000);
        assert_eq!(io_capacity_mb(modifier), 2_600);
        assert_eq!(reserve_capacity_mb(modifier), 520_000);
    }

    #[test]
    fn sacrificing_two_health_pays_two_hundred_lp() {
        assert_eq!(sacrifice_lp(ORB_SACRIFICE_HEALTH), 200);
        assert_eq!(sacrifice_lp(0), 0);
        assert_eq!(sacrifice_lp(-3), 0);
    }

    #[test]
    fn lp_overflows_into_the_reserve_and_stops_at_its_cap() {
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        assert_eq!(altar.add_lp(8_000), 8_000);
        assert_eq!(altar.lp, 8_000);
        assert_eq!(altar.add_lp(4_000), 4_000, "2,000 in the tank, 2,000 spare");
        assert_eq!(altar.lp, 10_000);
        assert_eq!(altar.reserve, 2_000);
        assert_eq!(
            altar.add_lp(1_000_000),
            198_000,
            "the reserve caps at 200,000"
        );
        assert_eq!(altar.reserve, 200_000);
        assert_eq!(altar.add_lp(0), 0);
    }

    #[test]
    fn the_reserve_refills_the_main_tank() {
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        altar.add_lp(12_000);
        assert_eq!((altar.lp, altar.reserve), (10_000, 2_000));
        altar.lp = 0;
        assert_eq!(altar.move_reserve(), 2_000);
        assert_eq!((altar.lp, altar.reserve), (2_000, 0));
        assert_eq!(altar.move_reserve(), 0, "an empty reserve moves nothing");
    }

    #[test]
    fn the_reserve_moves_at_most_the_room_it_has() {
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        altar.add_lp(12_000);
        altar.lp = 9_500;
        assert_eq!(altar.move_reserve(), 500);
        assert_eq!((altar.lp, altar.reserve), (10_000, 1_500));
    }

    #[test]
    fn the_weak_orb_costs_exactly_two_thousand_lp() {
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        altar.add_lp(2_000);
        let recipe = recipe_for("minecraft:diamond", altar.tier, |tag, item| {
            tag == "c:gems/diamond" && item == "minecraft:diamond"
        });
        assert_eq!(recipe.map(|r| r.id), Some("weak_blood_orb"));
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(recipe, 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 1_000),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 200, "2,000 LP at 10 a tick");
        assert_eq!(altar.lp, 0);
        assert_eq!(altar.progress, 0);
    }

    #[test]
    fn the_bucket_recipe_fills_a_bucket_for_a_thousand_lp() {
        // recipe/ara_vitae/bucket_life.json: an empty bucket in, a full
        // Essentia Vitae bucket out, 1,000 LP at 5 a tick, tier 0.
        let recipe =
            recipe_for("minecraft:bucket", 0, |_, _| false).expect("the bucket recipe is carried");
        assert_eq!(recipe.id, "bucket_life");
        assert_eq!(recipe.output, "neovitae:essentia_vitae_bucket");
        assert_eq!(recipe.lp, 1_000);
        assert_eq!(recipe.craft_speed, 5);
        assert_eq!(recipe.drain_speed, 0);
        assert_eq!(recipe.min_tier, 0);
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        altar.add_lp(1_000);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 1_000),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 200, "1,000 LP at 5 a tick");
        assert_eq!(altar.lp, 0);
        assert_eq!(altar.progress, 0);
        // The round trip's second half: the full bucket is not an altar input,
        // so using it on the altar is the fluid path, not another craft.
        assert!(recipe_for("neovitae:essentia_vitae_bucket", 5, |_, _| false).is_none());
    }

    #[test]
    fn the_transcendent_orb_recipe_needs_the_transcendent_tier() {
        // recipe/ara_vitae/transcendent_blood_orb.json: one crystal cluster in,
        // one transcendent orb out, 200,000 LP at 100 a tick, drain 200, tier 5.
        let recipe = recipe_for("neovitae:crystal_cluster", 5, |_, _| false)
            .expect("the transcendent orb recipe is carried");
        assert_eq!(recipe.id, "transcendent_blood_orb");
        assert_eq!(recipe.output, BLOOD_ORB_TRANSCENDENT);
        assert_eq!(recipe.lp, 200_000);
        assert_eq!(recipe.craft_speed, 100);
        assert_eq!(recipe.drain_speed, 200);
        assert_eq!(recipe.min_tier, 5);
        // The archmage altar (tier 4) cannot craft it: the e2e's in-run differential.
        assert!(
            recipe_for("neovitae:crystal_cluster", 4, |_, _| false).is_none(),
            "the minTier-5 recipe must not match at tier 4"
        );
        // The craft: 200,000 LP at 100 a tick is 2,000 ticks, on the ring that
        // holds it (172 capacity runes: the transcendent tier's 354,000 LP tank).
        let mut altar = Altar::new();
        altar.set_structure(
            5,
            RuneStats {
                capacity: capacity_mod(&[RUNE_CAPACITY; 172]),
                ..RuneStats::NONE
            },
        );
        assert_eq!(altar.capacity(), 354_000);
        altar.add_lp(200_000);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 5_000, "the craft ran away"),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 2_000, "200,000 LP at 100 a tick");
        assert_eq!(altar.lp, 0);
    }

    #[test]
    fn the_archmage_orb_recipe_needs_the_archmage_tier() {
        // recipe/ara_vitae/archmage_blood_orb.json: one hellforged block in,
        // one archmage orb out, 80,000 LP at 50 a tick, drain 100, tier 4.
        let recipe = recipe_for("neovitae:hellforged_block", 4, |_, _| false)
            .expect("the archmage orb recipe is carried");
        assert_eq!(recipe.id, "archmage_blood_orb");
        assert_eq!(recipe.output, BLOOD_ORB_ARCHMAGE);
        assert_eq!(recipe.lp, 80_000);
        assert_eq!(recipe.craft_speed, 50);
        assert_eq!(recipe.drain_speed, 100);
        assert_eq!(recipe.min_tier, 4);
        // The master altar (tier 3) cannot craft it: the e2e's in-run differential.
        assert!(
            recipe_for("neovitae:hellforged_block", 3, |_, _| false).is_none(),
            "the minTier-4 recipe must not match at tier 3"
        );
        // The craft: 80,000 LP at 50 a tick is 1,600 ticks, on the ring that
        // holds it (100 capacity runes: the archmage tier's 210,000 LP tank).
        let mut altar = Altar::new();
        altar.set_structure(
            4,
            RuneStats {
                capacity: capacity_mod(&[RUNE_CAPACITY; 100]),
                ..RuneStats::NONE
            },
        );
        assert_eq!(altar.capacity(), 210_000);
        altar.add_lp(80_000);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 3_000, "the craft ran away"),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 1_600, "80,000 LP at 50 a tick");
        assert_eq!(altar.lp, 0);
    }

    #[test]
    fn the_apprentice_orb_recipe_needs_the_apprentice_tier() {
        // recipe/ara_vitae/apprentice_blood_orb.json: one redstone block in
        // (the c:storage_blocks/redstone tag), one apprentice orb out,
        // 5,000 LP at 5 a tick, drain 5, tier 1.
        let redstone = |tag: &str, item: &str| {
            tag == "c:storage_blocks/redstone" && item == "minecraft:redstone_block"
        };
        let recipe = recipe_for("minecraft:redstone_block", 1, redstone)
            .expect("the apprentice orb recipe is carried");
        assert_eq!(recipe.id, "apprentice_blood_orb");
        assert_eq!(recipe.output, BLOOD_ORB_APPRENTICE);
        assert_eq!(recipe.lp, 5_000);
        assert_eq!(recipe.craft_speed, 5);
        assert_eq!(recipe.drain_speed, 5);
        assert_eq!(recipe.min_tier, 1);
        // The weak altar (tier 0) cannot craft it: the e2e's in-run differential.
        assert!(
            recipe_for("minecraft:redstone_block", 0, redstone).is_none(),
            "the minTier-1 recipe must not match at tier 0"
        );
        // The craft: 5,000 LP at 5 a tick is 1,000 ticks, on the apprentice ring
        // (four capacity runes: the 18,000 LP tank).
        let mut altar = Altar::new();
        altar.set_structure(
            1,
            RuneStats {
                capacity: capacity_mod(&[RUNE_CAPACITY; 4]),
                ..RuneStats::NONE
            },
        );
        assert_eq!(altar.capacity(), 18_000);
        altar.add_lp(5_000);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 2_000, "the craft ran away"),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 1_000, "5,000 LP at 5 a tick");
        assert_eq!(altar.lp, 0);
    }

    #[test]
    fn the_magician_orb_recipe_needs_the_mage_tier() {
        // recipe/ara_vitae/magician_blood_orb.json: one gold block in (the
        // c:storage_blocks/gold tag), one magician orb out, 25,000 LP at 20 a
        // tick, drain 20, tier 2.
        let gold = |tag: &str, item: &str| {
            tag == "c:storage_blocks/gold" && item == "minecraft:gold_block"
        };
        let recipe = recipe_for("minecraft:gold_block", 2, gold)
            .expect("the magician orb recipe is carried");
        assert_eq!(recipe.id, "magician_blood_orb");
        assert_eq!(recipe.output, "neovitae:blood_orb_magician");
        assert_eq!(recipe.lp, 25_000);
        assert_eq!(recipe.craft_speed, 20);
        assert_eq!(recipe.drain_speed, 20);
        assert_eq!(recipe.min_tier, 2);
        // The apprentice ring (tier 1) cannot craft it: the e2e's in-run
        // differential.
        assert!(
            recipe_for("minecraft:gold_block", 1, gold).is_none(),
            "the minTier-2 recipe must not match at tier 1"
        );
        // The craft: 25,000 LP at 20 a tick is 1,250 ticks, on the mage ring
        // (24 capacity runes: the 57,999 LP tank).
        let mut altar = Altar::new();
        altar.set_structure(
            2,
            RuneStats {
                capacity: capacity_mod(&[RUNE_CAPACITY; 24]),
                ..RuneStats::NONE
            },
        );
        assert_eq!(altar.capacity(), 57_999);
        altar.add_lp(25_000);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 2_000, "the craft ran away"),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 1_250, "25,000 LP at 20 a tick");
        assert_eq!(altar.lp, 0);
    }

    #[test]
    fn the_master_orb_recipe_needs_the_master_tier() {
        // recipe/ara_vitae/master_blood_orb.json: one weak blood shard in,
        // one master orb out, 40,000 LP at 30 a tick, drain 50, tier 3.
        let recipe = recipe_for("neovitae:weak_blood_shard", 3, |_, _| false)
            .expect("the master orb recipe is carried");
        assert_eq!(recipe.id, "master_blood_orb");
        assert_eq!(recipe.output, "neovitae:blood_orb_master");
        assert_eq!(recipe.lp, 40_000);
        assert_eq!(recipe.craft_speed, 30);
        assert_eq!(recipe.drain_speed, 50);
        assert_eq!(recipe.min_tier, 3);
        // The mage ring (tier 2) cannot craft it: the e2e's in-run
        // differential.
        assert!(
            recipe_for("neovitae:weak_blood_shard", 2, |_, _| false).is_none(),
            "the minTier-3 recipe must not match at tier 2"
        );
        // The craft: 40,000 LP at 30 a tick is 1,334 ticks, on the master ring
        // (52 capacity runes: the 113,999 LP tank).
        let mut altar = Altar::new();
        altar.set_structure(
            3,
            RuneStats {
                capacity: capacity_mod(&[RUNE_CAPACITY; 52]),
                ..RuneStats::NONE
            },
        );
        assert_eq!(altar.capacity(), 113_999);
        altar.add_lp(40_000);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 2_000, "the craft ran away"),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 1_334, "40,000 LP at 30 a tick");
        assert_eq!(altar.lp, 0);
    }

    #[test]
    fn the_blood_pearl_recipe_needs_the_apprentice_tier() {
        // recipe/ara_vitae/blood_pearl.json: one ender pearl in, one blood
        // pearl out, 500 LP at 5 a tick, drain 20, tier 1.
        let recipe = recipe_for("minecraft:ender_pearl", 1, |_, _| false)
            .expect("the blood pearl recipe is carried");
        assert_eq!(recipe.id, "blood_pearl");
        assert_eq!(recipe.output, "neovitae:blood_pearl");
        assert_eq!(recipe.lp, 500);
        assert_eq!(recipe.craft_speed, 5);
        assert_eq!(recipe.drain_speed, 20);
        assert_eq!(recipe.min_tier, 1);
        // The weak altar (tier 0) cannot craft it: the e2e's in-run differential.
        assert!(
            recipe_for("minecraft:ender_pearl", 0, |_, _| false).is_none(),
            "the minTier-1 recipe must not match at tier 0"
        );
        // The craft: 500 LP at 5 a tick is 100 ticks, on the apprentice ring
        // (four capacity runes: the 18,000 LP tank).
        let mut altar = Altar::new();
        altar.set_structure(
            1,
            RuneStats {
                capacity: capacity_mod(&[RUNE_CAPACITY; 4]),
                ..RuneStats::NONE
            },
        );
        assert_eq!(altar.capacity(), 18_000);
        altar.add_lp(500);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 200, "the craft ran away"),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 100, "500 LP at 5 a tick");
        assert_eq!(altar.lp, 0);
    }

    #[test]
    fn the_alchemy_flask_recipe_needs_the_apprentice_tier() {
        // recipe/ara_vitae/alchemy_flask.json: one glass bottle in, one
        // alchemy flask out, 4,000 LP at 5 a tick, drain 5, tier 1.
        let recipe = recipe_for("minecraft:glass_bottle", 1, |_, _| false)
            .expect("the alchemy flask recipe is carried");
        assert_eq!(recipe.id, "alchemy_flask");
        assert_eq!(recipe.output, "neovitae:alchemy_flask");
        assert_eq!(recipe.lp, 4_000);
        assert_eq!(recipe.craft_speed, 5);
        assert_eq!(recipe.drain_speed, 5);
        assert_eq!(recipe.min_tier, 1);
        // The weak altar (tier 0) cannot craft it: the e2e's in-run differential.
        assert!(
            recipe_for("minecraft:glass_bottle", 0, |_, _| false).is_none(),
            "the minTier-1 recipe must not match at tier 0"
        );
        // The craft: 4,000 LP at 5 a tick is 800 ticks, on the apprentice ring
        // (four capacity runes: the 18,000 LP tank).
        let mut altar = Altar::new();
        altar.set_structure(
            1,
            RuneStats {
                capacity: capacity_mod(&[RUNE_CAPACITY; 4]),
                ..RuneStats::NONE
            },
        );
        assert_eq!(altar.capacity(), 18_000);
        altar.add_lp(4_000);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 2_000, "the craft ran away"),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 800, "4,000 LP at 5 a tick");
        assert_eq!(altar.lp, 0);
    }

    #[test]
    fn the_spikes_recipe_needs_the_apprentice_tier() {
        // recipe/ara_vitae/spikes.json: one iron bars in, one spikes out,
        // 500 LP at 5 a tick, drain 20, tier 1.
        let recipe = recipe_for("minecraft:iron_bars", 1, |_, _| false)
            .expect("the spikes recipe is carried");
        assert_eq!(recipe.id, "spikes");
        assert_eq!(recipe.output, "neovitae:spikes");
        assert_eq!(recipe.lp, 500);
        assert_eq!(recipe.craft_speed, 5);
        assert_eq!(recipe.drain_speed, 20);
        assert_eq!(recipe.min_tier, 1);
        // The weak altar (tier 0) cannot craft it: the e2e's in-run differential.
        assert!(
            recipe_for("minecraft:iron_bars", 0, |_, _| false).is_none(),
            "the minTier-1 recipe must not match at tier 0"
        );
        // The craft: 500 LP at 5 a tick is 100 ticks, on the apprentice ring
        // (four capacity runes: the 18,000 LP tank).
        let mut altar = Altar::new();
        altar.set_structure(
            1,
            RuneStats {
                capacity: capacity_mod(&[RUNE_CAPACITY; 4]),
                ..RuneStats::NONE
            },
        );
        assert_eq!(altar.capacity(), 18_000);
        altar.add_lp(500);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 200, "the craft ran away"),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 100, "500 LP at 5 a tick");
        assert_eq!(altar.lp, 0);
    }

    #[test]
    fn the_wrong_item_matches_no_recipe() {
        assert!(
            recipe_for("minecraft:dirt", 0, |_, _| false).is_none(),
            "dirt is not a diamond"
        );
        assert!(recipe_for("minecraft:diamond", 0, |_, _| false).is_none());
    }

    #[test]
    fn a_tier_too_low_matches_no_recipe() {
        let above = RECIPES
            .iter()
            .find(|recipe| recipe.min_tier > 0)
            .expect("the mage-gated recipe is carried");
        assert_eq!(above.id, "air_tool");
        assert_eq!(above.min_tier, 2);
        assert!(
            recipe_for("minecraft:ghast_tear", 1, |_, _| false).is_none(),
            "the apprentice altar cannot craft a mage recipe"
        );
        assert!(
            recipe_for("minecraft:ghast_tear", 2, |_, _| false).is_some(),
            "the mage altar can"
        );
        assert!(
            recipe_for("minecraft:diamond", -1, |_, _| false).is_none(),
            "no structure, no crafting"
        );
    }

    #[test]
    fn a_dry_altar_keeps_progress_when_the_recipe_does_not_drain() {
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        altar.add_lp(500);
        let recipe = recipe_for("minecraft:diamond", 0, |_, _| true).unwrap();
        for _ in 0..50 {
            altar.craft_tick(Some(recipe), 1);
        }
        assert_eq!(altar.lp, 0);
        assert_eq!(altar.progress, 500);
        for _ in 0..10 {
            assert_eq!(altar.craft_tick(Some(recipe), 1), Craft::Working);
        }
        assert_eq!(altar.progress, 500, "drainSpeed 0 keeps the progress");
    }

    #[test]
    fn a_different_input_resets_the_progress() {
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        altar.add_lp(6_000);
        let tags = |tag: &str, item: &str| {
            (tag == "c:gems/diamond" && item == "minecraft:diamond")
                || (tag == "c:cobblestones/normal" && item == "minecraft:cobblestone")
        };
        let orb = recipe_for("minecraft:diamond", 0, tags).unwrap();
        let slate = recipe_for("minecraft:cobblestone", 0, tags).unwrap();
        assert_eq!(orb.id, "weak_blood_orb");
        assert_eq!(slate.id, "cobbled_deepslate");
        for _ in 0..20 {
            altar.craft_tick(Some(orb), 1);
        }
        assert_eq!(altar.progress, 200);
        altar.craft_tick(Some(slate), 1);
        assert_eq!(altar.progress, 5, "cobbled_deepslate draws 5 a tick: 0 + 5");
        assert_eq!(altar.recipe, Some("cobbled_deepslate"));
    }

    #[test]
    fn a_whole_stack_costs_its_count() {
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        altar.add_lp(10_000);
        let recipe = recipe_for("minecraft:cobblestone", 0, |tag, _| {
            tag == "c:cobblestones/normal"
        })
        .unwrap();
        assert_eq!(recipe.id, "cobbled_deepslate");
        let mut ticks = 0;
        loop {
            ticks += 1;
            if altar.craft_tick(Some(recipe), 3) == Craft::Done {
                break;
            }
            assert!(ticks < 1_000);
        }
        assert_eq!(ticks, 30, "3 x 50 LP at 5 a tick");
    }

    #[test]
    fn the_blood_lantern_crafts_its_output_at_fifteen_hundred_lp() {
        // recipe/ara_vitae/blood_lantern.json: a soul lantern in,
        // neovitae:blood_lantern out, 1,500 LP at 5 a tick - exactly 300 ticks.
        let recipe = RECIPES
            .iter()
            .find(|recipe| recipe.id == "blood_lantern")
            .expect("the Blood Lantern recipe is carried");
        assert_eq!(recipe.input, Ingredient::Item("minecraft:soul_lantern"));
        assert_eq!(recipe.output, BLOOD_LANTERN);
        assert_eq!(recipe.min_tier, 0);
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        altar.add_lp(1_500);
        let mut ticks = 0;
        loop {
            ticks += 1;
            if altar.craft_tick(Some(recipe), 1) == Craft::Done {
                break;
            }
            assert!(ticks < 1_000, "the blood lantern craft never finished");
        }
        assert_eq!(ticks, 300, "1,500 LP at 5 a tick");
        assert_eq!(altar.lp, 0);
        assert_eq!(altar.progress, 0);
    }

    #[test]
    fn the_sands_of_vitae_recipe_crafts_at_two_hundred_fifty_lp() {
        // recipe/ara_vitae/sands_of_vitae.json: soul sand in, neovitae:sands_of_vitae
        // out (count 1), 250 LP at 5 a tick - exactly 50 ticks - drain 1, tier 0.
        let recipe = recipe_for("minecraft:soul_sand", 0, |_, _| false)
            .expect("the Sands of Vitae recipe is carried");
        assert_eq!(recipe.id, "sands_of_vitae");
        assert_eq!(recipe.input, Ingredient::Item("minecraft:soul_sand"));
        assert_eq!(recipe.output, SANDS_OF_VITAE);
        assert_eq!(recipe.lp, 250);
        assert_eq!(recipe.craft_speed, 5);
        assert_eq!(recipe.drain_speed, 1);
        assert_eq!(recipe.min_tier, 0);
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        altar.add_lp(250);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 1_000),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 50, "250 LP at 5 a tick");
        assert_eq!((altar.lp, altar.progress), (0, 0));
        // The dry differential: with no LP the same recipe bleeds 1 a tick.
        let mut dry = Altar::new();
        dry.set_structure(0, RuneStats::NONE);
        dry.add_lp(45);
        for _ in 0..9 {
            assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        }
        assert_eq!((dry.lp, dry.progress), (0, 45));
        assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        assert_eq!(dry.progress, 44, "drain 1 a tick");
    }

    #[test]
    fn the_blood_sweat_and_tears_recipe_needs_the_transcendent_tier() {
        // recipe/ara_vitae/blood_sweat_and_tears_music.json: any
        // minecraft:creeper_drop_music_discs tag member in,
        // neovitae:blood_sweat_and_tears out (count 1), 2,000 LP at 5 a tick -
        // exactly 400 ticks - drain 1, minTier 5.
        let disc_tag = |tag: &str, item: &str| {
            tag == "minecraft:creeper_drop_music_discs" && item == "minecraft:music_disc_cat"
        };
        let recipe = recipe_for("minecraft:music_disc_cat", 5, disc_tag)
            .expect("the Blood, Sweat and Tears recipe is carried");
        assert_eq!(recipe.id, "blood_sweat_and_tears_music");
        assert_eq!(
            recipe.input,
            Ingredient::Tag("minecraft:creeper_drop_music_discs")
        );
        assert_eq!(recipe.output, BLOOD_SWEAT_AND_TEARS);
        assert_eq!(recipe.lp, 2_000);
        assert_eq!(recipe.craft_speed, 5);
        assert_eq!(recipe.drain_speed, 1);
        assert_eq!(recipe.min_tier, 5);
        // The minTier differential: the same disc matches nothing at tier 4.
        assert!(recipe_for("minecraft:music_disc_cat", 4, disc_tag).is_none());
        let mut altar = Altar::new();
        altar.set_structure(5, RuneStats::NONE);
        altar.add_lp(2_000);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 1_000),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 400, "2,000 LP at 5 a tick");
        assert_eq!((altar.lp, altar.progress), (0, 0));
        // The dry differential: the disc recipe bleeds 1 a tick.
        let mut dry = Altar::new();
        dry.set_structure(5, RuneStats::NONE);
        dry.add_lp(45);
        for _ in 0..9 {
            assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        }
        assert_eq!((dry.lp, dry.progress), (0, 45));
        assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        assert_eq!(dry.progress, 44, "drain 1 a tick");
    }

    #[test]
    fn the_water_scribe_tool_recipe_needs_the_mage_tier() {
        // recipe/ara_vitae/water_tool.json: a c:storage_blocks/lapis tag member
        // in, neovitae:water_scribe_tool out (count 1), 1,000 LP at 5 a tick -
        // exactly 200 ticks - drain 5, minTier 2.
        let lapis_tag = |tag: &str, item: &str| {
            tag == "c:storage_blocks/lapis" && item == "minecraft:lapis_block"
        };
        let recipe = recipe_for("minecraft:lapis_block", 2, lapis_tag)
            .expect("the Inscription Tool: Water recipe is carried");
        assert_eq!(recipe.id, "water_tool");
        assert_eq!(recipe.input, Ingredient::Tag("c:storage_blocks/lapis"));
        assert_eq!(recipe.output, WATER_SCRIBE_TOOL);
        assert_eq!(recipe.lp, 1_000);
        assert_eq!(recipe.craft_speed, 5);
        assert_eq!(recipe.drain_speed, 5);
        assert_eq!(recipe.min_tier, 2);
        // The minTier differential: the same lapis block matches nothing at
        // the apprentice tier.
        assert!(recipe_for("minecraft:lapis_block", 1, lapis_tag).is_none());
        let mut altar = Altar::new();
        altar.set_structure(2, RuneStats::NONE);
        altar.add_lp(1_000);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 1_000),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 200, "1,000 LP at 5 a tick");
        assert_eq!((altar.lp, altar.progress), (0, 0));
        // The dry differential: with no LP the same recipe bleeds 5 a tick.
        let mut dry = Altar::new();
        dry.set_structure(2, RuneStats::NONE);
        dry.add_lp(45);
        for _ in 0..9 {
            assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        }
        assert_eq!((dry.lp, dry.progress), (0, 45));
        assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        assert_eq!(dry.progress, 40, "drain 5 a tick");
    }

    #[test]
    fn the_earth_scribe_tool_recipe_needs_the_mage_tier() {
        // recipe/ara_vitae/earth_tool.json: a c:obsidians tag member in,
        // neovitae:earth_scribe_tool out (count 1), 1,000 LP at 5 a tick -
        // exactly 200 ticks - drain 5, minTier 2.
        let obsidian_tag =
            |tag: &str, item: &str| tag == "c:obsidians" && item == "minecraft:obsidian";
        let recipe = recipe_for("minecraft:obsidian", 2, obsidian_tag)
            .expect("the Inscription Tool: Earth recipe is carried");
        assert_eq!(recipe.id, "earth_tool");
        assert_eq!(recipe.input, Ingredient::Tag("c:obsidians"));
        assert_eq!(recipe.output, EARTH_SCRIBE_TOOL);
        assert_eq!(recipe.lp, 1_000);
        assert_eq!(recipe.craft_speed, 5);
        assert_eq!(recipe.drain_speed, 5);
        assert_eq!(recipe.min_tier, 2);
        // The minTier differential: the same obsidian matches nothing at
        // the apprentice tier.
        assert!(recipe_for("minecraft:obsidian", 1, obsidian_tag).is_none());
        let mut altar = Altar::new();
        altar.set_structure(2, RuneStats::NONE);
        altar.add_lp(1_000);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 1_000),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 200, "1,000 LP at 5 a tick");
        assert_eq!((altar.lp, altar.progress), (0, 0));
        // The dry differential: with no LP the same recipe bleeds 5 a tick.
        let mut dry = Altar::new();
        dry.set_structure(2, RuneStats::NONE);
        dry.add_lp(45);
        for _ in 0..9 {
            assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        }
        assert_eq!((dry.lp, dry.progress), (0, 45));
        assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        assert_eq!(dry.progress, 40, "drain 5 a tick");
    }

    #[test]
    fn the_fire_scribe_tool_recipe_needs_the_mage_tier() {
        // recipe/ara_vitae/fire_tool.json: one magma cream in,
        // neovitae:fire_scribe_tool out (count 1), 1,000 LP at 5 a tick -
        // exactly 200 ticks - drain 5, minTier 2.
        let no_tags = |_: &str, _: &str| false;
        let recipe = recipe_for("minecraft:magma_cream", 2, no_tags)
            .expect("the Inscription Tool: Fire recipe is carried");
        assert_eq!(recipe.id, "fire_tool");
        assert_eq!(recipe.input, Ingredient::Item("minecraft:magma_cream"));
        assert_eq!(recipe.output, FIRE_SCRIBE_TOOL);
        assert_eq!(recipe.lp, 1_000);
        assert_eq!(recipe.craft_speed, 5);
        assert_eq!(recipe.drain_speed, 5);
        assert_eq!(recipe.min_tier, 2);
        // The minTier differential: the same magma cream matches nothing at
        // the apprentice tier.
        assert!(recipe_for("minecraft:magma_cream", 1, no_tags).is_none());
        let mut altar = Altar::new();
        altar.set_structure(2, RuneStats::NONE);
        altar.add_lp(1_000);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 1_000),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 200, "1,000 LP at 5 a tick");
        assert_eq!((altar.lp, altar.progress), (0, 0));
        // The dry differential: with no LP the same recipe bleeds 5 a tick.
        let mut dry = Altar::new();
        dry.set_structure(2, RuneStats::NONE);
        dry.add_lp(45);
        for _ in 0..9 {
            assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        }
        assert_eq!((dry.lp, dry.progress), (0, 45));
        assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        assert_eq!(dry.progress, 40, "drain 5 a tick");
    }

    #[test]
    fn the_air_scribe_tool_recipe_needs_the_mage_tier() {
        // recipe/ara_vitae/air_tool.json: one ghast tear in,
        // neovitae:air_scribe_tool out (count 1), 1,000 LP at 5 a tick -
        // exactly 200 ticks - drain 5, minTier 2.
        let no_tags = |_: &str, _: &str| false;
        let recipe = recipe_for("minecraft:ghast_tear", 2, no_tags)
            .expect("the Inscription Tool: Air recipe is carried");
        assert_eq!(recipe.id, "air_tool");
        assert_eq!(recipe.input, Ingredient::Item("minecraft:ghast_tear"));
        assert_eq!(recipe.output, AIR_SCRIBE_TOOL);
        assert_eq!(recipe.lp, 1_000);
        assert_eq!(recipe.craft_speed, 5);
        assert_eq!(recipe.drain_speed, 5);
        assert_eq!(recipe.min_tier, 2);
        // The minTier differential: the same ghast tear matches nothing at
        // the apprentice tier.
        assert!(recipe_for("minecraft:ghast_tear", 1, no_tags).is_none());
        let mut altar = Altar::new();
        altar.set_structure(2, RuneStats::NONE);
        altar.add_lp(1_000);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 1_000),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 200, "1,000 LP at 5 a tick");
        assert_eq!((altar.lp, altar.progress), (0, 0));
        // The dry differential: with no LP the same recipe bleeds 5 a tick.
        let mut dry = Altar::new();
        dry.set_structure(2, RuneStats::NONE);
        dry.add_lp(45);
        for _ in 0..9 {
            assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        }
        assert_eq!((dry.lp, dry.progress), (0, 45));
        assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        assert_eq!(dry.progress, 40, "drain 5 a tick");
    }

    #[test]
    fn the_tenebrae_scribe_tool_recipe_needs_the_master_tier() {
        // recipe/ara_vitae/tenebrae_tool.json: the c:storage_blocks/coal tag in,
        // neovitae:tenebrae_scribe_tool out (count 1), 2,000 LP at 20 a tick -
        // exactly 100 ticks - drain 10, minTier 3.
        let coal_tag = |tag: &str, item: &str| {
            tag == "c:storage_blocks/coal" && item == "minecraft:coal_block"
        };
        let recipe = recipe_for("minecraft:coal_block", 3, coal_tag)
            .expect("the Inscription Tool: Tenebrae recipe is carried");
        assert_eq!(recipe.id, "tenebrae_tool");
        assert_eq!(recipe.input, Ingredient::Tag("c:storage_blocks/coal"));
        assert_eq!(recipe.output, TENEBRAE_SCRIBE_TOOL);
        assert_eq!(recipe.lp, 2_000);
        assert_eq!(recipe.craft_speed, 20);
        assert_eq!(recipe.drain_speed, 10);
        assert_eq!(recipe.min_tier, 3);
        // The minTier differential: the same coal block matches nothing at
        // the mage tier, and an untagged item matches nothing on the master.
        assert!(recipe_for("minecraft:coal_block", 2, coal_tag).is_none());
        assert!(recipe_for("minecraft:stone", 3, coal_tag).is_none());
        let mut altar = Altar::new();
        altar.set_structure(3, RuneStats::NONE);
        altar.add_lp(2_000);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 1_000),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 100, "2,000 LP at 20 a tick");
        assert_eq!((altar.lp, altar.progress), (0, 0));
        // The dry differential: with no LP the same recipe bleeds 10 a tick.
        let mut dry = Altar::new();
        dry.set_structure(3, RuneStats::NONE);
        dry.add_lp(45);
        // At 20 LP a tick, 45 LP builds 45 progress in three ticks (20+20+5).
        for _ in 0..3 {
            assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        }
        assert_eq!((dry.lp, dry.progress), (0, 45));
        assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        assert_eq!(dry.progress, 35, "drain 10 a tick");
    }

    #[test]
    fn the_teleposer_focus_recipe_needs_the_mage_tier() {
        // recipe/ara_vitae/teleposer_focus.json: one ender eye in,
        // neovitae:teleposer_focus out (count 1), 2,000 LP at 10 a tick -
        // exactly 200 ticks - drain 10, minTier 2.
        let no_tags = |_: &str, _: &str| false;
        let recipe = recipe_for("minecraft:ender_eye", 2, no_tags)
            .expect("the Teleposer Focus recipe is carried");
        assert_eq!(recipe.id, "teleposer_focus");
        assert_eq!(recipe.input, Ingredient::Item("minecraft:ender_eye"));
        assert_eq!(recipe.output, TELEPOSER_FOCUS);
        assert_eq!(recipe.lp, 2_000);
        assert_eq!(recipe.craft_speed, 10);
        assert_eq!(recipe.drain_speed, 10);
        assert_eq!(recipe.min_tier, 2);
        // The minTier differential: the same ender eye matches nothing at
        // the apprentice tier, and the vanilla item is not a wildcard.
        assert!(recipe_for("minecraft:ender_eye", 1, no_tags).is_none());
        assert!(recipe_for("minecraft:stone", 2, no_tags).is_none());
        let mut altar = Altar::new();
        altar.set_structure(2, RuneStats::NONE);
        altar.add_lp(2_000);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 1_000),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 200, "2,000 LP at 10 a tick");
        assert_eq!((altar.lp, altar.progress), (0, 0));
        // The dry differential: with no LP the same recipe bleeds 10 a tick.
        let mut dry = Altar::new();
        dry.set_structure(2, RuneStats::NONE);
        dry.add_lp(25);
        for _ in 0..3 {
            assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        }
        assert_eq!((dry.lp, dry.progress), (0, 25));
        assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        assert_eq!(dry.progress, 15, "drain 10 a tick");
    }

    #[test]
    fn an_efficiency_rune_shrinks_the_drain() {
        assert_eq!(efficiency_mod(&[]), 1.0);
        assert!((efficiency_mod(&[RUNE_EFFICIENCY]) - EFFICIENCY_POWER).abs() < 1e-6);
        assert!((efficiency_mod(&[RUNE_EFFICIENCY; 2]) - 0.7225).abs() < 1e-6);
        assert!((efficiency_mod(&[RUNE_EFFICIENCY_AUGMENTED]) - 0.7225).abs() < 1e-6);
        assert!(
            (efficiency_mod(&[RUNE_EFFICIENCY, RUNE_EFFICIENCY_AUGMENTED]) - 0.7225 * 0.85).abs()
                < 1e-6
        );
    }

    #[test]
    fn the_efficiency_rune_slows_the_drain_back() {
        // The Blood Lantern recipe drains 2 progress a tick when the altar is dry.
        let recipe = RECIPES
            .iter()
            .find(|recipe| recipe.id == "blood_lantern")
            .expect("the Blood Lantern recipe is carried for its drain");
        assert_eq!(recipe.drain_speed, 2);
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        altar.recipe = Some(recipe.id);
        altar.progress = 400;
        for _ in 0..20 {
            assert_eq!(altar.craft_tick(Some(recipe), 1), Craft::Working);
        }
        assert_eq!(altar.progress, 360, "the bare altar bleeds 2 a tick");
        assert_eq!(altar.drain_rate(recipe), 2);

        altar.progress = 400;
        altar.set_structure(
            0,
            RuneStats {
                efficiency: efficiency_mod(&[RUNE_EFFICIENCY]),
                ..RuneStats::NONE
            },
        );
        assert_eq!(altar.drain_rate(recipe), 1, "(int)(2 x 0.85)");
        for _ in 0..20 {
            assert_eq!(altar.craft_tick(Some(recipe), 1), Craft::Working);
        }
        assert_eq!(altar.progress, 380, "one efficiency rune halves the bleed");
    }

    #[test]
    fn the_leech_is_due_every_five_ticks() {
        assert!(leech_due(0));
        assert!(!leech_due(3));
        assert!(leech_due(5));
        assert!(leech_due(10));
    }

    #[test]
    fn the_leech_range_is_the_altars_box_grown_by_four() {
        let altar = [10, 64, -3];
        assert!(in_leech_range(altar, [12.5, 64.0, -2.5]), "two blocks away");
        assert!(
            in_leech_range(altar, [10.5, 60.0, -3.0]),
            "four below the block is the box's bottom"
        );
        assert!(
            !in_leech_range(altar, [16.5, 64.0, -3.0]),
            "six and a half blocks away is outside"
        );
        assert!(
            !in_leech_range(altar, [10.5, 59.9, -3.0]),
            "past the box's bottom"
        );
        assert!(
            !in_leech_range(altar, [10.5, 64.0, 3.6]),
            "past the box's far side"
        );
    }

    #[test]
    fn a_short_altar_is_the_leechs_trigger() {
        let recipe = RECIPES
            .iter()
            .find(|recipe| recipe.id == "blood_lantern")
            .expect("the Blood Lantern recipe is carried for its drain");
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        assert!(altar.short_of_lp(recipe, 1), "an empty altar is short");
        altar.add_lp(1_500);
        assert!(!altar.short_of_lp(recipe, 1), "the full cost is not short");
        altar.progress = 1_000;
        altar.lp = 400;
        assert!(
            altar.short_of_lp(recipe, 1),
            "400 LP cannot finish the last 500"
        );
        altar.lp = 500;
        assert!(
            !altar.short_of_lp(recipe, 1),
            "progress counts toward the cost"
        );
        assert!(altar.short_of_lp(recipe, 2), "two items cost twice as much");
    }

    #[test]
    fn the_leech_pays_two_hundred_lp_a_health() {
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        assert_eq!(altar.leech_lp(1.0), 200);
        assert_eq!(altar.leech_lp(0.5), 200, "a partial point is one whole one");
        assert_eq!(altar.leech_lp(2.0), 400);
        altar.set_structure(
            0,
            RuneStats {
                self_sacrifice: self_sacrifice_mod(&[RUNE_SACRIFICE_SELF; 4]),
                ..RuneStats::NONE
            },
        );
        assert_eq!(
            altar.leech_lp(1.0),
            280,
            "the self-sacrifice runes raise the leech too"
        );
    }

    #[test]
    fn any_orb_of_the_family_blocks_the_leech() {
        assert!(is_blood_orb("neovitae:blood_orb_weak"));
        assert!(is_blood_orb("neovitae:blood_orb_apprentice"));
        assert!(!is_blood_orb("neovitae:rune_blank"));
        assert!(!is_blood_orb("minecraft:diamond"));
    }

    #[test]
    fn an_acceleration_rune_shortens_the_tick_period() {
        assert_eq!(acceleration_mod(&[]), 0);
        assert_eq!(acceleration_mod(&[RUNE_ACCELERATION]), 1);
        assert_eq!(acceleration_mod(&[RUNE_ACCELERATION; 4]), 4);
        assert_eq!(acceleration_mod(&[RUNE_ACCELERATION_AUGMENTED]), 2);
        assert_eq!(
            acceleration_mod(&[RUNE_ACCELERATION, RUNE_ACCELERATION_AUGMENTED]),
            3
        );
        assert_eq!(tick_rate(0), 20, "the base period");
        assert_eq!(tick_rate(4), 16);
        assert_eq!(tick_rate(100), 1, "never below one tick");
    }

    #[test]
    fn a_dislocation_rune_widens_the_io_rate() {
        assert!((dislocation_mod(&[]) - 1.0).abs() < 1e-6);
        assert!((dislocation_mod(&[RUNE_DISLOCATION]) - 1.2).abs() < 1e-6);
        assert!((dislocation_mod(&[RUNE_DISLOCATION; 4]) - 2.0736).abs() < 1e-4);
        assert!((dislocation_mod(&[RUNE_DISLOCATION_AUGMENTED]) - 1.44).abs() < 1e-6);
        assert_eq!(io_rate(1.0), 20);
        assert_eq!(io_rate(1.2), 24);
        assert_eq!(
            io_rate(dislocation_mod(&[RUNE_DISLOCATION; 4])),
            41,
            "(int)(20 x 2.0736): upstream's truncating cast"
        );
    }

    #[test]
    fn the_altar_moves_its_input_tank_into_main_and_out() {
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        altar.input = 1_000;
        altar.transfer_fluids(true);
        assert_eq!(
            (altar.input, altar.lp, altar.output),
            (980, 0, 20),
            "20 in from the input tank, 20 out to the output tank"
        );
        // A full output tank stops the outmove: what comes in stays in the main tank.
        altar.output = altar.io_capacity();
        altar.input = 1_000;
        altar.transfer_fluids(true);
        assert_eq!(
            (altar.input, altar.lp, altar.output),
            (980, 20, altar.io_capacity())
        );
        // A full main tank takes nothing in, and the outmove still drains it.
        altar.output = 0;
        altar.lp = altar.capacity();
        altar.transfer_fluids(true);
        assert_eq!((altar.input, altar.lp), (980, altar.capacity() - 20));
    }

    #[test]
    fn the_transfer_runs_on_the_altars_tick_period() {
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        assert!(!altar.fluid_due(19));
        assert!(altar.fluid_due(20));
        assert!(!altar.fluid_due(21));
        altar.set_structure(
            0,
            RuneStats {
                acceleration: acceleration_mod(&[RUNE_ACCELERATION; 4]),
                dislocation: dislocation_mod(&[RUNE_DISLOCATION]),
                ..RuneStats::NONE
            },
        );
        assert_eq!(altar.tick_rate, 16);
        assert_eq!(altar.io_rate(), 24, "20 x 1.2");
        assert!(altar.fluid_due(16));
        assert!(!altar.fluid_due(20));
    }

    #[test]
    fn a_structure_shrink_clamps_the_tanks() {
        let mut altar = Altar::new();
        altar.set_structure(
            1,
            RuneStats {
                capacity: 2.6,
                consumption: 0.0,
                ..RuneStats::NONE
            },
        );
        altar.add_lp(26_000);
        assert_eq!(altar.lp, 26_000);
        altar.set_structure(0, RuneStats::NONE);
        assert_eq!(
            altar.lp, 10_000,
            "the tank cannot hold more than it has room for"
        );
        assert_eq!(altar.reserve, 0);
    }

    #[test]
    fn a_charging_rune_stores_ten_lp_a_step() {
        assert_eq!(charge_amount_mod(&[]), 0.0);
        assert_eq!(charge_amount_mod(&[RUNE_CHARGING]), 10.0);
        assert_eq!(charge_amount_mod(&[RUNE_CHARGING; 4]), 40.0);
        assert_eq!(charge_amount_mod(&[RUNE_CHARGING_AUGMENTED]), 20.0);
        assert_eq!(
            charge_amount_mod(&[RUNE_CHARGING, RUNE_CHARGING_AUGMENTED]),
            30.0
        );
        // Speed runes raise the charge rate too: total x (1 + consumption / 2).
        assert!((charge_amount_mod(&[RUNE_CHARGING, RUNE_SPEED]) - 11.0).abs() < 1e-5);
        let fast = [
            RUNE_CHARGING,
            RUNE_CHARGING,
            RUNE_CHARGING,
            RUNE_CHARGING,
            RUNE_SPEED,
            RUNE_SPEED,
            RUNE_SPEED,
            RUNE_SPEED,
        ];
        assert!(
            (charge_amount_mod(&fast) - 56.0).abs() < 1e-4,
            "40 x (1 + 0.8 / 2)"
        );
    }

    #[test]
    fn the_charging_capacity_is_a_thousand_a_rune_scaled_by_capacity() {
        // max(0.5 x capacityMod, 1) x charging runes, 1,000 mB a point.
        assert_eq!(charge_capacity_mod(1.0, 0), 0.0, "no rune, no tank");
        assert_eq!(charge_capacity_mod(1.0, 1), 1.0);
        assert_eq!(charge_capacity_mod(1.0, 4), 4.0);
        assert_eq!(charge_capacity_mb(charge_capacity_mod(1.0, 4)), 4_000);
        // Eight capacity runes: max(0.5 x 2.6, 1) = 1.3 a charging rune.
        assert!((charge_capacity_mod(2.6, 1) - 1.3).abs() < 1e-6);
        assert_eq!(charge_capacity_mb(charge_capacity_mod(2.6, 4)), 5_200);
    }

    #[test]
    fn the_charge_only_runs_while_the_altar_is_idle() {
        let mut altar = Altar::new();
        altar.set_structure(
            0,
            RuneStats {
                charge_amount: charge_amount_mod(&[RUNE_CHARGING; 4]),
                charge_capacity: charge_capacity_mod(1.0, 4),
                ..RuneStats::NONE
            },
        );
        altar.output = altar.io_capacity();
        altar.lp = 1_000;
        altar.transfer_fluids(true);
        assert_eq!(
            (altar.lp, altar.charging),
            (1_000, 0),
            "a matched recipe is active: nothing charges"
        );
        altar.transfer_fluids(false);
        assert_eq!((altar.lp, altar.charging), (960, 40), "idle: 40 a step");
    }

    #[test]
    fn the_charging_tank_stops_at_its_capacity() {
        let mut altar = Altar::new();
        altar.set_structure(
            0,
            RuneStats {
                charge_amount: charge_amount_mod(&[RUNE_CHARGING; 4]),
                charge_capacity: charge_capacity_mod(1.0, 4),
                ..RuneStats::NONE
            },
        );
        altar.output = altar.io_capacity();
        altar.lp = 10_000;
        for _ in 0..200 {
            altar.transfer_fluids(false);
        }
        assert_eq!(altar.charging, 4_000, "the charging tank is capped");
        assert_eq!(altar.lp, 6_000, "the main tank paid exactly the charge");
    }

    #[test]
    fn the_craft_drains_the_charging_tank_first() {
        let recipe = recipe_for("minecraft:diamond", 0, |_, _| true).unwrap();
        let mut altar = Altar::new();
        altar.set_structure(
            0,
            RuneStats {
                charge_amount: charge_amount_mod(&[RUNE_CHARGING; 4]),
                charge_capacity: charge_capacity_mod(1.0, 4),
                ..RuneStats::NONE
            },
        );
        altar.lp = 1_000;
        altar.charging = 2_000;
        assert_eq!(altar.craft_tick(Some(recipe), 1), Craft::Done);
        assert_eq!(
            (altar.lp, altar.charging),
            (1_000, 0),
            "the 2,000 charge paid the whole orb and the main tank was untouched"
        );
    }

    #[test]
    fn a_charged_tick_does_not_bleed_progress() {
        let recipe = RECIPES
            .iter()
            .find(|recipe| recipe.id == "blood_lantern")
            .expect("the Blood Lantern recipe is carried for its drain");
        let mut altar = Altar::new();
        altar.set_structure(
            0,
            RuneStats {
                charge_amount: charge_amount_mod(&[RUNE_CHARGING]),
                charge_capacity: charge_capacity_mod(1.0, 1),
                ..RuneStats::NONE
            },
        );
        altar.charging = 100;
        altar.craft_tick(Some(recipe), 1);
        assert_eq!(altar.progress, 100, "the charge paid; nothing bleeds back");
        assert_eq!(altar.charging, 0);
        altar.craft_tick(Some(recipe), 1);
        assert_eq!(altar.progress, 98, "dry again: the 2 a tick drain returns");
    }

    #[test]
    fn the_charging_tank_counts_toward_the_leech_trigger() {
        let recipe = RECIPES
            .iter()
            .find(|recipe| recipe.id == "blood_lantern")
            .expect("the Blood Lantern recipe is carried for its drain");
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        altar.lp = 1_000;
        altar.charging = 600;
        assert!(
            !altar.short_of_lp(recipe, 1),
            "main + charging covers the 1,500 LP"
        );
        altar.charging = 400;
        assert!(
            altar.short_of_lp(recipe, 1),
            "1,400 of LP cannot finish the 1,500"
        );
    }

    #[test]
    fn an_empty_tank_gives_no_comparator_signal() {
        assert_eq!(analog_signal(0, 10_000), 0);
    }

    #[test]
    fn a_half_tank_gives_eight() {
        // Mth.lerpDiscrete(0.5, 0, 15) = floor(0.5 * 14) + 1 = 8.
        assert_eq!(analog_signal(5_000, 10_000), 8);
    }

    #[test]
    fn a_full_tank_gives_fifteen() {
        assert_eq!(analog_signal(10_000, 10_000), 15);
    }

    #[test]
    fn any_lp_above_empty_steps_off_zero() {
        // The `+ (alpha > 0)` term: one millibucket is already signal 1.
        assert_eq!(analog_signal(1, 10_000), 1);
    }

    #[test]
    fn the_signal_steps_at_the_discrete_lerp_boundaries() {
        // floor(ratio * 14) + 1 for a non-empty tank.
        assert_eq!(analog_signal(2_500, 10_000), 4);
        assert_eq!(analog_signal(7_500, 10_000), 11);
        assert_eq!(analog_signal(9_999, 10_000), 14);
    }

    #[test]
    fn the_signal_follows_the_fill_not_the_absolute_amount() {
        // 9,000 of 18,000 is the same half fill as 5,000 of 10,000.
        assert_eq!(analog_signal(9_000, 18_000), 8);
    }

    #[test]
    fn the_signal_never_decreases_and_stays_in_range_as_the_tank_fills() {
        let mut last = -1;
        for lp in (0..=10_000).step_by(250) {
            let signal = analog_signal(lp, 10_000);
            assert!(signal >= last, "signal fell at lp {lp}");
            assert!((0..=15).contains(&signal), "signal {signal} at lp {lp}");
            last = signal;
        }
        assert_eq!(last, 15, "a full tank reaches the maximum");
    }

    #[test]
    fn an_altar_with_no_capacity_answers_zero() {
        assert_eq!(analog_signal(5_000, 0), 0);
    }

    #[test]
    fn the_pulse_on_crafting_blocks_are_the_jars_tag() {
        // NVTags.Blocks.PULSE_ON_CRAFTING: redstone_lamp and note_block.
        assert!(pulse_on_crafting("minecraft:redstone_lamp"));
        assert!(pulse_on_crafting("minecraft:note_block"));
        assert!(!pulse_on_crafting("minecraft:stone"));
        assert!(!pulse_on_crafting(ALTAR));
    }

    #[test]
    fn a_signaling_altar_answers_fifteen_and_a_quiet_one_zero() {
        // AraVitaeBlock.getSignal: altar.isSignaling() ? 15 : 0.
        assert_eq!(digital_signal(true), 15);
        assert_eq!(digital_signal(false), 0);
    }
}

#[cfg(test)]
mod pending_tests {
    use super::{AltarKey, Inserts, Pending};
    use std::time::{Duration, Instant};

    #[test]
    fn a_second_click_replaces_the_pending_one_and_hands_it_back() {
        // The click hook consumes the item when it queues the move, so a
        // replaced request has to come back for the caller to refund it; the
        // old queue dropped it on the floor (one item lost per double click).
        let mut pending = Pending::default();
        let key = AltarKey::new("minecraft:overworld", [10, 64, -3]);
        assert_eq!(pending.push(key.clone(), "first item"), None);
        assert_eq!(pending.push(key.clone(), "second item"), Some("first item"));
        assert_eq!(pending.len(), 1, "one move per altar");
        assert_eq!(pending.take(&key), Some("second item"));
        assert!(pending.is_empty());
    }

    #[test]
    fn the_same_coordinates_in_two_dimensions_do_not_share_work() {
        let mut pending = Pending::default();
        let overworld = AltarKey::new("minecraft:overworld", [0, 70, 0]);
        let nether = AltarKey::new("minecraft:the_nether", [0, 70, 0]);
        pending.push(overworld.clone(), "overworld click");
        pending.push(nether.clone(), "nether click");
        assert_eq!(pending.len(), 2);
        assert_eq!(pending.take(&nether), Some("nether click"));
        assert_eq!(
            pending.take(&overworld),
            Some("overworld click"),
            "the nether's settle must not consume the overworld's move"
        );
    }

    #[test]
    fn take_removes_only_the_matching_altar() {
        let mut pending = Pending::default();
        let near = AltarKey::new("minecraft:overworld", [4, 70, 4]);
        let far = AltarKey::new("minecraft:overworld", [40, 70, 4]);
        pending.push(near.clone(), 1);
        pending.push(far.clone(), 2);
        assert_eq!(pending.take(&near), Some(1));
        assert_eq!(pending.len(), 1);
        assert_eq!(pending.take(&near), None);
        assert_eq!(pending.take(&far), Some(2));
    }

    #[test]
    fn the_insert_guard_keeps_one_live_record_per_altar() {
        let guard = Duration::from_millis(500);
        let start = Instant::now();
        let mut inserts = Inserts::default();
        let altar = AltarKey::new("minecraft:overworld", [0, 70, 0]);
        for step in 0..1000 {
            inserts.note(altar.clone(), start + Duration::from_millis(step), guard);
        }
        assert_eq!(
            inserts.len(),
            1,
            "insert-only play must not grow the guard: one door per altar"
        );

        // A second altar gets its own record; an expired one is dropped on the
        // next insertion.
        let other = AltarKey::new("minecraft:the_nether", [0, 70, 0]);
        inserts.note(other.clone(), start, guard);
        assert_eq!(inserts.len(), 2);
        assert!(inserts.recent(&altar, start + Duration::from_millis(10), guard));
        assert!(inserts.recent(&other, start + Duration::from_millis(10), guard));
        assert!(
            !inserts.recent(&other, start + Duration::from_millis(600), guard),
            "a record older than the guard is no longer recent"
        );
        inserts.note(altar.clone(), start + Duration::from_millis(700), guard);
        assert_eq!(
            inserts.len(),
            1,
            "the expired record is pruned when the next insert arrives"
        );
    }
}

#[cfg(test)]
mod spike_tests {
    use super::{
        Altar, DEFAULT_EV_PER_DAMAGE, RuneStats, SPIKES_DAMAGE, SPIKES_STUCK, SpikeContact,
        SpikeCredit, SpikeTally, in_trap_range, spike_anchor, spike_contact, spike_retracts,
        spike_trap_ev, trap_front,
    };

    #[test]
    fn an_item_is_skipped_and_everything_else_is_stuck_and_hurt() {
        // BlockSpikes.entityInside: `if (entity.getType() == EntityType.ITEM) return;`
        // then makeStuckInBlock(0.55/0.20/0.55) and a 2.0 hurt.
        assert_eq!(
            spike_contact("minecraft:item"),
            None,
            "an item entity is skipped"
        );
        let cow = spike_contact("minecraft:cow").expect("a cow is not skipped");
        assert_eq!(cow.stuck, SPIKES_STUCK);
        assert_eq!(cow.stuck, [0.55, 0.20, 0.55]);
        assert_eq!(cow.damage, SPIKES_DAMAGE);
        assert_eq!(cow.damage, 2.0);
        // Only the item type is skipped: not only living entities, not only mobs.
        for kind in [
            "minecraft:player",
            "minecraft:experience_orb",
            "minecraft:arrow",
        ] {
            assert_eq!(
                spike_contact(kind),
                Some(SpikeContact {
                    stuck: SPIKES_STUCK,
                    damage: SPIKES_DAMAGE,
                }),
                "{kind}"
            );
        }
    }

    #[test]
    fn the_spikes_anchor_is_the_block_behind_its_facing() {
        // state.getValue(FACING).getOpposite(): up is below, north is south (+z),
        // east is west (-x).
        assert_eq!(spike_anchor("up"), Some([0, -1, 0]));
        assert_eq!(spike_anchor("down"), Some([0, 1, 0]));
        assert_eq!(spike_anchor("north"), Some([0, 0, 1]));
        assert_eq!(spike_anchor("south"), Some([0, 0, -1]));
        assert_eq!(spike_anchor("east"), Some([-1, 0, 0]));
        assert_eq!(spike_anchor("west"), Some([1, 0, 0]));
        assert_eq!(spike_anchor("sideways"), None, "not a facing the block has");
    }

    #[test]
    fn the_spikes_retracts_only_when_the_block_behind_is_air() {
        // BlockState.isAir(): the three air states, and nothing else.
        for air in ["minecraft:air", "minecraft:cave_air", "minecraft:void_air"] {
            assert!(spike_retracts(air), "{air} is air");
        }
        for solid in ["minecraft:stone", "minecraft:water", "neovitae:spikes"] {
            assert!(!spike_retracts(solid), "{solid} is not air");
        }
    }

    #[test]
    fn the_spike_traps_front_is_the_block_it_faces() {
        // pos.relative(FACING): the facing itself, the opposite of the spikes'
        // anchor.
        assert_eq!(trap_front("up"), Some([0, 1, 0]));
        assert_eq!(trap_front("down"), Some([0, -1, 0]));
        assert_eq!(trap_front("north"), Some([0, 0, -1]));
        assert_eq!(trap_front("south"), Some([0, 0, 1]));
        assert_eq!(trap_front("east"), Some([1, 0, 0]));
        assert_eq!(trap_front("west"), Some([-1, 0, 0]));
        assert_eq!(trap_front("sideways"), None, "not a facing the block has");
        for facing in ["up", "down", "north", "south", "east", "west"] {
            let front = trap_front(facing).expect("every facing has a front");
            let anchor = spike_anchor(facing).expect("every facing has an anchor");
            assert_eq!(front, [-anchor[0], -anchor[1], -anchor[2]], "{facing}");
        }
    }

    #[test]
    fn the_spike_trap_credits_the_sacrifice_value_scaled_by_its_multiplier() {
        // A cow: 25 EV a damage x 2.0 = 50, x 0.325 = 16.25 -> 16.
        assert_eq!(spike_trap_ev(25, None, 2.0), 16);
        // A chicken: 15 x 2.0 = 30, x 0.325 = 9.75 -> 9.
        assert_eq!(spike_trap_ev(15, None, 2.0), 9);
        // The default value is 25 EV a damage.
        assert_eq!(spike_trap_ev(DEFAULT_EV_PER_DAMAGE, None, 2.0), 16);
        // The cap applies before the multiplier: 500 x 10 = 5,000, capped at
        // 2,500, x 0.325 = 812.5 -> 812.
        assert_eq!(spike_trap_ev(500, Some(2500), 10.0), 812);
        // A one-damage hit: 25 x 0.325 = 8.125 -> 8.
        assert_eq!(spike_trap_ev(25, None, 1.0), 8);
        // Truncated to nothing: 2 x 1 = 2, x 0.325 = 0.65 -> 0.
        assert_eq!(spike_trap_ev(2, None, 1.0), 0);
    }

    #[test]
    fn a_landed_hit_queues_one_credit_and_a_zero_damage_hit_queues_nothing() {
        let contact = SpikeCredit {
            dimension: "minecraft:the_end".to_owned(),
            trap: [10, 101, 0],
            kind: "minecraft:cow".to_owned(),
        };
        let mut tally = SpikeTally::default();
        tally.contact(7, contact.clone());
        assert_eq!(tally.queued(), 0, "a contact alone is not a credit");
        assert!(
            !tally.landed(7, 0.0),
            "a hit that took no health credits nothing"
        );
        assert!(
            tally.landed(7, 2.0),
            "the hit the marked contact queued landed"
        );
        assert_eq!(tally.queued(), 1);
        assert!(!tally.landed(7, 2.0), "one contact credits once");
        assert_eq!(tally.queued(), 1);
        // An entity no contact marked is not the spikes' hit.
        assert!(!tally.landed(9, 2.0));
        // The last contact before the hit is the one credited.
        let mut earlier = contact.clone();
        earlier.trap = [11, 101, 0];
        tally.contact(11, earlier);
        tally.contact(11, contact);
        assert!(tally.landed(11, 2.0));
        let drained = tally.drain_near("minecraft:the_end", [10, 101, 0]);
        assert_eq!(drained[1].trap, [10, 101, 0], "the last contact wins");
    }

    #[test]
    fn the_altar_takes_only_the_credits_inside_the_traps_sixteen_block_box() {
        // betweenClosed(-16, 16) includes 16 on every axis.
        assert!(in_trap_range([0, 0, 0], [16, 16, 16]));
        assert!(in_trap_range([0, 0, 0], [-16, -16, -16]));
        assert!(!in_trap_range([0, 0, 0], [17, 0, 0]));
        assert!(!in_trap_range([0, 0, 0], [0, 0, -17]));

        let contact = |trap| SpikeCredit {
            dimension: "minecraft:the_end".to_owned(),
            trap,
            kind: "minecraft:cow".to_owned(),
        };
        let mut tally = SpikeTally::default();
        for (entity, trap) in [
            (1, [10, 101, 0]),
            (2, [26, 117, 0]),
            (3, [27, 101, 0]),
            (4, [10, 101, -16]),
        ] {
            tally.contact(entity, contact(trap));
            assert!(tally.landed(entity, 2.0), "{entity}");
        }
        let near = tally.drain_near("minecraft:the_end", [10, 101, 0]);
        assert_eq!(near.len(), 3, "16 is inside on every axis, 17 outside");
        assert_eq!(near[0].trap, [10, 101, 0]);
        assert_eq!(near[1].trap, [26, 117, 0]);
        assert_eq!(near[2].trap, [10, 101, -16]);
        assert_eq!(tally.queued(), 1, "the trap 17 blocks away is left queued");
        // Another dimension takes none.
        assert!(
            tally
                .drain_near("minecraft:overworld", [10, 101, 0])
                .is_empty()
        );
        assert_eq!(tally.queued(), 1);
        let far = tally.drain_near("minecraft:the_end", [27, 101, 0]);
        assert_eq!(far.len(), 1);
        assert_eq!(far[0].trap, [27, 101, 0]);
        assert_eq!(tally.queued(), 0);
    }

    #[test]
    fn a_sacrifice_credits_the_altar_as_its_own_ev() {
        let mut altar = Altar::new();
        altar.set_structure(0, RuneStats::NONE);
        assert_eq!(altar.add_sacrifice(16), 16);
        assert_eq!(altar.lp, 16);
        // The overflow goes to the reserve, as addSacrificeEV does.
        altar.lp = altar.capacity();
        assert_eq!(altar.add_sacrifice(100), 100);
        assert_eq!(altar.lp, altar.capacity());
        assert_eq!(altar.reserve, 100);
        // Nothing is credited when there is no room anywhere.
        altar.reserve = altar.reserve_capacity();
        assert_eq!(altar.add_sacrifice(100), 0);
    }
}

#[cfg(test)]
mod lantern_tests {
    use super::*;

    #[test]
    fn a_lantern_wards_non_monster_spawns_within_sixteen_manhattan() {
        // BloodLanternSpawnHandler.onFinalizeSpawn: RADIUS 16, Manhattan
        // (Math.abs(dx) + Math.abs(dy) + Math.abs(dz)), a monster or a
        // chunk-generation spawn skipped.
        let lantern = [[0, 64, 0]];
        assert_eq!(manhattan([1, 2, 3], [-4, 6, 3]), 9);
        // Exactly 16 blocks still wards (the Java test is `> RADIUS`).
        assert!(spawn_warded(false, false, [16, 64, 0], lantern));
        assert!(!spawn_warded(false, false, [17, 64, 0], lantern));
        // Manhattan, not Euclidean: [9, 72, 0] is 11.4 blocks away but 17 by
        // Manhattan, and [8, 72, 0] is exactly 16.
        assert!(spawn_warded(false, false, [8, 72, 0], lantern));
        assert!(!spawn_warded(false, false, [9, 72, 0], lantern));
        // A monster and a chunk-generation animal are never warded.
        assert!(!spawn_warded(true, false, [1, 64, 0], lantern));
        assert!(!spawn_warded(false, true, [1, 64, 0], lantern));
        // No lantern, no warding.
        assert!(!spawn_warded(false, false, [1, 64, 0], []));
        assert_eq!(LANTERN_WARD_RADIUS, 16);
    }

    #[test]
    fn the_lantern_index_scans_chunks_and_updates_on_place_and_invalidate() {
        // BloodLanternSpawnHandler.LanternIndex: a chunk is scanned once, a
        // placed lantern joins at once, and a chunk load/unload forgets it.
        let mut index = LanternIndex::new();
        assert_eq!(LanternIndex::chunk_of([-1, 64, 15]), [-1, 0]);
        assert!(!index.indexed([0, 0]));
        index.put_chunk([0, 0], vec![[1, 64, 1]]);
        assert!(index.indexed([0, 0]));
        // A placement in a not-yet-scanned chunk is visible before the scan.
        index.add([20, 70, 3]);
        assert!(!index.indexed(LanternIndex::chunk_of([20, 70, 3])));
        // The 3x3 chunks around the center are searched, radius included.
        assert_eq!(
            index.near([1, 64, 1], LANTERN_WARD_RADIUS),
            vec![[1, 64, 1]]
        );
        assert_eq!(
            index.near([16, 64, 1], LANTERN_WARD_RADIUS),
            vec![[1, 64, 1], [20, 70, 3]]
        );
        // The radius is Manhattan and inclusive: 16 is in, 17 is out.
        let mut boundary = LanternIndex::new();
        boundary.put_chunk([0, 0], vec![[0, 64, 0]]);
        assert_eq!(
            boundary.near([0, 64, 16], LANTERN_WARD_RADIUS),
            vec![[0, 64, 0]]
        );
        assert!(boundary.near([0, 64, 17], LANTERN_WARD_RADIUS).is_empty());
        // A chunk unload forgets the chunk until it is scanned again.
        index.invalidate([0, 0]);
        assert!(!index.indexed([0, 0]));
        assert!(index.near([1, 64, 1], LANTERN_WARD_RADIUS).is_empty());
        index.put_chunk([0, 0], vec![[1, 64, 1], [2, 64, 1]]);
        assert_eq!(
            index.near([1, 64, 1], LANTERN_WARD_RADIUS),
            vec![[1, 64, 1], [2, 64, 1]]
        );
    }

    #[test]
    fn a_demon_lantern_blocks_only_unpowered_in_a_loaded_area() {
        // BloodLanternSpawnHandler.hasBlockingLantern: a Demon Lantern is
        // accepted only when its weak-power area is loaded and
        // `!level.hasNeighborSignal(lantern)`; isLantern names both blocks.
        assert_eq!(lantern_kind(BLOOD_LANTERN), Some(LanternKind::Blood));
        assert_eq!(lantern_kind(DEMON_LANTERN), Some(LanternKind::Demon));
        assert_eq!(lantern_kind("minecraft:redstone_block"), None);
        assert!(lantern_blocks(LanternKind::Demon, true, false));
        assert!(!lantern_blocks(LanternKind::Demon, true, true));
        assert!(!lantern_blocks(LanternKind::Demon, false, false));
        assert!(!lantern_blocks(LanternKind::Demon, false, true));
    }

    #[test]
    fn a_blood_lantern_blocks_whatever_its_power() {
        // The Blood Lantern's branch has no power or chunk test upstream.
        for signal_area_loaded in [true, false] {
            for powered in [true, false] {
                assert!(lantern_blocks(
                    LanternKind::Blood,
                    signal_area_loaded,
                    powered
                ));
            }
        }
    }

    #[test]
    fn the_enhanced_teleposer_focus_recipe_needs_the_master_tier() {
        // recipe/ara_vitae/enhanced_teleposer_focus.json: one teleposer focus
        // in, neovitae:enhanced_teleposer_focus out (count 1), 10,000 LP at
        // 20 a tick - exactly 500 ticks - drain 10, minTier 3.
        let no_tags = |_: &str, _: &str| false;
        let recipe = recipe_for(TELEPOSER_FOCUS, 3, no_tags)
            .expect("the Enhanced Teleposer Focus recipe is carried");
        assert_eq!(recipe.id, "enhanced_teleposer_focus");
        assert_eq!(recipe.input, Ingredient::Item(TELEPOSER_FOCUS));
        assert_eq!(recipe.output, ENHANCED_TELEPOSER_FOCUS);
        assert_eq!(recipe.lp, 10_000);
        assert_eq!(recipe.craft_speed, 20);
        assert_eq!(recipe.drain_speed, 10);
        assert_eq!(recipe.min_tier, 3);
        // The minTier differential: the same focus matches nothing at the
        // mage tier, and an unrelated item is not a wildcard.
        assert!(recipe_for(TELEPOSER_FOCUS, 2, no_tags).is_none());
        assert!(recipe_for("minecraft:stone", 3, no_tags).is_none());
        let mut altar = Altar::new();
        altar.set_structure(3, RuneStats::NONE);
        altar.add_lp(10_000);
        let mut ticks = 0;
        loop {
            ticks += 1;
            match altar.craft_tick(Some(recipe), 1) {
                Craft::Done => break,
                Craft::Working => assert!(ticks < 1_000),
                Craft::Idle => panic!("the recipe went idle"),
            }
        }
        assert_eq!(ticks, 500, "10,000 LP at 20 a tick");
        assert_eq!((altar.lp, altar.progress), (0, 0));
        // The dry differential: with no LP the same recipe bleeds 10 a tick.
        let mut dry = Altar::new();
        dry.set_structure(3, RuneStats::NONE);
        dry.add_lp(45);
        for _ in 0..3 {
            assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        }
        assert_eq!((dry.lp, dry.progress), (0, 45));
        assert_eq!(dry.craft_tick(Some(recipe), 1), Craft::Working);
        assert_eq!(dry.progress, 35, "drain 10 a tick");
    }
}
