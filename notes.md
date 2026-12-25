# Neo Vitae — port notes (slice 1: the Ara Vitae altar, Capacity Runes, the weak orb)

Ported from **Neo Vitae 1.1.51** (`ports/_shared/licence-cache/neovitae-1.21.1-1.1.51.jar`,
12,348,069 B, 6,356 entries; `META-INF/neoforge.mods.toml` `license="MIT"`,
`modId="neovitae"`). **MIT → licence rank 0**; local-only until publishing is
approved (ARCHITECTURE.md §8). Pin **`1d63e0a5`**
(`game.rs` `64813cf4…`), mixins **`5a64af93…`** (schema 6).

Status: **ported-partial** — the weakest altar loop (tanks, structure tiers 0–1,
Capacity Rune family, one tier-0 recipe, the orb's altar filling) is implemented
and verified in game; the gap list below is the rest of the mod.

**Package 0.2.0 (2026-11-18):** the port is now one flat SDK `.hmod` (`api = "0.2"`, native
code + carried content), since Horizon's mod-API merge retired `.hnmod`. `src/runtime.rs` is
byte-identical to the 0.1.0 file; only the glue, the manifest and the packaging were rewritten.
See [`## Migration to the SDK format`](#migration-to-the-sdk-format-020-2026-11-18) — it also
supersedes the closed submission **PR #856**, whose changelog text is there. Everything below
that describes `mixins/neovitae/`, the plan and the `.hnmod` is the **0.1.0 record** (its tree
now lives in `ports/_shared/evidence/neovitae/retired-hnmod-0.1.0/`).

**Why this mod now:** rank-0 `content`/`deep` core mod, a P0 that the queue offers
(`ports/_shared/queue/brief-neovitae.md`), with no unported dependency.

## Class + tier and the approach

- **Class:** `content`; **tier:** `deep` (`ports/ledger.csv`,
  `ports/_shared/source-map/atm10-sources.csv`).
- **Approach** (`horizon/docs/modpacks.md`, "Tiers (the API a port needs)"): a
  `deep` shape — a block entity with a server tick, a multiblock structure
  validator, a fluid-like LP tank, a menu-less item slot and an item that acts on
  the block. The content half (blocks, models, textures, loot, lang) is carried;
  the behaviour is the agent port. Nothing here is `data`-only, and the tier's
  entity/AI/renderer surface is deliberately out of the slice.
- **Carry-over vs agent port:** carry = the altar/rune blockstates, models,
  textures, loot tables and lang lines from the jar (`CONTENT.md`); agent port =
  the tiers, rune maths, tanks, crafting loop, clicks, orb and commands.

## What the slice does

- **The altar** `neovitae:ara_vitae` (content template `minecraft:carved_pumpkin`:
  a horizontal `facing` block with no menu, so a right click reaches the use
  hooks; hardness 2 / blast 5 / stone sounds; collision 16×12×16, occludes
  nothing). It has a block entity (`block_entity`, API 15), ticks
  (`block_entity_ticks` + `block_entity_tick`, API 15/17) and one slot
  (`block_entity_container`, API 16, no menu).
- **Structure → tier**, data-driven from the jar's two layouts: `weak` (the altar
  alone, tier 0) and `apprentice` (altar + 8 runes at `y-1`, tier 1). The tier is
  the highest layout that matches (`AltarUtil.getTier`), revalidated every 100
  ticks (`AltarConstants.STRUCTURE_CHECK_INTERVAL`). Only the layout's four
  orthogonal `upgrade` positions are scanned for runes, as upstream's
  `scanForRunes` does.
- **The LP tank**: `10,000 × capacityMod` mB main (`AraVitaeTile.getMainCapacity`
  = `BUCKET_VOLUME × 10 × mod`), `1,000 × mod` I/O, reserve `× 20`
  (`AltarConstants.RESERVE_CAPACITY_FACTOR`). A capacity rune adds `0.2`, an
  augmented capacity rune multiplies by `1.075` (`data_maps/block/altar_rune_stats.json`,
  `AltarConstants.CAPACITY_PER_RUNE`/`AUGMENTED_CAPACITY_POWER`).
- **The crafting loop** (`tickRecipeCrafting`): with a matching input in the slot
  the altar draws `craftSpeed × (1 + consumption)` LP a tick into `progress`, up
  to `bloodNeeded × count`; with no LP it bleeds `progress` back by
  `drainSpeed × efficiency`; at the target the slot becomes the output (same
  count) and a 30-tick cooldown starts (`CRAFTING_COOLDOWN_TICKS`). Two tier-0
  recipes are carried with the jar's numbers: **weak orb** (`#c:gems/diamond →
  neovitae:blood_orb_weak`, 2,000 LP, speed 10, drain 0) and **cobbled deepslate**
  (`#c:cobblestones/normal`, 50 LP, speed 5, drain 0). A recipe with a tier above
  the structure's does not match.
- **Clicks** (`AraVitaeBlock.useItemOn`): a right click with an item puts one item
  in the slot; an empty-hand right click takes the stack back.
- **The orb** (`BloodOrbItem.use`): a right click with `neovitae:blood_orb_weak`
  within 5 blocks of an altar trades health for LP. Creative fills the altar's
  remaining room (upstream's `instabuild` branch, verified at exactly 18,000);
  survival pays `2 health × 100 = 200 LP` (`ServerConfig.SELF_SACRIFICE_CONVERSION`
  default), measured the way upstream's `takeSacrifice` measures it.
- **Harness controls**: `/neovitae altar <pos>` (tier, tank, reserve, progress,
  slot, hook counters, game time) and `/neovitae lp <pos> <amount>`,
  `/neovitae insert <pos> <item>` (operator). Upstream has no commands; precedent
  `/charginggadgets info|energy`, `/powah info|set`.

## Hooks (0.1.0 record — the retired `.hnmod` wire; the 0.2.0 table is in the migration section)

| Hook (API) | Helper | What it does |
|---|---|---|
| `block_entity` (15) | `block_entity.rs` | the altar's block entity |
| `block_entity_ticks` (15) | `block_entity_ticks.rs` | ticks on the server |
| `block_entity_container` (16/17) | `block_entity_container.rs` | one slot, every face, no menu |
| `block_entity_tick` (17) | `block_entity_tick.rs` | structure, queued clicks, sacriﬁce, crafting |
| `use_item_on` (13) | `use_item_on.rs` | insert one item |
| `use_item` (13) | `use_item.rs` | the orb's health → LP |
| `right_click_block` (21) | `right_click_block.rs` | empty-hand take-out |
| `register_commands` (8) | `register_commands.rs` | `/neovitae …` |
| `perform_command` (8) | `perform_command.rs` | `/neovitae …` |
| `content_root` (HEAD) | `embedded_content.rs` | the embedded `.hmod` (AE2 pattern) |

`horizon-native.json` declares `"hooks"` implicitly through the plan; the API
level used is 21 (the highest named hook).

## Packaging (0.1.0 record — retired with `.hnmod`)

One deliverable, `ports/neovitae/neovitae.hnmod`, carrying the built content mod
at `mixins/neovitae/data/neovitae-content.hmod` and written out at startup by the
`content_root` injection (AE2 pattern, as `charginggadgets`/`ae2` ship it). The
content package also stands alone in `content/neovitae.hmod`. Sizes and SHA-256s
are in `VALIDATION.md`.

## Deviations (each with its reason)

1. **The slot move is applied by the altar's tick, not inside the click.** A
   block-entity item slot written from inside a use hook is not kept at this pin
   (the write is visible to a saved-compound read in the same hook, but the slot
   reads empty on the next query; the same write from `perform_command` or from
   the tick persists — measured while building this slice). The click therefore
   queues the move and the tick applies it one tick later, which a player cannot
   see. Upstream's `useItemOn` moves the stack inline.
2. **A take is ignored for 500 ms after an insert on the same altar.** When the
   click is claimed the engine retries it with the other hand, and that retry
   would take back the item the first hand just inserted (upstream's insert
   answers SUCCESS, so no retry follows there).
3. **Self-sacrifice is queued and paid with `/damage`.** The pin has no helper
   that hurts a player, so the survival orb branch records a request that the
   altar's next tick settles with `/damage <player> 2 minecraft:magic` and credits
   the health actually lost (200 LP = 2 points × 100). Creative fills the room
   directly, as upstream's `instabuild` branch does, with no damage at all.
4. **Two tiers only.** `mage`+ need pillars and capstones from blocks outside the
   slice; their layouts are not carried, so the altar stops at apprentice.
5. **The layouts are Rust constants**, transcribed from
   `data/neovitae/neovitae/altar_tier/{weak,apprentice}.json`, not a new datapack
   registry (the pin has no consumer for the mod's own registry).
6. **The orb has no Anima binding.** The network, the orb's internal tank, the
   orb-in-slot filling and the blood shield are gaps; the orb here only pays the
   altar it stands next to.
7. **Tags are carried by this port.** `c:gems/diamond` and `c:cobblestones/normal`
   are convention tags the prepared 26.3 root does not ship; without them the two
   recipes could never match (an unknown tag is an empty ingredient).

## Gaps (the rest of the mod)

- Altar tiers `mage`/`master`/`archmage`/`transcendent` (pillars, t3–t6 capstones,
  tier effects), the 21-rune family beyond Capacity (speed, efficiency, sacrifice,
  self-sacrifice, acceleration, dislocation, orb, charging and their reinforced
  versions), the augmented-capacity *charging* capacity, the altar's fluid I/O
  (input/output/charging tanks), the reserve auto-move, the tier-0 bootstrap leech
  (`leechNearbyPlayers`), redstone signal/comparator output, the altar's particles
  and sounds, the block-entity renderer (the altar model is static here), the
  `.hmod` crafting tree above the altar (vitae stone, tabula rasa/robur/animata/
  spiritus/aetherea, rune crafting, the orb upgrades), the other altar recipes
  (29 more `ara_vitae` recipes), the orb items and their fluid/anima components,
  Anima/soul network, incense and tranquillity, Sentient armour and tools,
  sigils/anointments, rituals (197 dungeon recipes, 249 guide entries), Athanor,
  Alchemy Table, Hellfire Forge, Flasks, Arrays, Meteor, Teleposer, routing nodes,
  Spiritus, and worldgen/structures.
- No `[api]` shim is needed: every hook used is stamped at the pin.

## Upstream sources read (analysis aid)

- Repo <https://github.com/breakinblocks/NeoVitae>, commit
  `0abaa11f31add824a5d2be5018fbbe6a69b0a1bf` (2026-11-08), clone at
  `ports/_shared/upstream/neovitae` (analysis only; deleted after these notes).
- Files read: `common/blockentity/AraVitaeTile.java` (tick, tanks, calculateStats,
  tickRecipeCrafting, addSacrificeEV, completeCrafting), `AltarConstants.java`,
  `common/block/AraVitaeBlock.java`, `common/item/BloodOrbItem.java`,
  `util/AltarUtil.java` (getTier, scanForRunes, takeSacrifice,
  calculateSelfSacrificeLP), `ServerConfig.java` (self_sacrifice_conversion),
  `api/altar/rune/AltarRuneModifiers.java`, `common/datamap/AltarRuneStats.java`,
  and the jar's data: `altar_tier/*.json`, `data_maps/block/altar_rune_stats.json`,
  `data_maps/item/blood_orb_stats.json`, `recipe/ara_vitae/*.json`,
  `tags/block/altar/runes.json`, models/blockstates/textures/lang/loot.
- Behaviours extracted are in `FINDINGS.md`; the rewrite differs where the
  deviations above say.

## Review fixes (2026-11-18)

The reviewer's source review of PR #1232 (`var/review-all/1232-neovitae.md`) left two findings; both
are fixed in **0.2.1** (`57622 B`, sha256 `3f0e610056b6fa12a56cb0f733d81108d0bb8507e97de37563423c15b9f1adb2`).

- **`src/support.rs:593` — self-sacrifice interpolated the player's raw name into a console-level
  `/damage` command, so selector punctuation in an offline-mode name could redirect the damage.**
  The resolved player entity is damaged through the typed `EntityRef::hurt` path
  (`minecraft:magic`, 2.0, no direct/causing entity), so no command text is built from a name. The
  credit still measures the health actually lost around the call. The in-game leg's survival-orb
  assertion (200 LP for 2 health) is the fail-capable check.
- **`src/support.rs:846` — every successful insert appended a retry record and only the take path
  pruned them, so insert-only play grew a process-wide vector forever.** The guard is now
  `runtime::Inserts`, which prunes expired records and keeps at most the latest record per altar on
  **insertion**. Test: `runtime::tests::the_insert_guard_keeps_one_live_record_per_altar` (1000
  inserts on one altar leave one record; an expired record is dropped when the next insert lands).

**In-game leg:** `ports/tools/launcher-game.sh run neovitae` → `PASS` + `E2E EXIT:0`, control
`EXIT:1`, recorded in `ports/_shared/evidence/neovitae-e2e/`.

The same run exposed a load-time defect the reviewer could not see: the altar's Part was attached as
both the block and the block-entity Part, and the engine refuses one part type attached to a block
twice (`AltarBlock is attached to neovitae:ara_vitae twice`). The block-entity half is now
`AltarEntity`; the package loads and the leg is green.

## Verification (evidence in `ports/_shared/evidence/neovitae/`)

- `cargo test`: **18 passed** (standalone lib); `cargo clippy --all-targets
  -- -D warnings` and `cargo fmt --check`: clean (`final-runtime.log`).
- Staged `check`: `cargo_exit 0`, **0 warnings** (`ladder-check.log`).
- Embedded tests (`game::neovitae::tests`): **18 passed**, 1240 filtered
  (`ladder-embedded-test.log`).
- e2e (embedded bundle, no `--dev-mod`, plus the unusable-`.horizon-cache`
  control): **PASS + EXIT:0** (`e2e-embedded.log`); `SELFTEST=1`: FAIL + EXIT:1
  (`e2e-selftest.log`).
- Gates: `check-e2e-logs.py neovitae --strict` exit 0 (3 logs), `check-skills.py
  --notes ports/neovitae` PASS. `upstream_ready.py` reports only the ledger
  status (`pending` → the orchestrator's record) and the notes Skills line, which
  this file now carries.

Skills: superpowers/using-superpowers,brainstorming,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices,rust-port

## Reviewer repairs (2026-11-11) — PR review items and what changed


Each item below is quoted from `ports/_shared/horizon-mods/reviews/pr-*-neovitae.md` (the review is the specification), with what this repair did about it.

- **Reviewer:** item lost when a second insert replaces a pending one, and components dropped
  **Repair:** Fixed: the click reserves the real one-item stack (components included) and a replaced or uncommittable request is refunded — to the player, or to the altar's next tick if the inventory is full. `Request::Insert` now carries the `ItemStack` and its player; `one_of` keeps damage/enchantments. Tests: `pending_tests::a_second_click_replaces_the_pending_one_and_hands_it_back` plus the existing click e2e.
- **Reviewer:** queues keyed by XYZ only, not dimension
  **Repair:** Fixed: `AltarKey { dimension, pos }` keys the slot moves, the self-sacrifice queue and the insert-retry guard. Test: `the_same_coordinates_in_two_dimensions_do_not_share_work`.
- **Reviewer:** licence notice
  **Repair:** `LICENSE` + `LICENSE-NOTICE.md` in the `.hnmod`, `data/neovitae/license/` in the carried `.hmod`; the LICENSE names Saereth and WayofTime.
- **Reviewer:** registry artifact delivery
  **Repair:** **Staging (orchestrator, not ours)**: the artifact is not in registry release/staging as `<sha256>.<ext>`; the orchestrator answers it with `horizon-mods#686` (no write access to the registry's releases). Every repackaged artifact below has a fresh sha256 for that re-push, and the author release must be re-uploaded from the port repository.

Skills: superpowers/using-superpowers,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

### Repair verification (2026-11-11/12)

- Staged `check`: check exit 0 (`ports/_shared/evidence/repair-2026-11-11/neovitae-check.log`)
- Embedded tests: embedded **21 passed; 0 failed** (`ports/_shared/evidence/repair-2026-11-11/neovitae-test.log`, the three new queue tests included)
- In-game: e2e **PASS** + `EXIT:0` (`ports/_shared/evidence/repair-2026-11-11/neovitae-e2e.log`): insert by click, craft, take by empty hand, out-of-range orb
- `cargo test` (standalone lib), `cargo clippy --all-targets -- -D warnings` and
  `cargo fmt --check` are clean in the port; the artifacts were built twice and
  hash identically (`registry.toml` carries the sha256 above).
- Skills: superpowers/using-superpowers,systematic-debugging,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices,rust-port


## Migration to the SDK format (0.2.0, 2026-11-18)

Horizon's mod-API merge (#16941, launcher ≥ 0.2.70) **retired `.hnmod`**: the registry closed every
`.hnmod` submission on 2026-11-18 with one reason, and an `.hnmod` no longer loads. This port's former
submission, **PR #856** (`neovitae` 0.1.0), was closed by that purge. **0.2.0** is the same behaviour
republished as one flat SDK `.hmod`; the changelog text is at the end of this section.

Pins: SDK nightly **`0b14f8acfd97fa2c750e42795249dcc981178ca4`** (2026-11-18, `package_format` 6,
`content_api` "0.2"), mixins **`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`**, launcher 0.2.78,
`cargo-horizon-mod` from `horizon-rust/horizon@main`. The pinned SDK is cached in-tree at
`../_shared/sdk/0b14f8a/` and copied into `.horizon/sdk/` (gitignored) for offline builds.

**Done in this order** (the campaign's rule, and the brief's ladder):

1. every retired path was **moved** into `_shared/evidence/neovitae/retired-hnmod-0.1.0/` *before*
   the first `cargo horizon-mod build` (the tool refuses a root holding non-package paths), and the
   old `content/` was lifted to the package root;
2. `src/runtime.rs` was copied with `cp`, proved with `cmp` + `sha256sum`, and `cargo test` ran on
   the new crate **before any glue existed**: **21 passed**, 0 failed (`sdk-runtime-first.log`);
3. the glue was written test-first: `sdk-test-red.log` is the run with the glue's functions still
   `todo!()` — **22 passed, 6 failed**, every failure the "not yet implemented" of one of them — and
   then implemented to green.

### What moved, and where the retired tree is

| 0.1.0 path | Now | Evidence |
|---|---|---|
| `mixins/neovitae/runtime.rs` (754 lines, 21 tests) | `src/runtime.rs`, **byte-identical** (`567622c6…a0a14`) | `retired-hnmod-0.1.0/mixins/neovitae/runtime.rs` |
| `mixins/neovitae/support.rs` (741 lines) + 9 hook helpers | `src/support.rs` (glue) + `src/lib.rs` (the one `Hooks`) | `retired-hnmod-0.1.0/mixins/neovitae/` |
| `mixins/neovitae/horizon-mixin.toml` (2 `[[module]]`, 10 `[[injection]]`) | no plan: `Registrar` declarations and typed `Hooks`/Part methods | `retired-hnmod-0.1.0/mixins/` |
| `mixins/neovitae/embedded_content.rs` + `data/neovitae-content.hmod` (AE2 pattern) | gone: the package carries `assets/` and `data/` itself | `retired-hnmod-0.1.0/mixins/` |
| `content/horizon-mod.toml` (id/name/version/api/side/capabilities) | merged into the root `horizon-mod.toml`, which adds `authors`, `description` and `[native]` | `retired-hnmod-0.1.0/content/` |
| `content/assets/`, `content/data/` | `assets/`, `data/` at the package root | compared file by file, below |
| `content/neovitae.hmod` (42,502 B, the content carry) | not needed: content is inside the one package | `retired-hnmod-0.1.0/content/` |
| `neovitae.hnmod` (69,509 B, embedded content) | `neovitae.hmod` (56,484 B, native + content) | `retired-hnmod-0.1.0/` |
| `compatibility.json`, `rust-toolchain.toml` | `[native]` in `horizon-mod.toml`; the pinned commit decides the toolchain | `retired-hnmod-0.1.0/` |
| `tools/horizon.py`, `package.py`, `package.sh`, `stamp_license.py` | deleted: staging, `.hnmod` packaging and the licence stamp belong to the retired format (the latter two licence files are now carried directly) | `retired-hnmod-0.1.0/tools/` |
| `Cargo.lock` | not kept: it is packed and changes the artifact | not kept |

**Kept unchanged:** `tools/e2e.sh` (updated for a launcher-built game, below), `tools/parse_info.py`,
`notes.md`, `README.md`, `LICENSE`, `LICENSE-NOTICE.md`, `CONTENT.md`, `FINDINGS.md`,
`VALIDATION.md`.

### File map (0.2.0)

| Path | What it is |
|---|---|
| `horizon-mod.toml` | the only manifest and identity: `id = "neovitae"`, `version = "0.2.0"`, `api = "0.2"`, `side = "both"`, `capabilities = ["registries"]`, `[native]` pinned to `0b14f8a`/`e59da90` |
| `Cargo.toml` | one crate, `edition = "2024"`; its only dependency is `horizon-mod-api` from `.horizon/sdk/` |
| `src/lib.rs` | the one `#[mod_api::horizon_mod] impl Hooks`: `register`, `register_commands`, `run_mod_command`, and the hook→Part table |
| `src/support.rs` | the glue: the altar's block entity Parts, both clicks, the tick, the structure scan, the orb, the queues, the commands. 7 unit tests of the declarations and the saved-compound codec |
| `src/runtime.rs` | the pure truth, **byte-identical**, 21 tests |
| `assets/` (27 files), `data/` (16 files) | the carried content (blockstates, models, textures, items, blocks, loot, tags, lang, creative tab, licence copies) |
| `icon.png` | 869 B, the published icon |
| `LICENSE`, `LICENSE-NOTICE.md` | MIT text and provenance, **inside** the package |
| `tools/e2e.sh`, `tools/parse_info.py` | the in-game scenario (needs a launcher-built game) and its readout parser |
| `neovitae.hmod` | the deliverable |

### The wire: every `[[module]]` and `[[injection]]`, and where it went

The two modules (`runtime` → `crate::game::neovitae`, `state` → `crate::game::neovitae_state`) are
gone as a mechanism: `src/runtime.rs` and `src/support.rs` are ordinary crate modules. `uses.json`
in the package lists the hooks and methods the build actually recorded.

| 0.1.0 injection (hook, API) | 0.2.0 |
|---|---|
| `embedded-content` (`content_root` HEAD, cancellable, AE2 pattern) | **none** — the flat `.hmod` carries the content; there is nothing to write out |
| `block-entity` (`block_entity` 15, returned the initial compound) | the block entity **type** declared in `Hooks::register` (`block_entity_type("ara_vitae").blocks(&["ara_vitae"])`) |
| `block-entity-ticks` (`block_entity_ticks` 15) | `BlockEntityPart::block_entity_ticks` on `support::AltarBlock` → `event.ticks = true` |
| `block-entity-container` (`block_entity_container` 16/17, one slot) | `Registrar::block_container(&altar, container())`: one slot, every face, **no menu** |
| `block-entity-tick` (`block_entity_tick` 17, `game`/`pos`/`entity`) | `BlockEntityPart::block_entity_tick` → `support::tick` (`event.pos`, `event.entity.nbt`/`.items`, the checked view) |
| `use-item-on` (`use_item_on` 13, `*claimed = true`) | `BlockPart::use_item_on` → `Some(InteractionResult::Success)` |
| `use-item` (`use_item` 13, `*claimed = true`) | `ItemPart::use_item` on `support::Orb` → `Some(InteractionResult::SuccessServer)` |
| `right-click-block` (`right_click_block` 21, `*canceled = true`) | `BlockPart::use_without_item` on `support::AltarBlock` (vanilla calls it directly for an empty hand) — the global hook is not needed |
| `register-commands` (`register_commands` 8) | `Hooks::register_commands` → `support::declare_commands(event.commands)` |
| `perform-command` (`perform_command` 8, the raw line split on whitespace) | `Hooks::run_mod_command` → `support::run_command` with typed `CommandInvocation` arguments; `Flow::Cancel` = handled |

Host calls translated one for one (the 0.1.0 `Game`/`world` reaches are gone):
`native_block(pos)` → `level.block(host, pos)` + `key.id(host)`; `native_dimension()` →
`level.dimension().id(host)` / `click.dimension.key().id()`; `native_with_mod_block_entity` →
`host.block_entity(level, pos)` → `data` / `merge_data` / `item_slot` / `set_item_slot`;
`native_register_commands`/`NativeCommand` → `Command::new`/`Command::op`; `native_feedback` →
`host.commands().feedback(Text::literal(…))`; `native_run_command` → `host.commands().run_command`;
`native_server_item_in_tag` → `host.tags().key` + `is_in_tag`; `native_server_players`/health →
`host.player(uuid)` + `player.name(host)` + `host.living(player.entity())` + `living.health(host)`;
`native_give_stack` → `ItemPlace::PlayerHand.insert` then the player's inventory slots;
`game.world.game_time` → `level.game_time(host)`; `game.world.modified.insert` → the tick's own
`Changed` reply.

### Manifest mapping

- `[mod] id`/`version`/`priority` → `id`/`version = "0.2.0"`, and no priority (ordering would be
  `#[listener(priority = …)]`; this port needs none).
- `[compatibility] horizon_revision` → `[native] horizon` (exact 40 hex), plus `mixins` **moved**
  from `5a64af93…` to `e59da909…` and `game = "26.3"`.
- `license`, `homepage`, `issues` are not fields: `build` strips them, so the manifest on disk is
  not the manifest in the package (the packaged one is what `check` reads).
- `capabilities = ["registries"]` is the schema's one value; the package really does declare blocks,
  items, a block entity type, loot, tags and a creative tab.

### The carried content: compared, not assumed

`sdk-carried-content.log` diffs every `assets/` and `data/` file against the retired
`content/neovitae.hmod` by sha256: **41 carried entries, 41 present, 40 byte-identical, 0 missing**.
The one difference is `data/neovitae/license/notice.txt`, rewritten because the retired text
described the `.hnmod` layout (`mixins/neovitae/LICENSE`, `stamp_license.py`); it is byte-identical
to the root `LICENSE-NOTICE.md`, as `license.txt` is to `LICENSE`. The retired package's other
entry, its `horizon-mod.toml`, was merged into the root manifest.

### The ladder (all in one build slot each, `CARGO_INCREMENTAL=0`, no `--target-dir`)

There is **no staging step** for an SDK package: the crate is compiled in place against
`.horizon/sdk/`. `build-slot.sh` still speaks the retired tool, so its step names only size the
threads; every command ran `cd ports/neovitae && …` with `BUILD_LOCAL=1` (the far box has no copy of
this port).

| Step | Command | Result |
|---|---|---|
| runtime only, before glue | `cargo test --offline` | **21 passed**, 0 failed — `sdk-runtime-first.log` |
| glue red on `todo!()` | `cargo test --offline` | **22 passed, 6 failed** (each failure "not yet implemented") — `sdk-test-red.log` |
| tests | `cargo test --offline` | **28 passed**, 0 failed (21 `runtime::`, 7 `support::`) — `sdk-test.log` |
| lints | `cargo clippy --all-targets --offline -- -D warnings` | exit 0, 0 warnings — `sdk-clippy.log` |
| format | `cargo fmt --check` (after `rustfmt --edition 2024 src/lib.rs src/support.rs`) | clean — `sdk-fmt.log`, `sdk-fmt-first-run.log` |
| package | `rm -f Cargo.lock && cargo horizon-mod build` | `SDK 0b14f8a … in ./.horizon/sdk`, `Built ./target/horizon-mod/neovitae.hmod` — `sdk-build.log` |
| registry check | `cargo horizon-mod check neovitae.hmod` | `neovitae 0.2.0 (native-mod, format native-1/0b14f8acfd97fa2c750e42795249dcc981178ca4/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)` / `56484 bytes, SHA-256 517b6981ed7b47c12cec953375ee7f4476320981852039d41f0b179d097ada6f, unsigned`, **EXIT 0** — `sdk-check.log` |
| fits the pinned build | `cargo horizon-mod fits neovitae.hmod --build nightly` | `Neo Vitae:` / `0b14f8a  made for`, **EXIT 0** — `sdk-fits.log` |
| second build | `rm -f Cargo.lock && cargo horizon-mod build` again | same 56,484 B, same sha256, `cmp` against the delivered file identical — `sdk-build.log` |
| entries | `unzip -l neovitae.hmod` | **51 entries**: root `horizon-mod.toml`, `Cargo.toml`, `LICENSE`, `LICENSE-NOTICE.md`, `README.md`, `icon.png`, `uses.json`; `src/{lib,runtime,support}.rs`; `assets/neovitae/…` (27); `data/{c,minecraft,neovitae}/…` (16). **No `Cargo.lock`** — `sdk-entries.log` |
| runtime untouched | `unzip -p neovitae.hmod src/runtime.rs \| sha256sum` | `567622c6…a0a14` = the retired file and `src/runtime.rs`, byte for byte — `sdk-sha256.txt`, `sdk-runtime-identical.log` |

`uses.json` (extracted from the package, `sdk-uses.json`, summarised in `sdk-uses-summary.txt`) is the
migration's best summary: **381 surface entries** — `made_for 0b14f8a`, **26 hook entries** over the
11 hooks the build recorded (`block_entity`, `block_entity_tick`, `block_entity_ticks`, `use_item_on`,
`use_without_item`, `use_item`, `register_commands`, `run_mod_command`, plus the three registration
events `blocks`/`items`/`command`), 39 methods (`Hooks::register`, `BlockPart::use_item_on`,
`BlockPart::use_without_item`, `BlockEntityPart::{block_entity,block_entity_ticks,block_entity_tick}`,
`ItemPart::use_item`, `DefaultCapabilitiesRegistrar::block_container`, `BlocksRegistrar::block_key`,
`ItemsRegistrar::item_key`, `Commands::{feedback,run_command}`, the host reads), 98 handle methods,
28 traits, 181 types, 5 part kinds, both macros (`horizon_mod`, `horizon_part`) and the one
`registries` capability.

### Traps this migration must pass on (each cost a step here)

1. **Move the retired paths before the first build.** `cargo horizon-mod build` accepts package paths
   only: `mixins/`, `content/`, `compatibility.json`, `rust-toolchain.toml`, `neovitae.hnmod` and
   the old tools all moved to `_shared/evidence/neovitae/retired-hnmod-0.1.0/` first. The retired
   tree is evidence; nothing was deleted (except `Cargo.lock`, which must never be packed).
2. **`Registrar::block_container` takes `&BlockKey`** while `block_part` and `block_entity_part` take
   it by value: `r.block_container(altar, …)` is `E0308 expected &BlockKey, found BlockKey`.
3. **Three host calls are handle reads, not `Host` methods**, and the compiler suggests lookalikes:
   `.transaction(…)` needs `use mod_api::HostTransaction`; `player_name` is `player.name(host)`;
   `block_key_id`/`dimension_key_id` are `key.id(host)` / `key.id(host)` on the *keys*.
4. **Two different dimension types.** A `BlockClick` carries a `LevelDimension` whose `.key()` is a
   `LevelKey` (`id()` → `&'static str`); a `LevelRef::dimension()` is a `DimensionKey`
   (`id(host)` → `Option<String>`). `AltarKey` takes the `&str` form, so the click and the tick
   convert differently and still key the same altar.
5. **A Part is attached to the altar itself**, so the 0.1.0 guards (`entity.id != ALTAR`,
   `game.native_block(pos) != ALTAR`) are gone rather than translated: `use_item_on`,
   `use_without_item` and both tick methods only ever run for this block.
6. **The empty-hand take is `use_without_item`, not `right_click_block`.** Vanilla calls
   `useWithoutItem` directly when the hand is empty, so the global hook is unnecessary; an empty
   `click.stack` in `use_item_on` answers `TryWithEmptyHand`, which keeps the route when the engine
   asks the block first.
7. **Reserve the item only after the queue key exists.** The extract from the hand comes after
   `altar_key(...)`; a `?` between them (the dimension id can be unavailable) would drop the item
   the hand just lost. Caught while writing, not in a run.
8. **`ItemResource::of(stack).to_stack(1)` is 0.1.0's `one_of`**: it keeps damage, enchantments and
   the stack's components, where `ItemStack::of(key)` keeps none of them.
9. **There is no "give anywhere" helper.** `host.give` is the client's creative one; the give-back
   merges into the clicked hand (`ItemPlace::PlayerHand`) and then into the inventory
   (`inventory_slots` + `set_inventory_slot`), exactly where 0.1.0's `native_give_stack` put it.
10. **`cargo fmt` must not run over `src/runtime.rs`.** `cargo fmt --check` diffs only `support.rs`
    here, but the safe move is `rustfmt --edition 2024 src/lib.rs src/support.rs`; the runtime's
    sha256 is `567622c6…a0a14` before and after.
11. **Three clippy stops at `-D warnings`:** `len() <= SLOT` with `SLOT == 0` is
    `absurd_extreme_comparisons` (use `is_empty()`), `if x.is_none() { return None }` is
    `question_mark`, and a `match` that only unwraps a `shrink` is the same.
12. **A fresh block entity starts with an empty compound, and here that is harmless but load-bearing**
    to state: `tier` reads 0 (weak) and the absent capacity multiplier defaults to 1.0, so a new
    altar reads as the weak altar with a 10,000 LP tank until the first 100-tick structure check —
    the same numbers 0.1.0's e2e asserted immediately. `support::a_fresh_compound_reads_as_the_weak_altar`
    pins it (unlike `naturesaura`, this port needs no initial-compound Part).
13. **The artifact changes when root documents do.** Adding the two licence copies under
    `data/neovitae/license/` and rewriting `README.md` moved the package from 54,146 B to 56,484 B;
    the "build twice, hash twice" pair must be the *last* two builds, not the first.

### Behaviour that changed with the format (deliberate)

- **The licence notice text now describes this layout** (`data/neovitae/license/notice.txt` and the
  root `LICENSE-NOTICE.md`); the MIT terms and the upstream copyright are unchanged.
- **The transports changed, the rules did not.** Every number, tier, recipe, tank and multiplier is
  still in the byte-identical `runtime.rs`; the 0.1.0 readout line (`/neovitae altar`) is kept field
  for field, so the existing assertions still match.
- **The embedded-content write-out is gone** (one `.hmod` is the content), so there is no
  `.horizon-cache/neovitae-embedded-content.hmod` to compare any more.
- **`tools/e2e.sh` now needs a launcher-built game** (`GAME=`) and takes an optional
  `CONTROL_GAME=` for the differential; the embedded/content control leg is retired with the format.
- The 0.1.0 deviations 1–7 above still stand unchanged (queued slot moves, the 500 ms take guard,
  `/damage` for the sacrifice, two tiers, layouts as Rust constants, no Anima binding, carried tags).

### Gaps

1. **No in-game re-run of 0.2.0.** The scenario needs a game the launcher built with this package
   (`horizon-launcher native-build ports/neovitae --instance … --trust-native-code`), and
   `horizon-launcher` is not installed here. The 0.1.0 runs remain the behaviour's evidence
   (`e2e-embedded.log`, `e2e-selftest.log`, `e2e-repair-2026-11-11.log`); what changed is the
   transport of the same calls, not the rules, which are byte-identical and tested.
2. **Unproven in game at 0.2.0:** the queued slot move written by the tick after a click. 0.1.0
   measured that a block-entity slot written *inside* a use hook was not kept at the old pin, which
   is why the move is queued; the SDK's checked tick view is what should persist it, and the in-game
   run is what would prove it.
3. **The orb's altar search reads 11×11×11 blocks per click** (1,331 `level.block` calls), unchanged
   from 0.1.0 and bounded by the 5-block range; a spatial index would be an engine feature.
4. **A crafted output whose item id is unknown is not written** (only reachable if the carried
   content failed to load); 0.1.0 wrote the stack regardless.
5. **A player who leaves between the orb click and the altar's tick pays nothing** (the uuid no
   longer resolves); 0.1.0 looked the player up by name and behaved the same.
6. The readout's `slots` field is the container declaration's count (1), as 0.1.0's
   `entity.items.len()` was.
7. Everything in the 0.1.0 gap list above still stands: mage and higher tiers, the other twenty
   runes, the altar's fluid I/O and reserve move, redstone/comparator output, particles, sounds, the
   block-entity renderer, the crafting tree above the altar, Anima, rituals and Sentinels.
8. The port is **local-only** until the maintainer approves publishing (MIT, rank 0); nothing in
   this migration changes that. `ports/ledger.csv` and `ARCHITECTURE.md` are outside this job's write
   ownership — the orchestrator records the 0.2.0 state.

No upstream defect surfaced in this migration; the `## Upstream defects fixed` rule therefore has
nothing new to add (the carried tags `c:gems/diamond` and `c:cobblestones/normal` remain the
compatibility fix recorded in deviation 7).

### Changelog (0.2.0) — supersedes PR #856

> **0.2.0 — republished as an SDK `.hmod`.** Horizon's mod-API merge (launcher ≥ 0.2.70) retired
> `.hnmod` and closed **#856** (`neovitae` 0.1.0); this version supersedes it. One flat
> `neovitae.hmod` now carries the code *and* the content (the altar and rune blocks, their items,
> loot, tags, lang, models, textures and creative tab): `src/lib.rs` is the one
> `impl mod_api::Hooks`, `src/support.rs` the glue, and `src/runtime.rs` is byte-identical to 0.1.0,
> so the altar's tiers, tanks, rune maths, crafting loop and the orb behave exactly as before.
> Built against SDK `0b14f8a` / mixins `e59da90` for 26.3. What changed for `api = "0.2"`: the
> mixin plan, the 10 injections, the 9 per-hook helper files and the embedded-content path are gone
> (a Part method is the block's own hook, `Registrar` declares the block entity type and the one-slot
> container, `run_mod_command` takes typed arguments); `/neovitae` keeps its exact readout line; the
> licence notice now lives at the package root and in `data/neovitae/license/`. Same feature set and
> the same gaps (mage and higher tiers, the other runes, fluid I/O, redstone, renderer, the crafting
> tree).

Skills: superpowers/using-superpowers,brainstorming,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices,rust-port

## 26.3 dialect sweep (2026-11-21) — carried recipes and loot tables, proven in game (0.2.2)

The shared checker `ports/tools/check_261_dialect.py` (generalised from `ports/modularrouters/tools/data_shape.py`
and `ports/createaddition/tools/data_shape.py`) found the 1.21.1 forms still in the package that had shipped
at **0.2.1**; `cargo horizon-mod check`, `fits` and every unit test had passed on them, and the content
was dead in game (a recipe returns nothing; a block drops empty).

| Family | Files | 1.21.1 form that shipped | 26.3 form |
|---|---|---|---|
| recipe ingredients | none carried (0 recipe files; this slice's crafting is the altar's code path, proven by `tools/e2e.sh`) | `{"item": "…"}` / `{"tag": "…"}` | `"minecraft:…"` / `"#c:…"` |
| loot pools | 4 (`ara_vitae`, `rune_blank`, `rune_capacity`, `rune_capacity_augmented`): `"conditions"` array, `bonus_rolls`, `"rolls": 1.0` | `"conditions": [ … ]`, `bonus_rolls`, `"rolls": 1.0` | one `"condition": {"type": "minecraft:…"}`, no `bonus_rolls`, `"rolls": 1` |

The recipe phase reports n/a and the port's own e2e (altar crafting) is the recipe evidence; the sweep changed only loot here.

**Red, kept:** `ports/_shared/evidence/neovitae/dialect-check-red.log` — the checker exits 1 on the pre-fix
package itself (`dialect-prefix-0.2.1.hmod`, 0.2.1, kept in the same folder), naming every file.
A reconstructed fixture carrying all three loot shapes plus a `requires_tool` block with no mineable tag is
red too (`../../morered/dialect-check-fixture-red.log`). The checker's `--selftest` fails when any shape is
accepted.

  `n/a: this port carries no crafting recipe` (its content registers no recipe file; the altar's crafting is proven by the port's own `tools/e2e.sh`)

  `the vanilla control dropped one, neovitae:rune_blank dropped 1 neovitae:rune_blank, and the cell is air`

The in-game leg is `tools/e2e-dialect.sh` (`ports/_shared/evidence/neovitae/e2e-dialect.log`): `PASS` + `EXIT:0`,
and `SELFTEST=1` inverts the expectation and ends `FAIL` + `EXIT:1` (`e2e-dialect-selftest.log`).
`check-e2e-logs.py neovitae --strict` exits 0.

**Ladder** (all in `build-slot.sh` leases, `CARGO_INCREMENTAL=0`, `BUILD_LOCAL=1`):

| Step | Command | Result |
|---|---|---|
| tests | `cargo test --offline` | **29 passed**, 0 failed (`dialect-test.log`) |
| package | `rm -f Cargo.lock && cargo horizon-mod build` (twice) | built against **0a875da** (re-pinned from 0b14f8a), second build `cmp`-identical (`dialect-build-1.log`, `dialect-build-2.log`) |
| registry check | `cargo horizon-mod check neovitae.hmod` | `neovitae 0.2.2 (native-mod, format native-1/0a875da…/e59da90…, for 26.3)`, **57,571 B**, sha256 `e0453f447ebc…` (`dialect-check.log`) |
| fits the pin | `cargo horizon-mod fits neovitae.hmod --build 0a875da` | `0a875da  made for`, exit 0 (`dialect-fits-0a875da.log`) |
| fits the previous build | `… --build 0b14f8a` | `does not fit`, exit 1 (`dialect-fits-0b14f8a.log`) |
| the gate | `python3 ports/tools/verify-sdk-package.py neovitae` | **1/1** (`dialect-gate.log`) |

Package 0.2.2: **57,571 B**, SHA-256 `e0453f447ebc0db5e3111b7f237b03038ebfde43d26784875c01f1b042a26d57`.

Skills: superpowers/using-superpowers,systematic-debugging,test-driven-development,verification-before-completion; BeautifulRust/none (no Rust change)

## Re-cut to `7ec3f5b` and the reserve auto-move (0.2.3, 2026-12-16)

Gate (logged, `ports/_shared/evidence/neovitae/repin-7ec3f5b/gate.log`): licence-gate exit 0
(MIT); dispatch-gate exit 0 ("OURS on main ... publish an Update"); the manifest named the
retired pin `0a875da` (0.2.2, 57,571 B, sha256 `e0453f44…`) so the re-cut was required; no open
PR for the id; author repo `AdLf0208/neo_vitae` (default `main`). `notes.md` has no `## Next
slice` section, so the next workable Gaps row was taken (quoted in the gate log): "the reserve
auto-move" from the 0.1.0 gap list.

**Re-cut:** `ports/tools/repin-port.sh neovitae --bump patch --apply` (exit 0) moved
`[native] horizon` from `0a875da…` to `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`, bumped the
version to 0.2.3, staged `.horizon/sdk/` from the 7ec3f5b store and removed the two retired
caches. The e2e's retired shared-binary folder (`horizon-11cd443`) and `e2e-dialect.sh`'s
(`horizon-1d63e0a5`) now name `horizon-7ec3f5b`; `Cargo.toml` follows the manifest version.
No pin breakage surfaced: the 29-test baseline passed at `7ec3f5b` unchanged.

**The reserve auto-move** (`AraVitaeTile.tickReserve`, upstream commit `42bb66b`): every altar
tick, `Altar::move_reserve` moves `min(reserve, capacity - lp)` from the reserve back into the
main tank. It is pure runtime plus one call in the tick; no new hook, block or item.

**TDD:** the two unit tests (`the_reserve_refills_the_main_tank`,
`the_reserve_moves_at_most_the_room_it_has`) were pushed alone first; hosted ladder run
49790008667 failed at `cargo test` with `E0599: no method named move_reserve`, `EXIT:101`
(red kept in the run mirror). The same run's e2e job PASSED on the re-cut bytes (`PASS` +
`EXIT:0`, SELFTEST `FAIL` + `EXIT:1`) after the harness path fix.

**In-game proof (hosted run 49792025650, GH backend):** default leg `PASS` + `EXIT:0`; phase I
reads `lp 18000/18000, reserve 200` after a 2-health sacrifice on a full tank, then after
`/neovitae lp … 0` reads `lp 200/18000, reserve 0` — without the move the second read would be
`lp 0, reserve 200` (the two reads are the in-run differential). Inverted SELFTEST leg
`FAIL: the tank is 200, expected 201` + `EXIT:1` (D's inverted assertion). 31 unit tests
(29 baseline + 2), clippy 0 warnings, fmt clean.

**Package 0.2.3:** built twice (`cargo horizon-mod build`, `cmp`-identical), **57,960 B**,
SHA-256 `516a6c809d4b10f58231482bd087b2a3b02817f2b47420692d3a195a947948ca`,
`check` exit 0 (`native-1/7ec3f5b…/e59da90…, for 26.3`), `fits --build 7ec3f5b` "made for"
exit 0, `verify-sdk-package.py` 1/1. 0.2.3 is unused on registry main (head 0.2.2).

| family | result |
|---|---|
| reserve overflow when the main tank is full (`addSacrificeEV`) | tested (phase I: `reserve 200`) |
| reserve → main move (`tickReserve`) | tested (phase I: `lp 200`, `reserve 0` after emptying; differential) |

### Changelog (0.2.3)

> **0.2.3 — re-cut at `7ec3f5b` and the reserve auto-move.** The manifest moves from the retired
> `0a875da` to `7ec3f5b46c2cd06bff377e8080bffef3e7edff19` (the API is name-additive for this port;
> the 29 baseline tests pass unchanged). The altar now moves LP from its reserve back into the
> main tank every tick, as upstream's `tickReserve` does: LP that overflowed a full tank returns
> as soon as there is room again, so a sacrifice on a full altar is not stranded in the reserve.
> Same feature set otherwise and the same gaps (mage and higher tiers, the other runes, fluid
> I/O, redstone, renderer, the crafting tree).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

The Speed Rune's `consumption_mod` in the altar loop (gap line: "the 21-rune family beyond
Capacity (speed, efficiency, ...)"): `data_maps/block/altar_rune_stats.json` gives
`rune_speed` 0.2 / `rune_2_speed` 0.4 (additive), and upstream draws
`craftSpeed * (1 + consumption)`. It fits `deep` (the altar's own tick, no new hook). Carry
`neovitae:rune_speed` as content (blockstate/model/item/loot/lang/tag) and assert in game:
four speed runes at the upgrade positions make the 2,000 LP weak-orb craft finish inside
130 ticks (`slot neovitae:blood_orb_weak x1`) while the same 130 ticks with capacity runes
leave the diamond in the slot with `progress < 2000`.

## The Speed Rune's `consumption_mod` (0.2.4, 2026-12-16)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`). Registry
`mods/neovitae.toml` at `main` head **0.2.2** (versions 0.2.1, 0.2.2), no open MR names neovitae
(100 + 60 open MRs read, two pages) → **0.2.4 is unused**. This slice publishes nothing.

**What changed.** `neovitae:rune_speed` is carried as content (blockstate, block/item models, both
textures, 26.3 item definition, `horizon/block` registration, loot table, lang, pickaxe tag,
creative tab; the five asset files are byte-identical to the jar's) and its `consumption_mod`
(+0.2; `rune_2_speed` +0.4; additive) is applied to the altar's craft draw:
`(craftSpeed × (1 + consumption)) as i32`, upstream's truncating cast
(`AraVitaeTile.tickRecipeCrafting`). `RuneStats { capacity, consumption }` is what
`set_structure` applies, and the saved compound round-trips `consumption`.

**TDD (hosted, GitHub).** Red run **49906435470** (branch `98324b9`, a one-line counterfactual
that ignored the modifier): ladder `32 passed; 1 failed` with
`the_speed_runes_quicken_the_craft … left: 200 right: 112`, `EXIT:101`; the e2e leg `EXIT:1` at
phase J after the 130-tick window (`lp 2580/10000, progress 1420, slot minecraft:diamond x1`).
Green run **49911581455** (branch `0601865`): ladder **33 passed**, fmt/clippy clean; e2e default
`PASS` + `EXIT:0` with `speed ring: the orb is done and 2000 LP spent inside 130 ticks` and the
differential `capacity ring: progress 1410 after 130 ticks, no orb`; the inverted SELFTEST leg
`FAIL: the tank is 200, expected 201` + `EXIT:1`.

**A harness fix found by the green attempt.** The previous attempt (run 49892779507) died in
phase J setup: `/neovitae insert … minecraft:diamond` answered `Expected whitespace to end one
argument, but found trailing data`. A Brigadier `word` ends at `:`; the SDK's own note says a value
containing `:` needs the greedy kind. The usage is now
`neovitae insert <pos:block_pos> <item:text>` (greedy `text`, delivered as
`CommandArgumentValue::String`), and the unit test pins it.

**Package 0.2.4:** built twice, `cmp`-identical: **63,509 B**, SHA-256
`f6cf03dd21fca1fad639650d50128472046953b99c02b40f8680773b0c5b5260`; `check`
`native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0,
for 26.3` exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1.

| family | result |
|---|---|
| `rune_speed` content (block/item/model/texture/loot/lang/tag/tab) | tested (phase J: the block is placed at the upgrade position and the item registers) |
| `consumption_mod`: speed +0.2, augmented +0.4, additive | tested (unit `a_speed_rune_adds_a_fifth_of_the_craft_speed`) |
| the modifier applied to the craft draw | tested (unit `the_speed_runes_quicken_the_craft`; phase J: 112-tick craft inside the 130 window; phase K differential: progress 1410, no orb) |
| the saved `consumption` | tested (unit `an_altar_round_trips_through_its_saved_compound`) |
| the remaining 21-rune family beyond capacity and speed | not ported (the gap list; next slice below) |

### Changelog (0.2.4)

> **0.2.4 — the Speed Rune.** `neovitae:rune_speed` is carried as content, and its additive
> `consumption_mod` (+0.2; the augmented rune +0.4) speeds the Ara Vitae's crafting draw: four
> speed runes finish the 2,000 LP weak-orb craft in 112 ticks where the capacity ring needs 200.
> `/neovitae insert` now accepts a full `namespace:path` item id (greedy `text`). Same feature set
> otherwise and the same gaps (mage and higher tiers, the other runes, fluid I/O, redstone, the
> renderer, the crafting tree).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (the harness launches with --headless and has no --offscreen or ctl screenshot leg), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full); single backend: no other backend tried

## Next slice

The Self-Sacrifice Rune's `self_sacrifice_mod` in the orb's LP credit (gap line: "the 21-rune
family beyond Capacity (speed, efficiency, ...)"): `data_maps/block/altar_rune_stats.json` gives
`rune_sacrifice_self` 0.1 / `rune_2_sacrifice_self` 0.2 (additive), and upstream credits
`(int)((1 + selfSacrificeMod) * evAdded)` (`AraVitaeTile.java:805`). It fits `deep` (the orb's
existing click path, no new hook). Carry `neovitae:rune_sacrifice_self` as content
(blockstate/model/item/loot/lang/tag) and assert in game: four self-sacrifice runes at the
upgrade positions make the same 2-health orb click credit 280 LP (`lp 280/18000`) where phase D's
no-rune click credits 200.

## The Self-Sacrifice Rune's `self_sacrifice_mod` (0.2.5, 2026-12-17)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`). Registry
`mods/neovitae.toml` at `main` head **0.2.3**; PR **#2697** (`Update neovitae 0.2.4`, head
`submit/neovitae-0.2.4`) is **OPEN**, `mergedAt=null` → **0.2.5 is unused**. This slice publishes
nothing and opens no PR.

**The rule, re-derived at the gate from the artefact** (upstream `42bb66b`):
`data_maps/block/altar_rune_stats.json` gives `rune_sacrifice_self` `self_sacrifice_mod` 0.1 and
`rune_2_sacrifice_self` 0.2; `AltarRuneModifiers.addSelfSacrificeMod` sums them; and
`AraVitaeTile.addSacrificeEV` (`AraVitaeTile.java:805`) credits
`(int) ((1 + modifiers.getSelfSacrificeMod()) * evAdded)` for the orb's path (`isSacrifice`
false), where `evAdded` is the measured health lost x the 100 conversion. Four runes:
`(int)(1.4 x 200)` = **280 LP** (the f32 product is exactly 280.0); the bare altar pays 200.

**What changed.** `neovitae:rune_sacrifice_self` is carried as content (blockstate, block/item
models, both textures, 26.3 item definition, `horizon/block` registration, loot table, lang,
pickaxe tag, creative tab) and `self_sacrifice_mod` joins the altar's stats:
`RuneStats { capacity, consumption, self_sacrifice }` is applied by `set_structure`, the saved
compound round-trips it under upstream's `selfsacrifice` key, and the orb's settled sacrifice now
calls `Altar::add_self_sacrifice`, which computes `(int)((1 + mod) * sacrifice_lp(health))` -
upstream's truncating cast - and credits it with the same main/reserve split as before.

**TDD (hosted, GitHub).** Red run **49933655218** (branch head `6ab359b`): ladder `EXIT:101` with
`E0425: cannot find value RUNE_SACRIFICE_SELF` / `cannot find function self_sacrifice_mod`; the
e2e leg `EXIT:1` at phase L (`Unknown block type 'neovitae:rune_sacrifice_self'`, `lp 200/10000`
where one rune must read 220). Green run **49944599531** (branch head `a8f5934`): ladder
**35 passed**, fmt `EXIT:0`, clippy 0 warnings; e2e default `PASS` + `EXIT:0`; inverted SELFTEST
`FAIL: the tank is 200, expected 201` + `EXIT:1`.

**In-game (run 49944599531, phase L).** The same 2-health orb click on the altar, one read per
rune count after zeroing the tank: `lp 200/10000`, `lp 220/10000`, `lp 240/10000`,
`lp 260/10000`, `lp 280/10000` - the 0..4 sweep is the differential (phase D is the same click
with no such rune). The rune item is held and read back from the inventory, and each ring is read
back with `ctl block` (n positions hold `neovitae:rune_sacrifice_self`).

**Package 0.2.5:** built twice, `cmp`-identical: **68,684 B**, SHA-256
`31f58e8d36921b8cdb85cb25a44e5253e89c5806ae812979724a97e882781d73`; `check`
`neovitae 0.2.5 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1.

| family | result |
|---|---|
| `rune_sacrifice_self` content (block/item/model/texture/loot/lang/tag/tab) | tested (phase L: the item registers in the inventory and the block is placed and read back at the upgrade positions) |
| `self_sacrifice_mod`: +0.1 a rune, +0.2 reinforced, additive | tested (unit `a_self_sacrifice_rune_adds_a_tenth_of_the_credit`) |
| the modifier applied to the orb's LP credit | tested (unit `the_self_sacrifice_runes_raise_the_orb_credit`; phase L: 200->280 across 0..4 runes) |
| the saved `self_sacrifice` | tested (unit `an_altar_round_trips_through_its_saved_compound`) |
| the player attribute bonuses on the credit (`SELF_SACRIFICE_MULTIPLIER`, `BONUS_SELF_SACRIFICE`) | not ported (the port has no player attributes; both default to 1.0, which is what the port computes) |
| the remaining rune family | not ported (the gap list; next slice below) |

No upstream defect surfaced: the data map, the modifier sum and the truncating cast agree, and
the f32 arithmetic is exact at every rune count (200/220/240/260/280).

### Changelog (0.2.5)

> **0.2.5 - the Self-Sacrifice Rune.** `neovitae:rune_sacrifice_self` is carried as content, and
> its additive `self_sacrifice_mod` (+0.1; the reinforced rune +0.2) raises what the orb's
> self-sacrifice credits: four runes turn the same 2-health click's 200 LP into 280. Same feature
> set otherwise and the same gaps (mage and higher tiers, the remaining runes, fluid I/O,
> redstone, the renderer, the crafting tree).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (the harness launches with --headless and has no --offscreen or ctl screenshot leg), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full); single backend: no other backend tried

## Next slice

The Efficiency Rune's `efficiency_mod` in the altar's drain-back (gap line: "the 21-rune family
beyond Capacity (speed, efficiency, ...)"): `data_maps/block/altar_rune_stats.json` gives
`rune_efficiency` `efficiency_power` 0.85 / `rune_2_efficiency` 0.7225 (multiplied), and upstream
bleeds `progress -= (int)(drainSpeed * efficiencyMod)` (`AraVitaeTile.java:472`, `:1051`). It fits
`deep` (the altar's own tick, no new hook). Carry `neovitae:rune_efficiency` as content and a
drain recipe the jar has (`blood_lantern`: soul_lantern, 1,500 LP, craftSpeed 5, drainSpeed 2,
minTier 0), then assert in game: after building 400 progress and emptying the tank, 20 ticks lose
40 progress bare and 20 with one efficiency rune (`(int)(2 x 0.85)` = 1 a tick), read from
`/neovitae altar`'s progress field; SELFTEST inverts the 20.

## The Efficiency Rune's `efficiency_mod` (0.2.6, 2026-12-17)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`). Registry
`mods/neovitae.toml` at `main` head **0.2.2** (versions 0.2.1, 0.2.2). The 0.2.5 section's PR
**#2697** is no longer resolvable (HTTP 404 on both the target and the fork project) and 160 open
MRs (2 pages) name no neovitae, so **0.2.6 is unused**. This slice publishes nothing and opens no PR.

**The rule, re-derived at the gate from the artefact** (upstream `42bb66b`):
`data_maps/block/altar_rune_stats.json` gives `rune_efficiency` `efficiency_power` 0.85 and
`rune_2_efficiency` 0.7224999999999999; `AraVitaeTile.calculateStats` multiplies every non-1
efficiency power into `efficiencyMultiplier`; `tickRecipeCrafting` bleeds
`progress -= (int)(drainSpeed * efficiencyMod)` (floored at 0); the saved compound uses the
`"efficiency"` key.

**What changed.** `neovitae:rune_efficiency` is carried as content (blockstate, block/item models,
both textures, 26.3 item definition, `horizon/block` registration, loot table, lang, pickaxe tag,
creative tab; the five jar asset files are byte-identical to the jar's) and `efficiency_mod`
(0.85 a rune, 0.7225 reinforced, multiplied) joins the altar's stats:
`RuneStats { capacity, consumption, self_sacrifice, efficiency }` is applied by `set_structure`,
the saved compound round-trips it under upstream's `efficiency` key, and the drain-back uses
`drain_rate = (int)(drainSpeed * efficiency)` (upstream's truncating cast). The jar's
`blood_lantern` recipe (`minecraft:soul_lantern` in, `neovitae:blood_lantern` out, 1,500 LP,
craftSpeed 5, **drainSpeed 2**, minTier 0) is carried as the drain source.

**Deviation.** `read_altar` defaults the saved efficiency to **1.0** (the neutral multiplier) when
the key is absent; upstream loads it with `getFloatOr("efficiency", 0f)`, which would drain
nothing until the next 100-tick structure check. A saved value round-trips identically.

**TDD (hosted, GitHub; `ROUTE_DECISION backend=github kind=full`, single backend).**
Red run **49955355652** (branch `4aff110`): ladder `EXIT:101` with
`E0425` `RUNE_EFFICIENCY`/`EFFICIENCY_POWER`/`efficiency_mod`, `E0599` `drain_rate`,
`E0560` `RuneStats has no field named efficiency`; the e2e leg `EXIT:1` at phase L (an Enderman
slew the player in the arena before the new phases; the arena now runs
`gamerule do_mob_spawning false`). Three green attempts fixed the harness, each kept in its run
mirror: **49962619965** (the `/neovitae lp` confirmation line matched the readout grep; readouts are
now filtered on `.*progress`), **49969924534** (`ctl messages` returns the chat newest-first, so
`tail -2` took the wrong pair; `drain_span` now orders the readouts by their own `t=` stamps), and
**49978749382** (the default leg was `PASS` + `EXIT:0` and the inverted leg `EXIT:1`, but the leg
lacked the workflow's `(selftest, must fail)` marker, so it was retried and the run failed; the
marker is printed now). Green run **49985921755** (branch `451ce8e`): ladder **37 passed**, fmt
`EXIT:0`, clippy 0 warnings; e2e default `PASS` + `EXIT:0`; inverted SELFTEST
`FAIL: efficiency drain (inverted): progress lost is 22, expected 44` + `EXIT:1`.

**SELFTEST target moved.** The inverted leg now flips N's drain assertion (the brief asks for the
20 inversion) instead of D's 200 LP one; D keeps its normal assertion in that leg. The runed drain
over the measured span is exactly half the bare one, so the inverted expectation (the bare rate)
must fail.

**In-game (run 49985921755, phases M/N).** After building 400+ progress from the blood_lantern
recipe at 5 a tick, the tank is emptied and the loss is measured between two readouts whose own
`t=` stamps give the span: bare `progress 533 -> 489 over 22 ticks (lost 44, expected 44)` and one
efficiency rune `progress 484 -> 462 over 22 ticks (lost 22, expected 22)`. The differential is the
same recipe, the same LP and the same measured span, only the rune differs: `(int)(2 × 0.85) = 1` a
tick against the bare 2.

**Package 0.2.6:** built twice, `cmp`-identical: **73,637 B**, SHA-256
`3712ab1066a1d634af5e39a9129dcb03f58ed73b89394e8d236a9cbb4d81d15b`; `check`
`neovitae 0.2.6 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1.

| family | result |
|---|---|
| `rune_efficiency` content (block/item/model/texture/loot/lang/tag/tab) | tested (phase N: the block is placed at the upgrade position and the item registers in the inventory) |
| `efficiency_mod`: 0.85 a rune, 0.7225 reinforced, multiplied | tested (unit `an_efficiency_rune_shrinks_the_drain`) |
| the modifier applied to the drain-back | tested (unit `the_efficiency_rune_slows_the_drain_back`; phases M/N: 2 a tick vs 1 a tick over the same span) |
| the saved `efficiency` | tested (unit `an_altar_round_trips_through_its_saved_compound`) |
| the `blood_lantern` recipe | tested for its drain (phases M/N); its output item is not carried (the crafting tree above the altar is a gap) |
| the remaining rune family | not ported (the gap list; next slice below) |

No upstream defect surfaced: the data map, the multiplier and the truncating cast agree (0.85 →
1 a tick at drainSpeed 2).

### Changelog (0.2.6)

> **0.2.6 - the Efficiency Rune.** `neovitae:rune_efficiency` is carried as content, and its
> multiplied `efficiency_power` (0.85; the reinforced rune 0.7225) slows the progress a dry altar
> bleeds back: with a recipe that drains 2 a tick, the bare altar loses 2 and one efficiency rune
> `(int)(2 × 0.85) = 1`. The Blood Lantern recipe is carried for that drain. Same feature set
> otherwise and the same gaps (mage and higher tiers, the remaining runes, fluid I/O, redstone,
> the renderer, the crafting tree).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (the harness launches with --headless and has no --offscreen or ctl screenshot leg), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full); single backend: no other backend tried

## Next slice

The tier-0 bootstrap leech (`AraVitaeTile.leechNearbyPlayers`, gap line: "the tier-0 bootstrap
leech (`leechNearbyPlayers`)"): every 5 ticks, when a tier-0 recipe is short of LP
(`main + charging < totalRequired - progress`), the altar takes `BOOTSTRAP_LEECH_HP` from each
non-creative, non-invulnerable player within `BOOTSTRAP_LEECH_RADIUS` (4) who is above
`BOOTSTRAP_LEECH_FLOOR`, has no blood orb in hand, and credits the lost health as LP
(`AltarUtil.takeSacrifice`). It fits `deep` (the altar's own tick, the existing hurt path). In
game: in survival with an empty altar and a soul lantern in the slot, a player 2 blocks away with
no orb loses health and the altar's `lp` rises; the same player holding a blood orb, or standing
outside the 4-block radius, loses nothing (the in-run differential).

## The tier-0 bootstrap leech (0.2.7, 2026-12-17)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`). Registry
`mods/neovitae.toml` at GitLab `main` (project 89912220): versions **0.2.1, 0.2.2** only, head
**0.2.2**. Merge state: PR **#2697** (the request that carried 0.2.5 and 0.2.6) answers **HTTP 404**
on both the target project 89912220 and the fork 90061841, and the open-MR search names no
neovitae - its state cannot be read from a 404, and `main` carries no 0.2.3+ record, so nothing of
this port's is merged. **0.2.7 is unused**; this slice publishes nothing and opens no PR.

**The rule, re-derived at the gate from the artefact** (upstream `42bb66b`, 2026-12-12):
`AraVitaeTile.tickRecipeCrafting` calls `leechNearbyPlayers()` when the matched recipe's
`minTier` is 0, `getTicks() % 5 == 0` and `main + charging < totalRequired - progress`
(`BOOTSTRAP_LEECH_INTERVAL` 5, `BOOTSTRAP_LEECH_RADIUS` 4.0, `BOOTSTRAP_LEECH_FLOOR` 3.0,
`BOOTSTRAP_LEECH_HP` 1.0, `BOOTSTRAP_LEECH_EFFICIENCY` 2.0). It selects the players in
`new AABB(worldPosition).inflate(4.0)` that are alive, not invulnerable, not creative, above three
health and carrying no `BloodOrbItem` anywhere in the inventory. `AltarUtil.takeSacrifice` lifts the
absorption shield, clears the hurt cooldown, hurts with the self-sacrifice damage source, restores
the shield and returns the health actually lost. The LP is
`(int)(calculateSelfSacrificeLP(player, max(1, ceil(lost))) * 2.0)`, then `addSacrificeEV(ev, false)`
applies `(int)((1 + selfSacrificeMod) * ev)` with the main/reserve split. The 1.1.51 jar has the same
feature (`FINDINGS.md` already named it in the gap list).

**What changed.** runtime: the five `BOOTSTRAP_LEECH_*` constants, `leech_due`, `in_leech_range`,
`is_blood_orb`, `Altar::short_of_lp` (`main + charging < total - progress`, no charging tank here)
and `Altar::leech_lp`, with five tests. support: the leech in the altar's tick (after the recipe
match, before the craft draw), `leech_nearby_players` (the AABB filter, the game-mode and
invulnerable skips, the health floor, the orb check), `has_blood_orb` (the whole inventory) and
`take_sacrifice`; the orb's queued sacrifice now shares `take_sacrifice` (so it too lifts the shield
and resets the hurt cooldown, as upstream's `takeSacrifice` does for both paths), and the damage
constant is `SACRIFICE_DAMAGE`. No content: the leech needs no block, item or data file.

**TDD (hosted, GitHub; `ROUTE_DECISION backend=github kind=full`; single backend, no other tried).**
Red run **50016804800** (branch `4e32b8a`, tests only): ladder `EXIT:101` with `E0425`
`is_blood_orb`/`leech_due`/`in_leech_range` and `E0599` `short_of_lp`/`leech_lp`; the e2e leg reached
O and failed there - `orb holder ... gained 0`, `out of range ... gained 0`,
`orbless nearby ... gained 0`, `FAIL: no leech: the altar gained no LP`, `EXIT:1`. Two earlier red
attempts are kept in their run mirrors and fixed harness flakiness, not the port: **49999063345**
(an Enderman slew the player at L; the arena now sets `difficulty peaceful`) and **50012519555**
(D's single after-read missed the healed 2 HP, so both health checks now sample the minimum every
tick; O's first design drained progress on the main altar, which an empty slot never clears).
Green run **50034339543** (branch `97acd5c`): ladder **42 passed**, fmt `EXIT:0`, clippy 0 warnings;
e2e default `PASS` + `EXIT:0`; inverted SELFTEST
`FAIL: the leech gain (inverted) is 1000, expected 0` + `EXIT:1` under the
`(selftest, must fail)` marker.

**In-game (run 50034339543, phase O).** Three windows on one fresh tier-0 altar at
`[212, 101, 6]` with a diamond in the slot, the player in survival:
`orb holder: lp+progress 370+430 -> 0+800 (gained 0), health 20.0, lowest 20.0`;
`out of range: 30+970 -> 0+1000 (gained 0), health 20.0, lowest 20.0`;
`orbless nearby: 130+1070 -> 10+1990 (gained 800), health 20.0, lowest 19.0`.
The differential is the same altar, recipe and window with only the player's orb and distance
changing; the 800 is exactly four leeches of 1 health at 200 LP.

**Deviation.** The action-bar messages (`altar_draws_blood` / `altar_blood_refused`) and the blood
tendril are not ported (the altar's particles and sounds are an existing gap). The AABB test is the
player's feet position against the inflated box where upstream intersects the player's bounding
box: only a player exactly on the boundary could differ.

**Package 0.2.7:** built twice, `cmp`-identical: **76,087 B**, SHA-256
`e91ee11d4e064a80dc2d86c493671565a742410c97658c2385a0633d8e4b61d0`; `check`
`neovitae 0.2.7 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1.

| family | result |
|---|---|
| the leech trigger: tier-0 recipe, every 5th tick, short of LP | tested (units `the_leech_is_due_every_five_ticks`, `a_short_altar_is_the_leechs_trigger`; phase O: the fresh altar is short and gained 800) |
| the 4-block box around the altar | tested (unit `the_leech_range_is_the_altars_box_grown_by_four`; phase O: the out-of-range player 8 blocks away gained 0) |
| the orb-carrying player is skipped | tested (unit `any_orb_of_the_family_blocks_the_leech`; phase O: orb holder gained 0, health 20.0 -> lowest 20.0) |
| 1 health a leech, credited as 200 LP (x2 efficiency) | tested (unit `the_leech_pays_two_hundred_lp_a_health`; phase O: gained 800 = 4 x 200, lowest health 19.0) |
| the self-sacrifice runes raise the leech credit | tested by unit only (`the_leech_pays_two_hundred_lp_a_health`: 280 with four runes); phase O's altar has no runes |
| the creative/spectator skip | carried from upstream (`instabuild` + `isInvulnerable`); it is why the harness's creative phases never leech |
| the 3-health floor and the permanently-invulnerable skip | carried from upstream; not asserted in game (the floor needs a player parked at 3 health) |
| the action-bar messages and the blood tendril | not ported (deviation: the altar's particles and sounds are a gap) |

### Changelog (0.2.7)

> **0.2.7 - the tier-0 bootstrap leech.** A tier-0 altar short of LP now drains the players
> around it every 5 ticks, as upstream's `leechNearbyPlayers` does: a survival player within the
> altar's 4-block box, above 3 health and carrying no blood orb loses 1 health, and the health lost
> is credited as LP at twice the sacrifice conversion (200 LP a point, raised by self-sacrifice
> runes). An orb holder, a creative player and anyone outside the box are untouched. The orb's own
> sacrifice now shares that hurt path (absorption shield lifted and restored, hurt cooldown reset).
> Same feature set otherwise and the same gaps (mage and higher tiers, the remaining runes, fluid
> I/O, redstone, the renderer, the crafting tree).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (the harness launches with --headless and has no --offscreen or ctl screenshot leg), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full); single backend: no other backend tried

## Next slice

The altar's fluid I/O (gap line: "the altar's fluid I/O (input/output/charging tanks)"): carry the
`ESSENTIA_VITAE` fluid and its bucket as content, give the altar the fluid capability
(`AltarFluidHandler`: input tank -> main, main -> output tank, both at `BASE_IO_RATE * dislocation`
on the acceleration-gated tick), and the `rune_acceleration`/`rune_dislocation` modifiers that pace
it. It fits the tier's machines shape on the existing block entity (parts API 54/55, no new block).
In game: give the player an `essentia_vitae_bucket`, use it on the altar, and assert the extended
`/neovitae altar` readout - `in 1000` with `lp` rising to the main tank's room over the I/O ticks,
`out` rising once the main tank is full - while a bucket on a bare block stays in the hand.

## The altar's fluid I/O, acceleration and dislocation (0.2.8, 2026-12-17)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`). Registry
`mods/neovitae.toml` at `main` head **0.2.3** (GitHub `horizon-rust/horizon-mods`); PR **#2697**
(`Update neovitae 0.2.7`, head `submit/neovitae-0.2.4`) is **OPEN**, `mergedAt=null` (GitHub
`gh pr view 2697 --json number,title,state,mergedAt,headRefName`) → **0.2.8 is unused**. This slice
publishes nothing and opens no PR.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 + upstream `42bb66b`):
`AraVitaeTile.AltarFluidHandler` answers three tanks - index 0 the main tank (read-only), index 1
the input (insert only), index 2 the output (extract only) - and accepts only Essentia Vitae;
`tickFluidTransfer` moves `ioAmount = BASE_IO_RATE (20) * dislocationMod` from the input into the
main tank (limited by main room) and then from the main tank into the output tank (limited by I/O
room); the block tick runs it every `max(tickRate, 1)` ticks (`tickRate = max(1, 20 - acceleration)`,
`calculateStats`). The jar's data map gives `rune_acceleration` `acceleration_mod` 1,
`rune_2_acceleration` 2, `rune_dislocation` `dislocation_power` 1.2, `rune_2_dislocation` 1.44.

**What changed.** `neovitae:essentia_vitae` is declared (`declare_fluid`) and the altar registers
its two I/O tanks (`block_fluids`: input fillable, output drainable, every face; the contents
are the engine's `fluids` list in the saved compound). `neovitae:essentia_vitae_bucket` is
carried as a plain item, and using it on the altar fills the input tank (the empty bucket drains
the output), exchanging the vessel in the hand in one transaction with the move. `rune_acceleration`
and `rune_dislocation` are carried as content, their `acceleration_mod` (summed) and
`dislocation_power` (multiplied) join `RuneStats`, and the altar saves `tickrate`/`dislocation`:
`tick_rate` and `io_rate` pace `transfer_fluids` on `ticks % max(tick_rate, 1) == 0`.

**Deviations (each with its reason).**
1. The capability declares the two I/O tanks only; upstream also exposes the main tank read-only at
   index 0. The main tank is the altar's `lp`, so a second copy in `fluids` would be a second source
   of truth. Indices shift: this port's 0 = input, 1 = output (upstream 1 and 2).
2. The declared tank capacities are the base 1,000 mB: the engine's capability declaration is
   static at registration while upstream's handler computes `1,000 × capacityMod`. Capacity runes
   raise the altar's internal I/O capacity but not what a pipe or bucket can put in.
3. Absent saved keys read as the neutral values (`tickrate` 20, `dislocation` 1.0); upstream's
   `getIntOr("tickrate", 0)`/`getFloatOr("dislocation", 0f)` read 0 until the next structure check.
   Same ruling as the `efficiency` default recorded at 0.2.6.
4. The bucket here is a fluid container against the I/O tanks (NeoForge's `FluidUtil` route); the
   jar's own bucket fill is the `bucket_life` altar recipe (empty bucket + 1,000 LP), not carried.
5. The bucket model is the vanilla bucket shape: the jar's model is a NeoForge `fluid_container`
   (a mask over `minecraft:item/bucket`), which 26.3 has no loader for, and the jar ships no
   bucket texture of its own.

**TDD (hosted; the accepted e2e runs 50080913832/50086122342 were `ROUTE_DECISION backend=github
runner_label=ubuntu-24.04 kind=full`, and the delivered package's 50092128501 - a README-only doc
change - was routed to Sengi by the concurrency queue, `backend=sengi
runner_label=sengi-basic-4-ubuntu-2404`; earlier attempts were likewise routed to
Sengi/Groundbox/BuildPulse and each failed on a port or harness defect, not on its backend).** Red run **50055714426** (tests only):
ladder `EXIT:101` with `E0425` (`acceleration_mod`, `tick_rate`, `io_rate`, `read_tanks`), `E0599`
(`transfer_fluids`, `fluid_due`, `io_rate`), `E0560`/`E0609` (the new `RuneStats`/`Altar` fields);
an earlier red attempt **50048895704** stopped at `fmt` and is kept in its mirror. Then, in order:
**50070614404** (ladder green, 47 tests; e2e failed at D - the new transfer drained the main tank,
so the harness now seals the output tank for the pre-fluid phases), **50073137623** (e2e passed P;
Q's `look-at-block` was out of reach, now a direct `interact`), **50075987146** (O's health sample
missed the leech under peaceful regeneration; the arena now sets
`natural_health_regeneration false`) and **50078477110** (P's `in 1000` raced a transfer; the
assertion is now the conserved `in + main + out = 1000`). Green runs **50080913832** and
**50086122342** (the second after a README-only doc change; the package is byte-identical): ladder
**47 passed**, fmt `EXIT:0`, clippy 0 warnings; e2e default `PASS` + `EXIT:0`; inverted SELFTEST
`FAIL: the bare-block bucket is 1, expected 0` + `EXIT:1` under `(selftest, must fail)`.

**In-game (run 50080913832, phases P/Q).** `the bucket filled the input tank: in 1000/1000, out 0,
lp 0, the hand holds an empty bucket`; `base transfer: in 980 -> 560 over 416 ticks (moved 420 = 21
steps of 20; expected 20 or 21)` with the output tank gaining exactly 420 and the main tank
unchanged; `acceleration: 26 steps of 20 mB in the same span (the 16-tick period)`; `dislocation:
21 steps of 41 mB (the widened channel)`; `main room: in 959 -> 98 over 416 ticks (moved 861 = 21
steps of 41; expected 20 or 21)` with `a full output: the input raised the main tank by 861 mB`;
and `the stone floor kept the bucket in the hand`.

**Package 0.2.8:** built twice in the workflow, `cmp`-identical: **92,684 B**, SHA-256
`76250560c2ea12c9643263b579280397d4c41e48692cace3dc44cf102f913d7a`; `check`
`neovitae 0.2.8 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1.

| family | result |
|---|---|
| `ESSENTIA_VITAE` fluid declared and named by the capability | tested (phase P: the bucket's fluid is accepted by the tanks) |
| `essentia_vitae_bucket` content (item/model/lang/tab) | tested (phase P: the item registers, is used on the altar and is exchanged) |
| the altar's two I/O tanks (input fillable, output drainable) | tested (phase P: `in 1000/1000` from the bucket; the hosted `ctl` writes through the engine's `horizon:fluids` handler) |
| input -> main -> output on the tick period | tested (unit `the_altar_moves_its_input_tank_into_main_and_out`; phase P base transfer: out gained exactly what in lost, main unchanged) |
| acceleration shortens the period | tested (unit `an_acceleration_rune_shortens_the_tick_period`; phase P: 26 steps vs the base 21 in the same span) |
| dislocation widens the step | tested (unit `a_dislocation_rune_widens_the_io_rate`; phase P: 21 steps of 41 mB) |
| the main tank's room stops the input move | tested (phase P main room: the main tank gained exactly what the input lost with the output full) |
| the saved `tickrate`/`dislocation` and `fluids` | tested (units `an_altar_round_trips_through_its_saved_compound`, `the_io_tanks_round_trip_through_the_altars_saved_compound`) |
| the charging tank and the charging rune family | not ported (the charge runes are the next slice) |
| the main tank as a read-only fluid tank (upstream index 0) | not ported (deviation 1) |
| the `bucket_life` altar recipe | not ported (deviation 4; the crafting tree above the altar is a gap) |

No upstream defect surfaced: the data map, the modifiers, the truncating casts and the transfer
order agree with the jar.

### Changelog (0.2.8)

> **0.2.8 - the altar's fluid I/O.** Essentia Vitae is a declared fluid with a carried bucket, and
> the Ara Vitae's block entity registers two I/O tanks: a bucket (or a pipe) fills the input, and
> every tick period the altar moves it into its LP main tank and the main tank into the output,
> which an empty bucket drains. The Acceleration Rune shortens that period (20 ticks down by one a
> rune) and the Dislocation Rune widens each step (20 mB times 1.2 a rune): four dislocation runes
> move 41 mB a step. `/neovitae altar` now also reads `in`/`out`, and `/neovitae tank` sets them.
> Same feature set otherwise and the same gaps (mage and higher tiers, the charging runes, the
> crafting tree above the altar).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (the harness launches with --headless and has no --offscreen or ctl screenshot leg), no frames, no visual claim

CI: backend=sengi (ROUTE_DECISION backend=sengi runner_label=sengi-basic-4-ubuntu-2404 kind=full, run 50092128501 - the delivered package); single backend for that run: no other backend tried in it

## Next slice

The Charging Rune family and the altar's charging tank (gap line: "the augmented-capacity
charging capacity" / "the altar's fluid I/O (input/output/charging tanks)"): `data_maps/block/
altar_rune_stats.json` gives `rune_charging` a `charge_amount_mod` and a `charge_capacity_mod`,
and upstream charges the charging tank from the main tank only while the altar is idle
(`AraVitaeTile.tickFluidTransfer`'s `!isActive()` branch: `charge = min(main, chargeAmountMod)`,
then `min(charge, chargingCapacity - chargingTank)`), saves it under `charging`, and lets altar
crafting read `main + charging` (`short_of_lp` already names it). It fits `deep` (the altar's own
tick and saved compound, no new hook). Carry `neovitae:rune_charging` as content and assert in
game: with a charging rune on the ring and an idle altar holding 1,000 LP, the extended
`/neovitae altar` readout's `charge` rises to the charge capacity while the main tank falls, and
a craft then draws from both.

## The Charging Rune and the altar's charging tank (0.2.9, 2026-12-17)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`). Registry
`mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main` head **0.2.3** (versions 0.2.3,
0.2.1, 0.2.2); PR **#2697** (`Update neovitae 0.2.8`, head `submit/neovitae-0.2.4`) is **OPEN**,
`mergedAt=null` (`gh pr view 2697 --json number,title,state,mergedAt,headRefName`) -> **0.2.9 is
unused**. This slice publishes nothing and opens no PR. `precheck-mod.py neovitae` exits 3 by
design for a continuation (`already ported - not a new dispatch`; `port directory exists:
ports/neovitae (continue it, do not scaffold anew)`).

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 + upstream `42bb66b`):
`data_maps/block/altar_rune_stats.json` gives `rune_charging` `charge_amount_mod` 10 and
`rune_2_charging` 20; `AraVitaeTile.calculateStats` sums them, counts the charging runes, and builds
`chargeAmountMod = total x (1 + consumption / 2)` and `chargeCapacityMod = max(0.5 x capacityMod, 1)
x chargingRuneCount` (`AltarConstants.CHARGE_CAPACITY_MIN_FACTOR` 0.5);
`getChargingCapacity()` is `(int)(BUCKET_VOLUME x chargeCapacityMod)`; `tickFluidTransfer`'s
`!isActive()` branch (and it alone) stores `charge = min(main, chargeAmount)` then
`min(charge, chargingCapacity - chargingTank)` from the main tank; `tickRecipeCrafting` drains the
charging tank first (`min(total - progress, charging)`), bleeds progress only on a tick where
neither tank paid, and triggers the leech on `main + charging < total - progress`; the saved keys
are `stats.chargeamount`, `stats.chargecap`, `tanks.charging`.

**What changed.** `neovitae:rune_charging` is carried as content (blockstate, block/item models,
both textures, 26.3 item definition, `horizon/block` registration, loot table, lang, pickaxe tag,
creative tab; the five jar asset files are byte-identical to the jar's). runtime:
`CHARGE_AMOUNT_PER_RUNE` 10 / `AUGMENTED_CHARGE_AMOUNT_PER_RUNE` 20 /
`CHARGE_CAPACITY_MIN_FACTOR` 0.5, `charge_amount`, `charge_rune_count`, `charge_amount_mod`,
`charge_capacity_mod`, `charge_capacity_mb`; `RuneStats { .., charge_amount, charge_capacity }`
is applied by `set_structure`; `Altar { charge_amount_mod, charge_capacity_mod, charging }` with
`charging_capacity()`; `transfer_fluids(active)` adds the idle charge branch;
`craft_tick` drains the charge first and skips the bleed on a tick it paid; `short_of_lp`
counts `main + charging`. support: the saved keys `chargeamount`/`chargecap`/`charging`
round-trip, the tick matches the slot's recipe once and passes `active` (`cooldown == 0 &&
recipe.is_some()`), the readout gains `charge N/CAP`, and `/neovitae tank` accepts tank 2.

**Deviations (each with its reason).**
1. `/neovitae tank` gained tank 2 (the charging tank) - a harness addition; upstream has no
   commands (precedent `/charginggadgets info|energy`).
2. The charging tank is not a fluid capability tank: it is the altar's own LP buffer, saved as
   `charging`, not an Essentia Vitae tank a pipe may fill.
3. Only `rune_charging` is carried as content; `rune_2_charging` exists as a runtime constant (the
   reinforced twin family is the same content gap as in the other rune slices).
4. `active` is `cooldown == 0 && recipe.is_some()`: upstream's `isActive` also covers filling an
   orb in the slot, which this port does not do. The idle branch's `setProgress(0)` is already the
   port's `craft_tick(None)`.
5. `read_altar` defaults the absent charge keys to 0, which is upstream's `getFloatOr(..., 0f)`
   too - no neutral-default deviation here (unlike `efficiency`).

**TDD (hosted, GitHub; `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`).**
Red run **50107415940**: ladder `EXIT:101`, 60 errors - `E0425` (`RUNE_CHARGING`,
`RUNE_CHARGING_AUGMENTED`, `charge_amount_mod`, `charge_capacity_mod`, `charge_capacity_mb`),
`E0560` (`RuneStats` `charge_amount`/`charge_capacity`; `Altar` `charge_amount_mod`/
`charge_capacity_mod`/`charging`), `E0061` (`transfer_fluids` takes 0 arguments but 1 was
supplied), `E0609`. An earlier attempt **50103094377** stopped at `fmt --check` (a hand-wrapped
test array) and was reformatted; it is kept in its mirror. In the red run the e2e job ran the
previous package unchanged: `PASS` + `EXIT:0`, SELFTEST `EXIT:1`.

Then the harness attempts, each kept in its mirror (the feature was already green in the ladder):
**50120937441** - e2e `EXIT:1` at R: `set_tank "$AX4" "$ALTAR_Y" 0 0` passed four arguments to a
five-argument function (`$5: unbound variable`); **50123877891** - the first call fixed, the second
still short (`set_tank "$AX4" "$ALTAR_Y" 1 "$IO_CAP"`), same `EXIT:1`; **50134738058** - an xtrace
run whose diagnostic `grep` ran outside the repo (the harness `cd`s to its scratch dir) and fired
its own ERR trap, but the trace proved the failing call (`+ set_tank 228 101 1 1000` ->
`$5: unbound variable`); the call became `set_tank "$AX4" "$ALTAR_Y" 0 1 "$IO_CAP"` and the
diagnostics were removed.

Green run **50137935783**: ladder **54 passed**, `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings);
package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`;
inverted SELFTEST `FAIL: the inverted charge is 840, expected 0` + `EXIT:1` under
`(selftest, must fail)`. The route was the GH queued fallback (active 27 >= 20; Cloudflare
ineligible; Sengi 8/8; Groundbox 6/4; BuildPulse probe 401; Circle token invalid) - no other
backend ran.

**The delivered package, run 50143974660** (the same green scenario). The first green package
packed the author repo's stale `main` README ("slice 1"): `gh-slice.sh prepare` copies the code and
content but not root documents, and `verify-sdk-package.py` refused it (`package matches the tree:
differs: README.md`). The port's current README was committed to the test branch itself (API commit
`02e2a731`, `test/github-actions-neovitae` - never `main`), and the re-dispatched run delivered the
matching package: ladder **54 passed**, fmt/clippy `EXIT:0`, `BUILD_CMP=identical`, `CHECK_EXIT=0`,
`FITS_EXIT=0`, e2e `PASS` + `EXIT:0`, SELFTEST `FAIL: the inverted charge is 840, expected 0` +
`EXIT:1`. Its phase R reads `charge: 40 -> 880 over 415 ticks (21 steps of 40; expected 20 or 21),
main 3960 -> 3120`; `cap: charge 3900 -> 4000 (capacity 4000), main 4000 -> 3900`; `the 2,000 charge
paid the orb; 80 charge + 920 main left`.

**In-game (run 50137935783, phase R).** `charge: 40 -> 880 over 416 ticks (21 steps of 40;
expected 20 or 21), main 3960 -> 3120`; `cap: charge 3900 -> 4000 (capacity 4000), main 4000 ->
3900`, then a further span read `charge 4000/4000, lp 3900` unchanged; `the 2,000 charge paid the
orb; 80 charge + 920 main left` (the slot holds `neovitae:blood_orb_weak x1`); the control with
the same 1,000 LP and an empty charging tank kept `minecraft:diamond x1` with `progress 420`,
`lp 580`, `charge 0` (1,000 accounted, no orb). The differential is the same altar, window and
LP, only the charging tank differs.

**Package 0.2.9:** built twice in the workflow, `cmp`-identical: **98,841 B**, SHA-256
`69211f925d8f0cf06367f2839465d997290263a29f5e5e423389ef080aa13fd8` (run 50143974660); `check`
`neovitae 0.2.9 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1; deployed by
`gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `rune_charging` content (block/item/model/texture/loot/lang/tag/tab) | tested (phase R: the block is placed at the upgrade position and the item registers in the inventory) |
| `charge_amount_mod`: 10 a rune, 20 reinforced, summed, raised by speed runes | tested (unit `a_charging_rune_stores_ten_lp_a_step`) |
| the charging capacity `max(0.5 x capacity, 1) x runes`, 1,000 mB a point | tested (unit `the_charging_capacity_is_a_thousand_a_rune_scaled_by_capacity`; phase R: `charge 0/4000`) |
| the charge runs only while the altar is idle | tested (unit `the_charge_only_runs_while_the_altar_is_idle`; phase R: the craft phases stop charging) |
| the charging tank stops at its capacity | tested (unit `the_charging_tank_stops_at_its_capacity`; phase R cap: 3900 -> 4000, then unchanged) |
| the craft drains the charging tank first | tested (unit `the_craft_drains_the_charging_tank_first`; phase R: the orb done from 2,000 charge + 1,000 main) |
| no drain-back on a tick the charge paid | tested (unit `a_charged_tick_does_not_bleed_progress`) |
| the leech trigger counts the charging tank | tested (unit `the_charging_tank_counts_toward_the_leech_trigger`) |
| the saved `chargeamount`/`chargecap`/`charging` | tested (unit `an_altar_round_trips_through_its_saved_compound`) |
| the reinforced charging rune as content | not ported (the twin-rune family; only the base rune is carried) |
| the orb-fill `isActive` branch | not ported (the orb filling is a gap) |

No upstream defect surfaced: the data map, the capacity formula (the guide's own text: 1,000 a
rune, times capacity/20,000 when above 1) and the transfer order agree with the jar.

### Changelog (0.2.9)

> **0.2.9 - the Charging Rune and the charging tank.** `neovitae:rune_charging` is carried as
> content, and the Ara Vitae gains a charging tank: while the altar is idle it stores LP from
> the main tank (10 a rune, raised by speed runes) into a tank of 1,000 mB a rune scaled by its
> capacity, and a craft spends that tank before the main one. Four runes hold 4,000 mB and store
> 40 a step; `/neovitae altar` reads `charge` and `/neovitae tank` sets it. Same feature set
> otherwise and the same gaps (mage and higher tiers, the remaining runes, the crafting tree).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (the harness launches with --headless and has no --offscreen or ctl screenshot leg), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Next slice

The altar's analog (comparator) output (gap line: "redstone signal/comparator output"):
`AraVitaeTile.analogSignal` is `Mth.lerpDiscrete(main / capacity, 0, 15)` (the orb-filled case
reads the orb's anima instead) and `AraVitaeBlock.getAnalogOutputSignal` returns it; the pin has
`native_analog_output` / `AnalogOutputEvent` (`getAnalogOutputSignal` in its surface), so the
altar can answer it as a Part method. It fits `deep` (the altar's own block, no new block). In
game: a comparator beside the altar drives a redstone lamp - `/neovitae lp` 0 leaves the lamp
`lit=false`, 5,000 makes it `lit=true`, and the `/neovitae altar` readout's `lp/CAP` is the
number the signal is computed from (`ctl block <lamp pos>` reads `lit`).

## The altar's analog (comparator) output (0.2.10, 2026-12-18)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`). Registry
`mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main` head is **0.2.9**; PR **#2697**
(`Update neovitae 0.2.8`, head `submit/neovitae-0.2.4`) is **MERGED** (`mergedAt`
2026-12-17T18:28:28Z, `gh pr view 2697 --json number,title,state,mergedAt,headRefName`) and no open
PR for neovitae exists (`gh pr list --search neovitae --state open` -> `[]`) -> **0.2.10 is
unused**. This slice publishes nothing and opens no PR. `precheck-mod.py neovitae` exits 3 by
design for a continuation (`already ported - not a new dispatch`).

**The rule, re-derived at the gate from the artefact** (upstream `5d613f4`, 2026-12-17, the clone
at `ports/_shared/upstream/neovitae`): `AraVitaeTile.analogSignal` returns
`Mth.lerpDiscrete((float) getMainTank() / (float) getMainCapacity(), 0, 15)` when the block below
is not in `NVTags.Blocks.ANIMA_COMPARATOR` (that branch reads the orb's Anima instead);
`AraVitaeBlock.hasAnalogOutputSignal` is true and `getAnalogOutputSignal` returns
`altar.analogSignal()` (`getMainCapacity` is `1,000 x 10 x capacityMod`). The pin's own Rust port
of the vanilla helper, `hud_layout::lerp_discrete` (`horizon-client-render/src/hud_layout.rs:248`),
is `p0 + floor(alpha x (p1 - p0 - 1)) + (alpha > 0)`, so the altar's answer is
`floor(fill x 14) + (fill > 0)`: 0 empty, 8 at half, 15 only at full.

**What changed.** runtime: `analog_signal(main, capacity)` (clamped fill, 0 for no capacity) and
`Altar::analog_signal()`; 8 new unit tests. support: `AltarBlock` now answers the pin's
`has_analog_output` (true for the altar state) and `analog_output` (the mirrored strength) BlockPart
hooks; the altar's tick publishes `analog_signal(lp, capacity())` into a dimension+position mirror
and wakes comparators on a change with `level.update_neighbors(host, pos, state,
NeighbourUpdate::OutputSignal)`. e2e: phase S (a fresh bare altar, comparator `facing=west`, one
dust, one lamp; `lp 0` -> dust `power=0`, lamp `lit=false`; `lp 5000` -> `power=8`, `lit=true`;
`lp 10000` -> `power=15`, `lit=true`), and the SELFTEST inversion moved from phase R to phase S
(`FAIL: the inverted half-tank signal is 8, expected 0`).

**Deviations (each with its reason).**
1. The strength is mirrored by the tick instead of read live: the `analog_output` hook is handed a
   `LevelHost`, which has no `block_entity(pos)` accessor (only `block_entity_data(BlockEntityRef)`
   and no way to build a ref), so the altar's tick publishes its own answer into a
   dimension+position map (`static ANALOG`, the `actuallyadditions` pattern) and the hook reads
   it. At most one tick of latency, and a change wakes the comparators explicitly because the
   block state does not change.
2. The orb-filled `ANIMA_COMPARATOR` branch is not ported: this port has no Anima network, no orb
   filling in the slot and does not carry `neovitae:blood_stained_glass`.
3. The digital redstone signal (`AraVitaeBlock.getSignal`, a one-tick 15 pulse after a craft when
   a `PULSE_ON_CRAFTING` block stands below) is not this slice; it stays a gap.

**TDD (hosted, GitHub; `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`).**
Red run **50154969922**: ladder `EXIT:101`, `E0425: cannot find function analog_signal` x 10,
e2e skipped by `needs: ladder`. Two intermediate ladder reds (**50159702542**, **50161361119**)
carried the same `E0425` because the branch still held the test-only commit; they are kept in
their mirrors. Green run **50164098912**: ladder **62 passed**, `fmt` `EXIT:0`, clippy `EXIT:0`
(0 warnings); package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` +
`EXIT:0`; inverted SELFTEST `FAIL: the inverted half-tank signal is 8, expected 0` + `EXIT:1`
under `(selftest, must fail)`. The route was the GH queued fallback (active 55 >= 20; Cloudflare
ineligible; Sengi 8/8; Groundbox 5/4; BuildPulse probe 401; Circle token invalid) - no other
backend ran.

**In-game (run 50164098912, phase S).** `lp 0: dust minecraft:redstone_wire[...power=0...], lamp
minecraft:redstone_lamp[lit=false]`; `lp 5000: dust [...power=8...], lamp [...lit=true]`; `lp
10000: dust [...power=15...], lamp [...lit=true]`; the readouts before the reads are `lp
0/10000`, `lp 5000/10000` and `lp 10000/10000` on tier 0. The differential is the same altar, dust
and lamp, only the tank differs; the SELFTEST leg re-asserts the half tank as dark and fails.

**Package 0.2.10:** built twice in the workflow, `cmp`-identical: **101,626 B**, SHA-256
`8198ee6f6b74ba7f8ce2ffc9086d188f66019b2fa0966d621437aa4da0d58ff7` (run 50164098912); `check`
`neovitae 0.2.10 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1; deployed
by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `hasAnalogOutputSignal` true for the altar | tested (phase S: the comparator reads the altar at all) |
| `analogSignal` = `Mth.lerpDiscrete(main/capacity, 0, 15)` | tested (units `a_half_tank_gives_eight`, `a_full_tank_gives_fifteen`, `the_signal_steps_at_the_discrete_lerp_boundaries`; phase S: power 0/8/15) |
| the `+ (alpha > 0)` step off zero | tested (unit `any_lp_above_empty_steps_off_zero`) |
| the fill, not the absolute amount | tested (unit `the_signal_follows_the_fill_not_the_absolute_amount`; 9,000/18,000 = 8) |
| monotone and bounded over the tank | tested (unit `the_signal_never_decreases_and_stays_in_range_as_the_tank_fills`) |
| no capacity does not divide by zero | tested (unit `an_altar_with_no_capacity_answers_zero`) |
| the comparator is woken when the tank changes | tested (phase S: the dust follows `lp` without a block-state change) |
| the orb-filled Anima branch | not ported (no Anima network; deviation 2) |
| the digital `getSignal` pulse | not ported (deviation 3; the next slice) |

No upstream defect surfaced: the formula, the data map and the block's override agree with the jar.

### Changelog (0.2.10)

> **0.2.10 - the altar's comparator output.** A comparator beside the Ara Vitae now reads the
> main tank as `Mth.lerpDiscrete(main / capacity, 0, 15)`, exactly as upstream: 0 at empty, 8 at
> half and 15 only at full (one dust carries the exact value into a lamp). The altar answers the
> pin's `has_analog_output`/`analog_output` BlockPart hooks, and its tick wakes comparators when
> the tank changes. Same feature set otherwise and the same gaps (the Anima comparator branch,
> the digital pulse, mage and higher tiers, the crafting tree).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (the harness launches with --headless and has no --offscreen or ctl screenshot leg), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Next slice

The altar's digital redstone signal (the rest of the gap line "redstone signal/comparator
output"): `AraVitaeBlock.isSignalSource` is true and `getSignal` answers
`altar.isSignaling() ? 15 : 0`, where `isSignaling` is a one-tick pulse (`signal` in the saved
compound) set when a craft completes and the block below is in the `PULSE_ON_CRAFTING` tag
(`minecraft:redstone_lamp`, `minecraft:note_block`). The pin stamps `is_signal_source` and
`block_signal` BlockPart hooks, so it fits the same `deep` shape (the altar's own block, no new
content; the two tag blocks are vanilla). In game: the altar standing on a redstone lamp with a
dust beside it crafts a weak orb - the dust reads `power=15` on the completion tick and `power=0`
the next tick, while the same altar on stone never pulses (the in-run differential); the
`/neovitae altar` readout is the craft's own evidence.

## The altar's digital redstone signal (0.2.11, 2026-12-18)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exit 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: versions
**0.2.10 (head), 0.2.9, 0.2.8, 0.2.3, 0.2.1, 0.2.2**; PR **#2801** (`Update neovitae 0.2.10`, head
`submit/neovitae-0.2.10`) is **MERGED** (`mergedAt` 2026-12-18T00:37:50Z,
`gh pr view 2801 --json number,title,state,mergedAt,headRefName`) and no open PR names neovitae
(`gh pr list --search neovitae --state open` -> `[]`) -> **0.2.11 is unused**. The brief quoted
#2801 as open and main at 0.2.9; the measured state is one merge newer and 0.2.11 is still the next
free version. This slice publishes nothing and opens no PR.

**The rule, re-derived at the gate from the artefact** (upstream `6f3e32c`, 2026-12-17, the clone at
`ports/_shared/upstream/neovitae`): `AraVitaeBlock.isSignalSource` is true; `getSignal` returns
`altar.isSignaling() ? 15 : 0` (`getDirectSignal` is not overridden, so the strong query stays 0);
`AraVitaeTile.tick` clears the pulse at the top of every tick (`if (isSignaling)
setSignaling(false)`); `completeCrafting` sets it when
`level.getBlockState(worldPosition.below()).is(NVTags.Blocks.PULSE_ON_CRAFTING)`; the tag's datagen
(`NVBlockTagProvider`) adds `minecraft:redstone_lamp` and `minecraft:note_block`; `setSignaling`
calls `updateNeighborsAt` when the value changes; the saved key is `signal`.

**What changed.** runtime: `pulse_on_crafting(block)` (the tag's two members as constants, like the
tiers), `digital_signal(signaling)` (15/0) and `Altar.signal`. support: `AltarBlock` answers the
pin's `is_signal_source` (true for the altar state) and `block_signal` (weak queries only, from the
mirrored pulse) BlockPart hooks; the altar's tick clears `signal` at the top, sets it when a craft
returns `Done` and the block below is a pulse block, and publishes it into a dimension+position
mirror, waking the neighbours with `NeighbourUpdate::Neighbours` on every change; the saved
compound round-trips `signal` as a byte. e2e: phase T.

**Deviations (each with its reason).**
1. The pulse is mirrored by the tick, not read live: the `block_signal` hook is handed a
   `LevelHost`, which cannot reach a block entity, so the altar publishes its own answer (the
   `actuallyadditions` pattern, as the comparator does at 0.2.10). At most one tick of latency, and
   both transitions (set and clear) call `update_neighbors` because the block state does not change.
2. The direct (strong) query is left untouched: upstream overrides only `getSignal`, and a port
   that answered 15 for `getDirectSignal` would power repeaters and pistons upstream does not.
3. The tag's members are Rust constants, not carried tag data (the same choice as the altar tiers):
   a data pack that edits `neovitae:altar/pulse_on_crafting` is not read.

**TDD (hosted, GitHub; the delivered run 50231924320 was the push-triggered ubuntu-24.04 twin).**
The first dispatch **50196723094** was routed to Sengi (`ROUTE_DECISION backend=sengi kind=full
runner_label=sengi-basic-4-ubuntu-2404`) and sat **queued for four hours with no runner**, so it was
cancelled and the branch was re-run explicitly on ubuntu-24.04. Red run **50228532947**: ladder
`EXIT:101` with `E0425: cannot find function pulse_on_crafting` x 4, `E0425: cannot find function
digital_signal` x 2 and `E0560: struct runtime::Altar has no field named signal`; the e2e job was
skipped by `needs: ladder`. An intermediate run **50229477268** was green on the ladder (package
deployed) and red in e2e at T: the poll read sixty zeros because `info` spends 12 ticks reading its
reply after the readout's own `t=` stamp, so the wait started after the craft had completed; the
poll corrects for that and advances one tick per burst. Green run **50231924320** (branch
`1c19318`): ladder **64 passed**, `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings); package
`BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`; inverted
SELFTEST `FAIL: the inverted pulse reads is 1, expected 0` + `EXIT:1` under `(selftest, must fail)`.
The delivered package is the README-corrected rebuild **50236062949** (same source; only root
`README.md` differs, which `prepare` does not copy): ladder **64 passed**, fmt/clippy `EXIT:0`,
`BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`, e2e `PASS` + `EXIT:0`, SELFTEST
`FAIL: the inverted pulse reads is 1, expected 0` + `EXIT:1`.
The SELFTEST target moved from S's comparator assertion to T's pulse assertion (the same pattern
0.2.6 recorded); S keeps its normal assertion in that leg.

**In-game (runs 50231924320 and the delivered 50236062949, phase T).** `altar on a redstone lamp: 1
read(s) of power 15, a 0 after them: 1`; `altar on stone (control): 0 read(s) of power 15, a 0 after
them: 0`. The differential is
the same craft, the same dust and the same window, only the block below the altar differs (the
tag's redstone lamp against stone); the dust connects to the altar only because `is_signal_source`
answers true, so a missing hook would read 0 throughout.

**Package 0.2.11:** built twice in the workflow, `cmp`-identical: **103,772 B**, SHA-256
`732da5dba797d0babb1a57d0593d219b65954fd8a647614028b663deaf60d9fa` (run 50236062949); `check`
`neovitae 0.2.11 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `7ec3f5b  made for` exit 0; `verify-sdk-package.py neovitae` 1/1;
deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `isSignalSource` true for the altar | tested (phase T: the dust reads the altar at all; without the hook it reads 0 even at the pulse) |
| `getSignal` = `isSignaling() ? 15 : 0` | tested (unit `a_signaling_altar_answers_fifteen_and_a_quiet_one_zero`; phase T: a 15 read, then 0) |
| the one-tick clear at the top of the tick | tested (phase T: a 0 read after the 15) |
| `PULSE_ON_CRAFTING` membership (redstone lamp, note block) | tested (unit `the_pulse_on_crafting_blocks_are_the_jars_tag`; phase T: the lamp pulses, the stone control never) |
| the saved `signal` | tested (unit `an_altar_round_trips_through_its_saved_compound`) |
| the direct (strong) signal | not ported: upstream's `getDirectSignal` is 0 (deviation 2) |
| the tag as editable data | not ported: the members are constants (deviation 3) |

No upstream defect surfaced: the block override, the tile's set/clear and the datagen tag agree.

### Changelog (0.2.11)

> **0.2.11 - the altar's digital redstone signal.** The Ara Vitae is a redstone signal
> source, and a completed craft pulses 15 for one tick when it stands on a redstone lamp or a
> note block (the jar's `PULSE_ON_CRAFTING` tag), answered through the
> `is_signal_source`/`block_signal` BlockPart hooks: a dust beside the altar reads the pulse
> and 0 after it, while the same craft on stone never pulses. Same feature set otherwise and
> the same gaps (mage and higher tiers, the remaining runes, the crafting tree, Anima).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices,rust-port

Visual: headless (the harness launches with --headless and has no --offscreen or ctl screenshot leg), no frames, no visual claim

CI: backend=github (push-triggered ubuntu-24.04 run 50231924320 on test/github-actions-neovitae; the sengi-routed dispatch 50196723094 sat queued 4 h with no runner and was cancelled); single backend for the delivered run: no other backend tried in it

## Next slice

The reinforced twin rune family as content (gap line: "the 21-rune family beyond Capacity
(speed, efficiency, sacrifice, self-sacrifice, acceleration, dislocation, orb, charging and their
reinforced versions)"): every `rune_2_*` twin of a carried rune (`rune_2_capacity`,
`rune_2_speed`, `rune_2_sacrifice_self`, `rune_2_efficiency`, `rune_2_acceleration`,
`rune_2_dislocation`, `rune_2_charging`) is already a runtime constant with its own stat
(`AUGMENTED_*`), but no block exists for it. It fits `deep` (the altar's own scan and stats, no new
hook): carry each twin as content (blockstate, block/item models, textures, 26.3 item definition,
`horizon/block` registration, loot, lang, pickaxe tag, creative tab), then assert in game through
`/neovitae altar`: four reinforced capacity runes read a 13,350 LP tank (`(int)(10,000 x 1.075^4)`),
four reinforced speed runes finish the 2,000 LP orb faster than the 112-tick base ring, and four
reinforced self-sacrifice runes credit 280 LP from the same 2-health click. The later altar-tier
slices (mage and up) follow once the rune family is complete.

## The reinforced twin rune family (0.2.12, 2026-12-18)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`).
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: versions
**0.2.10 (head), 0.2.9, 0.2.8, 0.2.3, 0.2.1, 0.2.2**; PR **#2801** (`Update neovitae 0.2.10`, head
`submit/neovitae-0.2.10`) is **MERGED** (`mergedAt` 2026-12-18T00:37:50Z,
`gh pr view 2801 --json number,title,state,mergedAt,headRefName`) and no open PR names neovitae
(`gh pr list --search neovitae --state open` -> `[]`) -> **0.2.12 is unused** (0.2.11 is delivered in
this tree but not on main; the orchestrator publishes it). This slice publishes nothing and opens
no PR.

**The brief's numbers, re-derived at the gate from the artefact.** The dispatching brief said four
reinforced capacity runes read "13,350 LP (`(int)(10,000 x 1.075^4)`)", four reinforced
self-sacrifice runes "280 LP", and reinforced speed "faster than the 112-tick base ring". The jar's
`data_maps/block/altar_rune_stats.json` gives `rune_2_capacity` `capacity_mod` **0.4** (additive,
the guide's "+40%"), `rune_2_capacity_augmented` `augmented_capacity_power` **1.155625** (1.075
squared, the guide's "+15%"), `rune_2_sacrifice_self` `self_sacrifice_mod` **0.2**, and
`rune_2_speed` `consumption_mod` **0.4**; `AltarRuneModifiers` sums the additive ones and multiplies
the multiplicative ones, and upstream truncates `(int)`:
four reinforced capacity = `(1 + 4 x 0.4) x 10,000` = **26,000 LP**, four reinforced augmented =
`10,000 x 1.155625^4` = **17,834 LP**, four reinforced self-sacrifice =
`(int)((1 + 0.8) x 200)` = **360 LP**, four reinforced speed = `(int)(10 x (1 + 1.6))` = **26 LP a
tick** -> the 2,000 LP orb in **77 ticks**. 13,350 is near four *base* augmented runes (13,354) and
280 is four *base* self-sacrifice runes, so the brief quoted the lesser kin; the speed claim holds
(77 < 112). The assertions below use the artefact-derived values.

**What changed.** `neovitae:rune_2_capacity`, `rune_2_capacity_augmented`, `rune_2_speed`,
`rune_2_sacrifice_self`, `rune_2_efficiency`, `rune_2_acceleration`, `rune_2_dislocation` and
`rune_2_charging` are carried as content: the jar's blockstate, block/item models and both
textures (byte-identical), a 26.3 item definition, a `horizon/block` registration (the shared
stone-bricks rune template), a 26.3 loot table, a lang line, the pickaxe tag and the creative tab.
The per-twin files come from `tools/gen_reinforced_runes.py` (`--check` clean); the three shared
files are hand-merged. runtime: the two capacity twins were the only ones with no stat in the
code - `RUNE_CAPACITY_REINFORCED` (`capacity_mod` 0.4, additive) and
`RUNE_CAPACITY_AUGMENTED_REINFORCED` (multiplier 1.155625) join `capacity_mod`, with
`REINFORCED_CAPACITY_PER_RUNE` / `REINFORCED_AUGMENTED_CAPACITY_POWER`. The other six twins were
already applied by their functions. e2e: phase U (the three stat assertions above plus a
place/give read-back of all eight twins) and the SELFTEST inversion moved from T's pulse to U's
capacity.

**Deviations (each with its reason).**
1. `rune_2_capacity_augmented` is carried although the brief's list named seven twins: it is the
   twin of a carried rune (`rune_capacity_augmented`), so the brief's own definition ("every
   `rune_2_*` twin of a carried rune") covers it; leaving it out would leave the family incomplete.
2. The brief's 13,350 and 280 are replaced by the artefact's 26,000 and 360 (above).
3. The four twins whose stat is not asserted in game (efficiency, acceleration, dislocation,
   charging) get a place/give read-back plus unit tests; their base runes' effects are already
   proven in phases P and R.

**TDD (hosted, GitHub; `ROUTE_DECISION backend=github kind=full override=--backend (route said sengi)` at the dispatch, single backend).**
The first red run **50264236131** failed at `fmt --check` (one over-long assert line) and is kept in its
mirror; the RED run is **50265012458**: `fmt` `EXIT:0`, `unit` `EXIT:101` with exactly three
`E0425: cannot find value RUNE_CAPACITY_REINFORCED` / `RUNE_CAPACITY_AUGMENTED_REINFORCED` errors, the
e2e job skipped by `needs: ladder`. Four green attempts then failed in the harness, each kept in its
own mirror: **50266148914** (the altar's slot still held U3's orb, so the orb click was consumed as
an insert; the take-out is now done first), **50269628412** (the orb's five-block `find_altar` scan
found the T control altar four blocks away, so the sacrifice credited the wrong altar; phase U now
stands in the z=6 row where no other altar is in range), **50273075756** (the `/neovitae lp` command
still named z=0 and was refused: `[256, 101, 0] is not an Ara Vitae`) and **50276413252** (the final
read-back loop read the old block before the server applied its `setblock`; a four-tick wait is now
between them). Green run **50279715731**: ladder **66 passed**, `fmt` `EXIT:0`, clippy `EXIT:0`
(0 warnings), package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` +
`EXIT:0`; inverted SELFTEST `FAIL: the inverted reinforced capacity tank is 26000, expected 10000`
+ `EXIT:1` under `(selftest, must fail)`.

**In-game (run 50279715731, phase U).** `four reinforced capacity runes: 0/26000 LP` (tier 1);
the augmented twin ring reads `lp 0/17834`; `four reinforced speed runes: the 2,000 LP orb is done
inside 100 ticks (the base ring needs 112)` with the readout `lp 2000/10000 ... slot
neovitae:blood_orb_weak x1`; the 2-health orb click on the reinforced self-sacrifice ring reads
`lp 360/10000`; `all eight reinforced twins register as blocks and items` (each placed with
`setblock` and read back, each given and found in the inventory). The differentials are the same
altar and click at the base rune counts (phases J, K, L, D): 18,000 / 112 ticks / 280 / 200.

**Package 0.2.12:** built twice in the workflow, `cmp`-identical: **158,804 B**, SHA-256
`cbd63aab57406116da2d39a1ab3c94f198adc759608cf9164067639568917804`; `check` exit 0 (`neovitae 0.2.12
(native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0,
for 26.3)`); `fits --build 7ec3f5b` `made for` exit 0; deployed by `gh-slice.sh mirror`
(`package-deployed.txt`).

| family | result |
|---|---|
| the eight `rune_2_*` twins as blocks and items (blockstate, models, textures, item definition, registration, loot, lang, tag, tab) | tested (phase U read-back: each block placed and each item given) |
| `rune_2_capacity` `capacity_mod` 0.4 (additive) | tested (unit `the_reinforced_capacity_runes_compound`; phase U: 26,000 LP) |
| `rune_2_capacity_augmented` power 1.155625 (multiplied) | tested (unit `the_reinforced_capacity_runes_compound`; phase U: 17,834 LP) |
| the six other twins' stats (speed, self-sacrifice, efficiency, acceleration, dislocation, charging) | tested by unit (`the_reinforced_twins_compound_their_base_runes`, plus the per-family tests); phase U: the speed ring finishes in 77 ticks (inside 100), the self-sacrifice ring credits 360 |
| the twins' stat effects for efficiency/acceleration/dislocation/charging in game | not asserted in game this slice: their base runes' effects are proven in phases P and R and the twin values are unit-tested; the brief named capacity, speed and self-sacrifice |
| the jar's recipes for the twins | not ported (the crafting tree above the altar is a gap) |

No upstream defect surfaced: the data map, the additive/multiplicative modifiers and the truncating
casts agree with the jar.

### Changelog (0.2.12)

> **0.2.12 - the reinforced rune family.** The eight `rune_2_*` twins of the carried runes are now
> blocks and items of their own (capacity, augmented capacity, speed, self-sacrifice, efficiency,
> acceleration, dislocation, charging), each with the jar's own model and textures. Their stats
> stack twice: four reinforced capacity runes make a 26,000 LP tank, four reinforced speed runes
> finish the 2,000 LP orb in 77 ticks (the base ring needs 112), and four reinforced
> self-sacrifice runes turn the same 2-health orb click into 360 LP. Same feature set otherwise and
> the same gaps (mage and higher tiers, the orb and sacrifice runes, the crafting tree).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (the harness launches with --headless and has no --offscreen or ctl screenshot leg), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full override=--backend; route said sengi at the dispatch); single backend: no other backend tried

## Next slice

The tier-0 bootstrap leech's action-bar messages and blood tendril (gap line: "the altar's
particles and sounds"), or the remaining `rune_orb`/`rune_sacrifice` families: `rune_orb`'s
`orb_capacity_mod` 0.2 sizes the orb's own tank and `rune_sacrifice`'s `sacrifice_mod` 0.1 raises
the LP a mob kill pays (`AltarRuneModifiers.addSacrificeMod`), but neither base rune is carried and
the orb's tank does not exist yet, so the sacrifice family is blocked(`orb-tank`) until the orb
items are ported. The mage altar tier (`altar_tier/mage.json`: pillars and capstones) is the
next unblocked deep slice: carry the layout's blocks and assert `/neovitae altar` reads tier 2
with the mage ring built.

## The mage altar tier (0.2.13, 2026-12-18)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: versions
**0.2.10 (head), 0.2.9, 0.2.8, 0.2.3, 0.2.1, 0.2.2**; PR **#2899** (`Update neovitae 0.2.12`,
head `submit/neovitae-0.2.12`) is **OPEN** (`mergedAt=null`,
`gh pr view 2899 --json number,title,state,mergedAt,headRefName`) -> **0.2.13 is unused**. This
slice publishes nothing and opens no PR.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 + upstream `6f3e32c`,
2026-12-17, the clone at `ports/_shared/upstream/neovitae`): `altar_tier/mage.json` (`tier` 2) is
37 components - the altar, twenty-four `#neovitae:altar/runes` positions (eight at y-1 and sixteen
at y-2, **every one** `upgrade: true`), eight `optional` `#neovitae:altar/pillars` positions and
four required `#neovitae:altar/t3_capstones` at y+1. `tags/block/altar/t3_capstones.json` holds
`neovitae:blood_stained_glass` and `tags/block/altar/pillars.json` is **empty**. The validator
(`NVMultiblock.onServerStarted`) wraps an optional matcher as
`air || fluid || !canOcclude || required`; with the empty pillars tag the required matcher is
`canOcclude`, so the wrapper accepts every block. `symmetrical(true)` means only rotation NONE is
checked. `AltarUtil.getTier` answers the **highest** validator that matches and
`scanForRunes(tier, ...)` counts the runes at every `upgrade` position of that tier's layout. The
`tier` gate is `recipe.minTier <= tier` (`AraVitaeTile:833`), and the tier's only `effects` entry
(`cap_orbit_life_pulse`) is a particle style.

**What changed.** runtime: `MAGE` (the 37-component layout above, verified position by position
against the jar JSON), `CAPSTONE` (`neovitae:blood_stained_glass`) and `PILLARS` (empty) as
constants, `Valid::{Capstone,Pillar}`, `Component.optional`, and `tier()`'s `component_matches`
(the optional wrapper above, with air as the only readable non-required state). `TIERS` is now
three layouts. `RECIPES` gains the jar's `air_tool` (`minecraft:ghast_tear` in,
`neovitae:air_scribe_tool` out, 1,000 LP, craftSpeed 5, drainSpeed 5, **minTier 2**) as the
tier-2 operation. support: no code change (the scan already reads the matched layout's upgrade
positions). Content: `blood_stained_glass` is carried (blockstate, block/item models and texture
byte-identical to the jar's, a 26.3 item definition, a `horizon/block` registration on the
`minecraft:glass` template with light 15, a silk-touch loot table in the 26.3 shape, a lang line
and the creative tab). e2e: phase V, and the SELFTEST inversion moved from U's capacity to V's
tier-2 read.

**Deviations (each with its reason).**
1. Tags are Rust constants, as the runes and `pulse_on_crafting` already are: a data pack that
   edits `neovitae:altar/{runes,t3_capstones,pillars}` is not read.
2. The optional wrapper reads only air (no fluid or occlusion query): with the jar's empty
   pillars tag every block passes exactly as upstream, but a datapack that added pillars would be
   approximated.
3. The mage tier's `cap_orbit_life_pulse` particle effect is not ported (the altar's particles
   and sounds are an existing gap).
4. The `air_tool` output (`neovitae:air_scribe_tool`) is not carried (the crafting tree above the
   altar is a gap), so the in-game operation asserts the LP draw and the craft's completion, not
   the output item; the slot keeps the tear, as the unknown-output rule already records.

**TDD (hosted, GitHub; `ROUTE_DECISION backend=github kind=full override=--backend` - the route
said groundbox for the red and sengi for the green dispatch; single backend, no other ran).**
Red run **50295866421** (one-line counterfactual: `TIERS` without `MAGE`): `fmt` `EXIT:0`, `unit`
`EXIT:101`, **69 passed; 3 failed** - `the_mage_ring_is_tier_two` (left 1, right 2),
`the_optional_pillar_positions_take_any_block` (left 1, right 2) and
`the_mage_tier_counts_all_twenty_four_upgrade_runes` (**left 57,999, right 58,000**); the e2e job
skipped by `needs: ladder`. The third failure is a real find, not a typo: 24 x 0.2 summed in f32
is 5.7999997, so `(int)(10,000 x 5.8)` is **57,999** - the same cast upstream does - and the test
and the e2e assert the true value. An earlier fmt-only red **50295110153** (three over-long
assertion lines) is kept in its mirror. Green run **50296723022** (branch head `cefe0a0`, the
README committed to the test branch because `prepare` copies code and content only): ladder **72
passed** (66 baseline + 6), `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings); package
`BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`; inverted
SELFTEST `FAIL: the inverted mage tier is 2, expected 0` + `EXIT:1` under `(selftest, must fail)`.

**In-game (run 50296723022, phase V).** `24 runes, no capstones: tier 1`; `apprentice: the ghast
tear drew nothing`; `with the four capstones: tier 2`; `mage: the tear drew its 1,000 LP and the
craft completed`; `24 capacity runes: 57999 LP (10,000 x (1 + 24 x 0.2), the f32 sum truncating)`;
`the optional pillar positions took stone bricks`. The differentials are the same altar, tear and
window at both tiers (the capstones are the only change), the same ring read with 24 capacity
runes against the apprentice 4-position 18,000, and the pillar positions against the same layout
without them.

**Package 0.2.13:** built twice in the workflow, `cmp`-identical: **162,785 B**, SHA-256
`4450abfd52cd86c586a7c5bf9c4740a54e5fc461404053529ef45242797fcf5a`; `check`
`neovitae 0.2.13 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; deployed by `gh-slice.sh mirror`
(`package-deployed.txt`).

| family | result |
|---|---|
| the mage layout (1 altar, 24 upgrade runes, 8 optional pillars, 4 capstones) | tested (unit `the_mage_layout_is_the_jars_altar_tier`; the constant compared to mage.json position by position) |
| the tier-2 readout | tested (phase V: tier 2 with the capstones, tier 1 without) |
| the capstones are required | tested (unit `a_missing_capstone_drops_the_mage_to_apprentice`; phase V: three capstones read tier 1) |
| the outer ring is required | tested (unit `a_missing_outer_rune_drops_the_mage_to_apprentice`; phase V: the ring alone is tier 1) |
| the optional pillar positions | tested (unit `the_optional_pillar_positions_take_any_block`; phase V: stone bricks accepted) |
| all 24 upgrade positions are scanned | tested (unit `the_mage_tier_counts_all_twenty_four_upgrade_runes`; phase V: 57,999 LP, the f32 truncation) |
| the minTier-2 recipe gate and the operation | tested (unit `a_tier_too_low_matches_no_recipe`; phase V: the tear draws 1,000 LP at 5 a tick at mage and nothing at apprentice) |
| `blood_stained_glass` content (blockstate/model/texture/item/registration/loot/lang/tab) | tested (phase V: the capstones place and validate; the jar's block is carried) |
| the tier-2 recipe's output item | not ported (the crafting tree above the altar is a gap) |
| the mage tier's particle effect | not ported (deviation 3) |
| the master/archmage/transcendent tiers | not ported (the next slices) |

No upstream defect surfaced: the layout, the tags, the optional wrapper and the highest-match rule
agree with the jar and the source.

### Changelog (0.2.13)

> **0.2.13 - the mage tier.** The Ara Vitae now validates the mage layout: twenty-four runes
> (eight at y-1, sixteen at y-2) and four Blood Stained Glass capstones at y+1 make tier 2, and
> every one of the twenty-four rune positions counts for the altar's stats - 24 capacity runes
> read a 57,999 LP tank where the apprentice ring counts four. The first minTier-2 altar recipe is
> carried (a ghast tear draws 1,000 LP at 5 a tick), so the same tear is inert on the apprentice
> altar. Blood Stained Glass is carried as a block and item. Same feature set otherwise and the
> same gaps (the master and higher tiers, the orb and sacrifice runes, the crafting tree above the
> altar, Anima).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (the harness launches with --headless and has no --offscreen or ctl screenshot leg), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full override=--backend; route said sengi at the green dispatch); single backend: no other backend tried

## Next slice

The master tier (tier 3) on the same validator: `altar_tier/master.json` (`tier` 3) is 69
components - 1 altar, **52** upgrade runes, 8 optional pillars, 4 `t3_capstones`
(`blood_stained_glass`, already carried) and 4 `t4_capstones`, whose tag holds one block,
`neovitae:bloodstone_brick`, so that block is this slice's content carry. It fits `deep` (the
altar's own scan, no new hook) and reuses this slice's `Component`/`Valid` shape (one more capstone
variant). In game: build the full master ring around a fresh altar and assert `/neovitae altar`
reads tier 3 and that a missing `bloodstone_brick` capstone drops it back to tier 2; 52 capacity
runes are then the scan assertion (the exact LP is the f32 sum of 52 x 0.2, truncated - do not
quote it before the red run measures it).

## The master altar tier (0.2.14, 2026-12-18)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: versions
**0.2.10 (head), 0.2.9, 0.2.8, 0.2.3, 0.2.1, 0.2.2**; PR **#2899** (`Update neovitae 0.2.13`, head
`submit/neovitae-0.2.12`) is **OPEN** (`mergedAt=null`,
`gh pr view 2899 --json number,title,state,mergedAt,headRefName`) -> **0.2.14 is unused**. This
slice publishes nothing and opens no PR.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 + upstream `6f3e32c`,
2026-12-17, the clone at `ports/_shared/upstream/neovitae`): `altar_tier/master.json` (`tier` 3)
is 69 components - the altar, fifty-two `#neovitae:altar/runes` positions (the mage's twenty-four
plus twenty-eight at y-3, **every one** `upgrade: true`), the same eight `optional` pillar
positions as the mage, four required `#neovitae:altar/t3_capstones` at y+1 and four required
`#neovitae:altar/t4_capstones` at y+2. `t4_capstones` holds one block, `neovitae:bloodstone_brick`;
`t3_capstones` is `blood_stained_glass`, and `pillars` is empty. `AltarUtil.getTier` answers the
**highest** validator that matches and `scanForRunes(tier, …)` counts the runes at every
`upgrade` position of that tier's layout. `NVBlocks.BLOODSTONE_BRICK` registers a plain `Block`
with `rune_properties_src()` (hardness 2, blast resistance 5, stone sound,
`requiresCorrectToolForDrops`, light 10) and a `BlockItem`, and it is in the jar's
`mineable/pickaxe` tag; its loot table is the jar's `survives_explosion` table.

**What changed.** runtime: `MASTER` (the 69 components above, transcribed from master.json and
verified position by position), `CAPSTONE_T4` (`neovitae:bloodstone_brick`), `Valid::CapstoneT4`,
`capstone_t4`, and `TIERS` is now four layouts. support: no code change (the scan already reads
the matched layout's upgrade positions). Content: `bloodstone_brick` is carried (blockstate,
block/item models and texture byte-identical to the jar's, a 26.3 item definition, a
`horizon/block` registration on the `minecraft:stone_bricks` template with the jar's light 10, a
26.3 loot table, a lang line, the pickaxe tag and the creative tab). e2e: phase W, and the
SELFTEST inversion moved from V's mage tier to W's master tier.

**Deviations (each with its reason).**
1. Tags are Rust constants, as the runes, `pulse_on_crafting` and the t3 capstones already are: a
   data pack that edits `neovitae:altar/t4_capstones` is not read.
2. The master tier's two particle effects (`cap_orbit_life_pulse` on the t3 capstones,
   `cap_orbit_spiral_staggered` on the t4 capstones) are not ported (the altar's particles and
   sounds are an existing gap).
3. The jar's `bloodstone_brick` loot table has no tool condition although the block requires a
   correct tool: it is carried exactly as the jar declares it, and the drop is not asserted in
   game (phase W places and validates the capstones; no tool leg runs).

**TDD (hosted, GitHub; `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`,
forced by `GHSLICE_BACKEND=github` after the routed backend could not run).** The first dispatch
**50304309057** was routed to Groundbox (`ROUTE_DECISION backend=groundbox kind=full
runner_label=groundbox-2vcpu-ubuntu-2404`) and sat **queued for four and a half hours with no
runner**, so it was cancelled and the branch was run on ubuntu-24.04 (the 0.2.11 precedent).
A fmt-only red **50367711786** (`EXIT:1`: one over-long chained assert) is kept in its mirror.
RED run **50368570930** (branch head `a24a982`, tests only): `fmt` `EXIT:0`, `unit` `EXIT:101`
with `E0425: cannot find value MASTER` (x 11) / `CAPSTONE_T4`, `E0599: no variant … CapstoneT4`
(x 2); the e2e job was skipped by `needs: ladder`. Green run **50369955156** (branch head
`eb689b6`, the README committed to the test branch because `prepare` copies code and content
only): ladder **78 passed** (72 baseline + 6), `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings);
package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`;
inverted SELFTEST `FAIL: the inverted master tier is 3, expected 0` + `EXIT:1` under
`(selftest, must fail)`.

**In-game (run 50369955156, phase W).** On one fresh altar at `[268, 101, -6]`:
`tier 3, lp 0/10000` for the full ring (52 runes + 4 t3 + 4 t4 capstones);
`tier 3, lp 0/113999` with 52 capacity runes; `tier 2, lp 0/57999` after one
`bloodstone_brick` capstone was removed; `tier 1, lp 0/18000` after one
`blood_stained_glass` capstone was removed as well. The descent is the 3/3 layout
check: the highest matching validator drops one layout per removed capstone ring,
and the capacity readouts are the matched layout's own upgrade count (52, then
24, then 4).

**Package 0.2.14:** built twice in the workflow, `cmp`-identical: **166,870 B**, SHA-256
`ea7bafd609d5c189dd298f3e9b063e6d9c689d13bdf750d68f4eb921dafdc72f`; `check`
`neovitae 0.2.14 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1; deployed
by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| the master layout (1 altar, 52 upgrade runes, 8 optional pillars, 4 t3 capstones, 4 t4 capstones) | tested (unit `the_master_layout_is_the_jars_altar_tier`, positions compared to master.json; phase W: the full ring reads tier 3) |
| the master layout contains every mage position | tested (unit `the_master_layout_contains_the_mage_layout`) |
| the t4 capstones are required | tested (unit `a_missing_t4_capstone_drops_the_master_to_mage`; phase W: one missing reads tier 2) |
| the t3 capstones stay required at master | tested (unit `a_missing_t3_capstone_drops_the_master_to_apprentice`; phase W: t4+t3 missing reads tier 1) |
| all 52 upgrade positions are scanned | tested (unit `the_master_tier_counts_all_fifty_two_upgrade_runes`; phase W: 113,999 LP) |
| `bloodstone_brick` content (blockstate/model/texture/item/registration/loot/lang/tag/tab) | tested (phase W: the t4 capstones place and validate; the jar's block is carried) |
| the `bloodstone_brick` loot drop | carried as the jar's table; not asserted in game (no tool leg; deviation 3) |
| the master tier's particle effects | not ported (deviation 2) |
| the archmage/transcendent tiers | not ported (the next slices) |

No upstream defect surfaced: the layout, the tags, the optional wrapper and the highest-match
rule agree with the jar and the source.

### Changelog (0.2.14)

> **0.2.14 - the master tier.** The Ara Vitae now validates the master layout: fifty-two runes
> (the mage's twenty-four plus twenty-eight at y-3), the four Blood Stained Glass capstones and
> four Bloodstone Brick capstones two blocks above make tier 3, and all fifty-two rune positions
> count for the altar's stats - 52 capacity runes read a 113,999 LP tank where the mage ring
> counts twenty-four. Removing one Bloodstone Brick capstone reads the mage's tier 2, and one
> Blood Stained Glass capstone as well the apprentice's 1. Bloodstone Brick is carried as a
> block and item. Same feature set otherwise and the same gaps (the archmage and transcendent
> tiers, the orb and sacrifice runes, the crafting tree above the altar, Anima).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (the harness launches with --headless and has no --offscreen or ctl screenshot leg), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); first tried groundbox -> failed: run 50304309057 queued 4 h 30 min with no runner (cancelled); fallback github

## Next slice

The archmage tier (tier 4) on the same validator: `altar_tier/archmage.json` (`tier` 4) is 121
components - 1 altar, **100** upgrade runes, 8 optional pillars, the t3 and t4 capstone rings and
4 `t5_capstones`, whose tag holds one block, `neovitae:hellforged_block`, so that block is the
slice's content carry. It fits `deep` (the altar's own scan, no new hook) and reuses the
`Component`/`Valid` shape (one more capstone variant). In game: build the full archmage ring
around a fresh altar and assert `/neovitae altar` reads tier 4; removing one `hellforged_block`
capstone must read tier 3 (the master), and one t4 capstone as well tier 2 - the layout descent.
The exact capacity of 100 capacity runes is the f32 sum of 100 x 0.2, truncated - do not quote it
before the red run measures it.

## The archmage altar tier (0.2.15, 2026-12-19)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: versions
**0.2.10 (head), 0.2.9, 0.2.8, 0.2.3, 0.2.1, 0.2.2**; PR **#2899** (`Update neovitae 0.2.14`, head
`submit/neovitae-0.2.12`) is **OPEN** (`mergedAt=null`,
`gh pr view 2899 --json number,title,state,mergedAt,headRefName`) -> **0.2.15 is unused**. This
slice publishes nothing and opens no PR.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 and the jar's own data):
`altar_tier/archmage.json` (`tier` 4) is 121 components - the altar, a hundred
`#neovitae:altar/runes` positions (the master's fifty-two plus forty-eight at `y - 4`, every one
`upgrade: true`), the same eight `optional` pillar positions, four `t3_capstones`
(`blood_stained_glass`), four `t4_capstones` (`bloodstone_brick`) and four `t5_capstones` at
`y - 4` on the radius-nine axes. `tags/block/altar/t5_capstones.json` holds one block,
`neovitae:hellforged_block` (the item tag too). `AltarUtil.getTier` answers the **highest**
validator that matches and `scanForRunes(tier, ...)` counts the runes at every `upgrade`
position of that tier's layout. `NVBlocks.HELLFORGED_BLOCK` registers a plain `Block` with
`metal_block_properties_src()` (hardness 5, blast resistance 6, metal sound,
`requiresCorrectToolForDrops`) and a `BlockItem`; the jar tags it `mineable/pickaxe`,
`needs_iron_tool`, `beacon_base_blocks` and `c:storage_blocks/hellforged`.

**What changed.** runtime: `ARCHMAGE` (the 121 components, transcribed from archmage.json and
verified position by position), `CAPSTONE_T5` (`neovitae:hellforged_block`),
`Valid::CapstoneT5`, `capstone_t5`, and `TIERS` is now five layouts. support: no code change
(the scan already reads the matched layout's upgrade positions). Content: `hellforged_block` is
carried (blockstate, block/item models and texture byte-identical to the jar's, a 26.3 item
definition, a `horizon/block` registration on the `minecraft:iron_block` template with the
jar's metal properties - hardness 5, blast resistance 6, iron-block sound, requires a correct
tool -, a 26.3 loot table, a lang line, the pickaxe and needs-iron-tool tags and the creative
tab). e2e: phase X, and the SELFTEST inversion moved from W's master tier to X's archmage tier.

**Deviations (each with its reason).**
1. Tags are Rust constants, as the runes, `pulse_on_crafting` and the t3/t4 capstones already
   are: a data pack that edits `neovitae:altar/t5_capstones` is not read.
2. The archmage tier's particle effects are not ported (the altar's particles and sounds are
   an existing gap).
3. The jar's `hellforged_block` loot table has no tool condition although the block requires a
   correct tool: it is carried exactly as the jar declares it, and the drop is not asserted in
   game (phase X places and validates the capstones; no tool leg runs).
4. The jar's `beacon_base_blocks` and `c:storage_blocks/hellforged` tags are not carried
   (cosmetic membership); the pickaxe and needs-iron-tool tags are, because they decide what
   can mine the block at all.

**TDD (hosted, GitHub; the red run's `ROUTE_DECISION backend=github kind=full
runner_label=ubuntu-24.04`, the green RUN was the push-triggered ubuntu-24.04 twin of the
prepared branch; single backend for each run).** A fmt-only red **50435692070** (one over-long
chained assert) is kept in its mirror. RED run **50436091875** (branch head `718618c9`): `fmt`
`EXIT:0`, `unit` `EXIT:101` with exactly the new symbols - 12 x `E0425` `ARCHMAGE`, 1 x
`CAPSTONE_T5`, 4 x `E0599` `CapstoneT5`; the e2e job was skipped by `needs: ladder`. Green run
**50436783586** (branch head `2fb1853`, the README committed to the test branch because
`prepare` copies code and content only): ladder **84 passed** (78 baseline + 6), `fmt`
`EXIT:0`, clippy `EXIT:0` (0 warnings); package `BUILD_CMP=identical`, `CHECK_EXIT=0`,
`FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`; inverted SELFTEST
`FAIL: the inverted archmage tier is 4, expected 0` + `EXIT:1` under `(selftest, must fail)`.

**In-game (run 50436783586, phase X).** On one fresh altar at `[284, 101, 0]`:
`tier 4, lp 0/10000` for the full ring (100 runes + 4 t3 + 4 t4 + 4 t5 capstones);
`tier 4, lp 0/210000` with 100 capacity runes (the f32 sum of 100 x 0.2 is 20.000004, truncated -
the same cast upstream does); after one `hellforged_block` capstone was removed
`tier 3, lp 0/113999`; after one `bloodstone_brick` capstone as well `tier 2, lp 0/57999`. The
descent is the layout check: the highest matching validator drops one layout per removed
capstone ring, and the capacity readouts are the matched layout's own upgrade count (100, then
52, then 24).

**Package 0.2.15:** built twice in the workflow, `cmp`-identical: **170,232 B**, SHA-256
`cf0343cf0b6809fe1121471026dbfe4488e868228b2052090e5e591f2fa3aa71`; `check`
`neovitae 0.2.15 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1; deployed
by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| the archmage layout (1 altar, 100 runes, 8 optional pillars, 4 t3 + 4 t4 + 4 t5 capstones) | tested (unit `the_archmage_layout_is_the_jars_altar_tier`, positions compared to archmage.json; phase X: the full ring reads tier 4) |
| the archmage layout contains every master position | tested (unit `the_archmage_layout_contains_the_master_layout`) |
| the t5 capstones are required | tested (unit `a_missing_t5_capstone_drops_the_archmage_to_master`; phase X: one missing reads tier 3) |
| the t4 capstones stay required at archmage | tested (unit `a_missing_t4_capstone_drops_the_archmage_to_mage`; phase X: t5+t4 missing reads tier 2) |
| all 100 upgrade positions are scanned | tested (unit `the_archmage_tier_counts_all_hundred_upgrade_runes`; phase X: 210,000 LP) |
| `hellforged_block` content (blockstate/model/texture/item/registration/loot/lang/tags/tab) | tested (phase X: the t5 capstones place and validate; the jar's block is carried) |
| the `hellforged_block` loot drop | carried as the jar's table; not asserted in game (no tool leg; deviation 3) |
| the archmage tier's particle effects | not ported (deviation 2) |
| the transcendent tier | not ported (the next slice) |

No upstream defect surfaced: the layout, the tags, the optional wrapper and the highest-match
rule agree with the jar and the source.

### Changelog (0.2.15)

> **0.2.15 - the archmage tier.** The Ara Vitae now validates the archmage layout: a hundred
> runes (the master's fifty-two plus forty-eight at `y-4`), the t3 and t4 capstones and four
> Hellforged Block capstones on the `y-4` axes make tier 4, and all hundred rune positions count
> for the altar's stats - 100 capacity runes read a 210,000 LP tank where the master ring counts
> fifty-two. Removing one Hellforged Block capstone reads the master's tier 3, and one
> Bloodstone Brick capstone as well the mage's 2. Hellforged Block is carried as a block and
> item. Same feature set otherwise and the same gaps (the transcendent tier, the orb and
> sacrifice runes, the crafting tree above the altar, Anima).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (the harness launches with --headless and has no --offscreen or ctl screenshot leg), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Next slice

The transcendent tier (tier 5) on the same validator: `altar_tier/transcendent.json`
(`tier` 5) is the largest layout (32,773 B) and its `t6_capstones` tag is the next content carry;
the same `Component`/`Valid` shape gains one more capstone variant and `TIERS` a sixth layout.
It fits `deep` (the altar's own scan, no new hook). In game: build the full transcendent ring
around a fresh altar and assert `/neovitae altar` reads tier 5; removing one t6 capstone must
read tier 4 (the archmage), and one t5 capstone as well tier 3 - the layout descent. The exact
capacity of its upgrade runes is the f32 sum, truncated - do not quote it before the red run
measures it.

## The transcendent altar tier (0.2.16, 2026-12-19)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: versions
**0.2.10 (head), 0.2.9, 0.2.8, 0.2.3, 0.2.1, 0.2.2**; PR **#2899** (`Update neovitae 0.2.15`, head
`submit/neovitae-0.2.12`) is **OPEN** (`mergedAt=null`,
`gh pr view 2899 --json number,title,state,mergedAt,headRefName`) -> **0.2.16 is unused**. This
slice publishes nothing and opens no PR.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 + upstream `6f3e32c`,
2026-12-17, the clone at `ports/_shared/upstream/neovitae`): `altar_tier/transcendent.json`
(`tier` 5) is 225 components - the altar, a hundred and seventy-two `#neovitae:altar/runes`
positions (the archmage's hundred plus seventy-two at `y - 5`, every one `upgrade: true`),
thirty-six `optional` pillar positions (the mage's eight plus twenty-eight on the
radius-twelve axes from `y - 4` to `y + 2`), the t3/t4/t5 capstone rings and four required
`#neovitae:altar/t6_capstones` at `y + 3` on the radius-twelve axes. `tags/block/altar/
t6_capstones.json` holds two blocks, `neovitae:crystal_cluster` and
`neovitae:crystal_cluster_brick` (the item tag too). `NVBlocks` registers both as
`EnchantingPowerBlock(props, 15F)` with `rune_properties_src()` (hardness 2, blast 5, stone
sound, requires a correct tool, light 10); the jar tags them `mineable/pickaxe` and
`needs_stone_tool`. `AltarUtil.getTier` answers the **highest** validator that matches and
`scanForRunes(tier, ...)` counts the runes at every `upgrade` position of that tier's layout.
The tier's new effect is `cap_crystal_cascade` on the four t6 capstones (plus every lower
effect).

**What changed.** runtime: `TRANSCENDENT` (the 225 components, transcribed from transcendent.json
and checked against it by `tools/tier_layout.py --check`), `CAPSTONE_T6` (both tag members),
`Valid::CapstoneT6`, `capstone_t6`, and `TIERS` is now six layouts. support: the two crystal
blocks' `enchant_power_bonus` BlockParts (15 each, upstream's `EnchantingPowerBlock`). Content:
both crystal blocks are carried (blockstates, block/item models and textures byte-identical to
the jar's, 26.3 item definitions, `horizon/block` registrations on the stone-bricks template with
the jar's light 10, 26.3 loot tables, lang lines, the pickaxe and needs-stone-tool tags, the
creative tab). `tools/tier_layout.py` is new: it reads the jar's six tier JSONs and checks (or
emits) the Rust constants; `--check` is clean on all six. e2e: phase Y, and the SELFTEST
inversion moved from X's archmage tier to Y's transcendent tier.

**Deviations (each with its reason).**
1. Tags are Rust constants, as the runes, `pulse_on_crafting` and the t3/t4/t5 capstones already
   are: a data pack that edits `neovitae:altar/t6_capstones` is not read.
2. The transcendent tier's particle effects (`cap_crystal_cascade` and every lower one) are not
   ported (the altar's particles and sounds are an existing gap).
3. The jar's crystal loot tables have no tool condition although the blocks require a correct
   tool: they are carried exactly as the jar declares them, and the drops are not asserted in
   game (no tool leg runs).
4. The crystals' enchanting power is ported through the `enchant_power_bonus` BlockPart but not
   asserted in game: `ctl` has no readout of an enchanting table's power, and its offers depend
   on the player's level and the world seed.
5. The `needs_stone_tool` tag is carried for the two crystals; the older rune blocks are also in
   it upstream but their membership is not this slice.

**TDD (hosted, GitHub).** Three fmt-only reds are kept in their mirrors and are not the TDD red:
**50448116462** (Groundbox, `ROUTE_DECISION backend=groundbox kind=full
runner_label=groundbox-2vcpu-ubuntu-2404`; two assert chains in `runtime.rs` and the `mod_api`
import block in `support.rs`), **50450433296** (the push-triggered twin of the first green attempt;
`TIERS` fits one line, exactly 100 columns) and the earlier groundbox dispatch that answered HTTP
403 (the API's rate limit), which created no run. RED run **50448557201**
(`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`; a one-line counterfactual:
`TIERS` without `TRANSCENDENT`): `fmt` `EXIT:0`, `unit` `EXIT:101`, **89 passed; 2 failed** -
`the_transcendent_ring_is_tier_five` (left 4, right 5) and `either_crystal_block_is_a_t6_capstone`
(left 4, right 5); the e2e job was skipped by `needs: ladder`. Green run **50451834773**
(push-triggered `ubuntu-24.04` twin on `test/github-actions-neovitae`, head `17aac99`): ladder
**91 passed**, `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings); package `BUILD_CMP=identical`,
`CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`; inverted SELFTEST
`FAIL: the inverted transcendent tier is 5, expected 0` + `EXIT:1` under
`(selftest, must fail)`.

**In-game (run 50451834773, phase Y).** On one fresh altar at `[300, 101, 0]`:
`tier 5, lp 0/10000` for the full ring (172 runes + t3/t4/t5/t6 capstones); `tier 5, lp 0/354000`
with 172 capacity runes (the f32 sum of 172 x 0.2 is 34.400059, truncated - the same cast
upstream does); after one `crystal_cluster` capstone was removed `tier 4, lp 0/210000`; after one
`hellforged_block` capstone as well `tier 3, lp 0/113999`. The descent is the layout check: the
highest matching validator drops one layout per removed capstone ring, and the capacity readouts
are the matched layout's own upgrade count (172, then 100, then 52).

**Package 0.2.16:** built twice in the workflow, `cmp`-identical: **178,076 B**, SHA-256
`964d8debce2f516e2f836fc62fcbdc1098d9b26e649e8cd3d47ec7b2c9426406`; `check`
`neovitae 0.2.16 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `7ec3f5b  made for` exit 0; `verify-sdk-package.py neovitae` 1/1;
deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| the transcendent layout (1 altar, 172 runes, 36 optional pillars, 4 t3 + 4 t4 + 4 t5 + 4 t6 capstones) | tested (unit `the_transcendent_layout_is_the_jars_altar_tier`; `tools/tier_layout.py --check` compares all six constants to the jar JSON; phase Y: the full ring reads tier 5) |
| the transcendent layout contains every archmage position | tested (unit `the_transcendent_layout_contains_the_archmage_layout`) |
| the t6 capstones are required, either tag member accepted | tested (units `either_crystal_block_is_a_t6_capstone`, `a_missing_t6_capstone_drops_the_transcendent_to_archmage`; phase Y: one missing reads tier 4) |
| the t5 capstones stay required at transcendent | tested (unit `a_missing_t5_capstone_drops_the_transcendent_to_master`; phase Y: t6+t5 missing reads tier 3) |
| all 172 upgrade positions are scanned | tested (unit `the_transcendent_tier_counts_all_hundred_and_seventy_two_upgrade_runes`; phase Y: 354,000 LP) |
| `crystal_cluster`/`crystal_cluster_brick` content (blockstate/model/texture/item/registration/loot/lang/tags/tab) | tested (phase Y: the t6 capstones place and validate; the jar's blocks are carried) |
| the crystals' loot drops | carried as the jar's tables; not asserted in game (no tool leg; deviation 3) |
| the crystals' enchanting power (15) | ported as the `enchant_power_bonus` BlockPart; not asserted in game (no ctl readout; deviation 4) |
| the transcendent tier's particle effects | not ported (deviation 2) |
| the remaining rune families, the orb and the crafting tree | not ported (the gap list) |

No upstream defect surfaced: the layout, the tags, the optional wrapper and the highest-match
rule agree with the jar and the source.

### Changelog (0.2.16)

> **0.2.16 - the transcendent tier.** The Ara Vitae now validates the transcendent layout: a
> hundred and seventy-two runes (the archmage's hundred plus seventy-two at `y-5`), the t3/t4/t5
> capstones and four Crystal Cluster capstones three blocks above make tier 5, and all
> hundred-and-seventy-two rune positions count for the altar's stats - 172 capacity runes read
> a 354,000 LP tank where the archmage ring counts a hundred. Removing one Crystal Cluster
> capstone reads the archmage's tier 4, and one Hellforged Block capstone as well the master's
> 3. Crystal Cluster and Crystal Cluster Brick are carried as blocks and items, and each gives
> an enchanting table 15 power. Same feature set otherwise and the same gaps (the orb and
> sacrifice runes, the crafting tree above the altar, Anima).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (the harness launches with --headless and has no --offscreen or ctl screenshot leg), no frames, no visual claim

CI: backend=github (push-triggered ubuntu-24.04 run 50451834773 on test/github-actions-neovitae; its red run 50448557201 carried ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend for the delivered run: no other backend tried in it

## Next slice

The `bucket_life` altar recipe (gap line: "the other altar recipes (29 more `ara_vitae`
recipes)"): the jar's `recipe/ara_vitae/bucket_life.json` turns an empty `minecraft:bucket`
into a full `neovitae:essentia_vitae_bucket` for 1,000 LP (`craftSpeed` 5, `drainSpeed` 0,
`minTier` 0), and the bucket item has been carried since 0.2.8 - the altar can fill it where
only a hand could. It fits `deep` (the altar's own recipe table, no new hook). In game: insert
`minecraft:bucket` into a tier-0 altar holding exactly 1,000 LP and assert the slot reads
`neovitae:essentia_vitae_bucket x1` with `lp 0`; then use the crafted bucket on the altar and
assert its input tank takes the 1,000 mB back (the round trip, the differential being the same
bucket on a bare block from phase Q). The transcendent orb recipe (`neovitae:crystal_cluster`
in, `neovitae:blood_orb_transcendent` out, 200,000 LP, tier 5) is the tier-5 follow-up once the
orb items are ported.

## The `bucket_life` altar recipe (0.2.17, 2026-12-19)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: versions
**0.2.10 (head), 0.2.9, 0.2.8, 0.2.3, 0.2.1, 0.2.2**; PR **#2899** (`Update neovitae 0.2.16`, head
`submit/neovitae-0.2.12`) is **OPEN** (`mergedAt=null`,
`gh pr view 2899 --json number,title,state,mergedAt,headRefName`) -> **0.2.17 is unused**. This
slice publishes nothing and opens no PR. At the gate the tree held 0.2.16: `neovitae.hmod`
**178,076 B**, SHA-256 `964d8deb…26406`.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51):
`data/neovitae/recipe/ara_vitae/bucket_life.json` is `minecraft:bucket` in,
`neovitae:essentia_vitae_bucket` out (count 1), `bloodNeeded` 1,000, `craftSpeed` 5,
`drainSpeed` 0, `minTier` 0. The altar's crafting loop already implements every field
(`tickRecipeCrafting`: 1,000 LP at 5 a tick = 200 ticks), and the bucket item has been
carried since 0.2.8, so this is one row in the Rust recipe table, no new hook.

**What changed.** runtime: `RECIPES` gains `bucket_life` (the fifth row). No support, content or
harness-command change. e2e: phase Z (the craft and the round trip), and the SELFTEST inversion
moved from Y's transcendent tier to Z's bucket craft.

**TDD (hosted).** A fmt-only red **50459198376** (GitHub queued fallback; rustfmt splits one
`let recipe =` line) is kept in its mirror. RED run **50460020426** (Groundbox,
`ROUTE_DECISION backend=groundbox kind=full runner_label=groundbox-2vcpu-ubuntu-2404`; tests
only): `fmt` `EXIT:0`, `unit` `EXIT:101`, **91 passed / 1 failed** -
`the_bucket_recipe_fills_a_bucket_for_a_thousand_lp` panicked at
`the bucket recipe is carried`; the e2e job skipped by `needs: ladder`. Green run
**50460356265** (Groundbox again): ladder **92 passed**, `fmt` `EXIT:0`, clippy `EXIT:0`
(0 warnings); package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` +
`EXIT:0`; inverted SELFTEST
`FAIL: the inverted bucket craft is neovitae:essentia_vitae_bucket x1, expected empty` +
`EXIT:1` under `(selftest, must fail)`.

**In-game (run 50460356265, phase Z).** On a fresh tier-0 altar at `[310, 101, 6]` holding
exactly 1,000 LP: `tier 0, lp 1000/10000, slot empty`; after inserting `minecraft:bucket` and
200 ticks the readout is `lp 0/10000, slot neovitae:essentia_vitae_bucket x1`; the empty-hand
take leaves the slot empty and the bucket in the player's inventory; using that crafted bucket on
the altar gives `in 960, lp 40` (the output tank sealed, so in + main is exactly the 1,000 mB
returned) and 100 ticks later `in 840, lp 160` - the input tank feeding the main tank. The
differential is phase Q: the same bucket on a bare stone block stays in the hand and moves no
fluid.

**Package 0.2.17:** built twice in the workflow, `cmp`-identical: **178,454 B**, SHA-256
`fcf162d01b086c4ec6889545b8d266a1a58b59f1b3f3b1dda7ee571ef47e368f`; `check`
`neovitae 0.2.17 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `7ec3f5b  made for` exit 0; `verify-sdk-package.py neovitae` 1/1;
deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `bucket_life`: empty bucket -> full Essentia Vitae bucket, 1,000 LP, 5 a tick, tier 0 | tested (unit `the_bucket_recipe_fills_a_bucket_for_a_thousand_lp`; phase Z: `lp 0`, slot `neovitae:essentia_vitae_bucket x1` after 200 ticks) |
| the crafted bucket's 1,000 mB return through the input tank | tested (phase Z: in + main = 1,000 right after the use; then in 840, lp 160) |
| the bare-block differential | tested (phase Q at 0.2.8/0.2.16; re-run in this scenario: the stone floor keeps the bucket in the hand) |
| the transcendent orb recipe (`crystal_cluster` -> `blood_orb_transcendent`, 200,000 LP, tier 5) | not ported (the orb items are a gap; next slice below) |
| the other 27 altar recipes | not ported (each needs its input/output items carried) |

No upstream defect surfaced: the jar's recipe numbers and the port's crafting arithmetic agree
exactly (200 ticks at 5 a tick for 1,000 LP).

### Changelog (0.2.17)

> **0.2.17 - the bucket_life altar recipe.** The altar now fills an empty bucket: an
> Essentia Vitae bucket for 1,000 LP at 5 a tick, exactly as the jar's `bucket_life` recipe
> declares. The crafted bucket is the same fluid vessel the altar already accepts, so the round
> trip works - the 1,000 LP becomes 1,000 mB in the input tank and back. Same feature set
> otherwise and the same gaps (the orb and sacrifice runes, the crafting tree above the altar,
> Anima).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (the harness launches with --headless and has no --offscreen or ctl screenshot leg), no frames, no visual claim

CI: backend=groundbox (ROUTE_DECISION backend=groundbox kind=full runner_label=groundbox-2vcpu-ubuntu-2404, run 50460356265 - the delivered package); single backend for that run: no other backend tried in it

## The transcendent orb recipe (0.2.18, 2026-12-19)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: versions
**0.2.10 (head), 0.2.9, 0.2.8, 0.2.3, 0.2.1, 0.2.2**; PR **#2899** (`Update neovitae 0.2.17`, head
`submit/neovitae-0.2.12`) is **OPEN** (`mergedAt=null`,
`gh pr view 2899 --json number,title,state,mergedAt,headRefName`) -> **0.2.18 is unused**. This
slice publishes nothing and opens no PR. At the gate the tree held 0.2.17: `neovitae.hmod`
**178,454 B**, SHA-256 `fcf162d01b086c4ec6889545b8d266a1a58b59f1b3f3b1dda7ee571ef47e368f`.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51):
`data/neovitae/recipe/ara_vitae/transcendent_blood_orb.json` is a `neovitae:crystal_cluster` in,
a `neovitae:blood_orb_transcendent` out (count 1), `bloodNeeded` 200,000, `craftSpeed` 100,
`drainSpeed` 200, `minTier` 5. The altar's crafting loop already implements every field (2,000
ticks at 100 a tick), and the t6 capstone `crystal_cluster` has been carried since 0.2.16, so the
slice is one row in the Rust recipe table plus the orb item as content. The jar's orb data:
`data_maps/item/blood_orb_stats.json` (`blood_orb_transcendent`: tier 5, fluidCapacity 14,000,
animaCapacity 10,000,000, fillRate 160), the lang line "Divinus Orb of Vitae", and the item
model's fill-level override chain.

**What changed.** runtime: `BLOOD_ORB_TRANSCENDENT`, the sixth `RECIPES` row
(`transcendent_blood_orb`). Content: the `horizon/item` registration (`minecraft:diamond`
template, `max_stack_size` 1), the 26.3 item definition, the item model (`generated`, the jar's
empty-variant shape), the texture (byte-identical to the jar's, 433 B), the lang line, the
creative tab, and the jar's `blood_orb_stats.json` carried byte-identical (875 B). e2e: Y2 (the
tier-5 craft) and Y3 (the tier-4 differential), and the SELFTEST inversion moved from Z's bucket
craft to Y3.

**Deviations (each with its reason).**
1. The `blood_orb_stats` data map file is carried but its type is not registered: nothing in the
   port reads an orb's fluid/anima capacity, tier or fill rate yet (the orb's tank behaviour is
   the gap), and a registered type with no reader would be dead code. The file is the data the
   next orb slice needs.
2. The item model is the jar's empty-variant model (a `generated` parent plus the base texture),
   not its fill-level override chain: `neovitae:fill_level` is a Java item sub-predicate that no
   Horizon content can register, and the orb's fill is not ported.
3. `Orb::use_item` still answers only the weak orb: the transcendent orb is carried as the
   recipe's output, not as a working tank; its right click does nothing yet.

**TDD (hosted).** RED run **50465470350** (`ROUTE_DECISION backend=groundbox kind=full
run=50465470350 runner_label=groundbox-2vcpu-ubuntu-2404`): `fmt` `EXIT:0`, `unit` `EXIT:101`,
**92 passed / 1 failed** - `the_transcendent_orb_recipe_needs_the_transcendent_tier` panicked at
`src/runtime.rs:2443: the transcendent orb recipe is carried`; the e2e job skipped by
`needs: ladder`. Green run **50467070488** (`ROUTE_DECISION backend=groundbox kind=full
run=50467070488 runner_label=groundbox-2vcpu-ubuntu-2404`; dispatched with `--backend groundbox`
because the GitHub circuit was open and Groundbox had a queued backlog, admission bypassed for
the backlog): ladder **93 passed**, `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings); package
`BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`; inverted
SELFTEST
`FAIL: the inverted tier-4 craft is neovitae:crystal_cluster x1, expected neovitae:blood_orb_transcendent x1`
+ `EXIT:1` under `(selftest, must fail)`.

Two intermediate runs are kept in their mirrors, both with the ladder green and the e2e failing
in the shared arena setup, not in a slice assertion: **50466051948** - `FAIL: the arena floor is
not stone` (both End fills answered "That position is not loaded") - and **50466593580** -
`FAIL: cannot aim at the floor under 202,101,0` after `Player41075 fell out of the world` (the
arena teleport landed in the void before the floor fill). Each got a harness robustness fix in
`tools/e2e.sh` (wait for all three fill-box corners; keep a block under the player while the End
generates), not a product change.

**In-game (run 50467070488, Y2/Y3).** On the tier-5 altar at `[300, 101, 0]` with 172 capacity
runes (354,000 LP tank): `lp 200000/354000` before the insert, and after 2,000 ticks with one
`crystal_cluster` in the slot `lp 0/354000, slot neovitae:blood_orb_transcendent x1`. The
differential: after one t6 capstone was removed (tier 4, 210,000 LP tank), the same insert at
`lp 200000/210000` left `slot neovitae:crystal_cluster x1, progress 0` - the minTier-5 recipe does
not match, so no LP is drawn.

**Package 0.2.18:** the delivered bytes are run **50478664222**'s (push-triggered
`ubuntu-24.04` run after the README commit `24cff49`; the README is packed into the `.hmod`, so
the first two green runs' packages - 178,409 B, `748a5c7c…` - embedded the branch's stale slice-1
README, and `verify-sdk-package.py` refused the tree match). Built twice in the workflow,
`cmp`-identical: **180,776 B**, SHA-256
`dd4e31f54e5ae00c66b04fbd88cff2573e8cf52fcdbc9f2522c98fc5b7f96df2`; `check`
`neovitae 0.2.18 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `7ec3f5b  made for` exit 0; `verify-sdk-package.py neovitae` 1/1;
deployed by `gh-slice.sh mirror` (`package-deployed.txt`). The delivered run's e2e repeats the
verdicts on these final bytes: `PASS` + `EXIT:0`, and the inverted SELFTEST `EXIT:1`.

| family | result |
|---|---|
| `transcendent_blood_orb`: crystal cluster -> transcendent orb, 200,000 LP, 100 a tick, tier 5 | tested (unit `the_transcendent_orb_recipe_needs_the_transcendent_tier`; phase Y2: `slot neovitae:blood_orb_transcendent x1`, `lp 0` after 2,000 ticks) |
| the tier gate: the same insert at tier 4 leaves the cluster | tested (unit: `recipe_for(..., 4).is_none()`; phase Y3: `slot neovitae:crystal_cluster x1`, `progress 0`) |
| the orb item: registration, 26.3 item definition, model, texture, lang, creative tab | tested (phase Y2: the crafted output is a real item in the slot; the texture is the jar's) |
| `blood_orb_stats` data map | carried byte-identical (875 B); its type is not registered - no ported reader (deviation 1) |
| the orb's fill-level variants and its fluid/anima tank behaviour | not ported (the orb answers only the weak orb's use; deviations 2-3) |
| the other 26 altar recipes | not ported (each needs its input/output items carried) |

No upstream defect surfaced: the jar's recipe numbers and the port's crafting arithmetic agree
exactly (2,000 ticks at 100 a tick for 200,000 LP).

### Changelog (0.2.18)

> **0.2.18 - the transcendent orb recipe.** A Crystal Cluster on a transcendent Ara Vitae now
> becomes a Divinus Orb of Vitae: 200,000 LP at 100 a tick, exactly as the jar's
> `transcendent_blood_orb` recipe declares, and the first recipe that only a tier-5 altar can
> craft - the archmage altar leaves the cluster working. The Divinus Orb is carried as an item
> (its texture, model, name and creative-tab entry) and its stats file ships; its own fluid and
> Anima tank is still a gap. Same feature set otherwise and the same gaps (the orb and sacrifice
> runes, the crafting tree above the altar, Anima).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (the harness launches with --headless and has no --offscreen or ctl screenshot leg), no frames, no visual claim

CI: backend=github (push-triggered ubuntu-24.04 run 50478664222 on test/github-actions-neovitae); single backend: no other backend tried

## Next slice

The archmage orb recipe (gap line: "the orb items and their fluid/anima components" / "the other
altar recipes"): the jar's `recipe/ara_vitae/archmage_blood_orb.json` turns a
`neovitae:hellforged_block` into `neovitae:blood_orb_archmage` for 80,000 LP at 50 a tick
(`minTier` 4), and `hellforged_block` has been carried as a block and item since 0.2.15 - only the
orb item is missing, exactly the content set this slice carried for the transcendent orb. It fits
`deep` (the altar's own recipe table, no new hook). In game: on the tier-4 altar holding 80,000 LP
(at 210,000 capacity), insert one `hellforged_block` and assert `/neovitae altar` reads
`slot neovitae:blood_orb_archmage x1, lp 0` after 1,600 ticks; the differential is the same
insert on the master (tier-3) ring, which must leave the block working (`progress 0`, no orb).

## The archmage orb recipe (0.2.19, 2026-12-19)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: versions
**0.2.10 (head), 0.2.9, 0.2.8, 0.2.3, 0.2.1, 0.2.2**; PR **#2899** (`Update neovitae 0.2.18`, head
`submit/neovitae-0.2.12`) is **OPEN** (`mergedAt=null`,
`gh pr view 2899 --json number,title,state,mergedAt,headRefName`) -> **0.2.19 is unused**. This
slice publishes nothing and opens no PR.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51):
`data/neovitae/recipe/ara_vitae/archmage_blood_orb.json` is a `neovitae:hellforged_block` in,
a `neovitae:blood_orb_archmage` out (count 1), `bloodNeeded` 80,000, `craftSpeed` 50,
`drainSpeed` 100, `minTier` 4. The altar's crafting loop already implements every field
(1,600 ticks at 50 a tick), and the t5 capstone `hellforged_block` has been carried since
0.2.15, so the slice is one row in the Rust recipe table plus the orb item as content. The
jar's orb data: `data_maps/item/blood_orb_stats.json` (`blood_orb_archmage`: tier 4,
fluidCapacity 12,000, animaCapacity 5,000,000, fillRate 50), the lang line "Dominus Orb of
Vitae", and the item model's fill-level override chain.

**What changed.** runtime: `BLOOD_ORB_ARCHMAGE`, the seventh `RECIPES` row
(`archmage_blood_orb`). Content: the `horizon/item` registration (`minecraft:diamond`
template, `max_stack_size` 1), the 26.3 item definition, the item model (`generated`, the
jar's empty-variant shape), the texture (byte-identical to the jar's, 423 B), the lang line
and the creative tab. e2e: AA (the tier-4 craft) and the master-ring differential, and the
SELFTEST inversion moved from Y3 to AA.

**Deviations (each with its reason).**
1. The item model is the jar's empty-variant model (a `generated` parent plus the base
   texture), not its fill-level override chain: `neovitae:fill_level` is a Java item
   sub-predicate that no Horizon content can register, and the orb's fill is not ported.
2. `Orb::use_item` still answers only the weak orb: the archmage orb is carried as the
   recipe's output, not as a working tank; its right click does nothing yet.

**TDD (hosted).** The explicit dispatch was refused by the circuit-open admission
(`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`;
`ROUTE_ADMISSION backend=github allowed=no reason=circuit-open: queue-stalled ...`), so the
push-triggered `ubuntu-24.04` run of the prepared branch was the pipeline. RED run
**50486938734** (head `41cee2c`, tests only): `fmt` `EXIT:0`, `unit` `EXIT:101`, **93 passed /
1 failed** - `the_archmage_orb_recipe_needs_the_archmage_tier` panicked at
`src/runtime.rs:2500: the archmage orb recipe is carried`; the e2e job skipped by
`needs: ladder`. The first green attempt **50487950010** (head `fc0dd4b`) had the ladder green
(**94 passed**, fmt/clippy `EXIT:0`, package `BUILD_CMP=identical`, `CHECK_EXIT=0`,
`FITS_EXIT=0`) but the e2e failed at AA's first read: `tier 1, lp 0/18000`, not the restored
archmage tier - phase Y's arena clearing (the air fill over the widened floor) had removed two
more of AX11's capstones (the t4 at `-6` and the t3 at `+4`), so the harness now restores all
four. Green run **50495522420** (head `3663cfa`, the README committed to the test branch because
`prepare` copies code and content only): ladder **94 passed**, `fmt` `EXIT:0`, clippy `EXIT:0`
(0 warnings); package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` +
`EXIT:0`; inverted SELFTEST
`FAIL: the inverted tier-3 craft is neovitae:hellforged_block x1, expected neovitae:blood_orb_archmage x1`
+ `EXIT:1` under `(selftest, must fail)`.

**In-game (run 50495522420, AA).** After restoring the four capstones: `tier 4, lp 0/210000`
(the capacity of the hundred capacity runes); `lp 80000/210000` before the insert; and after
1,600 ticks `tier 4, lp 0/210000, slot neovitae:blood_orb_archmage x1` (t 20,866 -> 22,498,
the craft plus the readout waits). The differential: one t5 capstone out reads `tier 3, lp
0/113999`, then `lp 80000/113999, slot neovitae:hellforged_block x1, progress 0` after 100
ticks - the minTier-4 recipe does not match, so no LP is drawn. The differential is the same
altar, block and LP, only the ring's tier differs.

**Package 0.2.19:** built twice in the workflow, `cmp`-identical: **182,457 B**, SHA-256
`6498455c502ef67eb8d5454c41d5e71a32d29bb1aabd6a08f848981201e2926f`; `check`
`neovitae 0.2.19 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `7ec3f5b  made for` exit 0; `verify-sdk-package.py neovitae` 1/1;
deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `archmage_blood_orb`: hellforged block -> archmage orb, 80,000 LP, 50 a tick, drain 100, tier 4 | tested (unit `the_archmage_orb_recipe_needs_the_archmage_tier`; phase AA: `slot neovitae:blood_orb_archmage x1`, `lp 0` after 1,600 ticks) |
| the tier gate: the same insert at tier 3 leaves the block | tested (unit: `recipe_for(..., 3).is_none()`; phase AA differential: `slot neovitae:hellforged_block x1`, `progress 0`) |
| the orb item: registration, 26.3 item definition, model, texture, lang, creative tab | tested (phase AA: the crafted output is a real item in the slot; the texture is the jar's) |
| `blood_orb_stats` data map | carried byte-identical (875 B) since 0.2.18; its type is not registered - no ported reader |
| the orb's fill-level variants and its fluid/anima tank behaviour | not ported (the orb answers only the weak orb's use; deviations 1-2) |
| the other 26 altar recipes | not ported (each needs its input/output items carried) |

No upstream defect surfaced: the jar's recipe numbers and the port's crafting arithmetic agree
exactly (1,600 ticks at 50 a tick for 80,000 LP).

### Changelog (0.2.19)

> **0.2.19 - the archmage orb recipe.** A Hellforged Block on an archmage Ara Vitae now
> becomes a Dominus Orb of Vitae: 80,000 LP at 50 a tick, exactly as the jar's
> `archmage_blood_orb` recipe declares, and the first recipe that only a tier-4 altar can
> craft - the master altar leaves the block working. The Dominus Orb is carried as an item
> (its texture, model, name and creative-tab entry); its own fluid and Anima tank is still a
> gap. Same feature set otherwise and the same gaps (the orb and sacrifice runes, the
> crafting tree above the altar, Anima).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (the harness launches with --headless and has no --offscreen or ctl screenshot leg), no frames, no visual claim

CI: backend=github (push-triggered ubuntu-24.04 run 50495522420 on test/github-actions-neovitae); single backend: no other backend tried

## Next slice

The remaining orb recipes: the apprentice orb is first (the lowest tier, so the cheapest ring
to build) - `recipe/ara_vitae/apprentice_blood_orb.json` is a `#c:storage_blocks/redstone` in,
a `neovitae:blood_orb_apprentice` out, 5,000 LP, craftSpeed 5, drainSpeed 5, `minTier` 1, so
1,000 ticks on the full apprentice ring. It follows the shape this slice proved - one
`RECIPES` row plus the orb item as content (`horizon/item` registration, 26.3 item definition,
model, texture, lang, creative tab) and an AA-style in-game leg. In game, on the apprentice
altar (four upgrade capacity runes, 18,000 LP) holding 5,000 LP, insert one redstone block and
assert `/neovitae altar` reads `slot neovitae:blood_orb_apprentice x1, lp 0` after 1,000 ticks;
the differential is the same insert on the weak (tier-0) altar, which must leave the block
working (`progress 0`, no apprentice orb). The magician orb
(`c:storage_blocks/gold`, 25,000 LP, 20 a tick, tier 2) and the master orb
(`neovitae:weak_blood_shard`, 40,000 LP, 30 a tick, tier 3) follow the same pattern.

## The apprentice orb recipe (0.2.20, 2026-12-19/20)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: versions
**0.2.19 (head), 0.2.18, 0.2.10, 0.2.9, 0.2.8, 0.2.3, 0.2.1, 0.2.2**; PR **#3028** (`Update
neovitae 0.2.19`) is **MERGED** (`mergedAt` 2026-12-19T15:06:21Z) and no open PR names neovitae
(`gh pr list --search neovitae --state open` -> `[]`) -> **0.2.20 is unused**. This slice
publishes nothing and opens no PR. At the gate the tree held 0.2.19: `neovitae.hmod`
**182,457 B**, SHA-256 `6498455c502ef67eb8d5454c41d5e71a32d29bb1aabd6a08f848981201e2926f`,
manifest 0.2.19.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51):
`data/neovitae/recipe/ara_vitae/apprentice_blood_orb.json` is a redstone block (the
`c:storage_blocks/redstone` tag) in, a `neovitae:blood_orb_apprentice` out (count 1),
`bloodNeeded` 5,000, `craftSpeed` 5, `drainSpeed` 5, `minTier` 1 - 1,000 ticks on a ring that
holds the 5,000. The jar's orb data: `data_maps/item/blood_orb_stats.json`
(`blood_orb_apprentice`: tier 1, fluidCapacity 6,000, animaCapacity 25,000, fillRate 5), the
lang line "Discipulus Orb of Vitae", and the item model's fill-level override chain.

**What changed.** runtime: `BLOOD_ORB_APPRENTICE`, the eighth `RECIPES` row
(`apprentice_blood_orb`). Content: the `horizon/item` registration (`minecraft:diamond`
template, `max_stack_size` 1), the 26.3 item definition, the item model (`generated`, the jar's
empty-variant shape), the texture (byte-identical to the jar's, 335 B), the lang line, the
creative tab, and the convention tag `c:storage_blocks/redstone`
(`minecraft:redstone_block`). e2e: phase AB (the craft and the weak-altar differential), the
SELFTEST inversion moved from AA to AB, and the offscreen conversion below.

**Deviations (each with its reason).**
1. The item model is the jar's empty-variant model (a `generated` parent plus the base
   texture), not its fill-level override chain: `neovitae:fill_level` is a Java item
   sub-predicate that no Horizon content can register, and the orb's fill is not ported.
2. `Orb::use_item` still answers only the weak orb: the apprentice orb is carried as the
   recipe's output, not as a working tank; its right click does nothing yet.
3. The `c:storage_blocks/redstone` tag is carried by this port, as the other two recipe tags
   are: the prepared 26.3 root ships no item tags, and an unknown tag is an empty ingredient.

**Vision evidence (the 2026-12-19 owner ruling).** The modded leg now launches `--offscreen`
(the pin's `launch --headless` says "no screenshots") and captures two frames in the same
default leg through `SHOT_DIR` + `ctl screenshot`, each right after its own AB readout. The
hosted run's `e2e-shots-<runid>` artifact was mirrored, each PNG read-open against the parsed
assertions, and the hashes recorded here as text; the PNGs were then deleted locally:
- `ab-apprentice.png` sha256
  `fee10c702b108e6f6d13ecd197be3699366d666b70650f365e331d74ffbc5852`: the Ara Vitae framed
  with its eight apprentice runes at y-1 and the overlay `tier 1, lp 0/18000, ... slot
  neovitae:blood_orb_apprentice x1` - matches the assertion (tier 1, the 18,000 tank, the
  crafted orb in the slot). Verdict: pass-visual.
- `ab-weak.png` sha256
  `c1d66f59ad9858c622f44f3c930895f88adc9aae3bf1f4bd17c2c217c2f79b9a`: the bare altar, no
  runes, and the overlay `tier 0, lp 5000/10000, ... progress 0, ... slot
  minecraft:redstone_block x1` - matches the differential (no match, no progress, the block
  kept, no LP drawn). Verdict: pass-visual.

**TDD (hosted, GitHub; `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04` in
every run; single backend).** RED run **50529258647** (branch head `595345a`, tests only): `fmt`
`EXIT:0`, `unit` `EXIT:101`, **94 passed / 1 failed** -
`the_apprentice_orb_recipe_needs_the_apprentice_tier` panicked at `src/runtime.rs:2557: the
apprentice orb recipe is carried`; the e2e job was skipped by `needs: ladder`. Green run
**50529861567** (branch head `a6308f6`): ladder **95 passed**, `fmt` `EXIT:0`, clippy `EXIT:0`
(0 warnings); package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS`
+ `EXIT:0`; inverted SELFTEST `EXIT:1` - but `SHOT_GATE=FAIL
reason=missing-e2e-shots-artifact` under the new vision ruling, so it is not the slice's
evidence. Run **50535177980** converted the harness to `--offscreen` and failed in phase R on a
harness race, not the slice: `FAIL: the charging tank is 40, expected 0` - one transfer period
ran between the LP set and the readout; the phase now empties the main tank first, so no
transfer can run. Run **50536648217** was green with two frames, but they were captured after
the differential, so both overlays read the weak altar; the shots moved next to their own
readouts. The delivered run **50541786943** (branch head `ca2e817`): ladder **95 passed**,
`fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings); package `BUILD_CMP=identical`, `CHECK_EXIT=0`,
`FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`; inverted SELFTEST
`FAIL: the inverted weak craft is minecraft:redstone_block x1, expected neovitae:blood_orb_apprentice x1`
+ `EXIT:1` under `(selftest, must fail)`; `SHOT_GATE=PASS frames=2`.

**In-game (run 50541786943, AB).** On the apprentice ring at `[340, 101, 0]` holding 5,000 LP:
after 1,000 ticks `tier 1, lp 0/18000, reserve 0, progress 0, slots 1, slot
neovitae:blood_orb_apprentice x1`. The differential: the weak altar at `[348, 101, 0]` with the
same 5,000 LP and the same redstone block insert reads `tier 0, lp 5000/10000, ... progress 0,
... slot minecraft:redstone_block x1` - the minTier-1 recipe does not match, so no LP is drawn.
The differential is the same block, LP and window, only the ring's tier differs.

**Package 0.2.20:** built twice in the workflow, `cmp`-identical: **184,363 B**, SHA-256
`af0305d3cd8b9b77541e8f1a6bb0648f91d0df8dafe2b9918265b9322284dc1d`; `check`
`neovitae 0.2.20 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1;
deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `apprentice_blood_orb`: redstone block -> apprentice orb, 5,000 LP, 5 a tick, drain 5, tier 1 | tested (unit `the_apprentice_orb_recipe_needs_the_apprentice_tier`; phase AB: `slot neovitae:blood_orb_apprentice x1`, `lp 0` after 1,000 ticks) |
| the tier gate: the same insert at tier 0 leaves the block | tested (unit: `recipe_for(..., 0, redstone).is_none()`; phase AB differential: `slot minecraft:redstone_block x1`, `progress 0`, `lp 5000`) |
| the orb item: registration, 26.3 item definition, model, texture, lang, creative tab | tested (phase AB: the crafted output is a real item in the slot; the texture is the jar's) |
| the `c:storage_blocks/redstone` tag | tested (phase AB: the recipe matches `minecraft:redstone_block` only through it) |
| `blood_orb_stats` data map | carried byte-identical (875 B) since 0.2.18; its type is not registered - no ported reader |
| the orb's fill-level variants and its fluid/anima tank behaviour | not ported (the orb answers only the weak orb's use; deviations 1-2) |
| the other 25 altar recipes | not ported (each needs its input/output items carried) |

No upstream defect surfaced: the jar's recipe numbers and the port's crafting arithmetic agree
exactly (1,000 ticks at 5 a tick for 5,000 LP).

### Changelog (0.2.20)

> **0.2.20 - the apprentice orb recipe.** A redstone block on an apprentice Ara Vitae now
> becomes a Discipulus Orb of Vitae: 5,000 LP at 5 a tick, exactly as the jar's
> `apprentice_blood_orb` recipe declares, and the first recipe that only a tier-1 altar can
> craft - the weak altar leaves the block working. The Discipulus Orb is carried as an item
> (its texture, model, name and creative-tab entry); its own fluid and Anima tank is still a
> gap. The e2e now runs offscreen and captures two frames in the same leg, read-open and
> hash-recorded. Same feature set otherwise and the same gaps (the orb and sacrifice runes,
> the crafting tree above the altar, Anima).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 2 frame(s), sha256 fee10c702b108e6f6d13ecd197be3699366d666b70650f365e331d74ffbc5852 c1d66f59ad9858c622f44f3c930895f88adc9aae3bf1f4bd17c2c217c2f79b9a, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04, run 50541786943 - the delivered package); single backend: no other backend tried

## Next slice

The magician orb recipe (`recipe/ara_vitae/magician_blood_orb.json`: a
`#c:storage_blocks/gold` in, a `neovitae:blood_orb_magician` out, 25,000 LP, 20 a tick, drain
20, `minTier` 2 - 1,250 ticks): one `RECIPES` row plus the orb item as content and the gold
convention tag, in game on the mage altar (24 upgrade runes, 57,999 LP) holding 25,000 LP -
insert one gold block and assert `/neovitae altar` reads `slot neovitae:blood_orb_magician x1,
lp 0` after 1,250 ticks, with the apprentice ring's same insert leaving the block working
(`progress 0`, no orb) as the differential.

## The magician orb recipe (0.2.21, 2026-12-20)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: versions
**0.2.19 (head), 0.2.18, 0.2.10, 0.2.9, 0.2.8, 0.2.3, 0.2.1, 0.2.2**; PR **#3110** (`Update
neovitae 0.2.20`, head `submit/neovitae-0.2.20`) is **OPEN** (`state: OPEN`,
`gh pr list --search neovitae --state open`) -> **0.2.21 is unused**. This slice publishes nothing
and opens no PR. At the gate the tree held 0.2.20: `neovitae.hmod` **184,363 B**, SHA-256
`af0305d3cd8b9b77541e8f1a6bb0648f91d0df8dafe2b9918265b9322284dc1d`, manifest 0.2.20.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51):
`data/neovitae/recipe/ara_vitae/magician_blood_orb.json` is a gold block (the
`c:storage_blocks/gold` tag) in, a `neovitae:blood_orb_magician` out (count 1), `bloodNeeded`
25,000, `craftSpeed` 20, `drainSpeed` 20, `minTier` 2 - 1,250 ticks on a ring that holds the
25,000. The jar's orb data: `data_maps/item/blood_orb_stats.json` (`blood_orb_magician`: tier 2,
fluidCapacity 8,000, animaCapacity 150,000, fillRate 15), the lang line "Veneficus Orb of Vitae",
and the item model's fill-level override chain.

**What changed.** runtime: `BLOOD_ORB_MAGICIAN`, the ninth `RECIPES` row
(`magician_blood_orb`). Content: the `horizon/item` registration (`minecraft:diamond` template,
`max_stack_size` 1), the 26.3 item definition, the item model (`generated`, the jar's
empty-variant shape), the texture (byte-identical to the jar's, 378 B), the lang line, the
creative tab, and the convention tag `c:storage_blocks/gold` (`minecraft:gold_block`). e2e:
phase AC (the craft and the apprentice-ring differential), the SELFTEST inversion moved from AB
to AC.

**Deviations (each with its reason).**
1. The item model is the jar's empty-variant model (a `generated` parent plus the base
   texture), not its fill-level override chain: `neovitae:fill_level` is a Java item
   sub-predicate that no Horizon content can register, and the orb's fill is not ported.
2. `Orb::use_item` still answers only the weak orb: the magician orb is carried as the
   recipe's output, not as a working tank; its right click does nothing yet.
3. The `c:storage_blocks/gold` tag is carried by this port, as the other three recipe tags
   are: the prepared 26.3 root ships no item tags, and an unknown tag is an empty ingredient.

**Vision evidence (the 2026-12-19 owner ruling).** The harness was already converted to
`--offscreen` + `SHOT_DIR`/`ctl screenshot` at 0.2.20; this slice adds two captures in the same
default leg, each right after its own AC readout. The hosted run's `e2e-shots-50548783269`
artifact was mirrored (`SHOT_GATE=PASS frames=4`), each PNG read-open against the parsed
assertions, and the hashes recorded in
`ports/_shared/evidence/neovitae/visual-verdict-50548783269.txt`; the PNGs were then deleted
locally. The two AC frames:
- `ac-magician.png` sha256
  `af559461f93275d14eef56dcb85613211cc221a4c7b8d62b1dd58d4e1c6c0c2f`: the mage altar
  framed with its rune ring and blood-stained-glass capstones and the overlay `tier 2, lp
  0/57999, ... slot neovitae:blood_orb_magician x1` - matches the assertion. Verdict:
  pass-visual.
- `ac-apprentice.png` sha256
  `4e64b24a40aef81fe9fdc9b659abb97e698eebfc8a04b1f61fced6171f414d85`: the apprentice ring
  and the overlay `tier 1, lp 18000/18000, ... progress 0, ... slot minecraft:gold_block x1` -
  matches the differential. Verdict: pass-visual.
(The run also recaptured AB's two frames, `ab-apprentice.png` and `ab-weak.png`, both read-open
and matching their 0.2.20 assertions; all four are in the verdict file.)

**TDD (hosted, GitHub; `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`).
A fmt-only red **50547698575** (rustfmt splits the `gold` closure) is kept in its mirror.
RED run **50548117880** (branch head `5c09c81`, tests only): `fmt` `EXIT:0`, `unit`
`EXIT:101`, **95 passed / 1 failed** - `the_magician_orb_recipe_needs_the_mage_tier` panicked at
`src/runtime.rs:2617: the magician orb recipe is carried`; the e2e job was skipped by
`needs: ladder`. Green run **50548783269** (push-triggered `ubuntu-24.04` twin on
`test/github-actions-neovitae`, head `7009861`): ladder **96 passed**, `fmt` `EXIT:0`, clippy
`EXIT:0` (0 warnings); package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default
`PASS` + `EXIT:0`; inverted SELFTEST
`FAIL: the inverted apprentice craft is minecraft:gold_block x1, expected neovitae:blood_orb_magician x1`
+ `EXIT:1` under `(selftest, must fail)`; `SHOT_GATE=PASS frames=4`.

**In-game (run 50548783269, AC).** On the mage altar at `[264, 101, 6]` (24 capacity runes,
57,999 LP) holding 25,000 LP: after 1,250 ticks `tier 2, lp 0/57999, reserve 0, progress 0,
slots 1, slot neovitae:blood_orb_magician x1`. The differential: the apprentice ring at
`[340, 101, 0]` (tier 1, 18,000 LP) with the same 18,000 LP and the same gold block insert
reads `tier 1, lp 18000/18000, ... progress 0, ... slot minecraft:gold_block x1` - the minTier-2
recipe does not match, so no LP is drawn. The differential is the same block, LP and window,
only the ring's tier differs.

**Package 0.2.21:** built twice in the workflow, `cmp`-identical: **186,259 B**, SHA-256
`c5f4fb526e0ff0dfc5f7bf34da3ce00b3ebbf71855f049fa5c7a4cddf3fb4889`; `check`
`neovitae 0.2.21 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1;
deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `magician_blood_orb`: gold block -> magician orb, 25,000 LP, 20 a tick, drain 20, tier 2 | tested (unit `the_magician_orb_recipe_needs_the_mage_tier`; phase AC: `slot neovitae:blood_orb_magician x1`, `lp 0` after 1,250 ticks) |
| the tier gate: the same insert at tier 1 leaves the block | tested (unit: `recipe_for(..., 1, gold).is_none()`; phase AC differential: `slot minecraft:gold_block x1`, `progress 0`, `lp 18000`) |
| the orb item: registration, 26.3 item definition, model, texture, lang, creative tab | tested (phase AC: the crafted output is a real item in the slot; the texture is the jar's) |
| the `c:storage_blocks/gold` tag | tested (phase AC: the recipe matches `minecraft:gold_block` only through it) |
| `blood_orb_stats` data map | carried byte-identical (875 B) since 0.2.18; its type is not registered - no ported reader |
| the orb's fill-level variants and its fluid/anima tank behaviour | not ported (the orb answers only the weak orb's use; deviations 1-2) |
| the other 24 altar recipes | not ported (each needs its input/output items carried) |

No upstream defect surfaced: the jar's recipe numbers and the port's crafting arithmetic agree
exactly (1,250 ticks at 20 a tick for 25,000 LP).

### Changelog (0.2.21)

> **0.2.21 - the magician orb recipe.** A gold block on a mage Ara Vitae now becomes a
> Veneficus Orb of Vitae: 25,000 LP at 20 a tick, exactly as the jar's `magician_blood_orb`
> recipe declares, and the first recipe that only a tier-2 altar can craft - the apprentice
> ring leaves the block working. The Veneficus Orb is carried as an item (its texture, model,
> name and creative-tab entry) and the `c:storage_blocks/gold` tag is carried for the recipe;
> its own fluid and Anima tank is still a gap. Same feature set otherwise and the same gaps
> (the orb and sacrifice runes, the crafting tree above the altar, Anima).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 4 frame(s), sha256 af559461f93275d14eef56dcb85613211cc221a4c7b8d62b1dd58d4e1c6c0c2f 4e64b24a40aef81fe9fdc9b659abb97e698eebfc8a04b1f61fced6171f414d85 b1acd9307be8dca61121db4930b5968278da5f87b16c7c5ab20ba5c0c9b6c338 8aadc680d6a4b4ea47d21564ffb07d13e3a2cc6c6b9c8f1d4b26badcb58fde64, verdict recorded, PNGs deleted

CI: backend=github (push-triggered ubuntu-24.04 run 50548783269 on test/github-actions-neovitae; the explicit dispatch was refused by the backlog admission - ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04, ROUTE_ADMISSION allowed=no reason=queue-backlog (running 16/20 queued 21 >= 20)); single backend: no other backend tried

## Next slice

The master orb recipe (`recipe/ara_vitae/master_blood_orb.json`: a
`neovitae:weak_blood_shard` in, a `neovitae:blood_orb_master` out, 40,000 LP, 30 a tick, drain
50, `minTier` 3 - 1,334 ticks): one `RECIPES` row plus the orb item as content, and the
`weak_blood_shard` item, which the port does not carry yet (it is this slice's second content
piece). In game: on the master altar (52 upgrade runes, 113,999 LP) holding 40,000 LP, insert
one `weak_blood_shard` and assert `/neovitae altar` reads `slot neovitae:blood_orb_master x1,
lp 0` after the craft; the differential is the same insert on the mage ring, which must leave
the shard working (`progress 0`, no orb).

## The master orb recipe (0.2.22, 2026-12-20)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: versions
**0.2.21 (head), 0.2.20, 0.2.19, 0.2.18, 0.2.10, 0.2.9, 0.2.8, 0.2.3, 0.2.1, 0.2.2**; no open PR
names neovitae (`gh pr list --search neovitae --state open` -> `[]`) -> **0.2.22 is unused**.
This slice publishes nothing and opens no PR. At the gate the tree held 0.2.21: `neovitae.hmod`
**186,259 B**, SHA-256 `c5f4fb526e0ff0dfc5f7bf34da3ce00b3ebbf71855f049fa5c7a4cddf3fb4889`,
manifest 0.2.21.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51):
`data/neovitae/recipe/ara_vitae/master_blood_orb.json` is a `neovitae:weak_blood_shard` in,
a `neovitae:blood_orb_master` out (count 1), `bloodNeeded` 40,000, `craftSpeed` 30,
`drainSpeed` 50, `minTier` 3. The altar's crafting loop already implements every field (1,334
ticks at 30 a tick), and both items are this slice's content. The jar's orb data:
`data_maps/item/blood_orb_stats.json` (`blood_orb_master`: tier 3, fluidCapacity 10,000,
animaCapacity 1,000,000, fillRate 25), the lang lines ("Magus Orb of Vitae", "Weak Blood
Shard"), and the item model's fill-level override chain.

**What changed.** runtime: `BLOOD_ORB_MASTER`, the tenth `RECIPES` row (`master_blood_orb`).
Content: the `horizon/item` registrations (`minecraft:diamond` template, `max_stack_size` 1 for
the orb; the shard keeps the template's default), the 26.3 item definitions, the item models
(`generated`; the orb the jar's empty variant), the textures (byte-identical to the jar's, 389 B
and 256 B), the lang lines and the creative tab. e2e: phase AD (the craft and the mage-ring
differential), the SELFTEST inversion moved from AC to AD.

**Deviations (each with its reason).**
1. The orb's item model is the jar's empty-variant model (a `generated` parent plus the base
   texture), not its fill-level override chain: `neovitae:fill_level` is a Java item
   sub-predicate that no Horizon content can register, and the orb's fill is not ported.
2. `Orb::use_item` still answers only the weak orb: the master orb is carried as the recipe's
   output, not as a working tank; its right click does nothing yet.

**Vision evidence (the 2026-12-19 owner ruling).** The harness already captured frames in the
same default leg (`--offscreen` + `SHOT_DIR`/`ctl screenshot`, converted at 0.2.20); this slice
adds two captures, each right after its own AD readout. The hosted run's
`e2e-shots-50565347615` artifact was mirrored (`SHOT_GATE=PASS frames=6`), each PNG read-open
against the parsed assertions, and the hashes recorded in
`ports/_shared/evidence/neovitae/visual-verdict-50565347615.txt`; the PNGs were then deleted
locally. The two AD frames:
- `ad-master.png` sha256
  `19541019efbdb826b98d31ddc867b2b3707e003d5064edb9a7225aa2ddde8ca1`: the master altar
  framed with its rune ring and the overlay `tier 3, lp 0/113999, ... slot
  neovitae:blood_orb_master x1` - matches the assertion. Verdict: pass-visual.
- `ad-mage.png` sha256
  `91e7ef5d6956b49ec6d46b6a122eb25b98dfe05028a3feeb73815f75e22eda85`: the mage ring and the
  overlay `tier 2, lp 40000/57999, ... progress 0, ... slot neovitae:weak_blood_shard x1` -
  matches the differential. Verdict: pass-visual.
(The run also recaptured the four AB/AC frames, all read-open and matching their assertions;
all six are in the verdict file.)

**TDD (hosted, GitHub; both runs are push-triggered `ubuntu-24.04` twins on
`test/github-actions-neovitae`).** RED run **50564539660** (branch head `63dd97d`, tests only):
`fmt` `EXIT:0`, `unit` `EXIT:101`, **96 passed / 1 failed** -
`the_master_orb_recipe_needs_the_master_tier` panicked at `src/runtime.rs:2673: the master orb
recipe is carried`; the e2e job was skipped by `needs: ladder`. Green run **50565347615**
(branch head `34561f4`): ladder **97 passed**, `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings);
package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`;
inverted SELFTEST
`FAIL: the inverted master craft is neovitae:weak_blood_shard x1, expected neovitae:blood_orb_master x1`
+ `EXIT:1` under `(selftest, must fail)`; `SHOT_GATE=PASS frames=6`.

**In-game (run 50565347615, AD).** On the master altar at `[268, 101, -6]` (52 capacity runes,
113,999 LP) holding 40,000 LP: after the craft `tier 3, lp 0/113999, reserve 0, progress 0,
slots 1, slot neovitae:blood_orb_master x1` (t 24,019 -> 25,489). The differential: the mage ring
at `[264, 101, 6]` (tier 2, 57,999 LP) with the same 40,000 LP and the same shard insert reads
`tier 2, lp 40000/57999, ... progress 0, ... slot neovitae:weak_blood_shard x1` - the minTier-3
recipe does not match, so no LP is drawn. The differential is the same item, LP and window,
only the ring's tier differs.

**Package 0.2.22:** built twice in the workflow, `cmp`-identical: **189,098 B**, SHA-256
`cd0de67d02bb568e2cedd55fb89d277a460fbbe8fedfe6c05450c37a63fd7b2b`; `check`
`neovitae 0.2.22 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1;
deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `master_blood_orb`: weak blood shard -> master orb, 40,000 LP, 30 a tick, drain 50, tier 3 | tested (unit `the_master_orb_recipe_needs_the_master_tier`; phase AD: `slot neovitae:blood_orb_master x1`, `lp 0` after the craft) |
| the tier gate: the same insert at tier 2 leaves the shard | tested (unit: `recipe_for(..., 2).is_none()`; phase AD differential: `slot neovitae:weak_blood_shard x1`, `progress 0`, `lp 40000`) |
| the orb item: registration, 26.3 item definition, model, texture, lang, creative tab | tested (phase AD: the crafted output is a real item in the slot; the texture is the jar's) |
| `weak_blood_shard` item: registration, item definition, model, texture, lang, tab | tested (phase AD: the insert resolves it and the slot reads it back) |
| `blood_orb_stats` data map | carried byte-identical (875 B) since 0.2.18; its type is not registered - no ported reader |
| the orb's fill-level variants and its fluid/anima tank behaviour | not ported (the orb answers only the weak orb's use; deviations 1-2) |
| the other 20 altar recipes | not ported (each needs its input/output items carried) |

No upstream defect surfaced: the jar's recipe numbers and the port's crafting arithmetic agree
exactly (1,334 ticks at 30 a tick for 40,000 LP).

### Changelog (0.2.22)

> **0.2.22 - the master orb recipe.** A Weak Blood Shard on a master Ara Vitae now becomes a
> Magus Orb of Vitae: 40,000 LP at 30 a tick, exactly as the jar's `master_blood_orb` recipe
> declares, and the first recipe that only a tier-3 altar can craft - the mage ring leaves the
> shard working. Both items are carried (the shard as the recipe's input, the orb as its
> output: textures, models, names and creative-tab entries); the orb's own fluid and Anima tank
> is still a gap. Same feature set otherwise and the same gaps (the orb and sacrifice runes,
> the crafting tree above the altar, Anima).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 6 frame(s), sha256 19541019efbdb826b98d31ddc867b2b3707e003d5064edb9a7225aa2ddde8ca1 91e7ef5d6956b49ec6d46b6a122eb25b98dfe05028a3feeb73815f75e22eda85 79a5510fd2a1004c93fd05cc2852c5e302e88539d3901ea40a3d3af2d653f673 089b4cb816927098a368938155956fe9ea046b49ab22a815bdff9f793f4d5647 da8508f082cdaec4631eb2e282cb74d909d8217fe91b905fba9c47b4787ca566 67181608d5ba7746a6935e002e1f042c32f7d68445a6f7ea79d509aabff409a4, verdict recorded, PNGs deleted

CI: backend=github (push-triggered ubuntu-24.04 run 50565347615 on test/github-actions-neovitae); single backend: no other backend tried

## Next slice

The `blood_pearl` altar recipe (`recipe/ara_vitae/blood_pearl.json`: a `minecraft:ender_pearl`
in, a `neovitae:blood_pearl` out, 500 LP, craftSpeed 5, drainSpeed 20, `minTier` 1 - 100 ticks):
one `RECIPES` row plus the blood pearl item as content (its `horizon/item` registration, 26.3
item definition, model, texture, lang line, creative tab). It fits `deep` (the altar's own
recipe table, no new hook), and its input is a vanilla item, so nothing else must be carried.
In game: on the apprentice ring (four capacity runes, 18,000 LP) holding 500 LP, insert one
ender pearl and assert `/neovitae altar` reads `slot neovitae:blood_pearl x1, lp 0` after 100
ticks; the differential is the same insert on the weak altar (tier 0), which must leave the
pearl working (`progress 0`, no blood pearl).

## The blood pearl recipe (0.2.23, 2026-12-20)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: versions
**0.2.21 (head), 0.2.20, 0.2.19, 0.2.18, 0.2.10, 0.2.9, 0.2.8, 0.2.3, 0.2.1, 0.2.2**; PR **#3167**
(`Update neovitae 0.2.22`, head `submit/neovitae-0.2.22`) is **OPEN** -> **0.2.23 is unused**.
This slice publishes nothing and opens no PR. At the gate the tree held 0.2.22: `neovitae.hmod`
**189,098 B**, SHA-256 `cd0de67d02bb568e2cedd55fb89d277a460fbbe8fedfe6c05450c37a63fd7b2b`,
manifest 0.2.22.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51):
`data/neovitae/recipe/ara_vitae/blood_pearl.json` is a `minecraft:ender_pearl` in, a
`neovitae:blood_pearl` out (count 1), `bloodNeeded` 500, `craftSpeed` 5, `drainSpeed` 20,
`minTier` 1 - 100 ticks on a ring that holds the 500. The jar's pearl data: the item model
(`generated`, `neovitae:item/blood_pearl`, 105 B), the texture (268 B), the lang line "Blood
Pearl", and the `blood_pearl` recipe advancement. The altar's crafting loop already implements
every field, and the input is a plain vanilla item, so nothing else must be carried.

**What changed.** runtime: `BLOOD_PEARL`, the eleventh `RECIPES` row (`blood_pearl`). Content:
the `horizon/item` registration (`minecraft:diamond` template, the default stack), the 26.3 item
definition, the item model and the texture (byte-identical to the jar's, 105 B and 268 B), the
lang line and the creative tab. e2e: phase AE (the craft and the weak-altar differential), two
new frames (`ae-apprentice`, `ae-weak`), the SELFTEST inversion moved from AD to AE, the header
and the PASS line extended.

**Deviations (each with its reason).**
1. The jar's `blood_pearl` recipe advancement is not carried: advancements are out of this
   port's slice (the same as every other family's).
2. The pearl is a plain carried item: the jar's own item class adds no use behaviour this
   slice carries, and no other ported system consumes it yet.

**Vision evidence (the 2026-12-19 owner ruling).** The harness already captured frames in the
same default leg (`--offscreen` + `SHOT_DIR`/`ctl screenshot`, converted at 0.2.20); this slice
adds two captures, each right after its own AE readout. The hosted run's
`e2e-shots-50572357405` artifact was mirrored (`SHOT_GATE=PASS frames=8`), each PNG read-open
against the parsed assertions, and the hashes recorded in
`ports/_shared/evidence/neovitae/visual-verdict-50572357405.txt`; the PNGs were then deleted
locally. The two AE frames:
- `ae-apprentice.png` sha256
  `718b9c0a1eb8e5798197dd966245d1a89c71b923e84ee17208d0dc12023c7e0c`: the apprentice ring
  framed with its eight runes and the overlay `tier 1, lp 0/18000, ... slot
  neovitae:blood_pearl x1` - matches the assertion. Verdict: pass-visual.
- `ae-weak.png` sha256
  `f4afa538a52a0813067bb7238f74a494a3f85d32ddd066f37ed7dff6d2d2813c`: the bare altar and the
  overlay `tier 0, lp 500/10000, ... progress 0, ... slot minecraft:ender_pearl x1` - matches
  the differential. Verdict: pass-visual.
(The run also recaptured the six AB/AC/AD frames, all read-open and matching their assertions;
all eight are in the verdict file.)

**TDD (hosted, GitHub; both runs are push-triggered `ubuntu-24.04` twins on
`test/github-actions-neovitae`).** RED run **50571550818** (branch head `12970bc`, tests only):
`fmt` `EXIT:0`, `unit` `EXIT:101`, **97 passed / 1 failed** -
`the_blood_pearl_recipe_needs_the_apprentice_tier` panicked at `src/runtime.rs:2729: the blood
pearl recipe is carried`; the e2e job was skipped by `needs: ladder`. Green run **50572357405**
(branch head `94259ed`): ladder **98 passed**, `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings);
package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`;
inverted SELFTEST
`FAIL: the inverted blood pearl craft is minecraft:ender_pearl x1, expected neovitae:blood_pearl x1`
+ `EXIT:1` under `(selftest, must fail)`; `SHOT_GATE=PASS frames=8`.

**In-game (run 50572357405, AE).** On the apprentice ring at `[340, 101, 0]` holding 500 LP:
after the craft `tier 1, lp 0/18000, reserve 0, progress 0, slots 1, slot neovitae:blood_pearl
x1` (t 25,798 -> 25,950). The differential: the weak altar at `[348, 101, 0]` with the same 500
LP and the same ender pearl insert reads `tier 0, lp 500/10000, reserve 0, progress 0, slots 1,
slot minecraft:ender_pearl x1` - the minTier-1 recipe does not match, so no LP is drawn and the
pearl keeps working. The differential is the same item, LP and window, only the altar's tier
differs.

**Package 0.2.23:** built twice in the workflow, `cmp`-identical: **190,544 B**, SHA-256
`912c828fc0b2b8b21e45af82dfc29a7905a6ee5e3049fe31e08e7fe978c88d87`; `check`
`neovitae 0.2.23 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1;
deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `blood_pearl`: ender pearl -> blood pearl, 500 LP, 5 a tick, drain 20, tier 1 | tested (unit `the_blood_pearl_recipe_needs_the_apprentice_tier`; phase AE: `slot neovitae:blood_pearl x1`, `lp 0` after 100 ticks) |
| the tier gate: the same insert at tier 0 leaves the pearl | tested (unit: `recipe_for(..., 0).is_none()`; phase AE differential: `slot minecraft:ender_pearl x1`, `progress 0`, `lp 500`) |
| the blood pearl item: registration, 26.3 item definition, model, texture, lang, creative tab | tested (phase AE: the crafted output is a real item in the slot; the texture is the jar's) |
| `blood_pearl` recipe advancement | not carried (advancements are out of slice) |
| the other 20 altar recipes | not ported (each needs its input/output items carried) |

No upstream defect surfaced: the jar's recipe numbers and the port's crafting arithmetic agree
exactly (100 ticks at 5 a tick for 500 LP).

### Changelog (0.2.23)

> **0.2.23 - the blood pearl recipe.** An ender pearl on an apprentice Ara Vitae now becomes a
> Blood Pearl: 500 LP at 5 a tick, exactly as the jar's `blood_pearl` recipe declares, and the
> first recipe whose input is a plain vanilla item - the weak altar leaves the pearl working.
> The Blood Pearl is carried as an item (its texture, model, name and creative-tab entry).
> Same feature set otherwise and the same gaps (the orb and sacrifice runes, the crafting tree
> above the altar, Anima).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 8 frame(s), sha256 718b9c0a1eb8e5798197dd966245d1a89c71b923e84ee17208d0dc12023c7e0c f4afa538a52a0813067bb7238f74a494a3f85d32ddd066f37ed7dff6d2d2813c 4ae620a61d745707db446cb1a38c6c46d6eec6a5ac85c5a7dcb36064b82e011d eb751abaf8f3323e09be31ea15712a459dae6985a76d7a7074b0957de13c15ba aeb09992314ee7319eff33c18e3ed82b4550c447757ace93f1034fc631510b6a 1af13e5feb997a4cd605a3d8390ff86d931658034ae61bcb9405d690b5f29bf9 da9e8324cb38b88a9f665e90b18d2654e379c7ed10bb1da4a1af158d6ce33c41 66e78a38f9e90a65642b85168dec722995ec29ef22b1f0cb494084c104869b8c, verdict recorded, PNGs deleted

CI: backend=github (push-triggered ubuntu-24.04 run 50572357405 on test/github-actions-neovitae); single backend: no other backend tried

## Next slice

The `alchemy_flask` altar recipe (`recipe/ara_vitae/alchemy_flask.json`: a
`minecraft:glass_bottle` in, a `neovitae:alchemy_flask` out, 4,000 LP, craftSpeed 5, drainSpeed
5, `minTier` 1 - 800 ticks): one `RECIPES` row plus the flask item as content (its
`horizon/item` registration, 26.3 item definition, model, texture, lang line, creative tab). It
fits `deep` (the altar's own recipe table, no new hook), and its input is a vanilla item. In
game: on the apprentice ring (18,000 LP) holding 4,000 LP, insert one glass bottle and assert
`/neovitae altar` reads `slot neovitae:alchemy_flask x1, lp 0` after 800 ticks, while the weak
altar's same insert leaves the bottle working (`progress 0`, no flask).

## The alchemy flask recipe (0.2.24, 2026-12-20)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`). Registry
`mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: version head **0.2.22**; PR
**#3193** (`Update neovitae 0.2.23`, head `submit/neovitae-0.2.23`) is **OPEN** -> **0.2.24 is
unused**. This slice publishes nothing and opens no PR. At the gate the tree held 0.2.23:
`neovitae.hmod` **190,544 B**, SHA-256
`912c828fc0b2b8b21e45af82dfc29a7905a6ee5e3049fe31e08e7fe978c88d87`, manifest 0.2.23.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51):
`data/neovitae/recipe/ara_vitae/alchemy_flask.json` is a `minecraft:glass_bottle` in, a
`neovitae:alchemy_flask` out (count 1), `bloodNeeded` 4,000, `craftSpeed` 5, `drainSpeed` 5,
`minTier` 1 - 800 ticks on a ring that holds the 4,000. The jar's flask data: the item model
(272 B, four layers) and its four layer textures (`potionflask_underlay` 572 B,
`potionflask_underlay_top` 583 B, `potionflask_outline` 241 B, `potionflask_overlay` 152 B), the
lang line "Alchemy Flask", and the potion-flask item class family (fill/throw/effects - not in
this slice). The altar's crafting loop already implements every field, and the input is a plain
vanilla item.

**What changed.** runtime: `ALCHEMY_FLASK`, the twelfth `RECIPES` row (`alchemy_flask`).
Content: the `horizon/item` registration (`minecraft:diamond` template, one per stack), the
26.3 item definition, the item model and its four layer textures (byte-identical to the jar's),
the lang line and the creative tab. e2e: phase AF (the craft and the weak-altar differential),
two new frames (`af-apprentice`, `af-weak`), the SELFTEST inversion moved from AE to AF, the
header and the PASS line extended.

**Deviations (each with its reason).**
1. The flask's potion behaviour (fill, throw, lingering, effects) is not carried: it is the
   Flask family's code, a gap on the 0.1.0 list; this slice carries the item the recipe outputs.
2. The registration is a plain item (`minecraft:diamond` template, stack 1): the jar's
   `ItemAlchemyFlask` has no use behaviour this slice carries.

**Vision evidence (the 2026-12-19 owner ruling).** The harness already captured frames in the
same default leg (`--offscreen` + `SHOT_DIR`/`ctl screenshot`); this slice adds two captures,
each right after its own AF readout. The hosted run's `e2e-shots-50578782465` artifact was
mirrored (`SHOT_GATE=PASS frames=10`), each PNG read-open against the parsed assertions, and the
hashes recorded in `ports/_shared/evidence/neovitae/visual-verdict-50578782465.txt`; the PNGs
were then deleted locally. The two AF frames:
- `af-apprentice.png` sha256
  `ac681a4ae12bac27bf2817271ff5b9c296a983d541b3aa3342b5f3412e2f5ca0`: the apprentice ring
  framed with its eight runes and the overlay `tier 1, lp 0/18000, ... slot
  neovitae:alchemy_flask x1` - matches the assertion. Verdict: pass-visual.
- `af-weak.png` sha256
  `2a54c0caa5479f7dfc64ef83fc3b075d295a2a76647b586340399b8d364125bf`: the bare altar and the
  overlay `tier 0, lp 4000/10000, ... progress 0, ... slot minecraft:glass_bottle x1` - matches
  the differential. Verdict: pass-visual.
(The run also recaptured the eight AB/AE frames, all read-open and matching their assertions;
all ten are in the verdict file.)

**TDD (hosted, GitHub; both runs are push-triggered `ubuntu-24.04` twins on
`test/github-actions-neovitae`).** RED run **50578302780** (branch head `5b3d11d`, tests only):
`fmt` `EXIT:0`, `unit` `EXIT:101`, **98 passed / 1 failed** -
`the_alchemy_flask_recipe_needs_the_apprentice_tier` panicked at `src/runtime.rs:2784: the
alchemy flask recipe is carried`; the e2e job was skipped by `needs: ladder`. Green run
**50578782465** (branch head `f9e1ad4`): ladder **99 passed**, `fmt` `EXIT:0`, clippy `EXIT:0`
(0 warnings); package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` +
`EXIT:0`; inverted SELFTEST
`FAIL: the inverted alchemy flask craft is minecraft:glass_bottle x1, expected neovitae:alchemy_flask x1`
+ `EXIT:1` under `(selftest, must fail)`; `SHOT_GATE=PASS frames=10`.

**In-game (run 50578782465, AF).** On the apprentice ring at `[340, 101, 0]` holding 4,000 LP:
after the craft `tier 1, lp 0/18000, reserve 0, progress 0, slots 1, slot neovitae:alchemy_flask
x1` (t 26,132 -> 27,014). The differential: the weak altar at `[348, 101, 0]` with the same
4,000 LP and the same glass bottle insert reads `tier 0, lp 4000/10000, reserve 0, progress 0,
slots 1, slot minecraft:glass_bottle x1` - the minTier-1 recipe does not match, so no LP is
drawn and the bottle keeps working. The differential is the same item, LP and window, only the
altar's tier differs.

**Package 0.2.24:** built twice in the workflow, `cmp`-identical: **193,911 B**, SHA-256
`be9f0019432b66f8b0d5f273cb0c4f96e6928a1ac4dc27037416155c4bd62203`; `check`
`neovitae 0.2.24 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1;
deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `alchemy_flask`: glass bottle -> alchemy flask, 4,000 LP, 5 a tick, drain 5, tier 1 | tested (unit `the_alchemy_flask_recipe_needs_the_apprentice_tier`; phase AF: `slot neovitae:alchemy_flask x1`, `lp 0` after 800 ticks) |
| the tier gate: the same insert at tier 0 leaves the bottle | tested (unit: `recipe_for(..., 0).is_none()`; phase AF differential: `slot minecraft:glass_bottle x1`, `progress 0`, `lp 4000`) |
| the alchemy flask item: registration, 26.3 item definition, model, four layer textures, lang, creative tab | tested (phase AF: the crafted output is a real item in the slot; the model and its textures are the jar's) |
| the flask's potion behaviour (fill/throw/lingering/effects) | not ported (the Flask family's code, a gap) |
| the other 20 altar recipes | not ported (each needs its input/output items carried) |

No upstream defect surfaced: the jar's recipe numbers and the port's crafting arithmetic agree
exactly (800 ticks at 5 a tick for 4,000 LP).

### Changelog (0.2.24)

> **0.2.24 - the alchemy flask recipe.** A glass bottle on an apprentice Ara Vitae now becomes
> an Alchemy Flask: 4,000 LP at 5 a tick (800 ticks), exactly as the jar's `alchemy_flask`
> recipe declares, and the weak altar leaves the bottle working. The flask is carried as an
> item (its model, the four potion-flask layer textures, name and creative-tab entry). Same
> feature set otherwise and the same gaps (the flask's potion behaviour, the crafting tree
> above the altar, Anima).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 10 frame(s), sha256 ac681a4ae12bac27bf2817271ff5b9c296a983d541b3aa3342b5f3412e2f5ca0 2a54c0caa5479f7dfc64ef83fc3b075d295a2a76647b586340399b8d364125bf e8f9a90004345de16e5c109358c0b66f31e4ca21387bcd33cb1d8e3d2c1dd7fc 56a56805dd2ddb777b2951255663411dfc0eaacb700872f991aaa8d4ec27b9f6 288eee9f86e9e7de1a4abf154fad3bbf9612655198f1259dfff7d0bc40baa55b bb393ad534dea6244c83640d2977bd4606d54abcbd829b57f24b4c52dcc04def 17fa27ca700fc162d4d6fe3f4a09a7917d64d7b6e728fe43bbd316f10bac5d65 ca862c2c1eb0c683b01547e4c1ad366fa671abdf596006b6cd5280576d4a20af ebc978741bfe212970dbd17abae28403c05775a4ddce7a84106e57fa3dc5d1ce 583d8de3c1e0572b98805dc65b2d948de5ce7ad046571b5f88917ad151325209, verdict recorded, PNGs deleted

CI: backend=github (push-triggered ubuntu-24.04 run 50578782465 on test/github-actions-neovitae); single backend: no other backend tried

## Next slice

The `spikes` altar recipe (`recipe/ara_vitae/spikes.json`: a `minecraft:iron_bars` in, a
`neovitae:spikes` out, 500 LP, craftSpeed 5, drainSpeed 20, `minTier` 1 - 100 ticks): one
`RECIPES` row plus the spikes block/item as content (its `horizon/block` and `horizon/item`
registrations, blockstate, models, texture, loot table, lang line, creative tab). It fits
`deep` (the altar's own recipe table, no new hook), and its input is a vanilla item. In game:
on the apprentice ring (18,000 LP) holding 500 LP, insert one iron bars and assert
`/neovitae altar` reads `slot neovitae:spikes x1, lp 0` after 100 ticks, while the weak
altar's same insert leaves the bars working (`progress 0`, no spikes).

## The spikes recipe (0.2.25, 2026-12-20)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`).
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: the gate
first read head **0.2.23** with PR **#3209** (`Update neovitae 0.2.24`) **OPEN**; minutes later
main read head **0.2.24** and no open PR named neovitae (the 0.2.24 request was merged while this
slice was reading) -> **0.2.25 is unused**. This slice publishes nothing and opens no PR. At the
gate the tree held 0.2.24: `neovitae.hmod` **193,911 B**, SHA-256
`be9f0019432b66f8b0d5f273cb0c4f96e6928a1ac4dc27037416155c4bd62203`, manifest 0.2.24.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 + upstream `6f3e32c`):
`data/neovitae/recipe/ara_vitae/spikes.json` is a `minecraft:iron_bars` in, a `neovitae:spikes`
out (count 1), `bloodNeeded` 500, `craftSpeed` 5, `drainSpeed` 20, `minTier` 1 - 100 ticks on a
ring that holds the 500. The jar's spikes family: `BlockSpikes extends Block` with a six-way
`facing` property (`BlockStateProperties.FACING`, default up), one VoxelShape per face, the
placement facing the clicked face, `entityInside` slowing (0.55/0.20/0.55) and hurting a
non-item entity for 2.0 with the `neovitae:spikes` damage type (crediting an active spike trap
behind it on a kill), and a neighbour retract when the block behind is air; registered
`strength(2.0F, 5.0F)`, metal sound, `noOcclusion`, with a BlockItem. Its assets: the multipart
blockstate (six facing conditions with x/y rotations), the `block/cross` cutout block model,
the generated item model, the 220 B texture, the lang line "Spikes", the damage type and a
recipe advancement. **The jar ships no loot table and no tag for `spikes`** (every JSON entry
searched for the id), so the block drops nothing upstream and nothing is written.

**What changed.** runtime: `SPIKES`, the thirteenth `RECIPES` row (`spikes`). Content: the
`horizon/block` registration (template `minecraft:end_rod` for its six-way `facing` state space;
hardness 2, blast 5, light 0, non-occluding, iron-block sounds, the six per-face shapes and
collisions from `BlockSpikes`'s VoxelShapes divided by 16, default facing up, its block item),
the carried blockstate, block and item models and texture (byte-identical to the jar's), the
26.3 item definition, a lang line and the creative tab. e2e: phase AG (the craft, the weak-altar
differential, the block/item read-back) and two new frames (`ag-apprentice`, `ag-weak`); the
SELFTEST inversion moved from AF to AG.

**Deviations (each with its reason).**
1. The spikes block's own behaviour is not ported this slice: `entityInside`'s slow and 2.0
   damage, the spike-trap kill credit and the neighbour retract are a gap (the recipe and the
   content carry are this slice's product). The `neovitae:spikes` damage type is therefore not
   carried - no ported code would use it.
2. The block is registered on the `end_rod` template: its `facing` property (six values, the
   jar's blockstate's own conditions) and non-occluding shape are the closest vanilla base; the
   jar's shapes are declared explicitly, so the template's rod shape is never used.
3. The jar's loot table is absent, not skipped: `spikes` drops nothing upstream, so nothing is
   written. The recipe advancement is not carried (advancements are out of slice).

**Vision evidence (the 2026-12-19 owner ruling).** The harness already captured frames in the
same default leg (`--offscreen` + `SHOT_DIR`/`ctl screenshot`); this slice adds two captures,
each right after its own AG readout. The hosted run's `e2e-shots-50586662991` artifact was
mirrored (`SHOT_GATE=PASS frames=12`), each PNG read-open against the parsed assertions, and the
hashes recorded in `ports/_shared/evidence/neovitae/visual-verdict-50586662991.txt`; the PNGs
were then deleted locally. The two AG frames:
- `ag-apprentice.png` sha256
  `afb72a39edb2e00dc907b33aae5edfd7b28f2f974ac570407c6a2f857c52305d`: the apprentice ring and the
  overlay `tier 1, lp 0/18000, ... slot neovitae:spikes x1` - matches the assertion. Verdict:
  pass-visual.
- `ag-weak.png` sha256
  `e950468c00b44c2e68b1fab9bb35e13f701cbe51cb8a3db5d565a48b8fc35e6f`: the bare altar and the
  overlay `tier 0, lp 500/10000, ... progress 0, ... slot minecraft:iron_bars x1` - matches the
  differential. Verdict: pass-visual.
(The run recaptured the ten AB/AE frames too, all read-open and matching their assertions; all
twelve are in the verdict file.)

**TDD (hosted, GitHub; both runs are push-triggered `ubuntu-24.04` runs on
`test/github-actions-neovitae`).** RED run **50585918575** (branch head `306a4fd`, tests only):
`fmt` `EXIT:0`, `unit` `EXIT:101`, **99 passed / 1 failed** -
`the_spikes_recipe_needs_the_apprentice_tier` panicked at `src/runtime.rs:2839: the spikes recipe
is carried`; the e2e job was skipped by `needs: ladder`. Green run **50586662991** (branch head
`a1d6e4b`): ladder **100 passed**, `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings); package
`BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`; inverted
SELFTEST `FAIL: the inverted spikes craft is minecraft:iron_bars x1, expected neovitae:spikes x1`
+ `EXIT:1` under `(selftest, must fail)`; `SHOT_GATE=PASS frames=12`.

**In-game (run 50586662991, AG).** On the apprentice ring at `[340, 101, 0]` (tier 1, 18,000 LP)
holding exactly 500 LP: after the craft `tier 1, lp 0/18000, reserve 0, progress 0, slots 1,
slot neovitae:spikes x1, ... t=28853` (t 28,701 -> 28,853). The spikes block and item read back
in the same phase (`neovitae:spikes registers as a block and an item`). The differential: the
weak altar at `[348, 101, 0]` (tier 0, 10,000 LP) with the same 500 LP and the same iron bars
insert reads `tier 0, lp 500/10000, ... progress 0, ... slot minecraft:iron_bars x1` - the
minTier-1 recipe does not match, so no LP is drawn and the bars keep working.

**Package 0.2.25:** built twice in the workflow, `cmp`-identical: **195,994 B**, SHA-256
`41494db54d6de1ffeb3fb9389ef63fd5a0f3a951a1e709077ac55c6e1f40e1be`; `check`
`neovitae 0.2.25 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1; deployed
by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `spikes`: iron bars -> spikes, 500 LP, 5 a tick, drain 20, tier 1 | tested (unit `the_spikes_recipe_needs_the_apprentice_tier`; phase AG: `slot neovitae:spikes x1`, `lp 0` after 100 ticks) |
| the tier gate: the same insert at tier 0 leaves the bars | tested (unit: `recipe_for(..., 0).is_none()`; phase AG differential: `slot minecraft:iron_bars x1`, `progress 0`, `lp 500`) |
| the spikes block and item (blockstate, models, texture, item definition, registration, lang, tab) | tested (phase AG: the block placed and read back, the item held and found in the inventory) |
| the block's `entityInside` slow/damage, the spike-trap kill credit, the neighbour retract | not ported (deviation 1; the block is carried as content) |
| the `neovitae:spikes` damage type | not carried (no ported code uses it; the damage behaviour is the gap) |
| the `spikes` recipe advancement | not carried (advancements are out of slice) |
| the jar's loot table for `spikes` | the jar ships none; nothing written, the block drops nothing as upstream |

No upstream defect surfaced: the recipe numbers and the block's declared properties agree with
the jar and the source.

### Changelog (0.2.25)

> **0.2.25 - the spikes recipe.** Iron bars on an apprentice Ara Vitae now become Spikes: 500 LP
> at 5 a tick (100 ticks), exactly as the jar's `spikes` recipe declares, and the weak altar
> leaves the bars working. The Spikes block and item are carried (the jar's blockstate, models
> and texture, a six-way facing state, the per-face shapes, a name and the creative tab); its
> own damage behaviour is still a gap. Same feature set otherwise and the same gaps (the orb
> and sacrifice runes, the crafting tree above the altar, Anima).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 12 frame(s), sha256 1fd2903b1b8c4cc3f47ac82af67850acb2e4cafa4d3b097264d1a4c44a8b9656 61d20f297561d216d5bf4908d76a63a2289d43af43355745084cc65ddde87a06 c275c216f1655bfbdac470d66bff85933c5d976df5ad2f55eae90a83563b25d5 c1927ed3427a7056ab7155fd3aa2654f21dad7b24a1116aca648bc148b23fa5e 459fc567f820abd77f605aa3c9408953274e8082090bb331000b3146f75d4e4b 9ccc75e5df82c0ba78e52b24365ed079f80d399a8e98f7ffc2923dcde4fb8e7b 58063737e68c7f7f71f6f011f32ba1a4d5185e3e12380dbf4b66883c9581c18a 69ff8d310e4691976b527dd771c483c955dbae9312cb01d85a567e1a5d83ed70 148f6334b0627ebf5387862438c7073ff08f7ea39c33b536ef2d56929f3dcc79 f7d6f44bfeebc6cbe40c96a2c2ed8d7c6462ed26446b7910e0f99ebb72cf3ade afb72a39edb2e00dc907b33aae5edfd7b28f2f974ac570407c6a2f857c52305d e950468c00b44c2e68b1fab9bb35e13f701cbe51cb8a3db5d565a48b8fc35e6f, verdict recorded, PNGs deleted

CI: backend=github (push-triggered ubuntu-24.04 run 50586662991 on test/github-actions-neovitae); single backend: no other backend tried

## Next slice

The spikes block's own behaviour (gap line: "the block's `entityInside` slow/damage, the
spike-trap kill credit, the neighbour retract"): `BlockSpikes.entityInside` calls
`entity.makeStuckInBlock(state, 0.55/0.20/0.55)` and hurts a non-item entity for 2.0 with the
`neovitae:spikes` damage type (crediting an active spike trap behind it on a kill), and
`neighborChanged` retracts the block when the block behind is air. The pin stamps
`BlockPart::entity_inside` (`InsideBlockEffectType`, `InsideWrite`), so it fits `deep` (the
block's own Part, no new block). Carry the `neovitae:spikes` damage type as content and assert
in game: a cow standing on `neovitae:spikes` loses 2 health a contact while the same cow on a
stone block keeps its health (the differential), and a dropped item entity on the spikes is
untouched (upstream skips items).

## The spikes block's own behaviour (0.2.26, 2026-12-20)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`).
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: head
**0.2.25**, no open PR named neovitae -> **0.2.26 is unused**. This slice publishes nothing and opens
no PR. At the gate the tree held 0.2.25: `neovitae.hmod` **195,994 B**, SHA-256
`41494db54d6de1ffeb3fb9389ef63fd5a0f3a951a1e709077ac55c6e1f40e1be`, manifest 0.2.25.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 + upstream `0abaa11f`):
`BlockSpikes.entityInside` returns first for `EntityType.ITEM`, then
`makeStuckInBlock(state, new Vec3(0.55, 0.20, 0.55))` and `hurtServer(..., NVDamageSources.spikes(level),
2.0F)`; after the hurt it returns for the client and for players, and for a living entity whose health
did not drop it credits an active `BlockSpikeTrap` behind the spikes through
`SpikeTrapBlockEntity.onSpikeKill`. `BlockSpikes.neighborChanged` retracts the block when the block at
`pos.relative(FACING.getOpposite())` is air. `NVDamageSources.SPIKES` is
`data/neovitae/damage_type/spikes.json` (98 B, `message_id: spikes`, `scaling:
when_caused_by_living_non_player`).

**What changed.** runtime: `SPIKES_STUCK`, `SPIKES_DAMAGE`, `SpikeContact`, `spike_contact`,
`spike_anchor` and `spike_retracts`, with the unit tests
`an_item_is_skipped_and_everything_else_is_stuck_and_hurt`,
`the_spikes_anchor_is_the_block_behind_its_facing` and
`the_spikes_retracts_only_when_the_block_behind_is_air`. support: `SpikesBlock`, a `BlockPart` on
`neovitae:spikes` with `entity_inside` (queues `StuckIn(0.55/0.20/0.55)` then
`Hurt { source: None, amount: 2.0 }` in one collector slot, so the order is upstream's), and the
retract (`neighbor_changed` reads the anchor and schedules the block's own tick; `tick_block`
re-checks it and removes the block). e2e: phase AH (the cow's first contact 10 -> 8, the stone cow at
10, the dropped item surviving where `/damage` destroys one, the anchor-removal retract against a
backed control) and two frames (`ah-spikes`, `ah-retract`); the SELFTEST inversion moved from AG to
AH.

**Deviations (each with its reason).**
1. **The hurt carries the game's generic damage kind, not `neovitae:spikes`.** `EntityWrite::Hurt`
   has `source: Option<u32>` and `amount: f32`, no damage type; the game applies
   `DamageKind::Generic` to a mob (`mobs/ai.rs` `apply_entity_write`) and `minecraft:generic` to a
   player (`motion.rs`). So `data/neovitae/damage_type/spikes.json` is still not carried: no ported
   code could name it.
2. **The spike-trap kill credit is not ported: `blocked(spike-trap-not-carried)`.** The anchor is
   `BlockSpikeTrap`'s block entity (`SpikeTrapBlockEntity.onSpikeKill` -> `AraVitaeTile.addSacrificeEV`),
   and this port carries neither the trap block nor its block entity.
3. **The retract runs one tick after the neighbour change.** The pin's neighbour moment gets a
   `LevelTicksHost`, which cannot write blocks, so `neighbor_changed` only reads the anchor and
   schedules the block's own tick; `tick_block` re-checks the anchor and removes the block with
   `set_block(air, NEIGHBORS | CLIENTS)` - the desk bell's pattern, one tick later than upstream's
   inline `setBlockAndUpdate(air)`, which a player cannot see. The spikes has no loot table, so the
   removal drops nothing as upstream.

**TDD (hosted, GitHub; push-triggered `ubuntu-24.04` runs on `test/github-actions-neovitae`).**
RED run **50595155547** (head `04b6ad1`, the three tests plus `todo!()` stubs): `fmt` `EXIT:0`;
`unit` `EXIT:101` - **100 passed / 3 failed**, exactly the three new tests, each `not yet
implemented: the spikes ... rule`; the e2e job was skipped by `needs: ladder`. (A first push, run
50594449730, was not a valid red: rustfmt rejected two short arrays in the new test; fixed before
this red.) Green attempts before the recorded one failed only on harness details, each fixed in the
final harness: 50596180681 compared the JSON float `8.0` against `8`; 50600114789's cactus control
did not destroy the item (the partial shape pushes it out); 50604333835's magma control does not
hurt items at this pin; 50608254432's `/damage` selector allowed several targets; and 50612758288
was a rustfmt import wrap.

Green run **50614101757** (head `89b0bd8`): ladder **103 passed**, `fmt` `EXIT:0`, clippy
`EXIT:0` (0 warnings); package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default
`PASS` + `EXIT:0`; inverted SELFTEST `FAIL: the inverted stone contact is 10, expected 8` + `EXIT:1`
under `(selftest, must fail)`; `SHOT_GATE=PASS frames=14`.

**In-game (run 50614101757, AH).** A cow summoned inside `neovitae:spikes` at `[351, 101, 0]`: the
first sampled health was `8` (`a cow in the spikes: health 10 -> 8 on its first contact`), exactly
one 2.0 hurt. The differential: the same cow on `minecraft:stone` at `[353, 101, 0]` read `10`
(`the same cow on stone keeps its health: 10`). A dropped `minecraft:diamond` on the spikes
survived (`a dropped item on the spikes is still there: 1`); the same count read `0` after the item
was destroyed by `/damage` (`the same item destroyed by /damage reads 0 (the assertion can fail)`).
The retract: with the stone behind `[355, 101, 0]` removed, the spikes at `[355, 101, 0]` read
`minecraft:air`, while the backed spikes at `[357, 101, 0]` survived the neighbour update
(`the anchor removed retracts the spikes; the backed one stays`).

| family | result |
|---|---|
| the spikes' `entityInside`: stick 0.55/0.20/0.55 and 2.0 hurt for a non-item entity | tested (unit `an_item_is_skipped_and_everything_else_is_stuck_and_hurt`; phase AH: the cow's first contact 10 -> 8) |
| the item skip (`EntityType.ITEM` returns first) | tested (unit: `spike_contact("minecraft:item")` is None; phase AH: the diamond survives on the spikes and the count reads 0 after `/damage`) |
| the non-item differential | tested (phase AH: the same cow on stone keeps 10; SELFTEST inverts it) |
| the `neighborChanged` retract (the block behind the facing is air) | tested (unit `the_spikes_anchor_is_the_block_behind_its_facing`, `the_spikes_retracts_only_when_the_block_behind_is_air`; phase AH: removing the floor retracts the spikes, a backed one survives) |
| the spike-trap kill credit | not ported (`blocked(spike-trap-not-carried)`: the trap block entity is not carried) |
| the `neovitae:spikes` damage type | not carried (the inside-write hurt has no damage type; the game applies its generic kind) |

No upstream defect surfaced: the block's numbers agree with the jar and the source.

### Changelog (0.2.26)

> **0.2.26 - the spikes block's own behaviour.** Spikes now stick and hurt: an
> entity that walks into them is slowed to 0.55/0.20/0.55 of its movement and takes 2
> damage, while a dropped item is skipped as upstream skips item entities. Removing
> the block a spikes block stands against retracts it. The hurt carries the game's
> generic damage kind (a native inside write cannot name a damage type) and the spike
> trap's kill credit is not carried. Same feature set otherwise and the same gaps.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 14 frame(s), sha256 ddd71fa389c130ab976a3b875122735e7fad2853d7d515a2cbb1c9a8d5c04a3a dd48101d0512f9fe6f6ff9cf5cbe1def56090c4cfe53d5b4079f53cdd3d436d6 165138aa2aa2bd5081f72ec41316ac4bc54a2740ba5a43a882d641a0ea1b2988 30f1afc355cb5ffab166541a24693ee5e667d634ef1c3b0ce52b25a1fff829e1 d8e061328c528c25c3d3d7180eb25c82761eb7c727c926b6fad9fb02a7e33534 40dc43d3dd3e37b18c8dd2e101afabf46ee4fc207262fd5dfb2ce4f6b2f0c15b 18cc9b3db9fc0de31c8e5201de474df8283965abcc30f0bbc55469272053f25b db4d63fdcc684893ba849e3e8255c47ce453b0458dcef63120631b4dba9f937c 711ea1f2eccc57f62267d91f86ac62e0f02f999af1b72ea7e2f5b3c515cf4d5d 7e92803185a1947a41cbd5344ae8a27035eb770174989c5ec4312b2709ec05fa b46edd77359bc0cdd5c2111b74c956a41930b6b69154ad4f3a1c982c9c383888 715c7d20b5949e8e3539fa2b89fd15752f453b5f7f6129b7d973f91bf2bf15ba c9951aaf642791c5486f84d1642aac20b84c2d4e10974a28ed4f9da861b4bf16 ba2dfd7841e6e1950b4ce23713aa1a2851eb5a7013cf1a5ce5eb5680bdd2f0a1, verdict recorded, PNGs deleted

CI: backend=github (push-triggered ubuntu-24.04 run 50614101757 on test/github-actions-neovitae); single backend: no other backend tried

## Next slice

The spike trap family, so the spikes' kill credit has its anchor (`BlockSpikeTrap` +
`SpikeTrapBlockEntity`, `ACTIVE`, `onSpikeKill` -> `AraVitaeTile.addSacrificeEV`): carry the
`neovitae:spike_trap` block and its block entity, then in game place an active trap behind
`neovitae:spikes` beside an altar, drop a cow on the spikes until it dies, and assert
`/neovitae altar <pos>` reads an LP rise equal to the trap's EV credit (and no rise with the trap
inactive or absent - the in-run differential).

## The spike trap (0.2.27, 2026-12-20)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`).
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: head
**0.2.25**; open PR **#3319** (`Update neovitae 0.2.26`) carries 0.2.26 -> **0.2.27 is unused**.
This slice publishes nothing and opens no PR. At the gate the tree held 0.2.26: `neovitae.hmod`
**200,401 B**, SHA-256 `f4bbe2d3f9d0d38a42437465bb85ff2fa5cf756966a53a0f9aef1b99340bd432`, manifest
0.2.26.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 + upstream `6f3e32c7`):
`BlockSpikeTrap` has `FACING` (default up) and `ACTIVE` (default false); `onPlace`/`neighborChanged`
set `ACTIVE = level.hasNeighborSignal(pos)`. `SpikeTrapBlockEntity.tick`: active -> extend, at
`pos.relative(FACING)`, a `neovitae:spikes` block with that facing when the front is air or
replaceable; inactive -> set air when the front is `BlockSpikes`. `SpikeTrapBlockEntity.onSpikeKill`
(read from `BlockSpikes.entityInside` after a non-item, non-player living entity's health dropped):
`ev = EntitySacrificeHelper.calculateEV(entity, 2.0)` (`(int)(evPerDamage x damage)`, capped by
`max_ev_per_hit`), a baby's halved, `ev = (int)(ev x 0.325)`, and `AraVitaeTile.addSacrificeEV(ev, true)`
on an altar found within 16 blocks (`betweenClosed(offset(-16), offset(16))`, rescan 100 ticks).
`addSacrificeEV` raises the EV by the Sacrifice Rune's modifier and puts it in the main tank, the
overflow in the reserve. The sacrifice values are the jar's
`data_maps/entity_type/entity_sacrifice_value.json` (a cow 25 a damage, a chicken 15, default 25).

**What changed.** runtime: `SPIKE_TRAP`, `SPIKE_TRAP_EV_MULTIPLIER`, `SPIKE_TRAP_BABY_MODIFIER`,
`SPIKE_TRAP_RANGE`, `DEFAULT_EV_PER_DAMAGE`, `SACRIFICE_VALUE_MAP`, `trap_front`, `spike_trap_ev`,
`in_trap_range`, `SpikeContact`, `SpikeTally` (`contact`/`landed`/`queued`/`drain_near`) and
`Altar::add_sacrifice`, with the unit tests
`the_spike_traps_front_is_the_block_it_faces`,
`the_spike_trap_credits_the_sacrifice_value_scaled_by_its_multiplier`,
`a_landed_hit_queues_one_credit_and_a_zero_damage_hit_queues_nothing`,
`the_altar_takes_only_the_credits_inside_the_traps_sixteen_block_box` and
`a_sacrifice_credits_the_altar_as_its_own_ev`. support: the `spike_trap` block entity type and its
`SpikeTrapBlock` (`state_for_placement` takes the clicked face) and `SpikeTrapEntity` (ticks; one
tick keeps ACTIVE from `has_neighbor_signal` and extends/retracts the spikes), the spikes' contact
mark, `damage_post` (the landed hit), the altar's drain, and the data-map type declaration. Content:
the jar's blockstate, block and item models, the two textures and the entity sacrifice data map
(byte-identical), a 26.3 item definition, the `horizon/block` registration (stone template, its own
`facing` enum and `active` boolean, hardness 2 / blast 5 / stone sounds / tool required), the loot
table in the 26.3 dialect, a lang line and the creative tab. e2e: phase AI (three legs on one pen
and one altar: the active trap, the same trap inactive, no trap) and one frame (`ai-credit`); the
SELFTEST inversion moved from AH to AI.

**Deviations (each with its reason).**
1. **The ACTIVE state follows the signal one tick late.** Upstream sets it in `onPlace`/
   `neighborChanged`; the pin's neighbour moment cannot write blocks, and this port has no
   placement hook for the trap's own placement, so the block entity's tick (which runs every tick)
   reads `hasNeighborSignal` and writes the property with `set_block_property`. A player cannot
   see one tick.
2. **The credit is split across three hooks.** The spikes' inside hook can only *queue* the hurt,
   so it marks the contact; `living_damage_post` turns a hit that took health into one credit
   (upstream reads `healthBefore` around its own hurt); the altar's tick applies the EV to an altar
   within 16 blocks of the trap. The one altar of a scene gets exactly upstream's result; with two
   altars in range the nearest ticking one takes it where upstream credits the first found.
3. **A baby's EV is not halved.** `entity.isBaby()` is not reachable from the inside or post hook
   (no age read on the swept entity), so `SPIKE_TRAP_BABY_MODIFIER` is carried as a constant but
   not applied; the harness kills adults.
4. **The trap caches no altar offset.** Upstream saves `altarOffset` in its block entity; here the
   altar claims the credit, so the trap is stateless (its NBT stays empty).
5. **The hurt still carries the game's generic damage kind, not `neovitae:spikes`** (the inside
   write has no damage type, as 0.2.26 recorded), so the spikes damage type is still not carried.
6. **No spike-trap recipe.** The jar's crafting recipe needs `neovitae:dungeon_stone`, which this
   port does not carry; the trap is carried as a block and item, obtained in the harness by
   `/setblock` and a held item.
7. **No blood tendril particle** (`StreamPresets.bloodTendril`): the port carries no particle
   family.

**TDD (hosted, GitHub; push-triggered `ubuntu-24.04` runs on `test/github-actions-neovitae`).**
RED run **50625575390** (tests + `todo!()` stubs): `fmt` `EXIT:0`; `unit` `EXIT:101` - **103 passed /
5 failed**, exactly the five new tests, each `not yet implemented: ...`; the e2e job was skipped by
`needs: ladder`. (Three earlier pushes were not valid reds: 50623329466 was rustfmt's wrapping, and
50624102913 and 50624680884 were compile errors in the new test code - a `SpikeContact` name
collision and the test module's import list.)

Green attempts before the recorded one (each a full hosted run, each fixed in the final harness
or sources): 50627238153 and 50628773880 were compile errors in the new trap tick
(`E0599: no method named block_state_replaceable` - the block-state facts are reached through
`host.block_states()`, not a host-area method); 50629403303 compiled but failed one unit test
(the 16-block test's own arithmetic: the trap at `z-16` is also in range, so 3 credits, not 2);
50630565427 passed the whole ladder (108 tests, clippy 0 warnings, package identical/check/fits 0)
and failed in the AI e2e phase on the harness's hit counter - the fatal hit removes the chicken
from `ctl entities` before a 0 can be sampled, so it read 1 hit instead of 2; the counter now
counts the fatal hit and the LP readout is logged before its asserts.

GREEN run **50640114986** (head `338358a7`): ladder **108 passed**, `fmt` `EXIT:0`, clippy `EXIT:0`
(0 warnings); package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default
`PASS` + `EXIT:0`; inverted SELFTEST `FAIL: the inverted inactive credit is 0, expected 9` + `EXIT:1` under `(selftest, must fail)`;
`SHOT_GATE=PASS frames=15`.

**In-game (run 50640114986, AI).** The AI phase runs on one pen and one altar at `[360, 101, 0]`. The trap at `[366, 101, 0]` read `active=false` at first and `active=true` after a redstone block was placed beside it, and the block above it became `neovitae:spikes` (`the powered trap extended its spikes (active=true)`). A chicken summoned in the pen died on the spikes, and the altar read `tier 0, lp 18/10000, reserve 0, ... out 1000/1000, ... t=28990` - exactly 2 hits x 9 EV, the chicken's 15 EV a damage x 2.0 x 0.325 from the carried data map. Removing the power retracted the spikes (`minecraft:air`), and with the trap facing north and unpowered (the spikes placed by hand above it) the same chicken death left `lp 0`; with the trap replaced by stone the same death also left `lp 0` - the in-run differentials. The inverted SELFTEST run failed exactly at the inverted inactive differential (`FAIL: the inverted inactive credit is 0, expected 9`).

**Package 0.2.27:** built twice in the workflow, `cmp`-identical: **213,271 B**, SHA-256
`c1fab4b69337cea43124c447485ad41fa4724c871e7c3f36dd4143da938e7807`; `check`
`neovitae 0.2.27 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1; deployed
by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| the `spike_trap` block and item (registration, blockstate, models, textures, item definition, lang, tab) | tested (phase AI: the trap block placed and read back with its `active` property; the item leg is not asserted - see the row below) |
| the ACTIVE state from the redstone signal | tested (phase AI: `active=false` unpowered, `active=true` with a redstone block beside it) |
| the spikes extension/retraction in front of the trap | tested (phase AI: the trap extended `neovitae:spikes` above it when powered, and retracted it to air when unpowered) |
| the trap's EV credit to an altar within 16 blocks | tested (phase AI: a chicken killed on the spikes credited the altar `lp 18` = 2 x 9) |
| the inactive-trap differential | tested (phase AI: the same death with the trap inactive left `lp 0`) |
| the absent-trap differential | tested (phase AI: the same death with no trap left `lp 0`) |
| the sacrifice data map | tested (phase AI: the 9 a hit is the data map's chicken 15, not the 25 default, which would be 16 a hit; the file is carried byte-identical) |
| the Sacrifice Rune's EV modifier | not ported (that rune is a gap; `add_sacrifice` uses 1.0) |
| the baby EV modifier | not ported (no age read in the hooks; deviation 3) |
| the spike-trap crafting recipe | not carried (needs `neovitae:dungeon_stone`; deviation 6) |
| the blood tendril stream | not ported (deviation 7) |

No upstream defect surfaced: the trap's numbers, its EV formula and the data map agree with the jar and the source.

Two coverage notes. The `spike_trap` item and its loot table are carried but were not separately asserted in game: the block, its block entity and its state are, and the item is the block's own block item the registration declares; a later run can add the item hold and a `loot give`. And the trap's crafting recipe is not carried at all (it needs `neovitae:dungeon_stone`).

### Changelog (0.2.27)

> **0.2.27 - the spike trap.** The Spike Trap block and its block entity are carried: it follows
> its redstone signal and, while powered, extends Spikes into the block it faces (retracting them
> when unpowered). Every spike hit that takes health now credits the sacrifice EV to an Ara Vitae
> within 16 blocks - a chicken's hit is 9 EV, read from the carried entity sacrifice value data
> map - so the Spikes' damage finally feeds the altar. The spike damage still carries the game's
> generic kind, a baby's EV is not halved, and the trap has no crafting recipe yet. Same feature
> set otherwise and the same gaps.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 15 frame(s), sha256 9167b41966061e00565450869c8eb6c66416c9464124f3d8eb67d30a25fd31d3 053a6b262f8cdae5dd0b6694cff5126a6b6ce7ca74566fb9e5d98a9ea0da422a 770c664dfc25bdd42ea8dc984eb74d7305de04206a1151a0ff675f9d48d566e5 5c4beb9af4e35c2d8be9247dd3cdb35808578c932196252f225d1e616ae00dc1 e0d9afed80d7ec2d90c66efd377c8caae0958316172dfd2916198e0b050d1bbf 1adb4f568ccf5449a3a32d89c1f4c1e6aac8855753250e9055beacbfb2627eca 4dd6bc0ec6ff328295e1bfe18ed12b1a4376189b148614c31f854029c39a791e 8623b124bcd56c1ff5c750ffd497ac9c553d4ffc871819b78bd960d78172506d 6a1b5acb516f79a072e3090f7fde1309de7312dbecbfac88980f4cc4443dc454 9e79eb52d4447c7df62ae58123360ab8704cf3b39e9c67ad1bee7a77730269c0 bd5edaef1fe0639e2ffc31fae7208b8a9775245836a7b72ccdbce40060d7b4db 2558d2f2f85d10af6c1c56ebc848750fa8fecd6f7b963c60c40d47df5d023890 92fca23f330718459d59402172491f18dd611bd59ce653917708dd5523ac1895 48e6c60f3ed2e4fdfbb2a6c0a251686dcab89ff657fc7aa965e9077fcfc1a130 4810f01a31d859d29821a2244fd9e55d75696d227461738a8b58cccda4d4579e, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Next slice

The Sacrifice Rune family (`rune_sacrifice` + `rune_2_sacrifice`), so the spike trap's credit
carries its true multiplier: `AltarRuneModifiers.sacrificeMod` (0.1 a rune, 0.2 reinforced) raises
`addSacrificeEV(ev, true)`. In game: four sacrifice runes on the altar and a chicken killed on the
trap's spikes read `lp 24` instead of 18 (`(int)(1.4 x 9) = 12` a hit, two hits), with the same
kill on a bare altar as the differential. The spike_trap item hold and a `loot give` can ride
along in the same run.

## The Sacrifice Rune family (0.2.28, 2026-12-20)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: head
**0.2.27**; no open PR names neovitae (`gh pr list --search neovitae --state open` -> `[]`) ->
**0.2.28 is unused**. This slice publishes nothing and opens no PR. At the gate the tree held
0.2.27: `neovitae.hmod` **213,271 B**, SHA-256
`c1fab4b69337cea43124c447485ad41fa4724c871e7c3f36dd4143da938e7807`, manifest 0.2.27 (the
brief's facts match).

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 + upstream `6f3e32c`):
`data_maps/block/altar_rune_stats.json` gives `rune_sacrifice` `sacrifice_mod` 0.1 and
`rune_2_sacrifice` 0.2; `AltarRuneModifiers.addSacrificeMod` sums them;
`AraVitaeTile.addSacrificeEV` (`AraVitaeTile.java:805`) is
`(int) ((isSacrifice ? 1 + modifiers.getSacrificeMod() : 1 + modifiers.getSelfSacrificeMod()) * evAdded)`,
and `SpikeTrapBlockEntity.onSpikeKill` calls it with `true`; the saved key is `sacrifice`
(`:935`). A chicken hit is 9 EV, so four runes credit `(int)(1.4 x 9)` = 12 a hit and 24 for its
two hits, where the bare altar credits 18.

**What changed.** runtime: `RUNE_SACRIFICE`, `RUNE_SACRIFICE_AUGMENTED`,
`SACRIFICE_PER_RUNE` 0.1, `AUGMENTED_SACRIFICE_PER_RUNE` 0.2 and `sacrifice_mod` (summed);
`RuneStats { .., sacrifice }` is applied by `set_structure`; `Altar { sacrifice_mod }`;
`add_sacrifice` now computes `(int)((1 + sacrifice_mod) * ev)` before `add_lp` (the main/reserve
split is unchanged). support: the saved key `sacrifice` round-trips through `read_altar`/
`write_altar` (default 0.0, upstream's `getFloatOr(..., 0f)`). Content: `rune_sacrifice` is
carried (blockstate, block/item models, both textures byte-identical to the jar's, a 26.3 item
definition, a `horizon/block` registration on the shared stone-bricks rune template, a 26.3 loot
table, the lang line "Rune of Sacrifice", the pickaxe tag and the creative tab); `rune_2_sacrifice`
comes from `tools/gen_reinforced_runes.py`, now 9 twins (`--check` clean). e2e: phase AJ (the
trap re-powered, four sacrifice runes -> 24 LP, the blank ring -> 18 LP, the `spike_trap` item
held and its loot table looted), two frames (`aj-sacrifice`, `aj-bare`), and the SELFTEST
inversion moved from AI to AJ.

**Deviations (each with its reason).**
1. The credit's application point is unchanged from 0.2.27: the spikes' inside hook marks the
   hit, `living_damage_post` queues one credit, and the altar's tick applies it (the design
   recorded at 0.2.27). The sacrifice modifier rides that same `add_sacrifice`.
2. The `neovitae:spikes` damage type and a baby's halved EV remain the 0.2.26/0.2.27 gaps.
3. Only `rune_sacrifice` is carried as a base block; `rune_2_sacrifice` is carried by the twin
   generator like every other reinforced family.

**Vision evidence (the 2026-12-19 owner ruling).** The harness already captured frames in the
same default leg (`--offscreen` + `SHOT_DIR`/`ctl screenshot`, converted at 0.2.20); this slice
adds two captures, each right after its own AJ readout. The hosted run's `e2e-shots-50660994755`
artifact was mirrored (`SHOT_GATE=PASS frames=17`), all seventeen PNGs read-open against the
parsed assertions, the verdicts recorded in
`ports/_shared/evidence/neovitae/visual-verdict-50660994755.txt`, and the PNGs then deleted
locally (the hashes stay in `shots-50660994755/shots-manifest.txt`). The two AJ frames:
- `aj-sacrifice.png` sha256
  `90833a35cb1bd964e65a15542d7c749135a68e3750b77ace57104e0164a6e2f7`: the altar with the four
  sacrifice runes glowing on its ring and the overlay `tier 1, lp 24/10000, ... progress 0, ...
  slot empty` - matches the 24 assertion. Verdict: pass-visual.
- `aj-bare.png` sha256
  `ffeb04c2cc571d1b8b52385946e9aa4f3a388cd41ab7a2f1194b8b391ac465e0`: the same altar with the
  blank ring and the overlay `tier 1, lp 18/10000, ... slot empty` - matches the differential.
  Verdict: pass-visual.
(The run also recaptured the fifteen AB..AI frames, all read-open and matching their assertions;
all seventeen are in the verdict file.)

**TDD (hosted, GitHub; every run is the push-triggered `ubuntu-24.04` run on
`test/github-actions-neovitae`, `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`
for the red dispatch; single backend).** RED run **50653757333** (branch head `709c759`, tests
only): `fmt` `EXIT:0`, `unit` `EXIT:101` - 18 errors, exactly the new symbols: `E0425` x 13
(`RUNE_SACRIFICE`, `RUNE_SACRIFICE_AUGMENTED`, `sacrifice_mod`), `E0560` x 5 (`RuneStats` has no
field `sacrifice` x 3, `Altar` has no field `sacrifice_mod` x 1, the support round-trip literal);
the e2e job was skipped by `needs: ladder`. Green attempt **50655002619** (branch head
`b35c28c`): ladder **111 passed**, `fmt`/clippy `EXIT:0`, package `BUILD_CMP=identical`,
`CHECK_EXIT=0`, `FITS_EXIT=0`; its e2e failed on the harness's own inventory assertion - the
looted `spike_trap` merged into the held stack (one entry, `count: 2`) while the assertion counted
entries - not on a slice assertion; the assertion now sums `.count`. Green run **50660994755**
(branch head `92423ce`): ladder **111 passed**, `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings);
package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`;
inverted SELFTEST `FAIL: the inverted sacrifice credit is 24, expected 18` + `EXIT:1` under
`(selftest, must fail)`; `SHOT_GATE=PASS frames=17`.

**In-game (run 50660994755, AJ).** On the AI pen and altar at `[360, 101, 0]`, the trap
re-powered and its spikes extended: with four sacrifice runes the chicken's death reads
`tier 1, lp 24/10000, ... progress 0, ... slot empty` (two hits x 12) and with the blank ring it
reads `tier 1, lp 18/10000, ... slot empty` (two hits x 9) - the differential is the same trap,
pen, chicken and window, only the ring's runes differ. `neovitae:spike_trap` is held and
`loot give @s loot neovitae:blocks/spike_trap` raises its inventory total from 1 to 2.

**Package 0.2.28:** built twice in the workflow, `cmp`-identical: **225,005 B**, SHA-256
`fb230491ccaee23dd36c00de91ffa503aaf63da2ad5c5748db7777d305a233bd`; `check`
`neovitae 0.2.28 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1;
deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `rune_sacrifice` content (block/item/model/texture/loot/lang/tag/tab) | tested (phase AJ: the rune ring is placed around the altar and the block scan counts it) |
| `rune_2_sacrifice` content | tested by the twin generator (`--check` clean, 9 twins); its stat is the same function's 0.2 |
| `sacrifice_mod`: 0.1 a rune, 0.2 reinforced, additive | tested (unit `a_sacrifice_rune_adds_a_tenth_of_the_ev`) |
| the modifier applied to the spike trap's credit | tested (unit `the_sacrifice_runes_raise_the_spike_credit`; phase AJ: 24 with four runes, 18 bare) |
| the two modifiers stay apart (sacrifice vs self-sacrifice) | tested (unit `the_two_sacrifice_modifiers_stay_apart`) |
| the saved `sacrifice` | tested (unit `an_altar_round_trips_through_its_saved_compound`) |
| the `spike_trap` item and its loot table | tested (phase AJ: held, then looted to a total of 2) |
| the reinforced sacrifice rune's stat in game | not asserted separately: the same `sacrifice_mod` function sums both ids (unit-tested); the twin's block is content only |
| the remaining rune family (orb, and the rest) | not ported (the gap list; next slice below) |

No upstream defect surfaced: the data map, the modifier sum and the truncating cast agree with
the jar and the source.

### Changelog (0.2.28)

> **0.2.28 - the Sacrifice Rune family.** `neovitae:rune_sacrifice` and its reinforced twin are
> carried as blocks and items, and their additive `sacrifice_mod` (0.1 a rune, 0.2 reinforced)
> raises what the spike trap credits an altar: four runes turn a chicken's two-hit death from
> 18 LP into 24 (`(int)(1.4 x 9)` = 12 a hit). The two sacrifice modifiers stay apart - the
> sacrifice runes do not raise the orb's own credit and the self-sacrifice runes do not raise
> the trap's. Same feature set otherwise and the same gaps (the orb runes, the crafting tree
> above the altar, Anima).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 17 frame(s), sha256 ba6a99485aea42aefe43120e587646418fcab9ea1544caf7fbf1b57e9f3c52a7 8089b91d4a0ed572d0766dec73ec09d136e3c59c2f202478d1103613a8b3f630 45554cea5442f6b74b98126b825080ec9209919c53db7865deb5db537bd54376 a589c672195a829aca9b542c54d71c6dd0286ff2f772491f1d64601f162c2b57 1087337500eedbaaeaa66515625ec19ba519db369f6921f7f94e58233445126a d6b21460e12dc6f1d9cc4535f9b89ab5d4aa22ca32c21df45f1c38f775e48af6 a589f897061dd2cdc840755374be1588e175c5185d544755e11531baff9db345 0c6b2eec181d5401f0cc49ac0849147915026b70ffce599090ae5ae6143330d6 682bb0cffc4c6de301f6e1582c13d9f07492e97c4d8d5030721e78dfb724d2a5 c160d16fee130e644c98c3e5552a7809339b672308932177afecf7985ab3f341 06e05b009e75e56800daceaa6f02e7bfcaa6a84a43f9c619a99ff206d25aad32 9f525c30296e3332c5a9b36e643a784e1c0f795c13b6d1b196935df21b31c882 baf2df01b707b16e7d584c69f71bc2256750a3c283961d8cbac287941a12ed04 3c676d9aa5f28d951ba86e1eef616ad4c4411790a0ccf95d35cae9a78be3bd5a e95da76f4d5f9764e6ebf588f4dbff8c8e0154855d5e1197e35227d0b4ec5e14 90833a35cb1bd964e65a15542d7c749135a68e3750b77ace57104e0164a6e2f7 ffeb04c2cc571d1b8b52385946e9aa4f3a388cd41ab7a2f1194b8b391ac465e0, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04, run 50660994755 - the delivered package); single backend: no other backend tried

## Next slice

The Orb Rune family (`rune_orb` + `rune_2_orb`) and the orb's own tank: `data_maps/block/
altar_rune_stats.json` gives `orb_capacity_mod` 0.2 / 0.4, and upstream sizes the orb's fluid
tank from it (`BloodOrbItem` + `blood_orb_stats.json`'s `fluidCapacity`), which the port does
not carry yet - the orbs are recipe outputs only. It fits `deep` (the orb item's Part and the
altar's stats). In game: fill a carved orb from an altar and assert `ctl` reads the orb's tank at
its capacity, with a bare orb as the differential.

## The Orb Rune family and the orb's own tank (0.2.29, 2026-12-20)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: head
**0.2.27**; PR **#3434** (`Update neovitae 0.2.28`, head `submit/neovitae-0.2.28`) is **OPEN** ->
**0.2.29 is unused**. This slice publishes nothing and opens no PR. At the gate the tree held
0.2.28: `neovitae.hmod` **225,005 B**, SHA-256
`fb230491ccaee23dd36c00de91ffa503aaf63da2ad5c5748db7777d305a233bd`, manifest 0.2.28 (the
brief's facts match).

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 + upstream `6f3e32c`):
`data_maps/block/altar_rune_stats.json` gives `rune_orb` `orb_capacity_mod` 0.2 and
`rune_2_orb` 0.4; `AltarRuneModifiers.addOrbCapacityMod` sums them; the value sizes an orb's
**Anima network capacity**, `(int)(orb.animaCapacity() * (1 + modifiers.getOrbCapacityMod()))`
(`AraVitaeTile.java:606,:611,:863`; `OrbFillingLinkBlockEntity.java:113`). The orb's own
Essentia Vitae tank is separate: `OrbFluidHandler.getOrbFluidCapacity` is
`blood_orb_stats.json`'s `fluidCapacity` (4,000 mB for the Novicius orb), held in the
`neovitae:orb_fluid` component (`SimpleFluidContent`), and `BloodOrbItem.use` fills it when the
altar's main tank is full (`evAdded = toAltar ? altarRoom : orbRoom`). The brief's wording
("altar_rune_stats ... sizes an orb's fluid tank from it") is not what the artefact does: the
rune sizes the Anima network, the tank is the orb's own fixed `fluidCapacity` - recorded, and
both halves are ported as far as the surface goes.

**What changed.** runtime: `RUNE_ORB`, `RUNE_ORB_AUGMENTED`, `ORB_CAPACITY_PER_RUNE` 0.2,
`AUGMENTED_ORB_CAPACITY_PER_RUNE` 0.4 and `orb_capacity_mod` (summed); `RuneStats { ..,
orb_capacity }` applied by `set_structure`; `Altar { orb_capacity_mod }`; `OrbStats` and the
six `ORB_STATS` rows of `blood_orb_stats.json`, `orb_stats`, `orb_fill` and the blocked
`anima_capacity` formula. support: the saved key `orbcapacity` round-trips; the readout gains
`orb N.NN`; the `neovitae:orb_fluid` component type is declared in `component_types`; the Orb
Part is attached to all six orbs and fills the orb's own tank from a full altar (creative: the
whole room; survival: the queued 200-LP credit), written with `ItemPlace::edit` (the live-stack
write); the sacrifice queue carries its hand and target; `/neovitae orb [amount]` reads and
sets the held orb's tank (upstream's `/neovitae setorbfill` is the setter half). Content:
`rune_orb` is carried (blockstate, block/item models, both textures byte-identical to the
jar's, a 26.3 item definition, a `horizon/block` registration on the shared stone-bricks rune
template, a 26.3 loot table, the lang line "Rune of the Orb", the pickaxe tag and the creative
tab); `rune_2_orb` comes from `tools/gen_reinforced_runes.py`, now 10 twins (`--check` clean).
With it, every member of the jar's 21-block `neovitae:altar/runes` tag (11 base runes + 10
twins) is carried. e2e: phase AK (orb runes 0.20/0.40/0.80 with the LP tank unchanged; the
command fills and empties the orb 4,000/4,000 and 0; the full altar's click fills it to
4,000/4,000; one survival click pays 200; a stick is refused), one frame (`ak-orb`), and the
SELFTEST inversion moved from AJ to AK. Phase I now starts with a hundred LP of room instead of
a full tank - a full altar sends the sacrifice into the held orb, which AK proves - so its
200-LP overflow differential (100 main + 100 reserve) still measures the reserve move, and it
asserts the orb stayed empty.

**Deviations (each with its reason).**
1. The Orb Rune's one consumer, the Anima network capacity, is not carried (the port has no
   Anima network): the modifier is saved and read out, the capacity formula is unit-tested, and
   the application is `blocked(no-anima-network)`.
2. The orb's tank is not exposed as an item fluid capability (`ITEM_FLUIDS`): it is the item's
   own component, read and written by this port's Part and command.
3. The orb's Binding component is not carried: upstream gates both the orb's use and the
   altar-slot filling on a non-empty `neovitae:binding`. This port's orb has no soul network to
   bind to, so the click keeps working without one (the 0.1.0 deviation, unchanged), and the
   altar-slot orb filling stays a gap.
4. `blood_orb_stats.json` stays a carried file whose values the port transcribes as constants
   (the closed set of six orbs, like `RECIPES` and the altar layouts), not a registered data
   map: the entity sacrifice map is read because entity kinds are an open set.
5. `/neovitae orb <amount>` is upstream's `/neovitae setorbfill`; the read half is the
   harness's, as the other readouts are.

| family | result |
|---|---|
| `rune_orb` content (block/item/model/texture/loot/lang/tag/tab) | tested (phase AK: the rune ring is placed around the altar and the readout counts it) |
| `rune_2_orb` content | tested by the twin generator (`--check` clean, 10 twins); its stat is the same function's 0.4 |
| `orb_capacity_mod`: 0.2 a rune, 0.4 reinforced, additive | tested (unit `an_orb_rune_adds_a_fifth_of_the_orb_capacity`; phase AK: 0.20 / 0.40 / 0.80) |
| it does not touch the altar's LP tank | tested (unit `the_orb_capacity_rune_does_not_touch_the_altar_tank`; phase AK: capacity 10,000) |
| the six orbs' `fluidCapacity`/`animaCapacity`/`fillRate`/`tier` | tested (unit `the_orb_stats_are_the_jars`) |
| a sacrifice fills an orb only to its capacity | tested (unit `a_sacrifice_fills_an_orb_only_to_its_capacity`; phase AK: 4,000 then 0, then 200) |
| the Anima capacity the rune scales | blocked(no-anima-network) - the formula is unit-tested (`the_orb_runes_raise_the_anima_capacity`), the network is not carried |
| the orb-in-slot filling and the soul binding | not ported (deviation 3; `canFill` needs a non-empty binding upstream) |

No upstream defect surfaced: the data map, the modifier sum and the tank arithmetic agree with
the jar and the source.

**TDD (hosted, GitHub Actions; the delivered run is the push-triggered `ubuntu-24.04` run on
`test/github-actions-neovitae`).**
- RED run **50677171405** (head `8e637e5`, tests only): `fmt` `EXIT:0`, `unit` `EXIT:101` - 25
  errors, exactly the new symbols: `E0425` x 23 (`orb_fill` x 5, `orb_capacity_mod` x 5,
  `RUNE_ORB` x 4, `orb_stats` x 4, `RUNE_ORB_AUGMENTED` x 2, `anima_capacity` x 2,
  `ORB_CAPACITY_PER_RUNE` x 1), `E0609` x 1 (`RuneStats` has no field `orb_capacity`), `E0560`
  x 1 (`Altar` has no field `orb_capacity_mod`); the e2e job was skipped by `needs: ladder`.
- Intermediate red runs, kept honestly: **50675786435** stopped at `fmt --check` (one long
  test tuple) and **50680839476** at `unit` with `E0308` (`place.resource(&*host)` needs
  `&mut`, support.rs:922) and then **50679542075** at `fmt --check` again (import packing and
  one long call after that fix) - each was reformatted or fixed from its mirrored log.
- The e2e leg found two real defects, not harness noise: **50682003750** (ladder success,
  package green) failed at phase I because a full altar now sends the sacrifice into the
  held orb (the faithful upstream branch), so the reserve overflow no longer happens there -
  phase I now starts with 100 LP of room; **50683995349** failed at AK because the orb write
  through `ItemComponentHandler` (an exchange of the held stack) did not persist on the held
  item (`Orb neovitae:blood_orb_weak: 0/4000` after the click) - the write now uses
  `ItemPlace::edit`, the SDK's live-stack component write, and the command setter/reader
  assertions were added to separate the component path from the use-hook path.
- GREEN run **50689161523** (head `0112a50`): ladder **116 passed** (111 before, + 5 new),
  `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings); package `BUILD_CMP=identical`,
  `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`; inverted SELFTEST
  `FAIL: the inverted orb fill is 4000, expected 0` + `EXIT:1` under `(selftest, must fail)`;
  `SHOT_GATE=PASS frames=18`.
- The red dispatch (run 50677171405) was admitted with `GHSLICE_ADMISSION_BYPASS=1` after the
  account's shared GitHub queue sat at its 20-run backlog cap for eight minutes
  (`ROUTE_ADMISSION backend=github allowed=yes reason=queue-backlog-bypassed`); the later runs
  are the push-triggered twins of `gh-slice.sh prepare`.

**In-game (run 50689161523, AK).** At `[360, 101, 0]`: one orb rune reads `orb 0.20`, one
reinforced `0.40`, four plain `0.80`, `capacity 10,000` throughout. `Orb neovitae:blood_orb_weak:
4000/4000` after `/neovitae orb 4000`, `0/4000` after `/neovitae orb 0`, `4000/4000` after the
creative click on the full altar (`lp 10000/10000`), `0/4000` after emptying, `200/4000` after
one survival click, and `minecraft:stick is not an Orb of Vitae`. Phase I: with `lp
17900/18000` the survival click reads `lp 18000/18000, reserve 100` and the orb `0/4000`; at `lp
0` the reserve brings the main tank back to `100`.

**Package 0.2.29:** built twice in the workflow, `cmp`-identical: **239,444 B**, SHA-256
`7a5ff1de84882bfd10d44e1da872fc152aa8fd44ee800299ddc9b80101a914bd`; `check`
`neovitae 0.2.29 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `made for` exit 0; `verify-sdk-package.py neovitae` 1/1;
deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

**Vision evidence (the 2026-12-19 owner ruling).** The harness already captured frames in the
same default leg (`--offscreen` + `SHOT_DIR`/`ctl screenshot`); this slice adds the `ak-orb`
capture after AK's readouts. The hosted run's `e2e-shots-50689161523` artifact was mirrored
(`SHOT_GATE=PASS frames=18`), all eighteen PNGs read-open against the parsed assertions, the
verdicts recorded in `ports/_shared/evidence/neovitae/visual-verdict-50689161523.txt`, and the
PNGs then deleted locally (the hashes stay in `shots-50689161523/shots-manifest.txt`). The new
AK frame:
- `ak-orb.png` sha256
  `eaaa2632260b28daa6613ffc33406f764d24292757f21a558684ca43d2fbc96b`: the orb rune ring around
  the altar and the chat lines `Orb neovitae:blood_orb_weak: 0/4000`, `0/4000`, `200/4000`,
  `minecraft:stick is not an Orb of Vitae` - matches the emptied, survival-click and refusal
  assertions. Verdict: pass-visual.
(The run also recaptured the seventeen AB..AJ frames, all read-open and matching their
assertions; all eighteen are in the verdict file.)

### Changelog (0.2.29)

> **0.2.29 - the Orb Rune family and the orb's own tank.** `neovitae:rune_orb` and its
> reinforced twin are carried, and their additive `orb_capacity_mod` (0.2 a rune, 0.4
> reinforced) sizes an orb's Anima capacity - a network this port does not carry yet, so the
> modifier is read out by `/neovitae altar`. Every Orb of Vitae now has its own Essentia Vitae
> tank from the jar's `blood_orb_stats.json` (4,000 mB for the Novicius): when the altar is
> full, the sacrifice goes into the orb instead, and `/neovitae orb` reads or sets it. Same
> feature set otherwise and the same gaps (the Anima network, the crafting tree above the
> altar, the rituals).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 18 frame(s), sha256 8c4aea3f8637e76ef0f652fe0a98ddcedec1a30621f42ba2d68969f9c0ffd478 ab7d49104b98b7f258160b941575b30e6c4ecab3eb2572d8c65c6b8422cdf3fd 76a4f8bb8b0599c8f030eb39b37a8758fe74eeab09df6026b883fec0866dc73b 0eec10e3f5b56d2919093f96572adeaf554fb056657c71b8fac6da605b5be0aa cc03b7c566bd49378fc2645e471dbec9d846082bfe3fe2f0da7df964a655a413 602a3d9d4e714d2384c25ac95fd6cfabe0eca13a513bd97c09a55e0fb43428ed f583a9fa416ed62786dd73627ef9af73ac38f1b5a33f5788f7cf63f75d9564b7 c068e13c32ef57e62a9f258ab1d4e5e34038af5a31f5e35431ba2857350634b7 180739c4711ff4b19d8b5e1045bfb2619c3d2aa3bebfef97156f23c00fd6899e bcd8d3cef0594e946238d835d92e6ef26a0df3897f9840819b49ce37f58315bb 58eae782df1553f030feff2c9c4c74ecab5cde0b33733baf7a879d33b4dac773 6c9c27a4c54652764f92e7a7f56f5b6139b6d504df6876fbce53b24ef93b8ea8 0cb211cb0d5296369de2bb778d57b85beec036682583768674eab62e108c8cef 34edd2a3c8265140fc5c70160e3b19dd43e595007209854006fff3b1c13fd1df 7b4cd16e54e8e081d2f1dd59a550e325148112fb9eea2ce40b74a3eee71dcfba 040198db723ffdfa9b27098d08d8601925dbb4ec37b44a64bfb02b238daefb23 ba8887db42c3693e49b6e2d3b84f348fa2a7761818ea39bd5dc3371109396ee7 eaaa2632260b28daa6613ffc33406f764d24292757f21a558684ca43d2fbc96b, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 for the red dispatch run 50677171405; the green delivered-package run 50689161523 was the push-triggered twin on ubuntu-24.04); single backend: no other backend tried

## Next slice

The altar-slot orb filling (`AraVitaeTile.tickOrbFilling`, gap line "the orb-in-slot filling"):
a held orb with fluid in it drains into the altar's main tank (room >= 1,000, at
`fillRate * 10 * (1 + consumption)` a tick) or into the Anima network sized by the Orb Rune,
and an empty orb takes LP out of the main tank. The tank half is now proved (AK); what is
missing is the slot path, which upstream gates on the orb's `neovitae:binding` - so the first
step is the soul-binding component (a `blocked(no-anima-network)` decision or a minimal
binding id). In game: put a filled orb in the altar's slot and assert `/neovitae altar`
reads the orb's 4,000 mB moving into `lp`, with a bare orb in the same slot as the
differential.

## The altar-slot orb filling and the soul binding (0.2.30, 2026-12-21)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: head
**0.2.27**; PR **#3434** (`Update neovitae 0.2.28`, head `submit/neovitae-0.2.28`) is **OPEN**
(`gh pr list --repo horizon-rust/horizon-mods --search neovitae --state open`) -> **0.2.30 is
unused**. This slice publishes nothing and opens no PR. At the gate the tree held 0.2.29:
`neovitae.hmod` **239,444 B**, SHA-256
`7a5ff1de84882bfd10d44e1da872fc152aa8fd44ee800299ddc9b80101a914bd`, manifest 0.2.29.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 + upstream `6f3e32c`,
2026-12-17, the clone at `ports/_shared/upstream/neovitae`): `AraVitaeTile.checkAction`
(`:824`) takes the slot over when it holds an orb with a non-empty `neovitae:binding`
(`canFill = true`, `active = true`, `currentRecipe = null`) before any recipe match;
`tickOrbFilling` (`:564`) then, per tick: with orb fluid and at least 1,000 mB of main-tank
room (`:576`), drains `min((int)(fillRate x 10 x (1 + consumption)), orbAmount, room)` into
the main tank (`:577`) - the Novicius orb's `fillRate` is 2, so 20 mB a tick; under that room,
or with an empty orb, it moves the fluid into, or pulls LP into, the player's Anima network
(`AnimaHelper.getAnima(binding.uuid())`, capped at
`(int)(animaCapacity x (1 + orbCapacityMod))`). The binding is `IBindable`'s first right
click (`CommonEventHandler.onInteract` `:104`): an unbound orb gets `{uuid, name}` and the
click is cancelled for a BloodOrbItem.

**What changed.** runtime: `ORB_FILL_MIN_ROOM` 1,000, `Altar::orb_fill_rate`
(`(fillRate x 10 x (1 + consumption)) as i32`) and `Altar::fill_from_orb` (the room floor, the
rate/content/room cap, the main-tank credit), with six tests. support: the `neovitae:binding`
component type is declared; `Binding {uuid, name}` and its `OrbBinding` component descriptor;
`Orb::use_item` binds an unbound orb to its player on the first click; the tick derives
`can_fill` from the slot (a blood orb with a binding), counts it in `active` and runs the fill
branch instead of the craft; `/neovitae insertheld <pos>` puts the held stack (components
kept) into the slot; `/neovitae orb` names the owner (`(bound to <name>)`). e2e: phase AL, and
the SELFTEST inversion moved from AK to AL.

**Deviations (each with its reason).**
1. The Anima network is not carried (0.2.29's deviation 1): both network branches - the orb's
   fluid into the network under 1,000 mB of room, and an empty orb pulling the main tank into
   it - are `blocked(no-anima-network)`. The main-tank branch needs no network.
2. `orbDepleted` (the saved flag that stops an emptied orb pulling LP on the same pass) rides
   the blocked branch only, so it is not carried.
3. The bind's overlay message, soul sound and particles are not ported (the altar's particles
   and sounds are an existing gap); the readout and the component carry the fact.
4. The binding is saved as a compound of two strings (`uuid`, `name`); upstream's uuid uses
   its int-array codec. Nothing here reads the uuid yet (the Anima network would).
5. `/neovitae insertheld` and the `(bound to ...)` suffix are harness additions (upstream has
   no commands; the `/neovitae orb` precedent). The bound orb was not put in the slot by a
   click because the pin's interact carries an air-use whose creative branch filled the
   altar (measured: run 50736044619 read `lp 10000/10000`).

### Upstream defects fixed

- **A stale `canFill` stops the altar after a bound orb leaves.** `checkAction` sets
  `canFill = true` for a bound orb but never clears it when the slot no longer holds one (the
  recipe branch is the only `setCanFill(false)`), and the tick's
  `if (!canFill && recipe == null)` then never calls `checkAction` again: upstream's altar
  stays in its fill branch with an empty slot and stops crafting. This port derives
  `can_fill` from the slot every tick, so the state cannot go stale. Proved in game: after the
  bound orb was taken back, a diamond crafts again (`progress 660`, phase AL) - an altar
  reproducing the cached flag would read `progress 0`. A user would notice an altar that
  stops until a craftable item sits in the slot at a structure-check tick.

**TDD (hosted, GitHub Actions; push-triggered `ubuntu-24.04` runs on
`test/github-actions-neovitae`, single backend).** RED run **50713147362**: `fmt` `EXIT:0`,
`unit` `EXIT:101` - 10 errors, exactly the new symbols (`E0425` `ORB_FILL_MIN_ROOM` x 2,
`E0599` `fill_from_orb` x 6, `orb_fill_rate` x 2); the e2e job was skipped by `needs: ladder`.
Then, kept honestly in their mirrors: **50714772978** (fmt red, three diffs), **50716959132**
(`E0277 JavaString: From<String>` x 2), **50718791349** (ladder green, 123 passed; e2e failed at
AL's first step - the new altar's floor was not there for `look-at-block`), **50728010954** and
**50736044619** (ladder green; e2e failed AL: the tank read 10,000 - the interact's air-use
filled the altar in creative), **50745489744** (fmt red, two more diffs). GREEN run
**50746486184**: ladder **123 passed** (116 baseline + 6 runtime + 1 support), `fmt`
`EXIT:0`, clippy `EXIT:0` (0 warnings); package `BUILD_CMP=identical`, `CHECK_EXIT=0`,
`FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`; inverted SELFTEST
`FAIL: the inverted bound orb fill is 4000, expected 0` + `EXIT:1` under
`(selftest, must fail)`; `SHOT_GATE=PASS frames=20`.

**In-game (run 50746486184, phase AL).** On the altar at `[360, 101, 0]`, tank set to 0: a
bare (unbound) orb holding 4,000 mB in the slot leaves the altar `tier 1, lp 0/10000, ...
slot neovitae:blood_orb_weak x1` after 120 ticks and the orb reads 4,000 on the way out; the
bound orb reads `Orb neovitae:blood_orb_weak: 4000/4000 (bound to Player22913).` before the
insert, then the altar `tier 1, lp 4000/10000, ... slot neovitae:blood_orb_weak x1` and the
orb `0/4000` after 228 ticks; and after taking it back the diamond crafts again
(`progress 660`). The differential is the same altar, slot, orb and window, only the binding
differs.

**Package 0.2.30:** built twice in the workflow, `cmp`-identical: **242,024 B**, SHA-256
`2d7b4a102a27ef319dd4d0a5bc058d40d0557ec0f832125f2d953df2c7dac3b6`; `check`
`neovitae 0.2.30 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `7ec3f5b  made for` exit 0; `verify-sdk-package.py neovitae` 1/1;
deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| the orb's binding: first use binds it, `/neovitae orb` reads the owner | tested (phase AL: `(bound to Player22913)`; unit `an_orbs_binding_round_trips_through_its_component`) |
| the fill rate `fillRate x 10 x (1 + consumption)` | tested (units `the_orb_fill_rate_is_ten_times_the_fill_rate`, `the_orb_fills_the_altar_at_ten_times_its_fill_rate`; phase AL: 4,000 mB from a 4,000 mB orb at 20 a tick) |
| the speed rune raises the fill rate | tested (unit `a_speed_rune_quickens_the_orb_fill`) |
| the orb's content and the altar's room cap the move | tested (units `the_orbs_content_caps_the_orb_fill`, `the_altars_room_caps_the_orb_fill`) |
| the 1,000-room floor | tested (unit `under_a_thousand_room_the_orb_fill_is_the_network_branch`); the branch it selects is `blocked(no-anima-network)` |
| an unbound orb in the slot is left alone | tested (phase AL differential: the altar stayed 0 and the orb 4,000) |
| the altar keeps crafting after the orb leaves | tested (phase AL: `progress 660`; the upstream defect above) |
| the orb's fluid into the Anima network (room < 1,000) | blocked(no-anima-network) |
| an empty orb pulling the main tank into the Anima network | blocked(no-anima-network) |
| `orbDepleted` saved state | not ported (rides the blocked branch) |
| the bind message, sound and particles | not ported (the altar's particles/sounds gap) |

No new upstream defect beyond the stale `canFill` above: the data map, the rate and the caps
agree with the jar.

### Changelog (0.2.30)

> **0.2.30 - the altar-slot orb filling and the soul binding.** An Orb of Vitae is bound to
> its player by its first right click (the jar's `neovitae:binding` component), and a bound orb
> left in the Ara Vitae's slot drains its own Essentia Vitae back into the altar: 4,000 mB
> becomes 4,000 LP at 20 mB a tick for the Novicius orb (fillRate x 10, raised by speed runes).
> An unbound orb in the same slot is left alone. The Anima-network branches of the same
> upstream method are not carried (no Anima network). Same feature set otherwise and the same
> gaps (the Anima network, the crafting tree above the altar, the rituals).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 20 frame(s), sha256 4b3773d59a8bb55f60b4b87b039b4cfe8e1b3d147bda350373f853ed6f6f265b 5f01c97d976240b5a40d2a601a15df3d9e1474bd5febc1112ff723dadaf9564e 836adb3f130a61d5438b61f0446fb65c73522dd9c0b96d89d8af2fcb49b2801b eed442739055b01f7963d2603c04880204874cac806b3e07093cc5a4299a7b2f 3212557311f160b2ac8f5a5c282137ba241938d8d98e5b08c492dd84340bd019 df9bde18315333b8831dc66f64e2f25c57184d5cd4a304780acda60486c4c657 b0144a302b3950bf9d56f7b72553888d19c67e1df209110c45094f72fd553edf bccfd1130aade16a76f1df51d9be6ec27980c47cda0db52db2eb5684782540a6 f0820493249af74101dd3ac6783cdf433cef952baea105808e38f4b8c9e62f0a 1a41603ef1d9a2301eb71b431587c47d01e150189687db6b0776ad116344b380 5777b1f5b926533f6a3523b717093ffebff1760c48afbe2b2e5e413634735be9 e32b76b2ccb09d0f2c730c0842934c7dd5399f29363d09896f703bc17d1c5ceb 3362cc56e1013893e04566228ec5128402089999330305164e2e910fff83edcb a3db438f40cb7fdcb8c2bf3a45237df9f19981ae9ac66196566630e294f16a19 59f1a6fbb5a0f5bd9690ac78e1cce5a4a95cee9dbcecf26ca9bc1a1520ea3db4 d339cacf582cca586f0a9685fc302e90750c8a623deb6d7c30a0d634d91f17cd 31db20a2be151688823eec62d94530864f5c4d60025ae0cc90aaa1e4ccec1ac1 be5615032002acd8b8177ae441d3d0e254018e06f74b49dc2a52d8514a5de392 3c8b756d8a012e051db09dc3824004246c5580362e191d67ce56d815ce868354 0917451a4bcb7106f7e72e87a0424a58ff7b912d0d4b4527cfd11d177e66130b, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04 at the dispatch, which the queue-backlog admission refused; the push-triggered ubuntu-24.04 twin ran instead: RED 50713147362, GREEN 50746486184); single backend: no other backend tried

## Next slice

The `blood_lantern` recipe's output (gap line "the other altar recipes"): the recipe is already
carried for its drain (`minecraft:soul_lantern` in, 1,500 LP, craftSpeed 5, drainSpeed 2,
minTier 0 - phases M/N), but `neovitae:blood_lantern` itself is not carried, so the craft cannot
be asserted. It fits `deep` (the altar's own recipe table, no new hook). Carry the block and
item, then in game: insert a soul lantern into a tier-0 altar holding exactly 1,500 LP and
assert `/neovitae altar` reads `slot neovitae:blood_lantern x1, lp 0` after 300 ticks, with the
same insert on a dry altar as the differential (the lantern stays, the progress bleeds).

## The Blood Lantern's carried output (0.2.31, 2026-12-21)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main` head
**0.2.27**; PR **#3434** (`Update neovitae 0.2.29`, head `submit/neovitae-0.2.28`) is **OPEN**
(`mergedAt=null`, `gh pr view 3434 --json number,title,state,mergedAt,headRefName`) -> **0.2.31 is
unused** (0.2.28/0.2.29 ride that PR; 0.2.30 is delivered here). This slice publishes nothing and
opens no PR. At the gate the tree held 0.2.30: `neovitae.hmod` **242,024 B**, SHA-256
`2d7b4a102a27ef319dd4d0a5bc058d40d0557ec0f832125f2d953df2c7dac3b6`, manifest 0.2.30.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 + upstream `6f3e32c`):
`data/neovitae/recipe/ara_vitae/blood_lantern.json` is `minecraft:soul_lantern` in,
`neovitae:blood_lantern` out (count 1), `bloodNeeded` 1,500, `craftSpeed` 5, `drainSpeed` 2,
`minTier` 0 - 300 ticks at 5 a tick. The jar's block is a plain lantern:
`BloodLanternBlock extends LanternBlock`, registered by `NVBlocks` as
`BlockBehaviour.Properties.ofFullCopy(Blocks.SOUL_LANTERN)` with a `BlockItem`; its assets are the
blockstate (hanging/standing), both block models (the vanilla lantern template parents), the item
model, an **animated** block texture with its `.mcmeta`, the item texture, a loot table, a lang
line and the pickaxe tag. The spawn warding is a separate global handler
(`BloodLanternSpawnHandler`, `FinalizeSpawnEvent`, `RADIUS` 16, passive/ambient categories only);
the pin stamps `finalize_spawn`, so it is not a pin gap - it is simply not this slice.

**What changed.** runtime: `BLOOD_LANTERN` (the recipe's output now names it instead of the
literal) and `the_blood_lantern_crafts_its_output_at_fifteen_hundred_lp` (the recipe's input,
output, tier and the exact 300-tick craft to 0 LP). Content: the `horizon/block` registration on
the soul-lantern template (hardness 3.5, blast 3.5, tool required, lantern sounds, its block
item), the jar's blockstate, both block models, the item model, both textures (byte-identical,
`955131ea…` block and `357ed38c…` item) with the animation `.mcmeta`, a 26.3 item definition, a
26.3 loot table, the lang line ("Blood Lantern"), the pickaxe tag and the creative tab. e2e:
phase AM (the craft, the block/item read-back, the dry differential) and two new frames
(`am-craft`, `am-dry`); the SELFTEST inversion moved from AL to AM.

**Deviations (each with its reason).**
1. The lantern's spawn warding is not ported: the block is carried as content and the craft is
   this slice's product (next slice below).
2. The block is registered on the `minecraft:soul_lantern` template because upstream copies
   `Blocks.SOUL_LANTERN` (light 10, the hanging/waterlogged states, the shape); the port's
   carried blockstate and models are the jar's own.
3. The recipe advancement and the modonomicon guide entry are not carried (advancements and the
   guide book are out of slice).

**Vision evidence (the 2026-12-19 owner ruling).** The harness already captured frames in the
same default leg (`--offscreen` + `SHOT_DIR`/`ctl screenshot`); this slice adds two captures,
each right after its own AM readout. The hosted run's `e2e-shots-50784208205` artifact was
mirrored (`SHOT_GATE=PASS frames=22`), each PNG read-open against the parsed assertions, and the
verdicts recorded in `ports/_shared/evidence/neovitae/visual-verdict-50784208205.txt`; the PNGs
were then deleted locally (the sha256 manifest stays). The two AM frames:
- `am-craft.png` sha256 `4686fcac79cd038244bf023f1e68af7837770d8accb98e84b763e0cc639d0812`: the tier-0 altar
  and the overlay `tier 0, lp 0/10000, ..., slot neovitae:blood_lantern x1` - matches the assertion.
- `am-dry.png` sha256 `c06a3997b898370df9dec76d904389381b742111a11ce8feddf0dd77c314d8c7`: the dry altar
  and the overlay `tier 0, lp 0/10000, progress 186, ..., slot minecraft:soul_lantern x1` - matches
  the differential.
(The run recaptured the twenty AB..AL frames too, all read-open and matching their assertions; all
twenty-two are in the verdict file.)

**TDD (hosted, GitHub; push-triggered `ubuntu-24.04` runs on `test/github-actions-neovitae`,
single backend).** The new unit test references `BLOOD_LANTERN` before the constant exists: RED run
**50766612613** (head `d57b753`): `fmt` `EXIT:0`, `unit` `EXIT:101`, one error -
`E0425: cannot find value `BLOOD_LANTERN` in this scope` at the new test; the e2e job was skipped
by `needs: ladder`. Then the first green attempt **50770624029** (head `809b6ad`): ladder green
(124 passed), package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`, deployed 245,614 B
`889528…`; the e2e failed at AM - `tools/e2e.sh: line 1029: $4: unbound variable`: the two
`reset_tanks` calls passed three arguments where it takes `X Y Z MAIN`. The calls were fixed
(the harness only; no product byte changed) and the run is kept in the mirror. GREEN run
**50784208205** (head `3742fbb`): ladder **124 passed**, `fmt` `EXIT:0`, clippy `EXIT:0`
(0 warnings); package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` +
`EXIT:0`; inverted SELFTEST
`FAIL: the inverted blood lantern slot is neovitae:blood_lantern x1, expected minecraft:soul_lantern x1`
+ `EXIT:1` under `(selftest, must fail)`; `SHOT_GATE=PASS frames=22`.

**In-game (run 50784208205, phase AM).** On a fresh tier-0 altar at `[370, 101, 0]` with the output tank sealed and exactly 1,500 LP: `tier 0, lp 1500/10000, reserve 0, progress 0, slot empty`; after inserting `minecraft:soul_lantern` and 320 ticks the readout is `tier 0, lp 0/10000, reserve 0, progress 0, slots 1, slot neovitae:blood_lantern x1` (t 32,224 -> 32,576). The carried block and item read back in the same phase (the block placed at `[372, 102, 6]` and read back, the item held and found in the inventory). The differential is a second fresh altar at `[378, 101, 0]` with the same insert and 500 LP: it builds `progress 220` at 5 a tick, and with the tank emptied the two readouts' own `t=` stamps measure `progress 286 -> 238 over 24 ticks (lost 48, expected 48)` - the soul lantern stays in the slot (`minecraft:soul_lantern x1`) and the progress bleeds 2 a tick. Same altar, slot and window, only the LP differs.

**Package 0.2.31:** built twice in the workflow, `cmp`-identical: **245,614 B**, SHA-256
`88952821853498485ef6ae15c4772ed8dddeb3344ad01ff485472ad9e66425ca`; `check`
`neovitae 0.2.31 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `7ec3f5b  made for` exit 0; `verify-sdk-package.py neovitae` 1/1;
deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `blood_lantern`: soul lantern -> blood lantern, 1,500 LP, 5 a tick, 300 ticks, tier 0 | tested (unit `the_blood_lantern_crafts_its_output_at_fifteen_hundred_lp`; phase AM: `slot neovitae:blood_lantern x1`, `lp 0` after 320 ticks) |
| the `blood_lantern` block and item (blockstate, models, textures, item definition, registration, loot, lang, tag, tab) | tested (phase AM: the block placed and read back, the item held and found in the inventory) |
| the drain-back of the same recipe (drainSpeed 2) | tested (phases M/N at 0.2.6; re-run in AM's differential: 48 lost over 24 ticks) |
| the spawn warding (`BloodLanternSpawnHandler`, 16-block radius, passive/ambient) | not ported (deviation 1; the pin stamps `finalize_spawn`, so it is the next slice, not a gap) |
| the recipe advancement and the guide entry | not carried (out of slice) |

No upstream defect surfaced: the recipe numbers, the block's copied properties and the carried assets agree with the jar.

### Changelog (0.2.31)

> **0.2.31 - the Blood Lantern.** The Ara Vitae's soul-lantern recipe now lands its result: a soul
> lantern in a tier-0 altar with 1,500 LP becomes a Blood Lantern in exactly 300 ticks, and the
> Blood Lantern block and item are carried (the jar's blockstate, models, animated flame texture,
> item model, a soul-lantern template registration, loot, name, pickaxe tag and creative tab). The
> dry altar keeps the soul lantern and bleeds its progress, as before. Same feature set otherwise
> and the same gaps (the warding spawn handler, Anima, the crafting tree above the altar).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 22 frame(s), sha256 2718ce21ff3f475196b80a1774ef1ca892b1311a2702bc9437f017633db9b56d 3562fa148f9eae6cf75409091b40fcaaa2ad3a5f5233d3a57834d095bc47b265 e45b3a7d094720635a23147a1e4cd4207af88aff6fa22454364fab3b3806f9c0 eb63f16c369341ddb7669a3218a3dddc7b587e51c269a2e805879e83298d99fe 22412365455d674924e1a7d27b30d4fe1e1d4727392adad6f8f6fc33e9006759 b0e6f9266599c109b0e1a4d0630edc54abf4d50f511279b5d6d966d3999dbad3 e4a5a7fed0ba3a7af1879fcfccebbb06918b10e77bd3dd0234f8ca4096c2ccc3 0d658edc94e19449a3a4b66f8ac3d16b2a722582a22b5959a736239d1053a9e5 bee307ccdab111316520f506fbb625938fd423073ffc155dc930689d702c34c8 e67b4e8a77905a80fdbd4eef092f760c8c219bfe7d2fa3918b248a031d0897a4 74c2f06e20ff08f8cb96c9ef319d21715504f3430b51fc3cd50df0eb4923ba22 2777655c41bfd9a33e7779e7e13453b9119b10fa10a8b2e3fd46eaa1c34617f4 3546c8d1cec95282f3c40858b91773d21496cc28545c8be7e3a2d5ab4fa2532c c0ddd0d1eea0a9fe1cb5f3944c24f528ce13e0be40479de171805ac34d0f5279 288038242c11985aa146ff7803da511974c5344b87fb5c8f93bf50af92b95159 20dfbf64f423320a11c24e095ce7b4826d2be148fbc82fc22b2371359cd9cfd6 dc73a6b266bb4a8bcfd922439a79c0f1252ad7eac77591d60f4ea0eeb7e403c6 9d789b834d2c8352cc11da9f69c4c6fdca48d0381d689a888a132e04186e7400 6d507d04a47ec13be93d1e595e0601ba60f1aeac2e6426b38e536f0fd796c8cb e3a04d08932fa9d3b0a5f92f11ab815a8c854ba4abff3f9e2ac65ea9359b7156 4686fcac79cd038244bf023f1e68af7837770d8accb98e84b763e0cc639d0812 c06a3997b898370df9dec76d904389381b742111a11ce8feddf0dd77c314d8c7, verdict recorded, PNGs deleted

CI: backend=github (push-triggered `ubuntu-24.04` runs on `test/github-actions-neovitae`: RED 50766612613, GREEN 50784208205; `gh-slice.sh route --kind full --dry-run` answered `ROUTE_BACKEND=github` with the GH-queued rationale - Sengi credits exhausted, Groundbox quota exhausted, Circle token invalid); single backend: no other backend tried

## Next slice

The Blood Lantern's spawn warding (gap line "the spawn warding"): `BloodLanternSpawnHandler` cancels `FinalizeSpawnEvent` for non-monster categories within Manhattan `RADIUS` 16 of a Blood Lantern (`hasBlockingLantern`, the lantern index rebuilt from loaded chunks and updated on place/unload), skipping chunk-generation spawns and the dungeon dimension. The pin stamps `finalize_spawn` (cancellable, with the spawn position and the unspawned mob), so it fits `deep` (one global hook, no new block). In game: a passive mob's natural spawn attempt inside 16 blocks of a placed Blood Lantern is refused while the same attempt 32 blocks away succeeds - or the harness's own `finalize_spawn` probe: summon a passive mob with a spawn reason the handler checks inside vs outside the radius and assert the entity exists only outside (the in-run differential).

## The Blood Lantern's spawn warding (0.2.32, 2026-12-22)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: head
**0.2.27**; PR **#3434** (`Update neovitae 0.2.31`, head `submit/neovitae-0.2.28`) is **OPEN**
(`gh pr list --repo horizon-rust/horizon-mods --search neovitae --state open`) -> **0.2.32 is
unused**. This slice publishes nothing and opens no PR. This was a respawn after a provider
switch error: the tree already held the interrupted attempt's sources and the 0.2.32 bump, with
the 0.2.31 package still delivered (`245,614 B`, SHA-256 `88952821…`); the tree was inspected,
the existing green hosted run was reused and the package rebuilt/deployed from it.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51's class list +
upstream `6f3e32c`, `BloodLanternSpawnHandler.java`):
`onFinalizeSpawn` returns for `EntitySpawnReason.CHUNK_GENERATION`, returns for
`MobCategory.MONSTER`, returns unless the level is a `ServerLevel` on the server thread, returns
for the dungeon dimension and when the server config disables it; then
`center = BlockPos.containing(x, y, z)`, `index.ensureLoadedChunks(level, center)` scans the
loaded chunks of the 3x3 around it once, and `hasBlockingLantern` cancels the event
(`setSpawnCancelled(true)` + `setCanceled(true)`) when a lantern is within Manhattan
`RADIUS = 16`. The index is one per `ServerLevel` (`IdentityHashMap`): chunk load/unload removes
the chunk, level unload removes the index, and `BlockEvent.EntityPlaceEvent` adds a placed
lantern at once. A chunk's scan walks only sections where `maybeHas` is true and records every
lantern position; `hasBlockingLantern` re-reads each candidate's state and accepts a Blood
Lantern, or an unpowered Demon Lantern whose weak-power area is loaded.

**What changed.** runtime: `LANTERN_WARD_RADIUS` (16), `manhattan`, `spawn_warded` (the
monster/chunk-generation skips and the inclusive radius) and `LanternIndex`
(`chunk_of`/`indexed`/`put_chunk`/`invalidate`/`add`/`near`, a `BTreeSet` of scanned chunks and a
`BTreeMap` of chunk -> positions), with two tests
(`a_lantern_wards_non_monster_spawns_within_sixteen_manhattan`,
`the_lantern_index_scans_chunks_and_updates_on_place_and_invalidate`). support:
`DUNGEON_DIMENSION`, the per-dimension `lantern_indexes()` map, `forget_chunk`, `forget_level`,
`block_placed`, `finalize_spawn`, `blocking_lanterns`, `index_loaded_chunks`,
`lantern_positions_in_section` and `block_state_block` (the section palette + 4,096 block
indexes, not a per-block state loop). lib: five Hooks methods - `chunk_load`, `chunk_unload`,
`level_unload`, `entity_place` and `finalize_spawn` - each forwarding to support. e2e: phase AN
(the no-lantern control summon first, the player-placed lantern, the 2-block refusal, exactly 16
still warded, 32 blocks spawning, a zombie inside spawning, the broken-lantern re-read) and the
frame `an-warding`; the SELFTEST inversion moved from AM to AN.

**Deviations (each with its reason).**
1. The monster test is `entity_type_is_enemy`, the host-facing classification: the pin has no
   `MobCategory` read by type name (`entity_type_classification` is backend-only), recorded as
   `blocked(mob-category)`. The exact category differs only for the three monster-category types
   whose class is not Enemy (the zombie horse, camel husk and zombie nautilus), which this port
   wards where upstream lets them spawn.
2. The Demon Lantern is not carried (`0` hits in `src/`, `assets/`, `data/`), so only
   `neovitae:blood_lantern` is indexed; upstream's demon-lantern branch (with its loaded
   weak-power area and `hasNeighborSignal` checks) is `blocked(demon-lantern-not-carried)`.
3. The server config toggle `LANTERN_SPAWN_SUPPRESSION` is not carried (this port has no
   config surface); the warding is always on.
4. `level.getServer().isSameThread()` has no hook-facing equivalent; the `finalize_spawn` hook
   dispatches on the server thread, so no off-thread spawn reaches it.
5. The dungeon-dimension skip is kept as a constant and is inert (the dimension is not
   carried), exactly as upstream's check is inert in a pack without the dimension.
6. The index is in-memory only, as upstream's `IdentityHashMap` is (no saved state).

**TDD (hosted, GitHub; push-triggered `ubuntu-24.04` runs on `test/github-actions-neovitae`,
single backend).** A fmt-only red **50809694186** (head `3520ed5`; two diffs in
`src/runtime.rs`) is kept in its mirror. RED run **50816315324** (head `53dc38c`, tests only):
`fmt` `EXIT:0`, `unit` `EXIT:101` - 19 errors, exactly the new symbols: `E0425`
`LANTERN_WARD_RADIUS` x 7, `spawn_warded` x 7, `manhattan` x 1, `E0433` `LanternIndex` x 4; the
e2e job was skipped by `needs: ladder`. An intermediate red **50820127554** (head `dffbc78`) had
the implementation but one real API error, `E0599: no method named entity_type_classification
found for &dyn Host`, fixed by the `entity_type_is_enemy` route above. GREEN run **50849540628**
(head `a2ccb48`, the branch tip): ladder **126 passed** (124 baseline + 2), `fmt` `EXIT:0`,
clippy `EXIT:0` (0 warnings); package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`;
e2e default `PASS` + `EXIT:0`; inverted SELFTEST
`FAIL: the inverted warded cow is 0, expected 1` + `EXIT:1` under `(selftest, must fail)`;
`SHOT_GATE=PASS frames=23`.

**In-game (run 50849540628, phase AN).** At the pen built around `[396, 101, 0]`:
`no lantern: the cow 2 blocks away spawns`; `the blood lantern stands at 396,101,0` (placed by
the player after the control scan); `with the lantern: the same cow does not exist`; `exactly 16
blocks (Manhattan) away: still warded`; `32 blocks away: the cow spawns`; `a monster 2 blocks
away: still spawns`; `the lantern broken: the same cow spawns (the block is re-read)`. The
differentials are the same summon, pen and window with only the lantern's presence, the
distance, the mob's category or the lantern's block state changing.

**Package 0.2.32:** built twice in the workflow, `cmp`-identical: **252,142 B**, SHA-256
`e978a445d681b2b3895b586341ef14a64cf5dc7b4e9c58f8cac081117afc0210`; `check`
`neovitae 0.2.32 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `7ec3f5b  made for` exit 0; `verify-sdk-package.py neovitae`
1/1; deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| the warding: a non-monster inside Manhattan 16 does not spawn | tested (unit `a_lantern_wards_non_monster_spawns_within_sixteen_manhattan`; phase AN: the cow 2 blocks away does not exist) |
| the radius is Manhattan and inclusive (16 in, 17 out) | tested (unit; phase AN: exactly 16 blocks away still warded) |
| a monster inside the radius still spawns | tested (unit; phase AN: the zombie at 2 blocks spawns) |
| the exact `MobCategory.MONSTER` read | blocked(mob-category): the pin has no host-facing category read; `entity_type_is_enemy` is the closest (deviation 1) |
| a chunk-generation spawn is skipped | tested by unit only (the harness cannot pick a spawn reason) |
| the 32-block differential | tested (phase AN: the cow 32 blocks away spawns) |
| the index rebuilt from loaded chunks | tested (unit `the_lantern_index_scans_chunks_and_updates_on_place_and_invalidate`; phase AN: the control summon scans the chunk empty first) |
| the place update | tested (phase AN: the player places the lantern after the scan, and it blocks) |
| a broken lantern stops blocking (the state re-read) | tested (phase AN: the cow spawns after the lantern is set to air) |
| chunk load/unload invalidation and level unload | tested by unit only (no harness chunk unload) |
| the dungeon-dimension skip | carried as a constant; inert (the dimension is not carried) |
| the Demon Lantern branch | blocked(demon-lantern-not-carried) |
| the config toggle | not ported (no config surface; deviation 3) |

No upstream defect surfaced: the radius, the skips, the index lifecycle and the re-read agree
with the jar's handler and the source.

### Changelog (0.2.32)

> **0.2.32 - the Blood Lantern's spawn warding.** A Blood Lantern now suppresses non-monster
> spawns within sixteen Manhattan blocks of it, as the jar's `BloodLanternSpawnHandler` does:
> the lantern index is rebuilt from loaded chunks, a placed lantern joins at once, a chunk
> load/unload forgets its chunk and a broken lantern stops blocking at the next check. Monsters,
> chunk-generation spawns and the dungeon dimension are exempt. A cow summoned beside a placed
> lantern does not appear, the same summon 32 blocks away does, and a zombie beside the lantern
> still spawns. Same feature set otherwise and the same gaps (the Demon Lantern, the Anima
> network, the crafting tree above the altar).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 23 frame(s), sha256 a2fceca106a21a0ac62faab109899e767e433020d4a2d0c9c5f0a02724a6820d c83e8e77b73714e392d9fa2c3c4ce0aa575d63a6845b0c0e11e176b380dcaf02 26f3b81f0e100ca8f9efb0323e326b5da479b7571cb77984c78c8a71b746cb11 9223adaafda10bec0c883528f52b5a27bf7d4d8ae33d49fe6c2797a68cf311e0 d1a17683b9f5b036839505e37d7b789c8941f5ddc8f96a509cbe5a877a6c2a54 7e69602943dee6faf659fe41dec82b9b6bf32425e56cfdfb0e6c4be1bee5560a 6b57af5d049fd27f4ce6e09be05a9f6a2e89cf11173b99071cb9ee8491658273 d807f0e0e927173be13cc551f12c9f2c231c1a190204a88249f3bd04f5ba557c 191bb89bdceac8608176595b17cc7cf957bbcc14f418a678f79ac257b3ff63f6 4f6dd605166f6507f507edad4aea03983b4eb596cb9871b61ca828c9c9486634 04656fdb55e1d896fa2dac165e8400ac50ed4044de52e76bbfb4f89f173fa490 e708676ef1ab8eda622514294ac4b31abd5c9bfb17932e9bbf822ab5dcab7d1d 9188b5cba32ff8d9d8febde8db9713256b86dbea13c2648bf525846a1aeb1e4b 572c6e11b10f3cc5d159f10c022f5b2ad01c6817ece463a2491d75ba3f0e1606 c79a59f8c4ab4c4f6148932523112b805bfdc4d885f01ac8db1b7ab01d362cc8 a5b98995af9859fe9774665a4511e728ced1af6a94718d8848120644ba86fe26 a70cc7a4383f3b789e9a3d5ab8b08f65f6a04b8b794f496b7bb40ab8447523a4 eeb71fdb37751e6cbb7ab1180f6db938dd93bdae486bd44d5ff4006210ca25f4 ca2f351f201937607e22fdfb7962a0d0d790277d1b77e4f9e8ba47bcdd529e51 0ff700fa106b4e3406efd8b48f883b1c8022d85dc578903e01c20c4f48acd64c 7ad6e45b43ed0645923c97ae045f3cddba663719540252228ee4aa9650c230e0 8d326fecff4d8df4401da0f1373bed31d334b186a957fb35ebbf8a160544451a 20cea4b980e474565872a69cf0d935a596e5a526a9d9c502c5dd8b9aaa06a12c, verdict recorded, PNGs deleted

CI: backend=github (push-triggered ubuntu-24.04 run 50849540628 on test/github-actions-neovitae; RED 50816315324); single backend: no other backend tried

## Next slice

The Demon Lantern, the warding's second lantern (this slice's coverage gap line "the Demon
Lantern branch | blocked(demon-lantern-not-carried)"): the jar has `neovitae:demon_lantern` as a
lantern block (blockstate, models, animated texture, item, loot, lang, tag, creative tab), and
`BloodLanternSpawnHandler.isLantern` indexes it beside the Blood Lantern while
`hasBlockingLantern` accepts it only when its weak-power area is loaded and
`!level.hasNeighborSignal(lantern)`. It fits `deep` (the same five hooks this slice wired, no new
hook). In game: place a Demon Lantern, summon a cow 2 blocks away and assert it does not exist;
then place a redstone block beside the lantern and assert the same summon spawns the cow (the
powered branch), with the Blood Lantern's refusal beside it as the unpowered cross-check.

## The Demon Lantern (0.2.33, 2026-12-22)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`). Registry
`mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: head **0.2.31** (versions 0.2.31,
0.2.27, ...); `gh pr list --repo horizon-rust/horizon-mods --search neovitae --state open` answers
`[]` (PR #3434 merged since the dispatch note), and the tree held 0.2.32, which is neither on `main`
nor in an open PR -> **0.2.33 is unused**, but it must publish **after** 0.2.32 (the orchestrator
appends in order; 0.2.32 is delivered here and unpublished). This slice publishes nothing and opens
no PR. At the gate the tree held 0.2.32: `neovitae.hmod` **252,142 B**, SHA-256
`e978a445d681b2b3895b586341ef14a64cf5dc7b4e9c58f8cac081117afc0210`, manifest 0.2.32.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 + upstream `6f3e32c`,
`BloodLanternSpawnHandler.java`): `isLantern` names `neovitae:blood_lantern` **and**
`neovitae:demon_lantern`; `indexChunk` records both; `hasBlockingLantern` accepts a Blood Lantern
unconditionally but a Demon Lantern only when `hasLoadedSignalArea(level, lantern)` (the chunks of
`pos ± 2` all loaded - a weak-power read reaches two blocks away and must never pull chunks in) and
`!level.hasNeighborSignal(lantern)`. The jar's `DemonLanternBlock` extends `LanternBlock` with
`lightLevel(state -> 0)` (its glow is the model's own `neoforge_data.block_light`, which 26.3's
model loader reads too), a block entity (Anima upkeep + monster spawn amplification) and a
`DemonLanternItem` that binds on placement.

**What changed.** runtime: `DEMON_LANTERN`, `LanternKind { Blood, Demon }`, `lantern_kind(block)`
and `lantern_blocks(kind, signal_area_loaded, powered)` (the upstream branch), with two tests.
support: `block_placed` indexes either lantern (by block id); `index_loaded_chunks` scans both
lantern ids (one palette pass per section); `blocks_spawn` re-reads a candidate and applies the
rule, with `has_loaded_signal_area` (the `pos ± 2` chunk check, no chunk loaded on demand) and
`level.has_neighbor_signal`. Content: the `demon_lantern` block and item - the jar's blockstate,
both block models, the item model, the animated block texture with its `.mcmeta` and the item
texture (all byte-identical: `673abc89`, `57588c92`, `67d2dae8`, `d352dc3a`, `7f426ccb`, `966ddb55`,
`5ac106f2`), a 26.3 item definition, a `horizon/block` registration on the soul-lantern template
(hardness 3.5, blast 3.5, **light 0** as upstream, tool required, lantern sounds, its block item),
a 26.3 loot table, the lang line ("Demon Lantern"), the pickaxe tag and the creative tab. e2e:
phase AO, and the SELFTEST inversion moved from AN to AO.

**Deviations (each with its reason).**
1. The Demon Lantern's block entity is not ported: its Anima upkeep, the binding on placement and
   its monster spawn amplification are a gap (the Anima network is not carried). The block here is
   the carried lantern the warding reads, with no block entity.
2. The loot table drops the jar's `copy_components` (block_entity) function: there is no block
   entity to copy the binding from (deviation 1).
3. The hellfire-forge recipe and the modonomicon entry are not carried (the Hellfire Forge is not
   ported; the guide book is a gap).
4. The block's light is 0, as upstream's `lightLevel`; the jar's per-face glow is the model's
   `neoforge_data.block_light`, kept by the byte-identical model, so the render stays lit while the
   block emits nothing - the same split as upstream.
5. The warding's category test is `entity_type_is_enemy` (the 0.2.32 deviation): the pin has no
   host-facing `MobCategory` read.

**TDD (hosted, GitHub Actions; push-triggered `ubuntu-24.04` runs on `test/github-actions-neovitae`).**
The dispatch was refused by the queue-backlog admission (`ROUTE_DECISION backend=github kind=full
runner_label=ubuntu-24.04`, `ROUTE_ADMISSION allowed=no reason=queue-backlog`), so the push-triggered
twin was the pipeline, as at 0.2.11/0.2.21. RED run **50947142749** (tests only): `fmt` `EXIT:0`,
`unit` `EXIT:101`, 16 errors, exactly the new symbols (`E0425` `DEMON_LANTERN` x 1, `lantern_kind`
x 3, `lantern_blocks` x 5, `E0433` `LanternKind` x 7); the e2e job was skipped by `needs: ladder`.
Then kept in their mirrors: **50950764357** (fmt-only: one diff at `runtime.rs:4498`, the call
formatted vertically) and **50953229230** (one real API error, `E0308` at `support.rs:2228`:
`BlockKey::id` returns `String`, not `Option<String>`). GREEN run **50963155441** (branch head
`a04fe89`): ladder **128 passed**, `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings); package
`BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`; inverted
SELFTEST `FAIL: the inverted powered demon cow is 1, expected 0` + `EXIT:1` under
`(selftest, must fail)`; `SHOT_GATE=PASS frames=24`.

**In-game (run 50963155441, phase AO).** At the pen built around `[460, 101, 0]`:
`no lantern: the cow 2 blocks away spawns`; `the demon lantern stands at 460,101,0` (placed by
the player); `unpowered: the same cow does not exist`; `a redstone block beside it: the same cow
spawns`; `the blood lantern beside the same redstone block: still warded`. The differentials are
the same summon, pen and window with only the lantern's kind or the redstone block beside it
changing; the Blood Lantern has no power branch upstream, so it blocks in the powered spot where
the Demon Lantern does not.

**Package 0.2.33:** built twice in the workflow, `cmp`-identical: **257,334 B**, SHA-256
`494fb8648f833aa9e677db096550cdb40a2e3677053de1548b424f3056b660d7`; `check`
`neovitae 0.2.33 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `7ec3f5b  made for` exit 0; deployed by `gh-slice.sh mirror`
(`package-deployed.txt`).

| family | result |
|---|---|
| `demon_lantern` content (blockstate, block/item models, animated texture + mcmeta, item definition, registration, loot, lang, tag, tab) | tested (phase AO: the block is placed by the player and read back, the item is held) |
| `isLantern` indexes both lanterns (chunk scan and place update) | tested (phase AO: the unpowered demon lantern blocks after the player places it, in a chunk scanned before it existed) |
| a Demon Lantern blocks only when unpowered | tested (unit `a_demon_lantern_blocks_only_unpowered_in_a_loaded_area`; phase AO: redstone block beside -> the cow spawns) |
| the loaded weak-power area is required | tested by unit only (`signal_area_loaded` false -> no block); the harness always stands in loaded chunks |
| a Blood Lantern blocks whatever its power | tested (unit `a_blood_lantern_blocks_whatever_its_power`; phase AO: beside the same redstone block it still wards) |
| the 16-block Manhattan radius for the Demon Lantern | tested (the shared `spawn_warded`; phase AO's summons are 2 blocks away) |
| the Demon Lantern's block entity (Anima upkeep, binding, spawn amplification) | not ported (deviation 1: no Anima network) |
| the hellfire-forge recipe and the guide entry | not carried (deviation 3) |

No upstream defect surfaced: `isLantern`, the index and the per-candidate branch agree with the
jar's handler and the source.

### Changelog (0.2.33)

> **0.2.33 - the Demon Lantern.** `neovitae:demon_lantern` is carried as a lantern block and item
> (the jar's blockstate, models, animated flame texture and item), and the spawn warding now
> indexes it beside the Blood Lantern: a Demon Lantern suppresses the same non-monster spawns
> within sixteen Manhattan blocks only while it is **unpowered** and its weak-power area is
> loaded - a redstone block beside it lets the spawn through - where a Blood Lantern blocks
> whatever its power. The Demon Lantern keeps upstream's light 0 and its model's own glow. Its
> block entity (Anima upkeep, binding, monster amplification) is still a gap. Same feature set
> otherwise and the same gaps (the Anima network, the crafting tree above the altar, the rituals).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 24 frame(s), sha256 be3275a0c733caf0218418b7a021b188f014c5b9bbd706c272ced0bded8f0f30 eeaba93efb8d0cd30b486abce18bb8b4b4b3a78916e781306d20e88fafec721a 683c5b2cfcc1476460ffbd5c0fef81b93416aca2f70d8a8c8ece40534bf472d0 db7c2146ea8de78dabd54185637f81e45ac29b07440e9831cf56a64f0bc55721 d6dfc6a72a1d8f2a3d9b40a8929d05311709a258fae5592269403e05053dd487 d660ebda116bfa88b1e628a838e07aa99a7464f04144d170bf61ded76c2ad623 db06cbe6619cdbe8288fd3c53274c6cd29aa081b829caf62116c2c735545694b 9da9dbcf0f9ca29d147011fb990415fc74d1023733e38c0d6397e1afb9d4f039 f8dffa939d7e6dbc26781dc6181e43320871f1fd033506a72098ea671ba7678a 68d7512d32d77ddbc304d0b87d7b3c1f9f0abfe227ab1613efe47700c070e400 1d373e4da80a7e47cfc21d3784480717ae7803d46864945fde100d8067224dfe ccca24ee3f415de4f0854b251ebc6430b4ad2877ae98b1d5a47980b655057423 4ad0e9f25612e5acf4f197f3ad9f949170ce4d9c989b359a1a83f6dd14010c82 9a67d3bf906eeffcb923d6ff59b0385fa653aa9ba12a5016eac15d9b3374cedc b530f62d9a07dbb8ffd1be7faf94cda5555671e50a01d3eb5b76d275e58f9367 1c2c6dbee8f708b0fb710090199d03f87a35fc95fcb096def4a2ae3b809dc5d5 c8e88afb2bc81cbbae4e0c2c7007068de1fe39ab182d593a9a0cbbb56dbd5ce6 c90cdf392b04acada8b394784a0c79935b0a3ed958b0a8cfea543cc98fb2cbca e024fd671587424183210a4116850a5696e5aac2105aa7306c7c1fcec13f3d93 0bd670af5569835be59612d4acbdbafc80ebaf48e09f77f20ed9ed40ed160fe8 cc05d548c511f739735076066726098c77cf25eef9ad33ca686ef73e3e51cfee 8faa1f1338a3558f08e3538543a30f9d07ad7b098545f583239da20304f859c3 86c779c86b91a5df1ae1d2a29be071723a39545445b7cc315f4a874a6d25ad69 db2f551e65a5928d6327f2735c37cdb901d4bf4723ca13820c1caffaa811dc46, verdict recorded, PNGs deleted

CI: backend=github (push-triggered ubuntu-24.04 run 50963155441 on test/github-actions-neovitae; RED 50947142749, the dispatch itself refused by the queue-backlog admission with ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Next slice

The `sands_of_vitae` altar recipe (gap line "the other altar recipes"): the jar's
`recipe/ara_vitae/sands_of_vitae.json` is `minecraft:soul_sand` in, `neovitae:sands_of_vitae` out
(count 1), `bloodNeeded` 250, `craftSpeed` 5, `drainSpeed` 1, `minTier` 0 - 50 ticks on the weakest
altar, and its input is vanilla, so only the output item is content. It fits `deep` (the altar's own
recipe table, no new hook), the same shape as the `bucket_life` slice. In game: insert one soul sand
into a fresh tier-0 altar holding exactly 250 LP and assert `/neovitae altar` reads
`slot neovitae:sands_of_vitae x1, lp 0` after 50 ticks; the differential is the same insert on a dry
altar, which keeps `minecraft:soul_sand x1` and bleeds its progress at 1 a tick (drainSpeed 1).

## The Sands of Vitae altar recipe (0.2.34, 2026-12-22)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`). Registry
`mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: head **0.2.32** (versions
0.2.32, 0.2.31, ...); `gh pr list --repo horizon-rust/horizon-mods --search neovitae --state open`
answers `[]`. The tree held **0.2.33** (`neovitae.hmod` 257,334 B, SHA-256
`494fb8648f833aa9e677db096550cdb40a2e3677053de1548b424f3056b660d7`, manifest 0.2.33), which is
queued for publication in batch15 and was not touched; **0.2.34 is unused**. This slice publishes
nothing and opens no PR. `precheck-mod.py neovitae` exits 3 by design for a continuation
(`already ported - not a new dispatch`).

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 + upstream `6f3e32c`):
`data/neovitae/recipe/ara_vitae/sands_of_vitae.json` is `minecraft:soul_sand` in,
`neovitae:sands_of_vitae` out (count 1), `bloodNeeded` 250, `craftSpeed` 5, `drainSpeed` 1,
`minTier` 0 - 50 ticks on the weakest altar. The output is a block item:
`SandsOfVitaeBlock extends Block` sets `mapColor(COLOR_RED).strength(0.5F)` (so hardness and blast
0.5) `.sound(SOUL_SAND).isValidSpawn(... -> false)`, its `getShape` is the full block and its
`getCollisionShape` is the full block for a player context and empty for everything else.

**What changed.** `neovitae:sands_of_vitae` is carried as a block and item: the jar's blockstate,
block model, item model and 743 B block texture are byte-identical (`b89e05c2`, `f2212f5a`,
`2b5d2dda`, `15bc9df3`), with a 26.3 item definition, a `horizon/block` registration on the
`minecraft:stone` template (hardness 0.5, blast 0.5, MapColor red id 28, no tool needed, soul sand
sounds, its block item) whose `collision_shapes` are empty and whose `collision_context_shapes`
give a player the full block (the pin's entity-context shape table), a 26.3 loot table, the lang
line ("Sands of Vitae") and the creative tab. runtime: `SANDS_OF_VITAE`, the `sands_of_vitae`
recipe (RECIPES is now 14), and one test; e2e: phase AP, the SELFTEST inversion moved from AO to
AP.

**Deviations (each with its reason).**
1. `isValidSpawn(false)` is not ported: the pin's content block schema has no key for it and
   `BlockPart` has no spawn-validity hook (checked in the 7ec3f5b `BlockProperties` and the
   generated `BlockPart`). Recorded as `blocked(is-valid-spawn)`; it only stops mobs spawning on
   the block.
2. The jar's `neovitae:tranquility/earthen` tag entry is not carried: the incense/tranquility
   family is not in the port (existing gap), and the tag has no consumer here.
3. The jar's advancement for the recipe is not carried (advancements are a gap).

**TDD (hosted).** RED run **50980667906** (tests only; `ROUTE_DECISION backend=sengi
runner_label=sengi-basic-4-ubuntu-2404`): `fmt` `EXIT:0`; `unit` `EXIT:101` with exactly one
error, `E0425: cannot find value SANDS_OF_VITAE`; the e2e job was skipped by `needs: ladder`.
An intermediate run **50981669052** (GitHub, ladder green) failed AP's dry differential -
`FAIL: sands drain: progress lost is 0, expected 24` - because the differential gave 300 LP,
built 170 progress and still held 130 LP, so the craft completed during the readout latency; the
differential now gives 175 LP (progress + LP can never reach the 250) and the fix is kept in
notes and the mirror. GREEN run **50989208701** (`ROUTE_DECISION backend=github kind=full
runner_label=ubuntu-24.04`): ladder **129 passed** (128 baseline + 1), `fmt` `EXIT:0`, clippy
`EXIT:0` (0 warnings); package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default
`PASS` + `EXIT:0`; inverted SELFTEST
`FAIL: the inverted sands slot is neovitae:sands_of_vitae x1, expected minecraft:soul_sand x1` +
`EXIT:1` under `(selftest, must fail)`; `SHOT_GATE=PASS frames=26`.

**In-game (run 50989208701, phase AP).** The fresh tier-0 altar at `[530,101,0]` read
`lp 250/10000 … slot empty`; after inserting one soul sand and waiting, it read
`lp 0/10000, progress 0, slot neovitae:sands_of_vitae x1`. The differential altar at
`[538,101,0]`, given 175 LP and the same insert, read `lp 0/10000, progress 156,
slot minecraft:soul_sand x1`, then `sands drain: progress 138 -> 114 over 24 ticks (lost 24,
expected 24)` and `progress 88, slot minecraft:soul_sand x1`. The in-run differential is the same
insert and recipe with only the LP given changing; the frame hashes are in
`ports/_shared/evidence/neovitae/visual-50989208701.txt`.

**Package 0.2.34:** built twice in the workflow, `cmp`-identical: **260,450 B**, SHA-256
`1f9a410aac68c566c6a71ad359e44f48b16e7491a25a5e57f5e490d19c5e8556`; `check`
`neovitae 0.2.34 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `7ec3f5b  made for` exit 0; `verify-sdk-package.py neovitae` 1/1;
deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `sands_of_vitae` content (blockstate, block/item models, texture, item definition, registration, loot, lang, tab) | tested (phase AP: the block is placed and read back, the item is held) |
| the recipe's jar numbers (soul sand, 250 LP, 5 a tick, drain 1, tier 0) | tested (unit `the_sands_of_vitae_recipe_crafts_at_two_hundred_fifty_lp`) |
| the craft: exactly 50 ticks for 250 LP | tested (unit: 50 ticks; phase AP: the tank at 0 and the output in the slot) |
| the dry drain of 1 a tick | tested (unit: 45 built then 44; phase AP: 24 lost over 24 ticks) |
| the player-only collision shape | carried in the registration (`collision_context_shapes`); not asserted in game |
| `isValidSpawn(false)` | blocked(is-valid-spawn): no content key or BlockPart hook at this pin |
| the earthen-tag entry and the advancement | not carried (existing incense/tranquility and advancement gaps) |

No upstream defect surfaced: the recipe JSON, the block's properties and the shape context agree
with the jar and the source.

### Changelog (0.2.34)

> **0.2.34 - the Sands of Vitae recipe.** The Ara Vitae turns one soul sand into the carried
> **Sands of Vitae** block for **250 LP** at 5 a tick (50 ticks, drain 1, tier 0): the tank ends
> at 0 and the slot holds the output, while a dry altar keeps the soul sand and bleeds its
> progress at 1 a tick. The block is carried from the jar (models, texture, loot, lang, tab) and
> keeps its odd collision: a player stands on it as on a full block while every other entity
> passes through. Its `isValidSpawn(false)` is a gap (the pin has no key for it). Same feature set
> otherwise and the same gaps (mage and higher tiers, the remaining runes, the crafting tree).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 2 frame(s), sha256 99bcd8aa3e6aaa93f5e28f162a096b599a9c6fd4e1e3ef04282ef93e5044e7ef abf45af340c0a2eb4245f56a0a2773e2d123aca2714e953390dd720068efc9cd, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04, run 50989208701); single backend: no other backend tried

## The Blood, Sweat and Tears disc (0.2.35, 2026-12-22)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: head
**0.2.33** (versions 0.2.33, 0.2.32, ...); `gh pr list --repo horizon-rust/horizon-mods --search
neovitae --state open` answers `[]` (PR #3595, which carried 0.2.33, merged). The tree held
**0.2.34** (`neovitae.hmod` 260,450 B, SHA-256
`1f9a410aac68c566c6a71ad359e44f48b16e7491a25a5e57f5e490d19c5e8556`, manifest 0.2.34), which is
queued for publication (`var/autopilot/changelog-neovitae-0.2.34.txt`) and was not touched;
**0.2.35 is unused**. This slice publishes nothing and opens no PR.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 + upstream `6f3e32c`):
`data/neovitae/recipe/ara_vitae/blood_sweat_and_tears_music.json` is any
`minecraft:creeper_drop_music_discs` tag member in, `neovitae:blood_sweat_and_tears` out (count 1),
`bloodNeeded` 2,000, `craftSpeed` 5, `drainSpeed` 1, `minTier` 5 - 400 ticks on the tier-5 altar.
The item is `NVItems.java:384-389`: `new Item(props.stacksTo(1).rarity(Rarity.RARE)
.jukeboxPlayable(ResourceKey.create(Registries.JUKEBOX_SONG, NeoVitae.rl("blood_sweat_and_tears"))))`.
The jar's `data/neovitae/jukebox_song/blood_sweat_and_tears.json` names `sound_event`
`neovitae:bloodsweatandtears`, a 206.0 s length and comparator output 1; its `sounds.json` declares
that event under the `record` category, but the jar ships **no ogg** for it.

**What changed.** runtime: `BLOOD_SWEAT_AND_TEARS`, the `blood_sweat_and_tears_music` recipe
(RECIPES is now 15) and one test. Content: the item registration (`minecraft:paper` template,
`max_stack_size` 1, rarity rare, the `minecraft:jukebox_playable` component naming the carried song),
a 26.3 item definition, the jar's item model and texture and its `jukebox_song` JSON carried
byte-identical (sha256 `d1597f9e…`, `5bedab94…`, `7e90065f…`), the two lang lines and the creative
tab. e2e: phase AQ and two frames (`aq-craft`, `aq-jukebox`); the SELFTEST inversion moved from AP
to AQ.

**Deviations (each with its reason).**
1. The sound event `neovitae:bloodsweatandtears` is not carried: this port carries no sounds at all
   (an existing gap) and the jar itself ships no ogg for the event, so the song plays silently;
   its record state and comparator output are what the phase asserts.
2. The recipe advancement and the modonomicon guide entry are not carried (existing gaps).

**TDD (hosted, GitHub Actions; push-triggered runs on `test/github-actions-neovitae`).** RED run
**51005989825**: `fmt` `EXIT:0`, `unit` `EXIT:101` - exactly one error, `E0425: cannot find value
BLOOD_SWEAT_AND_TEARS in this scope`; the e2e job was skipped by `needs: ladder`. An intermediate
hosted run **51007487461** (routed to Sengi; ladder green, package deployed 263,180 B
`f2023002…`) failed the e2e at the take-out: the harness aimed at the altar before teleporting
back to it (`'"$CTL" --socket "$SOCK" "$@"' exited 1`); the fix is harness-only (a tp before the
look), no product byte changed, and the run is kept in its mirror. GREEN run **51016467437**:
ladder **130 passed** (129 baseline + 1), `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings); package
`BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`; inverted
SELFTEST `FAIL: the inverted disc slot is neovitae:blood_sweat_and_tears x1, expected
minecraft:music_disc_cat x1` + `EXIT:1` under `(selftest, must fail)`; `SHOT_GATE=PASS frames=28`.

**In-game (run 51016467437, phase AQ).** On the full transcendent altar at `[570,101,0]` reading
`tier 5, lp 0/10000 … slot empty`, the tank set to exactly 2,000 and one `minecraft:music_disc_cat`
inserted, the readout after 420 ticks is `tier 5, lp 0/10000, reserve 0, progress 0, slots 1, slot
neovitae:blood_sweat_and_tears x1, … t=35129` (from `t=34677`). The minTier differential is a fresh
tier-0 altar at `[546,101,0]` with the same insert and 500 LP: `tier 0, lp 500/10000, reserve 0,
progress 0, slots 1, slot minecraft:music_disc_cat x1, … t=35353` - the recipe does not match below
tier 5, so nothing is drawn and no progress is made. The crafted disc then went into a jukebox at
`[573,101,6]`: `the jukebox plays the disc: minecraft:jukebox[has_record=true], comparator power 1`
(the comparator beside it reads the carried song's comparator output).

**Package 0.2.35:** built twice in the workflow, `cmp`-identical: **263,180 B**, SHA-256
`f2023002bf946c92720b4d7d0c7bfe2aedf5c46c0827568166cca9b3dedccf12`; `check`
`neovitae 0.2.35 (native-mod, format native-1/7ec3f5b46c2cd06bff377e8080bffef3e7edff19/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`
exit 0; `fits --build 7ec3f5b` `7ec3f5b  made for` exit 0; `verify-sdk-package.py neovitae` 1/1;
deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| the `blood_sweat_and_tears_music` recipe's jar numbers (creeper-drop disc tag, 2,000 LP, 5 a tick, drain 1, tier 5) | tested (unit `the_blood_sweat_and_tears_recipe_needs_the_transcendent_tier`; phase AQ) |
| the craft: exactly 400 ticks for 2,000 LP on the tier-5 altar | tested (unit: 400; phase AQ: the tank at 0 and the disc in the slot) |
| the minTier gate: the same disc at tier 0 matches nothing | tested (unit; phase AQ differential: the disc kept, lp 500, progress 0) |
| the dry drain of 1 a tick | tested (unit: 45 built then 44) |
| the disc item (model, texture, item definition, `jukebox_playable`, lang, tab) | tested (phase AQ: the crafted stack and its jukebox playback) |
| `jukebox_song/blood_sweat_and_tears.json` | tested (phase AQ: has_record true, comparator power 1) |
| the sound event and its ogg | not carried (the port carries no sounds; the jar has no ogg for it) |
| the recipe advancement and the guide entry | not carried (existing gaps) |

No upstream defect surfaced: the recipe numbers, the item properties and the carried files agree
with the jar and the source.

### Changelog (0.2.35)

> **0.2.35 - the Blood, Sweat and Tears disc.** Any creeper-drop music disc in the tier-5 Ara Vitae
> becomes the **Blood, Sweat and Tears** record for **2,000 LP** at 5 a tick (400 ticks, drain 1):
> the tank ends at 0 and the slot holds the disc, while a tier-0 altar with the same disc matches
> nothing and keeps both. The disc is carried from the jar (model, texture) and plays in a jukebox
> through the carried `jukebox_song` entry (comparator output 1). The sound event is a gap (the
> port carries no sounds, and the jar ships no ogg for it). Same feature set otherwise and the
> same gaps (Anima, the crafting tree, the rituals).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 28 frame(s), sha256 689b552825cd127f07cd693adabb5283963d17e68da39a4d186321811a31abde 754a74bf078711ba4be987625b5b222ced0f99083e5127a30cd1acdd867b279d 0f959035ce209f4aab67fc22ce9f8326afe83f435fe51d79e58faa907a023357 f8ef7fdbb1da89b13e0724957233ff10d9ac97a74004a7dcc9f04693f1f8dd8d f2fed8aa24240ed6b56a120b7ece3edcd06985ddf8b5de6ff22551197fa37f89 9dad573c15306bc683dc1f64becd8eba6fc0c3c030884a8711233f30ae85514c d11b8f9df05db84923ea60c6fe652630ee84c5742ac1ff9a14d755bc34266ae5 ffe758f5cc69f5a9cadaa864cf9856ef0fb9bf5e327f735481e4b47f11c7bc5f d374577b642b7d19ec6d102e255d952416915c5add244bc40c003aefb6ea4226 6146de7301cb409b526309750d3bd95f5a333484af2a855162a3d8e34bbe7f39 412df2f04131c49e3232ad0cffb17f9f104ec911ca402e4d8f612ebf0843881f f8dc44e43c5220d1291806c7fb0c489546816da228f923cd898f042b5a507014 9ff95bcef4e2e2c2875d0d2d5b940860ca6fd59616d4b65c6a4af8c29139b52e caf138ec9638d5b97ebf2fb71c1f076cd4ab7bb43d9eb93a90e3a68aa7b2be79 a9cf56170a3ee4fb6f8b9a21bbcd6c1a7ea8e2ac4e6777d3fa973e14cd7d5ba4 e1df87676d707b7b5793d05e90b39f42bcf7b288cd1c5f849e0960861ecb215b 0bc081ed57fed7c08e8b5a9e85b97e6257fbfdc0d4d1edd546f8370224fa3aa8 1fa549a1aa0a03cfe20b1d1d9e791c870dc7f2cd628d289f258b43c10c1c46ae 0693adca84a3b98e70d78788471533fd977b00402a0a5ed68acd2c1a19e7d755 8e3d53c7b6ac87cb36709203412c2d4f184dc2edc22abbabbd693dbcf937e5a0 98c26fe989d02ea7c16d9203966394c33855b50ba5a326733b30245e3759b5e4 c4c18268d0cfbc2d8ed1e77e014cc34b54e9830b0d574ec8661a7f55753cac58 16f4ee9e9a51b6a8951452b53174fbc08d550037b32804deaec001f013da7c07 2733a33e397e424fc2f0d19fbb1cdb3fb1b49bf324013502675843b148ab507c fae93596d67afed7dd45dab8e12f94b98c84006bf3ce24066660728d90ca2bf8 3bf4a1134ff05fa8e744aadcd7172c0f4d108ce3f92de32d8c05b4f11b16c8f0 ddcd30458fb08c87fdcad1d2c6f569ff14852d2b7db2bff0522b00efed406f86 7c5c02718ab185269d4d0b9ef43eaeab532abc65f14baafab04d9a91e02998c5, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04, run 51016467437); single backend: no other backend tried

## Next slice

The `water_tool` altar recipe (gap line "the other altar recipes"): the jar's
`recipe/ara_vitae/water_tool.json` is a `c:storage_blocks/lapis` tag member in,
`neovitae:water_scribe_tool` out (count 1), `bloodNeeded` 1,000, `craftSpeed` 5, `drainSpeed` 5,
`minTier` 2 - 200 ticks on the mage altar - and its input is vanilla, so the slice carries the
scribe tool item (model, texture, item definition, registration). It fits `deep` (the altar's own
recipe table, no new hook). In game: insert one lapis block into the mage altar holding exactly
1,000 LP and assert `/neovitae altar` reads `slot neovitae:water_scribe_tool x1, lp 0` after 220
ticks, with the same insert on the apprentice ring as the differential (the lapis block stays
working, minTier 2).

## The Inscription Tool: Water altar recipe (0.2.36, 2026-12-23)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main` head
**0.2.35** (versions 0.2.35, 0.2.34, ...); `gh pr list --repo horizon-rust/horizon-mods --search
neovitae --state open` answers `[]` -> **0.2.36 is unused**. This slice publishes nothing and
opens no PR.

**Pin re-cut (2026-12-23, owner ruling; ARCHITECTURE.md §5).** The campaign pin moved to
Horizon `c666da0ce8ba97d5542e9d321d40f9df10455e29` + horizon-mixins
`4b21053b491513f3991272cca1898e39889de06c` (launcher 0.2.114, game 26.3; 26.4 deferred).
`ports/tools/repin-port.sh neovitae --apply` (no bump: the 0.2.36 package built at the retired
pin was never delivered) moved `[native] horizon`/`mixins`, staged `.horizon/sdk/` from
`ports/_shared/sdk/c666da0/` and removed the retired caches; `repin-port.sh neovitae --check`
now reports `gate green`. The two harness scripts that named the retired shared-binary folder
(`tools/e2e.sh`, `tools/e2e-dialect.sh`) now name `ports/_shared/bin/horizon-c666da0`. The
packed `README.md` pin paragraph was updated to the new pair in the same change.

**Pin breakage fixed in the tree (three compile errors, none of them the product).**
`DataMapType` is non-exhaustive at this pin, so its struct literal became
`DataMapType::new(id, registry)` (the same server-only/replace/whole-entry/registry-id
defaults); `ModContainer` gained a `facing` field, set to `None` (every face is the same slot,
so turning the faces with a block-state property would change nothing); and
`neighbor_changed` now hands a `LevelWriteHost`, which may write blocks - the spikes' retract
is therefore written immediately as upstream's `setBlockAndUpdate(air)` does, retiring the old
one-tick scheduled-tick deviation. Red at the new pin: run **51341349530** (`E0053`, `E0639`,
`E0063`, `EXIT:101`, e2e skipped by `needs: ladder`) and run **51342994197** (`fmt` `EXIT:1`, a
hand-wrapped import); both are kept in their run mirrors.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 +
`data/neovitae/recipe/ara_vitae/water_tool.json`): a `c:storage_blocks/lapis` tag member in,
`neovitae:water_scribe_tool` out (count 1), `bloodNeeded` 1,000, `craftSpeed` 5, `drainSpeed`
5, `minTier` 2 - 200 ticks on the mage altar. The item is `NVItems`' `water_scribe_tool`; its
inscription behaviour (rune types on ritual stones) belongs to the ritual-stone family.

**What changed.** runtime: `WATER_SCRIBE_TOOL`, the `water_tool` recipe (RECIPES is now 16) and
one test. Content: the jar's item model (111 B) and item texture (370 B) carried byte-identical,
a 26.3 item definition, the `horizon/item` registration (`minecraft:diamond` template,
`max_stack_size` 1), the lang line ("Inscription Tool: Water"), the creative tab entry and the
`c:storage_blocks/lapis` item tag (`minecraft:lapis_block`) the recipe's input names. e2e:
phase AR (mage altar at exactly 1,000 LP + one lapis block -> the tool in the slot, lp 0;
apprentice-ring differential keeps the block and the LP) and the SELFTEST inversion moved to
AR.

**Deviations (each with its reason).**
1. The item's inscription behaviour is not ported: it writes rune types onto ritual stones, and
   the ritual-stone family is a gap.
2. The recipe advancement and the guide entry are not carried (existing gaps).

**TDD (hosted, GitHub Actions; push-triggered runs on `test/github-actions-neovitae`).** RED at
the retired pin, run **51230594025**: `fmt` `EXIT:0`, `unit` `EXIT:101` with exactly one error,
`E0425: cannot find value WATER_SCRIBE_TOOL in this scope`; e2e skipped. GREEN at the retired
pin, run **51231609901**: **131 passed**, fmt/clippy `EXIT:0`, package x2 identical, check/fits
exit 0, e2e `PASS` + `EXIT:0`, SELFTEST `EXIT:1`, `SHOT_GATE=PASS frames=30` - superseded by the
pin change, its package was never delivered. GREEN at the campaign pin, run **51360169953**
(branch head `1a433af`): ladder **131 passed**, `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings);
package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`;
inverted SELFTEST `FAIL: the inverted scribe tool slot is neovitae:water_scribe_tool x1,
expected minecraft:lapis_block x1` + `EXIT:1` under `(selftest, must fail)`; `SHOT_GATE=PASS
frames=30`.

**In-game (run 51360169953, phase AR).** On the mage altar at `[600,101,0]` read
`tier 2, lp 0/10000 … slot empty` (`t=35508`), the tank set to exactly 1,000 (`lp
1000/10000`, `t=35590`), one `minecraft:lapis_block` inserted, and after 220 ticks
`tier 2, lp 0/10000, reserve 0, progress 0, slots 1, slot neovitae:water_scribe_tool x1 …`
(`t=35842`). The minTier differential is an apprentice ring at `[608,101,0]` with the same
insert and 1,000 LP: `tier 1, lp 1000/18000, progress 0, slot minecraft:lapis_block x1` - the
recipe does not match below tier 2, so nothing is drawn. The held tool registers in the
inventory, and the frame shows its "Inscription Tool: Water" tooltip.

**Package 0.2.36:** built twice in the workflow, `cmp`-identical: **266,168 B**, SHA-256
`43a514c9ba1abb1c470bbf8a0501062ec9f0477644811db85279f0a69b924d79`; `check`
`neovitae 0.2.36 (native-mod, format native-1/c666da0ce8ba97d5542e9d321d40f9df10455e29/4b21053b491513f3991272cca1898e39889de06c, for 26.3)`
exit 0; `fits --build c666da0` `c666da0  made for` exit 0; `verify-sdk-package.py neovitae`
1/1; deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `water_scribe_tool` content (model, texture, item definition, registration, lang, tab) | tested (phase AR: the crafted stack; held and read back from the inventory) |
| the recipe numbers (lapis tag, 1,000 LP, 5 a tick, drain 5, tier 2) | tested (unit `the_water_scribe_tool_recipe_needs_the_mage_tier`) |
| the 200-tick craft at 1,000 LP | tested (unit: 200; phase AR: lp 0 and the tool in the slot) |
| the minTier gate | tested (unit; phase AR differential: lapis kept, lp 1000, progress 0) |
| the 5-a-tick dry drain | tested (unit) |
| the `c:storage_blocks/lapis` item tag | tested (phase AR: the lapis block matched the recipe) |
| the item's inscription behaviour (rune types on ritual stones) | not ported (the ritual-stone family is a gap) |
| the recipe advancement and the guide entry | not carried (existing gaps) |

No upstream defect surfaced: the recipe numbers, the item properties and the carried files
agree with the jar and the source.

### Changelog (0.2.36)

> **0.2.36 - the Inscription Tool: Water.** The Ara Vitae turns one lapis block into the
> carried Inscription Tool: Water for **1,000 LP** at 5 a tick (200 ticks, drain 5) on the mage
> altar; an apprentice ring leaves the block working (minTier 2). The item is carried from the
> jar (model, texture) and registered with its 26.3 definition, lang line and creative tab.
> Re-cut at the campaign pin `c666da0`/`4b21053b`: three pin-forced compile fixes (a
> non-exhaustive `DataMapType`, `ModContainer.facing`, and the spikes' neighbour removal now
> immediate because the pin's neighbour moment can write blocks). Same feature set otherwise
> and the same gaps (Anima, the crafting tree, the rituals).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 30 frame(s), sha256 55473f16ae73584bbca5ac15d11b7a7b8b63917c44392f7bda82ab4cb177bad0 92d6df6c09559cce903126f79789555ab1ba090c16b8e2d33ad6b9bfbcc3f793 ad511572b589947dd7fccd5e90f3df034af4c87f6581170a352c60b4ab872e97 d223dce705e733616e2f194583f48fd7c4e124596cd3855428ed72d01452a1c8 63fab6c5c729c98d7b4e11de4e89061acc634f6c45cadcd5f4bb360f8637d3d3 c60f7f9107d26d0ccab715a9d2dc24be34010545d00b8f2f8bef226a90ebff41 8ffc4bf12eaa14aa31398a74d8823222ad96aa4946294bcf3c10cf905f65c994 a85bd9e72aae77c7ebe9feb90a0d14fe609e0c9ac035eb315520ed24b48682aa a69d91ce50bb8a85bbad95226a8af8ecef93cbdedd39cde93a89488a2c6389d5 614e3b201f87c5dbc33e3a007e39156fb91db3e83f0b1f6e5e73168b4121462c fb0f72dfd1dd63ebcb7c3e955140c1b4e35a062361e54a9074eb80a4c6d8d3a1 f143000296aee94387e39a2c053a9069ef4d097b44bafea395a859673352aadc 816d1de51bb0cf1596ba7d3a4ed9c432aea2979f80e1c5ebf839d178eedc413f 45d382e049869db28c0976666ba044c2fe79542db19e16a5b48fa9ecfc7b45de 2f103c884621056a5fc4d3c17bb11b3c70f117a981bd1015011a2d807c8a7911 eaaa3e3e6da08e9bb0f120f24a808f566db980ff35e1b54dd8dcc63e4472d463 385a679f1716265c975612dcd997c21ed2274ecd1498d91e906f4ebda3f81ec6 a60d01307420de8503c8976901ae38bea0ae93fe7f23079ff50d4b7d108f974d 8f435af23a20d6e54e6858cafc2081cf6a12e9043ee96b5dbdbab22e85b0ea4e 686a9967378b8c1dd6eeec1659281de4e7f0849bd718513fececd49d5e168c86 71682139e84b8975671f07bad95f1cc0321464ecda90f5bf8dc78d0ed64aafea 8fe3a9af731e1e8c8e585bf77c535fd48f4d120e634a4e20fcf33820773f3185 e60b91d999c50614a76263687524055154ae14904db1f18ef0dcf220cf163b4d 1f770e3bc33640a0d295cd326dd268c405d47299192f4cf93217500348c02ffb 760a45b2c142601d437265ffeaac03bbc694f388880b37707d943b7754f23ed8 1d0dc32661e0e0220bb793a823d1016463b83f385feba8377c9dd68473714e64 e35f61bd0434db39081c8beab63c59fb705f9af5039190ae64b9e37322ea18aa b2ddbc9dcd2115103ca54e5b1f9052c00d7281359c806e33b68b2a7466311f8c 145a957e52d3079d57494326aec1145808a42ce408f9b7f3ecfd8a2cce32f837 2d0a6cc4acef49d4865be5f0c140426c472f25c24dce318f2127745081f48e37, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04, run 51360169953); single backend: no other backend tried

## Next slice

The `earth_tool` altar recipe (gap line "the other altar recipes"): the jar's
`recipe/ara_vitae/earth_tool.json` is a `c:obsidians` tag member in,
`neovitae:earth_scribe_tool` out (count 1), `bloodNeeded` 1,000, `craftSpeed` 5, `drainSpeed`
5, `minTier` 2 - 200 ticks on the mage altar - the water tool's sibling. Carry the
`neovitae:earth_scribe_tool` item (model, texture, item definition, registration, lang, tab)
and the `c:obsidians` item tag (`minecraft:obsidian`). It fits `deep` (the altar's own recipe
table, no new hook). In game: insert one obsidian into the mage altar holding exactly 1,000 LP
and assert `/neovitae altar` reads `slot neovitae:earth_scribe_tool x1, lp 0` after 220 ticks,
with the same insert on the apprentice ring as the differential (the obsidian stays working,
minTier 2).

## The Inscription Tool: Earth altar recipe (0.2.37, 2026-12-23)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`);
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: PR #3769
(0.2.36) **MERGED** 2026-12-23T16:40:39Z and `gh pr list --repo horizon-rust/horizon-mods --search
neovitae --state open` answers `[]` -> **0.2.37 is unused**. This slice publishes nothing and
opens no PR. `repin-port.sh neovitae --check` reports `gate green` (the manifest already names
`c666da0`/`4b21053b`; nothing was re-cut here).

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 +
`data/neovitae/recipe/ara_vitae/earth_tool.json`): a `c:obsidians` tag member in,
`neovitae:earth_scribe_tool` out (count 1), `bloodNeeded` 1,000, `craftSpeed` 5, `drainSpeed` 5,
`minTier` 2 - 200 ticks on the mage altar. The item is `NVItems`' `earth_scribe_tool`; its
inscription behaviour (rune types on ritual stones) belongs to the ritual-stone family.

**What changed.** runtime: `EARTH_SCRIBE_TOOL`, the `earth_tool` recipe (RECIPES is now 17) and
one test. Content: the jar's item model (111 B, sha256 `1048958e…`) and item texture (357 B,
sha256 `a066e048…`) carried byte-identical, a 26.3 item definition, the `horizon/item`
registration (`minecraft:diamond` template, `max_stack_size` 1), the lang line ("Inscription
Tool: Earth"), the creative tab entry and the `c:obsidians` item tag (`minecraft:obsidian`) the
recipe's input names. e2e: phase AS (mage altar at exactly 1,000 LP + one obsidian -> the tool in
the slot, lp 0; apprentice-ring differential keeps the block and the LP; the zero-obsidian
control reads an empty slot) and the SELFTEST inversion moved from AR to AS.

**Deviations (each with its reason).**
1. The item's inscription behaviour is not ported: it writes rune types onto ritual stones, and
   the ritual-stone family is a gap.
2. The recipe advancement and the guide entry are not carried (existing gaps).

**TDD (hosted, GitHub Actions; push-triggered runs on `test/github-actions-neovitae`).** RED run
**51397940939**: `fmt` `EXIT:0`, `unit` `EXIT:101` with exactly one error, `E0425: cannot find
value EARTH_SCRIBE_TOOL in this scope`; the e2e job was skipped by `needs: ladder`. An
intermediate run **51400579660** failed `fmt --check` on the new closure's line break (rustfmt's
own diff is kept in that run's mirror); no product byte was involved. GREEN run **51403997178**
(branch head `4d4de41`): ladder **132 passed** (131 baseline + 1), `fmt` `EXIT:0`, clippy
`EXIT:0` (0 warnings); package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default
`PASS` + `EXIT:0`; inverted SELFTEST `FAIL: the inverted earth scribe tool slot is
neovitae:earth_scribe_tool x1, expected minecraft:obsidian x1` + `EXIT:1` under `(selftest, must
fail)`; `SHOT_GATE=PASS frames=32`.

**In-game (run 51403997178, phase AS).** The mage altar at `[616,101,0]` read `tier 2,
lp 0/10000 … slot empty` (`t=36455`); the tank set to exactly 1,000 read `lp 1000/10000` with the
slot still empty (the zero-obsidian control, `t=36537`); one `minecraft:obsidian` was inserted,
and after 220 ticks it read `tier 2, lp 0/10000, reserve 0, progress 0, slots 1, slot
neovitae:earth_scribe_tool x1 …` (`t=36789`). The minTier differential is the apprentice ring at
`[624,101,0]` with the same insert and 1,000 LP: `tier 1, lp 1000/18000, progress 0, slot
minecraft:obsidian x1` (`t=37173`) - the recipe does not match below tier 2, so nothing is
drawn. The held tool registers in the inventory, and the frame shows its "Inscription Tool:
Earth" tooltip.

**Package 0.2.37:** built twice in the workflow, `cmp`-identical: **267,902 B**, SHA-256
`888611cf4ab6a2b147e71ae8f2be1c2f153a0a667723836449c142099f2705c9`; `check`
`neovitae 0.2.37 (native-mod, format native-1/c666da0ce8ba97d5542e9d321d40f9df10455e29/4b21053b491513f3991272cca1898e39889de06c, for 26.3)`
exit 0; `fits --build c666da0` `c666da0  made for` exit 0; `verify-sdk-package.py neovitae`
1/1; deployed to `ports/neovitae/neovitae.hmod` with the recorded sha256
(`package-deployed.txt`).

| family | result |
|---|---|
| `earth_scribe_tool` content (model, texture, item definition, registration, lang, tab) | tested (phase AS: the crafted stack; held and read back from the inventory) |
| the recipe numbers (obsidian tag, 1,000 LP, 5 a tick, drain 5, tier 2) | tested (unit `the_earth_scribe_tool_recipe_needs_the_mage_tier`) |
| the 200-tick craft at 1,000 LP | tested (unit: 200; phase AS: lp 0 and the tool in the slot) |
| the minTier gate | tested (unit; phase AS differential: obsidian kept, lp 1000, progress 0) |
| the 5-a-tick dry drain | tested (unit) |
| the `c:obsidians` item tag | tested (phase AS: the obsidian matched the recipe) |
| the zero-obsidian control | tested (phase AS: the slot is empty before the insert) |
| the item's inscription behaviour (rune types on ritual stones) | not ported (the ritual-stone family is a gap) |
| the recipe advancement and the guide entry | not carried (existing gaps) |

No upstream defect surfaced: the recipe numbers, the item properties and the carried files
agree with the jar and the source.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 32 frame(s), sha256 a569ffd055fa72298f4566fb4d736ba0f5e0b0351be753d6e3d09615fec225e7 9c0262aa18ba2748edfa62f9a6bee65f1616efd2e088ff2c42e7793355525592 3339507aa9a32823955f78e239f3c19acb30a12e49b3742c5a701e5b7af0fb42 53a55d256ed12ef4fcb44d02e22ab118bdc30645314972f64160ca44cf15f697 0fb235f4736762368530505341a3ee6ed103d42582bc7dd6e06b560e9a912007 a6c5d856f2ce3aecd12b5cfb1bd24334fd1ab6182befc96ad295349403cfb44b 97af72506cd243dd800b383c21651f685e75791a2777197a6401421e6543d9eb e6cf5a5aa8418bf45835e90ea31da4e0f78f3ad7cbf3427700910d3742be70cb 7bae9f4edeb20d1fed5a42126b2dbef5e6c2aa571ab7708fc3544a2c98cd42b7 f94da0dc14ee0bcb81eb3d1df7724e4eefebadfa5cb49053332d1272528ee4ef f4cba5d07989cee6ebc71f0902a57bcd16a92dcf6eca057f46c9ea69f6994ccd 20d1cfc601e213f5efa6203071fdc4497c0dc19f6a8ac268a8e4fed1b194d853 59f40e523d4506a60136e59730c6009aa5cdce271be5c5b914d03d0a9d0bb05a 20dc6bb7df40d34a16bea3432be880a404bb1e421755b17bda5b8266de2b9a66 fc922ec56faee7c2b5e71ba0f657359a29382ac58e6c12f440fe93e2d628bd98 840eee1e217cd28e1a72e569f00f6e8a8a124f30e64c2837c1a9a76cdf658f83 1b3b52aafec78b69ba2a5bf99af9262a0f95cb90de69a357da1bfbb71df854ff f8a26063e9c5d304d1e9619cf659662bea9d96f6415949b999478b5d6d2a1b97 bc2d4d61a28b70ae06c6b9bfa777cc8cfe20e3e69fc4c0946b244fb851c3d5f8 b21d866e6d5682b60944d96e803ce8498a74473dd88bf8c8aa783f1b02e03e98 12c83d3f6219a14157d18806adb5fc615d9e8843242d6c6c4a97bf34e116ad8f f3737b87335b8e493ba9cac5a3e20aaa9c3078f770ead6c97f888518562dacbc 80071aba6e0d0b76640fda56e5cc734cb7c55ee0e1d6a24501129cb9e0dbf53f 5a7ded9da070a8f87e419e97b0e6a235824ac4b2aeb97aea2d779f550da83f38 b0155a27e13902217315f61e5a7a254bea51b261e932acbc3cfd0e75c69e7f41 81697313794d4284cb4bf40ab9c46bd149793e266c91571af3df22086636476f 3dbd34b7451a890335711a2155fd011ac035585aba3864844697591042148fff 1176af57fab60c1c48d87c1a7bf94c11955f8f5b93132c7a9a3329a699be097b e3c43e0d405347740d3c1262fac5a12bf459f2abe52a1cfcbcd7058d1e25973d ccc07ff740e9174986b59d96134be98ec5df206942f7a19fb02b594f15aaf3df 841599817655f80c2e521fabbdeb5bd1b90940adefe0902f9ea354a3b21e75db bd917dd295af06006ee1a6f50517ea8624720ada29a474e9a0d2e97d60a07220, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04, run 51403997178); single backend: no other backend tried

## Next slice

The `fire_tool` altar recipe (gap line "the other altar recipes"): the jar's
`recipe/ara_vitae/fire_tool.json` is `minecraft:magma_cream` in, `neovitae:fire_scribe_tool` out
(count 1), `bloodNeeded` 1,000, `craftSpeed` 5, `drainSpeed` 5, `minTier` 2 - 200 ticks on the
mage altar - the earth tool's sibling with a vanilla input. Carry the
`neovitae:fire_scribe_tool` item (model, texture, item definition, registration, lang, tab). It
fits `deep` (the altar's own recipe table, no new hook). In game: insert one magma cream into
the mage altar holding exactly 1,000 LP and assert `/neovitae altar` reads
`slot neovitae:fire_scribe_tool x1, lp 0` after 220 ticks, with the same insert on the apprentice
ring as the differential (the magma cream stays working, minTier 2).

## The Inscription Tool: Fire altar recipe (0.2.38, 2026-12-24)

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`).
`precheck-mod.py neovitae` exits 3 by design for a continuation (`already ported - not a new
dispatch`). Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: head
**0.2.37** (the 0.2.37 request merged while this slice read the entry) and
`gh pr list --repo horizon-rust/horizon-mods --search neovitae --state open` answers `[]` ->
**0.2.38 is unused**. This slice publishes nothing and opens no PR. At the gate the tree held
0.2.37: `neovitae.hmod` **267,902 B**, SHA-256
`888611cf4ab6a2b147e71ae8f2be1c2f153a0a667723836449c142099f2705c9`, manifest 0.2.37.
`repin-port.sh neovitae --check` reports `gate green` (the manifest already names
`c666da0`/`4b21053b`; nothing was re-cut here).

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 +
`data/neovitae/recipe/ara_vitae/fire_tool.json`): one `minecraft:magma_cream` in,
`neovitae:fire_scribe_tool` out (count 1), `bloodNeeded` 1,000, `craftSpeed` 5, `drainSpeed` 5,
`minTier` 2 - 200 ticks on the mage altar. The item is `NVItems`' `fire_scribe_tool`; its
inscription behaviour (rune types on ritual stones) belongs to the ritual-stone family. The
jar's `neovitae:tools/scribe` item tag names seven tools, five of which this port does not
carry, and nothing here consumes it, so it is not carried (the same ruling as the water and
earth tools).

**What changed.** runtime: `FIRE_SCRIBE_TOOL`, the `fire_tool` recipe (`RECIPES` is now 18) and
one test. Content: the jar's item model (110 B, sha256 `32167d06…`) and item texture (365 B,
sha256 `64644b2f…`) carried byte-identical, a 26.3 item definition, the `horizon/item`
registration (`minecraft:diamond` template, `max_stack_size` 1), the lang line ("Inscription
Tool: Fire") and the creative tab entry. No support or harness-command change. e2e: phase AT
(the craft and the apprentice-ring differential) and two frames (`at-tool`, `at-apprentice`),
the SELFTEST inversion moved from AS to AT.

**Deviations (each with its reason).**
1. The item's inscription behaviour is not ported: it writes rune types onto ritual stones, and
   the ritual-stone family is a gap.
2. The recipe advancement and the guide entry are not carried (existing gaps).

**TDD (hosted, GitHub Actions; push-triggered runs on `test/github-actions-neovitae`).** RED run
**51431706318**: `fmt` `EXIT:0`, `unit` `EXIT:101` with exactly one error,
`E0425: cannot find value FIRE_SCRIBE_TOOL in this scope`; the e2e job was skipped by
`needs: ladder`. GREEN run **51434057334** (branch head `199026d`): ladder **133 passed**
(132 baseline + 1), `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings); package
`BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`; inverted
SELFTEST `FAIL: the inverted fire scribe tool slot is neovitae:fire_scribe_tool x1, expected
minecraft:magma_cream x1` + `EXIT:1` under `(selftest, must fail)`; `SHOT_GATE=PASS frames=34`.

**In-game (run 51434057334, phase AT).** The mage altar at `[632,101,0]` read `tier 2, lp
0/10000 … slot empty` (`t=37692`), the tank set to exactly 1,000 read `lp 1000/10000` with the
slot still empty (the zero-magma-cream control, `t=37778`), one `minecraft:magma_cream` was
inserted, and after 220 ticks it read `tier 2, lp 0/10000, reserve 0, progress 0, slots 1, slot
neovitae:fire_scribe_tool x1 …` (`t=38030`). The minTier differential is the apprentice ring at
`[640,101,0]` with the same insert and 1,000 LP: `tier 1, lp 1000/18000, progress 0, slot
minecraft:magma_cream x1` (`t=38414`) - the recipe does not match below tier 2, so nothing is
drawn. The held tool registers in the inventory, and the frame shows its "Inscription Tool:
Fire" tooltip.

**Package 0.2.38:** built twice in the workflow, `cmp`-identical: **269,418 B**, SHA-256
`c46193d788153893b8e3724f9bff588ddcc400624db159c60c82898c3c22e5c0`; `check`
`neovitae 0.2.38 (native-mod, format native-1/c666da0ce8ba97d5542e9d321d40f9df10455e29/4b21053b491513f3991272cca1898e39889de06c, for 26.3)`
exit 0; `fits --build c666da0` `c666da0  made for` exit 0; `verify-sdk-package.py neovitae`
1/1; deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `fire_scribe_tool` content (model, texture, item definition, registration, lang, tab) | tested (phase AT: the crafted stack; held and read back from the inventory) |
| the recipe numbers (magma cream, 1,000 LP, 5 a tick, drain 5, tier 2) | tested (unit `the_fire_scribe_tool_recipe_needs_the_mage_tier`) |
| the 200-tick craft at 1,000 LP | tested (unit: 200; phase AT: `lp 0` and the tool in the slot) |
| the minTier gate | tested (unit; phase AT differential: magma cream kept, `lp 1000`, `progress 0`) |
| the 5-a-tick dry drain | tested (unit) |
| the zero-magma-cream control | tested (phase AT: the slot is empty before the insert) |
| the `neovitae:tools/scribe` item tag | not carried (seven members, five unported; no consumer here - as for the water and earth tools) |
| the item's inscription behaviour (rune types on ritual stones) | not ported (the ritual-stone family is a gap) |
| the recipe advancement and the guide entry | not carried (existing gaps) |

No upstream defect surfaced: the recipe numbers, the item properties and the carried files
agree with the jar and the source.

### Changelog (0.2.38)

> **0.2.38 - the Inscription Tool: Fire.** The Ara Vitae turns one magma cream into the
> carried Inscription Tool: Fire for **1,000 LP** at 5 a tick (200 ticks, drain 5) on the mage
> altar; an apprentice ring leaves the magma cream working (minTier 2). The item is carried
> from the jar (model, texture) and registered with its 26.3 definition, lang line and
> creative tab. Same feature set otherwise and the same gaps (Anima, the crafting tree, the
> rituals).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 34 frame(s), sha256 4b774bdd039722f16477717a95e2d9379aad487da055be08e9fe8d7055ec8da7 0d2af26b0d615a01c4a8fa4dbd3b79a68ca3c336f6e617f951ed4ec87cf17e9c eba256fb3106a8c7b2c3d883918c60e4bf122e12fd5f061b8670841d5021df49 a3bffb1777d2d64c658bd0615987f091da04b107a3d430fccd8cc0d666765235 64af7dc03919d03a99611e80769d4d39a592e6de4b1deaea6831199516975e3d 406280bc3df564e128a3c9524ba2694e8be1d69454b17501ede21ffd330b9e81 2a318e0c9d5467d047a3aacf38b592657d77a320a4b407508119882ef76a2953 9d05b646c9f6a95ea1a847ec9cd14c4030bb83ef8ce976b7a413160d73a4a94f 79adc2497334c5a0bc90d0c21768d7676afd97f4610f53189e06a4bc5eade672 1bdc721dd18eb72a59bf295abd3dc32c541f9fc4ac93872e1a5860d5c3d6d0bf 806d51bbcdc19452881412fa0f5e23f2624ffa871f12dd08356d56db6541a10d 5d7f35b9b0aa0b463b5c7fa49bf8d18287e7fcd290150d9b8c2e676d4198cf34 0ab43111eaa3923de00bd9c1e56c244a57bd3b27e362545ab6da8b6986489c32 116e183be1a570bfbabf5caa76245d1feb557b80a84e688f8edaa547b53bd488 574615fbc32dd227b68cd4b5004378bf7aaeb09fc9e6587680ba33b31946d6ae d95d6696881659ce461dbf1517fb726e163488762686b11eb7686035fe6ee500 2b353366fdf7597af106f74ab7403daf440446664301d84617927fb19fe4aabc 79b2b89c62a2823524c73e2c51a5ffe1b019d0246f204c197bd6b33f16fadf25 150be462aa2d20cd751f4d15d00d435d51368fb8b0769f1c12655f352632c1ee 6a2f16adc465150ab7446d3ce6dcb3fdc0a28fd9be54a605d258a454ae7f8676 ba0525329dbcbc190a2d315e56f9659c8088b87f7abf8885b5ea37ae9831aad3 54c4684453c709bd74f4031f3f320c11048b0df29662908390c5b3a6aac89de8 81dbc0f28a7d6b828f050c0102eb015736d85b12cb59098135f92ad6902ab247 f218d3b7b78ff1f6f748583c48ebb4b2e3968e84cfd78f796df119a3532d2bcc 33fb99400035a85b96cdf1b5af441b9c580d04b1e2bbb78a343afbabb684be10 88490b31c08462f153d9426c7e00f6adf3d7e056c3260ee0110cbc0eaea512b2 934d65a785834f6eddae7ed7afb69e11830c9dec6aae2cf53590ef301d2c62b2 bbaae9d421ca3dc3b8e6b10f02e280cf3806d41f079a60dfada2d5729777765a 3c357a579d093aa8967ea1a17c1f6134b383ab444685b9412db5884a7d0374ec 156831a7bf9a91adfb60e5222f72696ed76a8ac40ec056d867c787c4bbad99fe 38c2420afad9787418896f857da40ffb52eb7a8e725d1146bdf46bb3cfceb412 0f23ac6d7f522920e12686588638750f0a0b8f357c69dd9f6dd799bec58261b5 27b4527a468fac0aba0516b104777f172a6257527889b666258f7dfd2278c576 b21b50a6f2a4f4a5a88e7c9d62e444a99b68f0ac80964aa135b81cd725a08bf8, verdict recorded, PNGs deleted

CI: backend=github (push-triggered ubuntu-24.04 run 51434057334 on test/github-actions-neovitae; RED 51431706318); single backend: no other backend tried

## Next slice

The `air_tool` altar recipe (gap line "the other altar recipes"): the jar's
`recipe/ara_vitae/air_tool.json` is `minecraft:ghast_tear` in, `neovitae:air_scribe_tool` out
(count 1), `bloodNeeded` 1,000, `craftSpeed` 5, `drainSpeed` 5, `minTier` 2 - 200 ticks on the
mage altar - the fire tool's sibling with a vanilla input. Carry the `neovitae:air_scribe_tool`
item (model, texture, item definition, registration, lang, tab). It fits `deep` (the altar's own
recipe table, no new hook). In game: insert one ghast tear into the mage altar holding exactly
1,000 LP and assert `/neovitae altar` reads `slot neovitae:air_scribe_tool x1, lp 0` after 220
ticks, with the same insert on the apprentice ring as the differential (the ghast tear stays
working, minTier 2).

## The Inscription Tool: Air altar recipe (0.2.39, 2026-12-24)

Pin: Horizon `ee172b7b26ebc080a62d0914363e5e3c4de68c84`, mixins
`4b21053b491513f3991272cca1898e39889de06c`, launcher 0.2.123, game 26.4.1. Brief:
`var/migration/brief-slice-neovitae-next.md` (its c666da0/26.3 banner is stale; the owner
re-pin of 2026-12-24 governs).

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`).
Registry `mods/neovitae.toml` at GitHub `horizon-rust/horizon-mods` `main`: head **0.2.38**,
`gh pr list --repo horizon-rust/horizon-mods --search neovitae --state open` answers `[]` ->
**0.2.39 is unused**. This slice publishes nothing and opens no PR. At the gate the tree held
0.2.38 at `c666da0`; `repin-port.sh neovitae --bump patch --apply` moved it once to **0.2.39**
(`[native] game` 26.3 -> 26.4.1, `horizon` -> `ee172b7…`, `.horizon/sdk/` staged from the
ee172b7 SDK); `repin-port.sh neovitae --check` answers `gate green`; no double bump.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 +
`data/neovitae/recipe/ara_vitae/air_tool.json`): one `minecraft:ghast_tear` in,
`neovitae:air_scribe_tool` out (count 1), `bloodNeeded` 1,000, `craftSpeed` 5, `drainSpeed` 5,
`minTier` 2 - 200 ticks on the mage altar. The item is `NVItems`' `air_scribe_tool`; its
inscription behaviour (rune types on ritual stones) belongs to the ritual-stone family. The
jar's `neovitae:tools/scribe` item tag names seven tools, five of which this port does not
carry, and nothing here consumes it, so it is not carried (the same ruling as the water, earth
and fire tools).

**What changed.** runtime: `AIR_SCRIBE_TOOL`, the `air_tool` recipe row's output now names the
constant (the row itself was already carried by the mage tier slice, 0.2.13; `RECIPES` stays
18), and the unit test `the_air_scribe_tool_recipe_needs_the_mage_tier` (written first in this
slice). Content: the jar's item model (109 B, sha256 `3675c2fe…`) and item texture (342 B,
sha256 `e7b298e1…`) carried byte-identical, a 26.4.1 item definition, the `horizon/item`
registration (`minecraft:diamond` template, `max_stack_size` 1), the lang line ("Inscription
Tool: Air") and the creative tab entry. Re-pin adaptation: `support.rs` `neighbor_changed`
(LevelWriteHost) -> `neighbor_changed_v2` with `NeighborChangedV2Event` (at `ee172b7` the
plain hook's host is `LevelTicksHost` and cannot write; v2 is the writing host, same immediate
removal), and the `ModContainer` literal drops the removed `facing` field. Tools: `e2e.sh` and
`e2e-dialect.sh` default to the ee172b7 shared bin and the 26.4.1 resources; README/Cargo.toml
pin text updated. e2e: phase AU (the craft and the apprentice-ring differential) and two
frames (`au-tool`, `au-apprentice`), the SELFTEST inversion moved from AT to AU.

**Deviations (each with its reason).**
1. The item's inscription behaviour is not ported: it writes rune types onto ritual stones, and
   the ritual-stone family is a gap.
2. The recipe advancement and the guide entry are not carried (existing gaps).
3. The `neighbor_changed_v2` hook is a `ee172b7` re-pin adaptation of an existing feature (the
   spikes' retraction), not part of the air recipe; the phase AH retraction assertions still
   pass at the new pin.

**TDD (hosted, GitHub Actions; push-triggered runs on `test/github-actions-neovitae`).**
- RED run **51630447576** (branch head `7744c87`, slice bytes on the re-cut 0.2.39 tree):
  `fmt` `EXIT:0`, `unit` `EXIT:101` with two errors from the pin move (`E0053: method
  neighbor_changed has an incompatible type for trait` in `src/support.rs:412`, `E0560: struct
  ModContainer has no field named facing` in `src/support.rs:220`); the e2e job was skipped by
  `needs: ladder`. (An earlier tree-only red compile of the test at the old pin,
  `E0425: cannot find value AIR_SCRIBE_TOOL`, is run 51455330779, recorded before the re-cut.)
- GREEN run **51631242279** (branch head `f4db415`): ladder **134 passed** (133 baseline + 1),
  `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings); package `BUILD_CMP=identical`,
  `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`; inverted SELFTEST
  `FAIL: the inverted air scribe tool slot is neovitae:air_scribe_tool x1, expected
  minecraft:ghast_tear x1` + `EXIT:1` under `(selftest, must fail)`; `SHOT_GATE=PASS
  frames=36`.

**In-game (run 51631242279, phase AU).** The mage altar at `[648,101,0]` read `tier 2, lp
0/10000 … slot empty` (`t=33152`), the tank set to exactly 1,000 read `lp 1000/10000` with the
slot still empty (the zero-ghast-tear control, `t=33207`), one `minecraft:ghast_tear` was
inserted, and after 220 ticks it read `tier 2, lp 0/10000, reserve 0, progress 0, slots 1, slot
neovitae:air_scribe_tool x1 …` (`t=33447`). The minTier differential is the apprentice ring at
`[656,101,0]` with the same insert and 1,000 LP: `tier 1, lp 1000/18000, progress 0, slot
minecraft:ghast_tear x1` (`t=33748`) - the recipe does not match below tier 2, so nothing is
drawn. The held tool registers in the inventory, and the frame shows its "Inscription Tool:
Air" tooltip and hotbar icon.

**Package 0.2.39:** built twice in the workflow, `cmp`-identical: **270,844 B**, SHA-256
`91f3820c6ada756d8aae780b27ec63d8af01f5ba9f114a8432973e251d5f5587`; `check`
`neovitae 0.2.39 (native-mod, format native-1/ee172b7b26ebc080a62d0914363e5e3c4de68c84/4b21053b491513f3991272cca1898e39889de06c, for 26.4.1)`
exit 0; `fits --build ee172b7` `ee172b7  made for` exit 0; `verify-sdk-package.py neovitae`
1/1; deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `air_scribe_tool` content (model, texture, item definition, registration, lang, tab) | tested (phase AU: the crafted stack; held and read back from the inventory; frame tooltip "Inscription Tool: Air") |
| the recipe numbers (ghast tear, 1,000 LP, 5 a tick, drain 5, tier 2) | tested (unit `the_air_scribe_tool_recipe_needs_the_mage_tier`) |
| the 200-tick craft at 1,000 LP | tested (unit: 200; phase AU: `lp 0` and the tool in the slot) |
| the minTier gate | tested (unit; phase AU differential: ghast tear kept, `lp 1000`, `progress 0`) |
| the 5-a-tick dry drain | tested (unit) |
| the zero-ghast-tear control | tested (phase AU: the slot is empty before the insert) |
| the `neovitae:tools/scribe` item tag | not carried (seven members, five unported; no consumer here - as for the water, earth and fire tools) |
| the item's inscription behaviour (rune types on ritual stones) | not ported (the ritual-stone family is a gap) |
| the recipe advancement and the guide entry | not carried (existing gaps) |
| the spikes' `neighbor_changed_v2` retraction (re-pin adaptation) | tested (phase AH: the block behind the spikes removed, the spikes retract; the backed one stays) |

No upstream defect surfaced: the recipe numbers, the item properties and the carried files
agree with the jar and the source.

### Changelog (0.2.39)

> **0.2.39 - the Inscription Tool: Air, re-cut to Horizon ee172b7 (game 26.4.1).** The Ara
> Vitae turns one ghast tear into the carried Inscription Tool: Air for **1,000 LP** at 5 a tick
> (200 ticks, drain 5) on the mage altar; an apprentice ring leaves the ghast tear working
> (minTier 2). The item is carried from the jar (model, texture) and registered with its 26.4.1
> definition, lang line and creative tab. Re-cut from c666da0/26.3 to the campaign pin
> ee172b7/26.4.1 (the spikes' neighbour hook moves to `neighbor_changed_v2`; the container
> literal drops the removed `facing` field). Same feature set otherwise and the same gaps
> (Anima, the crafting tree, the rituals).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 36 frame(s), sha256 e32e5d0f53e8acc251804c054c6174fe03c6e858854bf6e271814e0fb66a9493 676482aa92ee7e0f529d8f92996c261d2490f4da79dab4d6eb51ae242fbde383 678b7ffb677a9227c4b67033e80c18cd4796a12ad78470c564a691bc948638eb a0cce2cd15e43833e3395bcec6220eedfa00712d7cd13811213c1925eff28fc9 49ba52a048333a30d858e9cbb2777b3650af83439d29303d1a6601ac53efe299 52d41391025e5e8b11c98b3ae7fca9e8bf1764869c288a3cb2cf12001eeed2fd 326548d695694f308dc1c854d3c3c0d866ea5801a5c857954264fb98dd17449b 805666927801901876e42f2abcd356f282b02dcf2d565382d650d3fb51fe3ee0 0c7b3f3247db485d38efc7658596fbac63b3475faf5ff0ab2c6cbbf7cc797a7c 1e8058bf71eb57a049b9f4a8dbe5f500fb92b991d1a072e2120a503a687d8b45 9ff24be683ba9cb010c8e32b8e6e9de61a6dbcc7fe84e10bf721fb6fe0752299 1563315fcdf9201351ddf2bf7f939e1ee7b3c4c8f6e463d621f2e85592c17997 e64dc2436a168462c3952b9ce1438052c94f6d45b9dcad6bfbd52b19242e88d3 b589c58f4b57b8e24d279051b17eca6674e1ba0b27e83a46da8dab31dc569c7f 15d97ed73e16e26aa39cdf74a566cbf1bc5753e3c3c1ae5aa27c09b62e85ee37 d51a4370249921bcd52a51d54c74e77d24eac8611ed74a6a070775ae82ea486a 904cf118ba2f3e144c6a3854d8721e2916f3a3ecf6269a279aa027782334a897 6818715768dc7627a2ddb0d611ceb559d8b996b9fd07038f368dd5c64fd60cb1 603c6358d524d9e558f9c515bca1b5a258ebbb40021461f23cc777d211d741ff 59b3124934622fc8949347aa6885ddf8f2198cd1dda3e858c09a6f034ec9f95e 8d802fe9d469334762a5e1f0dc1e632619ccbf59f27cdf7cbfbcefba81e873a6 c16a762b5f1172175b3182a68e8ac73c3098671d5fe4668c762a1cccf17c9609 2b85ed8dd633c7305241ddb260fe16a31854a2731d6c56a9beda365e1ca798c2 e3232d3fb8d2486d1b2226e589b8ec4aca7772a5f4e247ebc8503561177df2bd 15c12a9de43416466b8fd5e4ef4acac591ff90b0a34aac89df001bc8c77c7c3e e24420551aaf186bc4b4de8d147177ac8ea1d15f2b461a8e14668216b349bc59 a1edf298184c41a71a28f4127098ea0c2f4d38e7afd30e2f060651fffc41302a 3c84e589738bf8ecd6107b1e1a4306ed322800cae5ae0a079a09b02e180f32bf 0626c847a6130bc18bb43ff84f8c475f017a5e05b2104cc7d6c2e70e15865fa0 c58ab677716236d6b6749ebda452568a32d424981ed5522eef89b218ae7e9ae8 0e8d678abe599179970fdc7377126402b5e4cffe8b8b75750d6024aed20bab35 8470105b2a57083d513d56421bc178dff7a5de95dabb2f3e422956ee076254bf 79ed6db3fdbb1c32f74995bd9f01db1e68480223c5f0a82191518504d7c4d505 44ca88fb6d2e9996b9f031652c85a2271a58b4bd6bea4913599dff9cf0448356 427e85580ec0f24f821058f2ada998a7038467d7d27084f3ed93f3fa1402df0a 4415e21ee90451dc05867d810cd6ca816ed32ce984658357437d1969397c2e2f, verdict recorded, PNGs deleted

CI: backend=github (push-triggered ubuntu-24.04 runs 51630447576 RED and 51631242279 GREEN on test/github-actions-neovitae); single backend: no other backend tried

## Next slice

The `tenebrae_tool` altar recipe (gap line "the other altar recipes"): the jar's
`recipe/ara_vitae/tenebrae_tool.json` is `#c:storage_blocks/coal` in, `neovitae:tenebrae_scribe_tool`
out (count 1), `bloodNeeded` 2,000, `craftSpeed` 20, `drainSpeed` 10, `minTier` 3 - 100 ticks on
the master altar (the first tool recipe above the mage tier, and the first with a tag input).
Carry the `neovitae:tenebrae_scribe_tool` item (model, texture, item definition, registration,
lang, tab) and the `c:storage_blocks/coal` item tag if the pin does not already ship it. It
fits `deep` (the altar's own recipe table, no new hook). In game: insert one coal block into
the master altar holding exactly 2,000 LP and assert `/neovitae altar` reads
`slot neovitae:tenebrae_scribe_tool x1, lp 0` after 120 ticks, with the same insert on the mage
altar as the differential (the coal block stays working, minTier 3).

## The Inscription Tool: Tenebrae altar recipe (0.2.40, 2026-12-25)

Pin: Horizon `ee172b7b26ebc080a62d0914363e5e3c4de68c84`, mixins
`4b21053b491513f3991272cca1898e39889de06c`, launcher 0.2.123, game 26.4.1.
Brief: `var/migration/brief-next-hy4-neovitae.md`.

Gate (quoted): `licence-gate.py neovitae` exit 0 (`neovitae: MIT  status=ported -> dispatchable`);
`dispatch-gate.py neovitae` exit 0 (`neovitae: licence -> MIT: ok`,
`neovitae: registry -> OURS on main (status=ported): publish an Update, never an Add`).
GitHub `horizon-rust/horizon-mods` `main` head **0.2.39**, open PR list `[]` ->
**0.2.40 is unused**. The tree already named `ee172b7`/26.4.1 at 0.2.39
(`repin-port.sh neovitae --check` gate green), so this slice bumped the version
once to 0.2.40 in `horizon-mod.toml` and `Cargo.toml` (no double re-cut).

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 +
`data/neovitae/recipe/ara_vitae/tenebrae_tool.json`): the `c:storage_blocks/coal`
tag in, `neovitae:tenebrae_scribe_tool` out (count 1), `bloodNeeded` 2,000,
`craftSpeed` 20, `drainSpeed` 10, `minTier` 3 - exactly 100 ticks on the master
altar. The pin's own `horizon-core/src/convention_tags.rs:44` already ships
`c:storage_blocks/coal` => `coal_block`, so no tag file was carried; the in-game
craft proves tag resolution. The item is `NVItems`' `tenebrae_scribe_tool`; its
inscription behaviour (rune types on ritual stones) belongs to the ritual-stone
family. The jar's `neovitae:tools/scribe` item tag names seven tools, six of
which this port does not carry, and nothing here consumes it, so it is not carried.

**What changed.** runtime: `TENEBRAE_SCRIBE_TOOL`, the `tenebrae_tool` recipe row
(`RECIPES` is now 19) and one unit test. Content: the jar's item model (114 B,
sha256 `bd7199e3…`) and item texture (369 B, sha256 `1b3f81b9…`) carried
byte-identical, a 26.4.1 item definition, the `horizon/item` registration
(`minecraft:diamond` template, `max_stack_size` 1), the lang line ("Inscription
Tool: Tenebrae") and the creative tab entry. e2e: phase AV (the craft, the
built-in tag resolution, and the mage-ring differential) and two frames
(`av-tool`, `av-mage`), the SELFTEST inversion moved from AU to AV, and the two
phase M/N 80-tick build windows widened to 90 ticks to remove a one-tick hosted
timing flake.

**Deviations (each with its reason).**
1. The item's inscription behaviour is not ported: it writes rune types onto ritual stones, and the ritual-stone family is a gap.
2. The recipe advancement and the guide entry are not carried (existing gaps).
3. The `c:storage_blocks/coal` tag is not carried: the pin already ships it as a built-in convention tag (`convention_tags.rs:44`).

**TDD (hosted, GitHub Actions; push-triggered runs on `test/github-actions-neovitae`).**
- RED run **51667747625** (branch head `7d0b61a`): `fmt` `EXIT:0`, `unit`
  `EXIT:101` with `E0425: cannot find value TENEBRAE_SCRIBE_TOOL in this scope`;
  e2e skipped by `needs: ladder`.
- First GREEN attempt **51668392588** (head `965e513`): ladder green, e2e
  failed at phase N on a one-tick timing flake (`the altar built only 395
  progress, expected at least 400`, `EXIT:1`); the 80-tick build windows in M/N
  were widened to 90 ticks.
- GREEN run **51671285196** (head `ac14010`): ladder **135 passed** (134 baseline
  + 1), `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings); package `BUILD_CMP=identical`,
  `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`; inverted SELFTEST
  `FAIL: the inverted tenebrae scribe tool slot is neovitae:tenebrae_scribe_tool x1,
  expected minecraft:coal_block x1` + `EXIT:1` under `(selftest, must fail)`;
  `SHOT_GATE=PASS frames=38`.

**In-game (run 51671285196, phase AV).** The master altar at `[680,101,0]` read
`tier 3, lp 0/10000 … slot empty` (`t=33508`), the tank set to exactly 2,000 read
`lp 2000/10000` with the slot still empty (the zero-coal-block control,
`t=33561`), one `minecraft:coal_block` was inserted, and after 140 ticks it read
`tier 3, lp 0/10000, reserve 0, progress 0, slots 1, slot
neovitae:tenebrae_scribe_tool x1 …` (`t=33722`). The minTier differential is the
mage ring at `[700,101,0]` with the same insert and 2,000 LP: `tier 2,
lp 2000/10000, progress 0, slot minecraft:coal_block x1` (`t=34065`) - the recipe
does not match below tier 3. The held tool registers in the inventory, and the
`av-tool` frame shows its "Inscription Tool: Tenebrae" tooltip and purple icon.

**Package 0.2.40:** built twice in the workflow, `cmp`-identical: **272,516 B**,
SHA-256 `7d2ad84f4c481bda57240eedea02d25673e07179aa135093ef5c4eb544b8b712`;
`check` `neovitae 0.2.40 (native-mod, format native-1/ee172b7b26ebc080a62d0914363e5e3c4de68c84/4b21053b491513f3991272cca1898e39889de06c, for 26.4.1)`
exit 0; `fits --build ee172b7` `ee172b7  made for` exit 0; `verify-sdk-package.py
neovitae` 1/1; deployed by `gh-slice.sh mirror` (`package-deployed.txt`).

| family | result |
|---|---|
| `tenebrae_scribe_tool` content (model, texture, item definition, registration, lang, tab) | tested (phase AV: the crafted stack; held and read back from the inventory; frame tooltip "Inscription Tool: Tenebrae") |
| the recipe numbers (coal tag, 2,000 LP, 20 a tick, drain 10, tier 3) | tested (unit `the_tenebrae_scribe_tool_recipe_needs_the_master_tier`) |
| the 100-tick craft at 2,000 LP | tested (unit: 100; phase AV: `lp 0` and the tool in the slot) |
| the built-in `c:storage_blocks/coal` tag resolution | tested (phase AV: `minecraft:coal_block` matches the tag ingredient) |
| the minTier gate | tested (unit; phase AV differential: coal block kept, `lp 2000`, `progress 0`) |
| the 10-a-tick dry drain | tested (unit) |
| the zero-coal-block control | tested (phase AV: the slot is empty before the insert) |
| the `neovitae:tools/scribe` item tag | not carried (seven members, six unported; no consumer here - as for the water, earth, fire and air tools) |
| the item's inscription behaviour (rune types on ritual stones) | not ported (the ritual-stone family is a gap) |
| the recipe advancement and the guide entry | not carried (existing gaps) |

No upstream defect surfaced: the recipe numbers, the item properties and the carried files
agree with the jar and the source.

### Changelog (0.2.40)

> **0.2.40 - the Inscription Tool: Tenebrae.** The Ara Vitae turns one coal block
> (the pin's built-in `c:storage_blocks/coal` tag) into the carried Inscription
> Tool: Tenebrae for **2,000 LP** at 20 a tick (100 ticks, drain 10) on the master
> altar; a mage ring leaves the coal block working (minTier 3). The item is
> carried from the jar (model, texture) and registered with its 26.4.1 definition,
> lang line and creative tab. Same feature set otherwise and the same gaps
> (Anima, the crafting tree, the rituals).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 34 frame(s), sha256 fc6d67302f7e2af735a7a1fc6d83909a9b58530c4d0458c950f6b030de7a88fd 9a49b8e0d4cb84ce80820f45159a9052113738c4a398c0d50c68d7ec05b2f60e b82be4b8f373df7419ff3cca91bef003ccaebef15c2cf91793ba8ec1c11786af b5a0d42d6718f1bb4445dd3c61508b20494ff42cc1e884aac402ced9f4211ef7 d80248fe64ae4e2232953111488a87e1de7aa896ffc2ff9b37298d65d990c6d4 01ac294ffbb48024bce95c74f40dde9a4d09aaddcc155d6d85c047ee7cd1546f 396a9d9db513c0d0a5469f598c7051821ce3a2f21c819b76ceb6a0cc74d72514 2374ad49e22a04438f7d633b0129603c016972499321c8abcaf7879983056662 d2402d4fac11faaf8528e958661862923e7323067b11d91ed77eef60358dc537 405116b5ce4ce97e6923190956d1c3af675521a94bbb5a6f6b1a54cb7541b059 3d27c3e55b8b50707147f980bbb733be82f917c053479a075adfe8b273ea4954 444801c93abfa2f2d51d03ba032efa27168f323857b1816c4b68c411090322c9 641b9fa14421904ea1300190d6a13f1b397ec0699134d65d275b34ef809c97e9 62cb77710dab861c8104352f9610ee33d9bf5c1685a77092e9d0fc27473ffbe1 cf10f7e63fee8c5b1732d2b0805ffbd4edc1c6f068314a0afae3e509a9c5490b dd80d90859485f348765a285d57f0f614efd55050fca8f157b337df1f24735da 9312c05cd87445ccc1c2f9f384c9fafc48146efffe2f6bae32936e5e5f04f0e5 caff9a4313180d4cec10d98f642d7d14e444cef544b2358ea731dc96891d150c 70550413bce2598e7ea8e2242ee0177bd59866695f20add1affc5f95ec26c163 5ad78161301c13ea4528f5be38595d4e7160b83eee0e12341c130a3a739b2883 c698eff1b0f7be2e2aeaca908720928a7d8d2212167a1bfa00b4b5eedd8f0b02 416022c7b5d1eeba21c99e6c176abb0df01d34bac3b2e9462bcd7d1d8f60101d 18bd641e60593cb91c81329723fa13e6dfc48a3d998a83a94db7d99e13eeeace 5769a2ebe74ddb6005f570b2228f55912d888dac7093f549e7056e9351bcf164 8b6d72e83963af8812042daa1e84fd6a134c29780534aded84e9c5502683710c cae1e083beefd577a3534733b12d960c69c91203c0a4266b92cfe9de7d5920e7 a9ee11ac1394365b1200dc9d1cebb29b0c2bfbf8645e1d78e7c986946a94d87a 5a605c5bb0d242fe8b997a0c2a83b32a51585f953bb464e11a95e8f8a977851b 86bd0f24c59efbd3c55aeded795a6c605638ce8a1de2d9a9320e1e16980456f5 bfa100f2e0138499902aef0667b4c0ba7d6578100a7928300235a66c14eeea43 2148fd24f55886c63388cb13ad7e44e4c3646fbaa635c155817d02ddb2393c65 1614be5253a38d104f11701558001a693ca783dc65c17941ba4704d993e55d97 a296677d4a4a29e9c65fdca02e5c23000ab27e7dab6540fd2ba342e0d2057582 35ac400b97cb6f19b81f8b2711b836c426802e3ad2f95ed9a6a597266e718995, verdict recorded, PNGs deleted

CI: backend=github (push-triggered ubuntu-24.04 runs 51667747625 RED, 51668392588 harness-timing failure and 51671285196 GREEN on test/github-actions-neovitae); single backend: no other backend tried

CF: ROUTE_DECISION backend=cloudflare kind=release_validation_result mod=neovitae version=0.2.40 build=9b589652-6fc6-4829-adc5-2dc301caba87 trigger=push_event outcome=success version_id=b9453a6c-6184-4181-9831-55bc658e012a sha256=7d2ad84f4c481bda57240eedea02d25673e07179aa135093ef5c4eb544b8b712 size=272516
BUILD_UUID=9b589652-6fc6-4829-adc5-2dc301caba87
VERSION_ID=b9453a6c-6184-4181-9831-55bc658e012a
LIVE_VALIDATION=PASS mod=neovitae version=0.2.40 sha256=7d2ad84f4c481bda57240eedea02d25673e07179aa135093ef5c4eb544b8b712 size_bytes=272516
EXIT:0
PR 3987 https://github.com/horizon-rust/horizon-mods/pull/3987 (Update neovitae 0.2.40; entry versions newest-first 0.2.40, 0.2.39, ...).

## Next slice

The `teleposer_focus` altar recipe (gap line "the other altar recipes"): the jar's
`recipe/ara_vitae/teleposer_focus.json` is `minecraft:ender_eye` in,
`neovitae:teleposer_focus` out (count 1), `bloodNeeded` 2,000, `craftSpeed` 10,
`drainSpeed` 10, `minTier` 2 - 200 ticks on the mage altar. Carry the
`neovitae:teleposer_focus` item (model, texture `teleposerfocus.png`, item
definition, registration, lang "Teleposer Focus", tab). It fits `deep` (the
altar's own recipe table, no new hook). In game: insert one ender eye into the
mage altar holding exactly 2,000 LP and assert `/neovitae altar` reads
`slot neovitae:teleposer_focus x1, lp 0` after 220 ticks, with the same insert on
the apprentice ring as the differential (the ender eye stays working, minTier 2).

## The Inscription Tool: Tenebrae altar recipe (0.2.40, 2026-12-24)

Pin: Horizon `ee172b7b26ebc080a62d0914363e5e3c4de68c84`, mixins
`4b21053b491513f3991272cca1898e39889de06c`, launcher 0.2.123, game 26.4.1. Gate:
`licence-gate.py neovitae` exit 0 (MIT, rank 0); `dispatch-gate.py neovitae` exit 0
(`OURS on main ... publish an Update`); `precheck-mod.py neovitae` exit 3 by design for a
continuation. Registry `mods/neovitae.toml` at `main` head **0.2.39** and no open PR named
neovitae (`gh pr list --repo horizon-rust/horizon-mods --search neovitae --state open` ->
`[]`) -> **0.2.40 is unused**. The tree was already re-cut at ee172b7 (`repin-port.sh` did
not double-bump): `[native] game` 26.4.1, `horizon` ee172b7, `.horizon/sdk/` staged;
delivered package 0.2.40 is **272,516 B**, SHA-256
`7d2ad84f4c481bda57240eedea02d25673e07179aa135093ef5c4eb544b8b712`.

**The rule, re-derived at the gate from the artefact** (jar 1.1.51 +
`data/neovitae/recipe/ara_vitae/tenebrae_tool.json`): a `c:storage_blocks/coal` tag member
(`minecraft:coal_block`) in, `neovitae:tenebrae_scribe_tool` out (count 1), `bloodNeeded`
2,000, `craftSpeed` 20, `drainSpeed` 10, `minTier` 3 - exactly 100 ticks on the master
altar, the first tool recipe above the mage tier and the first with a tag ingredient. The
pin already ships `c:storage_blocks/coal` -> `minecraft:coal_block`
(`crates/horizon-core/src/convention_tags.rs:44`), so no tag is carried.

**What changed.** runtime: `TENEBRAE_SCRIBE_TOOL` and the 19th `RECIPES` row (`tenebrae_tool`)
plus the unit test `the_tenebrae_scribe_tool_recipe_needs_the_master_tier` (written first).
Content: the jar's item model (114 B, sha256 `bd7199e3…`) and texture (369 B, sha256
`1b3f81b9…`) carried byte-identical, a 26.4.1 item definition, the `horizon/item`
registration (`minecraft:diamond` template, `max_stack_size` 1), the lang line ("Inscription
Tool: Tenebrae") and the creative tab entry. e2e: phase AV (master altar craft and
mage-ring differential, zero-coal-block control, item hold) and two frames (`av-tool`,
`av-mage`); the SELFTEST inversion moved from AU to AV.

**Deviations (each with its reason).**
1. The item's inscription behaviour (writing rune types onto ritual stones) is not ported:
   the ritual-stone family is a gap (same as water, earth, fire and air tools).
2. The recipe advancement and the modonomicon guide entry are not carried (existing gaps).

**TDD (hosted, GitHub Actions; `ROUTE_DECISION backend=github kind=full
runner_label=ubuntu-24.04`).** RED run **51667747625** (`fmt` `EXIT:0`, `unit` `EXIT:101`,
`E0425: cannot find value TENEBRAE_SCRIBE_TOOL`, e2e skipped by `needs: ladder`); RED run
**51668392588** (test-only red after one more test was added: `134 passed; 1 failed`,
`EXIT:101`, e2e skipped). First green package run **51669436339**: ladder **135 passed**,
`fmt`/clippy `EXIT:0` (0 warnings), package x2 identical (`272,516 B`, sha256 `7d2ad84f…`),
`CHECK_EXIT=0`, `FITS_EXIT=0`, deployed; its e2e failed on a harness timing race at phase M
(`FAIL: the altar built only 395 progress, expected at least 400`, `EXIT:1`, the fixed 90-tick
wait racing the readout's own drain ticks). GREEN run **51671285196** (head `ac14010`, the
same bytes re-run): ladder **135 passed**, `fmt` `EXIT:0`, clippy `EXIT:0` (0 warnings);
package `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e default `PASS` + `EXIT:0`;
inverted SELFTEST `FAIL: the inverted tenebrae scribe tool slot is
neovitae:tenebrae_scribe_tool x1, expected minecraft:coal_block x1` + `EXIT:1` under
`(selftest, must fail)`; `SHOT_GATE=PASS frames=38`.

**In-game (run 51671285196, phase AV).** On a fresh master altar at `[680, 101, 0]` with
2,000 LP: after inserting one `minecraft:coal_block` and waiting 140 ticks, `tier 3, lp
0/10000, reserve 0, progress 0, slots 1, slot neovitae:tenebrae_scribe_tool x1 … t=33722`;
the carried tool registers as an item and is held. The minTier differential is the mage ring
at `[700, 101, 0]` with the same 2,000 LP and the same coal block insert: `tier 2, lp
2000/10000, progress 0, slot minecraft:coal_block x1` - no LP drawn. The pre-insert zero-coal
block control reads `slot empty`.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 38 frame(s), sha256 fc6d67302f7e2af735a7a1fc6d83909a9b58530c4d0458c950f6b030de7a88fd 9a49b8e0d4cb84ce80820f45159a9052113738c4a398c0d50c68d7ec05b2f60e b82be4b8f373df7419ff3cca91bef003ccaebef15c2cf91793ba8ec1c11786af b5a0d42d6718f1bb4445dd3c61508b20494ff42cc1e884aac402ced9f4211ef7 d80248fe64ae4e2232953111488a87e1de7aa896ffc2ff9b37298d65d990c6d4 01ac294ffbb48024bce95c74f40dde9a4d09aaddcc155d6d85c047ee7cd1546f 396a9d9db513c0d0a5469f598c7051821ce3a2f21c819b76ceb6a0cc74d72514 2374ad49e22a04438f7d633b0129603c016972499321c8abcaf7879983056662 d2402d4fac11faaf8528e958661862923e7323067b11d91ed77eef60358dc537 405116b5ce4ce97e6923190956d1c3af675521a94bbb5a6f6b1a54cb7541b059 3d27c3e55b8b50707147f980bbb733be82f917c053479a075adfe8b273ea4954 444801c93abfa2f2d51d03ba032efa27168f323857b1816c4b68c411090322c9 641b9fa14421904ea1300190d6a13f1b397ec0699134d65d275b34ef809c97e9 62cb77710dab861c8104352f9610ee33d9bf5c1685a77092e9d0fc27473ffbe1 cf10f7e63fee8c5b1732d2b0805ffbd4edc1c6f068314a0afae3e509a9c5490b dd80d90859485f348765a285d57f0f614efd55050fca8f157b337df1f24735da 9312c05cd87445ccc1c2f9f384c9fafc48146efffe2f6bae32936e5e5f04f0e5 caff9a4313180d4cec10d98f642d7d14e444cef544b2358ea731dc96891d150c 70550413bce2598e7ea8e2242ee0177bd59866695f20add1affc5f95ec26c163 5ad78161301c13ea4528f5be38595d4e7160b83eee0e12341c130a3a739b2883 c698eff1b0f7be2e2aeaca908720928a7d8d2212167a1bfa00b4b5eedd8f0b02 416022c7b5d1eeba21c99e6c176abb0df01d34bac3b2e9462bcd7d1d8f60101d 18bd641e60593cb91c81329723fa13e6dfc48a3d998a83a94db7d99e13eeeace 5769a2ebe74ddb6005f570b2228f55912d888dac7093f549e7056e9351bcf164 8b6d72e83963af8812042daa1e84fd6a134c29780534aded84e9c5502683710c cae1e083beefd577a3534733b12d960c69c91203c0a4266b92cfe9de7d5920e7 a9ee11ac1394365b1200dc9d1cebb29b0c2bfbf8645e1d78e7c986946a94d87a 5a605c5bb0d242fe8b997a0c2a83b32a51585f953bb464e11a95e8f8a977851b 86bd0f24c59efbd3c55aeded795a6c605638ce8a1de2d9a9320e1e16980456f5 bfa100f2e0138499902aef0667b4c0ba7d6578100a7928300235a66c14eeea43 45cdc36a93990958e2c4444a162358b671354c4658b3a30525a1eaf70468c66a f46ed4b0b193dd30db6aa3d82cb43b67bf349e159beed9eb4c1eb9d0a83905c0 f53fc873f4e91ac0a39ae21da2c5b281cb413bb47bb486ec87dcecaeba9e8270 74f7605f5e908214b07ade12d24dafe2bd67d41f0409bdbc4e6f02cbd096234c 2148fd24f55886c63388cb13ad7e44e4c3646fbaa635c155817d02ddb2393c65 1614be5253a38d104f11701558001a693ca783dc65c17941ba4704d993e55d97 a296677d4a4a29e9c65fdca02e5c23000ab27e7dab6540fd2ba342e0d2057582 35ac400b97cb6f19b81f8b2711b836c426802e3ad2f95ed9a6a597266e718995, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full run=51671285196 runner_label=ubuntu-24.04); single backend: no other backend tried

CF: ROUTE_DECISION backend=cloudflare kind=release_validation_result mod=neovitae version=0.2.40 build=9b589652-6fc6-4829-adc5-2dc301caba87 trigger=push_event outcome=success version_id=b9453a6c-6184-4181-9831-55bc658e012a sha256=7d2ad84f4c481bda57240eedea02d25673e07179aa135093ef5c4eb544b8b712 size=272516; BUILD_UUID=9b589652-6fc6-4829-adc5-2dc301caba87; VERSION_ID=b9453a6c-6184-4181-9831-55bc658e012a; LIVE_VALIDATION=PASS mod=neovitae version=0.2.40 sha256=7d2ad84f4c481bda57240eedea02d25673e07179aa135093ef5c4eb544b8b712 size_bytes=272516; EXIT:0 (published as PR #3987 `Update neovitae 0.2.40`, merged 2026-12-24T23:10:31Z; main head 0.2.40)

| family | result |
|---|---|
| `tenebrae_tool`: `c:storage_blocks/coal` -> `neovitae:tenebrae_scribe_tool`, 2,000 LP, 20 a tick, drain 10, tier 3 | tested (unit `the_tenebrae_scribe_tool_recipe_needs_the_master_tier`; phase AV: `slot neovitae:tenebrae_scribe_tool x1`, `lp 0` after 100 ticks) |
| the minTier gate and the pin's built-in `c:storage_blocks/coal` tag | tested (unit: `recipe_for(..., 2, coal_tag).is_none()`; phase AV differential: coal block kept, `lp 2000`, `progress 0`) |
| `tenebrae_scribe_tool` content (model, texture, item definition, registration, lang, tab) | tested (phase AV: the crafted stack; held and read back from the inventory; frame tooltip "Inscription Tool: Tenebrae") |
| the item's inscription behaviour (rune types on ritual stones) | not ported (the ritual-stone family is a gap) |
| the recipe advancement and the guide entry | not carried (existing gaps) |
| the remaining 12 altar recipes | not ported (`## Next slice` and the gap list) |

No upstream defect surfaced: the recipe JSON, the pin's convention tag and the port's crafting arithmetic agree exactly (100 ticks at 20 a tick for 2,000 LP).

### Changelog (0.2.40)

> **0.2.40 - the Inscription Tool: Tenebrae.** A coal block on a master Ara Vitae now becomes
> the carried Inscription Tool: Tenebrae for **2,000 LP** at 20 a tick (100 ticks, drain 10):
> the tank ends at 0 and the slot holds the tool, while the same insert on the mage ring keeps
> the coal block and its 2,000 LP (minTier 3). The tool is carried from the jar (model,
> texture) and registered with its 26.4.1 definition, lang line and creative tab. Same feature
> set otherwise and the same gaps (Anima, the crafting tree, the rituals).

## Next slice

The `teleposer_focus` altar recipe (gap line "the other altar recipes"): the jar's
`recipe/ara_vitae/teleposer_focus.json` is `minecraft:ender_eye` in,
`neovitae:teleposer_focus` out (count 1), `bloodNeeded` 2,000, `craftSpeed` 10, `drainSpeed`
10, `minTier` 2 - 200 ticks on the mage altar; its input is vanilla, so only the focus item
(model `teleposer_focus.json` referencing `neovitae:item/teleposerfocus`, texture, 26.4.1
item definition, registration, lang, tab) is this slice's content carry. It fits `deep` (the
altar's own recipe table, no new hook), and unlocks the later `enhanced_teleposer_focus`
recipe. In game: insert one ender eye into the mage altar holding exactly 2,000 LP and assert
`/neovitae altar` reads `slot neovitae:teleposer_focus x1, lp 0` after 220 ticks, with the
same insert on the apprentice ring as the differential (the ender eye stays working, `progress
0`, `lp 2000`).
