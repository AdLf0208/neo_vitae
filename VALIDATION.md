# Neo Vitae slice 1 — verification evidence

> **2026-11-18 (0.2.0):** this file is the **0.1.0 `.hnmod` and 2026-11-11 repair record**, kept as
> history: those binaries no longer load on launcher ≥ 0.2.70. The 0.2.0 SDK ladder — the package,
> its tests, `check`/`fits`, the hash and the entries, and the gap that the in-game leg needs a
> launcher-built game — is in `notes.md` under `## Migration to the SDK format (0.2.0, 2026-11-18)`
> and in `ports/_shared/evidence/neovitae/sdk-*.log`. The in-game logs named below
> (`e2e-embedded.log`, `e2e-selftest.log`, `e2e-repair-2026-11-11.log`) are historical evidence for
> the behaviour, not a run of this package.

Every command below ran through the campaign's build-slot registry
(`ports/tools/build-slot.sh`), which forwards the compile steps to the second
machine. Logs are in `ports/_shared/evidence/neovitae/`.

## 1. Pure runtime (standalone crate)

```
cargo fmt --check
cargo clippy --all-targets --locked --offline -- -D warnings
cargo test --locked --offline
```

`final-runtime.log`: **18 passed; 0 failed** (plus 0 doc-tests); clippy and fmt
clean, exit 0. A red run before the implementation is `red-runtime-tests.log`
(14 failed, 3 passed), then green in `green-runtime-tests.log`.

## 2. Staged build ladder (pin `1d63e0a5`, mixins `5a64af93`)

| Step | Log | Result |
|---|---|---|
| `tools/horizon.py stage` | `ladder-stage.log` | staged, `1d63e0a5…` |
| `tools/horizon.py check` | `ladder-check.log` | `cargo_exit 0`, **0 warnings** |
| `tools/horizon.py test` (`game::neovitae::tests`) | `ladder-embedded-test.log` | **18 passed**, 1240 filtered, exit 0 |
| `tools/horizon.py build` (fast) | `ladder-build.log` | `cargo_exit 0`, `horizon-client` fast binary |
| `tools/package.sh` | `package.log` | `.hmod` + `.hnmod`, both `horizon-mod check` green |

## 3. Packages (delivered in the port, not `target/`)

| File | Size | SHA-256 | Entries |
|---|---:|---|---:|
| `content/neovitae.hmod` | 20,913 B | `9f241738fc48c6dcfb9cd3d0ce6552b7c02909ff29514ce9cfe55cdbbc32e78d` | 40 |
| `neovitae.hnmod` | 33,165 B | `e187287c1a1962fa2a69466814aa1e59775e2a6f1c2b1cf95b55f4d9c8a9bae8` | 15 |

`horizon-mod check neovitae.hnmod --kind native-mod`:
`format native-1/1d63e0a5a37a7a708eb0b32b49bf0dfeb28ed8a9/5a64af938ec86b00d53d16a408aabc0038fb3e57, for 26.3`.

**Reproducible:** packaged twice from the same sources; both runs printed these
exact sizes and SHA-256s (`sha256sum` of the two runs was identical).

The `.hnmod` embeds the built content mod at
`mixins/neovitae/data/neovitae-content.hmod` (bytes identical to
`content/neovitae.hmod`: `cmp` clean, and the game's own startup copy was
compared byte-for-byte by the e2e below).

## 4. In-game e2e (`tools/e2e.sh`)

`build-slot.sh e2e --job NV-E17-final --port ports/neovitae -- tools/e2e.sh`:
**PASS + EXIT:0** (`e2e-embedded.log`). The run is the **embedded** leg — the game
is launched with **no `--dev-mod`**, so the block, item and recipes come only from
the content mod inside the `.hnmod` — and it includes a control launch of the same
binary with `.horizon-cache` made unusable, where the ids must be unknown.

Transcript points (each an assertion on a parsed `ctl` reply, not on the absence
of an error):

| Leg | What was checked |
|---|---|
| control (no embedded content) | `neovitae:ara_vitae` is not an item and `setblock` leaves `minecraft:air`; `.horizon-cache` untouched |
| embedded content | the bundle wrote `neovitae-embedded-content.hmod`, byte-identical to `content/neovitae.hmod` (20,913 B) |
| A | altar placed from its item: `tier 0`, `lp 0/10000` |
| B | eight runes at `y-1`: `tier 1`, `lp 0/18000` (only the four `upgrade` positions count) |
| C | creative orb click: `lp 18000/18000` (instabuild fills the room) |
| D | survival orb click from 0: `lp 200/18000`, health fell (200 LP = 2 points × 100) |
| E | right click with a diamond: slot `minecraft:diamond x1`, hover counters `uses 1 / right 2`; 30 ticks later still there with `lp 0` (dry-altar control) |
| F | after 220 ticks at `lp 18000`: slot `neovitae:blood_orb_weak x1`, `lp 16000` (2,000 LP at 10 a tick = 200 ticks) |
| G | empty-hand right click: the orb is in the player's inventory, slot empty |
| H | orb click 28 blocks away: the altar still holds the 1,000 LP the harness set |

**Fail-capable:** `CONTROL=0 EMBEDDED=1 SELFTEST=1 tools/e2e.sh` flips D's
assertion to 201 LP and the run exits non-zero: `FAIL: the tank is 200, expected
201` + `EXIT:1` (`e2e-selftest.log`). `e2e-diagnose.log` is the run that found the
hook-write behaviour noted in `notes.md` (a FAIL + `EXIT:1` by design).

## 5. Gates

```
python3 ports/tools/check-e2e-logs.py neovitae --strict   # exit 0, logs=3 ok=3
python3 ports/tools/check-skills.py --notes ports/neovitae # SKILLS GATE: PASS
python3 ports/tools/upstream_ready.py neovitae             # blocked only on the ledger status
```

`upstream_ready.py` accepts the licence (MIT, rank 0), the delivered `.hnmod` in
the port root, the `Skills:` line, the PASS e2e and the pin; its only remaining
objection is `status is pending, not ported`, which is the orchestrator's ledger
row to change.

## 26.3 dialect sweep (2026-11-21) — 0.2.2

| Check | Command | Result |
|---|---|---|
| static dialect | `python3 ports/tools/check_261_dialect.py neovitae.hmod` | exit 0; pre-fix package exit 1 (`../_shared/evidence/neovitae/dialect-check-red.log`) |
| tests | `cargo test --offline` | exit 0 (`dialect-test.log`) |
| package | `cargo horizon-mod build` twice after `rm -f Cargo.lock` | `cmp`-identical, built against 0a875da |
| registry check | `cargo horizon-mod check neovitae.hmod` | **57,571 B**, SHA-256 `e0453f447ebc0db5e3111b7f237b03038ebfde43d26784875c01f1b042a26d57`, exit 0 |
| fits the pin | `cargo horizon-mod fits neovitae.hmod --build 0a875da` | `0a875da  made for`, exit 0 |
| the gate | `python3 ports/tools/verify-sdk-package.py neovitae` | 1/1 |
| in game | `tools/e2e-dialect.sh` | `PASS` + `EXIT:0`; `SELFTEST=1` `FAIL` + `EXIT:1`; `check-e2e-logs.py neovitae --strict` exit 0 |

Changed: 4 loot tables. Proof: rune_blank drops 1; no recipe carried (altar crafting is the port's own e2e); pre-fix red. Full record in [`notes.md`](notes.md) §"26.3 dialect sweep".

## 0.2.4 (2026-12-16) — the Speed Rune

The 0.2.4 record is in [`notes.md`](notes.md) §"The Speed Rune's `consumption_mod` (0.2.4,
2026-12-16)": hosted red run **49906435470** (ladder 32 passed / 1 failed, `EXIT:101`; e2e
`EXIT:1` at phase J) and hosted green run **49911581455** (ladder 33 passed; e2e `PASS` +
`EXIT:0`; inverted SELFTEST `FAIL` + `EXIT:1`), package **63,509 B** SHA-256
`f6cf03dd21fca1fad639650d50128472046953b99c02b40f8680773b0c5b5260`, `check`/`fits`/`verify-sdk-package`
green. Everything above is the 0.1.0/0.2.0–0.2.3 history.

## 0.2.5 (2026-12-17) — the Self-Sacrifice Rune

Superseded record: this section is the current state; everything above is the 0.1.0 `.hnmod`
history, the 0.2.2 dialect sweep and the 0.2.3 re-cut.

- Hosted (GitHub Actions, `test/github-actions-neovitae`, `ROUTE_DECISION backend=github kind=full`):
  red run **49933655218** (ladder `EXIT:101`, the new tests missing their API; e2e `EXIT:1` at the
  new phase L), green run **49944599531** (ladder **35 passed**, fmt `EXIT:0`, clippy 0 warnings;
  e2e `PASS` + `EXIT:0`; inverted SELFTEST `FAIL: the tank is 200, expected 201` + `EXIT:1`).
- Phase L, the 0..4 rune sweep on the same 2-health orb click: `lp 200/10000`, `lp 220/10000`,
  `lp 240/10000`, `lp 260/10000`, `lp 280/10000` (upstream credits
  `(int)((1 + selfSacrificeMod) * evAdded)`).
- Package 0.2.5 built twice, `cmp`-identical: **68,684 B**, SHA-256
  `31f58e8d36921b8cdb85cb25a44e5253e89c5806ae812979724a97e882781d73`; `check` exit 0,
  `fits --build 7ec3f5b` exit 0, `verify-sdk-package.py neovitae` 1/1.
- The full record, the coverage table and the next slice are in `notes.md`.

## 0.2.6 (2026-12-17) — the Efficiency Rune

Superseded record: this section is the current state; everything above is the 0.1.0 `.hnmod`
history, the 0.2.2 dialect sweep, the 0.2.3 re-cut and the 0.2.4/0.2.5 rune records.

- Hosted (GitHub Actions, `test/github-actions-neovitae`, `ROUTE_DECISION backend=github kind=full`;
  single backend, no other tried): red run **49955355652** (ladder `EXIT:101` with `E0425`
  `RUNE_EFFICIENCY`/`EFFICIENCY_POWER`/`efficiency_mod`, `E0599` `drain_rate`, `E0560` `RuneStats`
  has no field `efficiency`; e2e `EXIT:1` at phase L from an arena hazard before the new phases),
  green run **49985921755** (ladder **37 passed**, fmt `EXIT:0`, clippy 0 warnings; e2e `PASS` +
  `EXIT:0`; inverted SELFTEST `FAIL: efficiency drain (inverted): progress lost is 22, expected 44` +
  `EXIT:1`).
- Phases M/N, the drain-back between two readouts whose own `t=` stamps give the span: bare
  `progress 533 -> 489 over 22 ticks (lost 44, expected 44)`, one efficiency rune
  `progress 484 -> 462 over 22 ticks (lost 22, expected 22)` — `(int)(2 × 0.85) = 1` a tick where
  the bare altar bleeds 2 (upstream `AraVitaeTile.tickRecipeCrafting`).
- Package 0.2.6 built twice, `cmp`-identical: **73,637 B**, SHA-256
  `3712ab1066a1d634af5e39a9129dcb03f58ed73b89394e8d236a9cbb4d81d15b`; `check` exit 0,
  `fits --build 7ec3f5b` exit 0, `verify-sdk-package.py neovitae` 1/1.
- The full record, the coverage table and the next slice are in `notes.md`.

## 0.2.7 (2026-12-17) — the tier-0 bootstrap leech

Superseded record: this section is the current state; everything above is the history (the
0.1.0 `.hnmod` ladder, the 0.2.2 dialect sweep, the 0.2.3 re-cut and the rune slices 0.2.4–0.2.6).

- Hosted (GitHub Actions, `test/github-actions-neovitae`, `ROUTE_DECISION backend=github kind=full`
  from the green run; single backend, no other tried): red run **50016804800** (ladder `EXIT:101`
  with the new tests' `E0425`/`E0599`; e2e `EXIT:1` at the new phase O:
  `orb holder ... gained 0`, `out of range ... gained 0`, `orbless nearby ... gained 0`,
  `FAIL: no leech: the altar gained no LP`), green run **50034339543** (ladder **42 passed**, fmt
  `EXIT:0`, clippy 0 warnings; e2e `PASS` + `EXIT:0`; inverted SELFTEST
  `FAIL: the leech gain (inverted) is 1000, expected 0` + `EXIT:1` under the
  `(selftest, must fail)` marker).
- Phase O, three windows on one fresh tier-0 altar at `[212, 101, 6]` with a diamond in the slot,
  the player in survival: `orb holder: lp+progress 370+430 -> 0+800 (gained 0), health 20.0,
  lowest 20.0`; `out of range: 30+970 -> 0+1000 (gained 0), health 20.0, lowest 20.0`;
  `orbless nearby: 130+1070 -> 10+1990 (gained 800), health 20.0, lowest 19.0` — four leeches of
  1 health each, 200 LP apiece (`AraVitaeTile.leechNearbyPlayers`).
- Package 0.2.7 built twice, `cmp`-identical: **76,087 B**, SHA-256
  `e91ee11d4e064a80dc2d86c493671565a742410c97658c2385a0633d8e4b61d0`; `check` exit 0,
  `fits --build 7ec3f5b` exit 0, `verify-sdk-package.py neovitae` 1/1.
- The full record, the coverage table and the next slice are in `notes.md`.

## 0.2.8 (2026-12-17) — the altar's fluid I/O, acceleration and dislocation

Superseded record: this section is the current state; everything above is the history.

- Hosted (`test/github-actions-neovitae`, the queue's concurrency routing; the delivered
  package is run **50092128501**, `ROUTE_DECISION backend=sengi runner_label=sengi-basic-4-ubuntu-2404
  kind=full`, the earlier green runs 50080913832/50086122342 ran GitHub-hosted): red run
  **50055714426** (ladder `EXIT:101` with the new tests' `E0425`/`E0599`/`E0560`/`E0609`;
  e2e `EXIT:1`), green runs **50080913832** and **50086122342** (the latter after a README-only
  doc change; both `PASS` + `EXIT:0`, inverted SELFTEST `FAIL` + `EXIT:1`).
- Ladder (green run): **47 passed**; `fmt` `EXIT:0`; clippy 0 warnings; package built twice,
  `cmp`-identical.
- Phase P: the bucket fills the input tank (`in 1000/1000, out 0, lp 0`, the hand exchanged for
  an empty bucket); the base transfer moved 420 mB in 21 steps of 20 over 416 ticks, with the
  output tank gaining exactly that and the main tank unchanged; four acceleration runes ran
  **26 steps** in the same span (the 16-tick period); four dislocation runes moved **21 steps of
  41 mB**; with the output tank full, the input raised the main tank by 861 mB. Phase Q: a
  bucket used on a bare stone block stayed in the hand.
- Package 0.2.8 built twice, `cmp`-identical: **92,684 B**, SHA-256
  `76250560c2ea12c9643263b579280397d4c41e48692cace3dc44cf102f913d7a`; `check` exit 0,
  `fits --build 7ec3f5b` exit 0, `verify-sdk-package.py neovitae` 1/1.
- The full record, the coverage table and the next slice are in `notes.md`.

## 0.2.9 (2026-12-17) - the Charging Rune and the charging tank

Superseded record: this section is the current state; everything above is the history.

- Hosted (GitHub Actions, `test/github-actions-neovitae`, `ROUTE_DECISION backend=github kind=full
  runner_label=ubuntu-24.04`, the GH queued fallback from the concurrency queue; single backend, no
  other ran): red run **50107415940** (ladder `EXIT:101`, 60 errors, `E0425`/`E0560`/`E0061`/`E0609`;
  the e2e leg ran the previous package unchanged: `PASS` + `EXIT:0`), green run **50137935783**
  (ladder **54 passed**, `fmt` `EXIT:0`, clippy 0 warnings; e2e `PASS` + `EXIT:0`; inverted SELFTEST
  `FAIL: the inverted charge is 840, expected 0` + `EXIT:1`).
- Phase R (run 50137935783): `charge: 40 -> 880 over 416 ticks (21 steps of 40; expected 20 or 21),
  main 3960 -> 3120`; `cap: charge 3900 -> 4000 (capacity 4000), main 4000 -> 3900`, then unchanged;
  `the 2,000 charge paid the orb; 80 charge + 920 main left` (`neovitae:blood_orb_weak x1` in the
  slot); the control with the same 1,000 LP and no charge kept `minecraft:diamond x1` at
  `progress 420`, `lp 580`, `charge 0`.
- The delivered package is run **50143974660** (the same green scenario): the first green package
  packed the author-main README and `verify-sdk-package` refused it (`differs: README.md`), so the
  port's README was committed to the test branch and the re-run delivered **98,841 B**, SHA-256
  `69211f925d8f0cf06367f2839465d997290263a29f5e5e423389ef080aa13fd8`; `check` exit 0,
  `fits --build 7ec3f5b` exit 0, `verify-sdk-package.py neovitae` 1/1.
- The full record, the harness attempts and the coverage table are in `notes.md`.

## 0.2.10 (2026-12-18) — the altar's analog (comparator) output

Superseded record: this section is the current state; everything above is the history.

- Hosted (GitHub Actions, `test/github-actions-neovitae`,
  `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`, the GH queued fallback from
  the concurrency queue; single backend, no other ran): red run **50154969922** (ladder
  `EXIT:101`, `E0425: cannot find function analog_signal` × 10; e2e skipped by `needs: ladder`),
  green run **50164098912** (ladder **62 passed**, `fmt` `EXIT:0`, clippy 0 warnings; e2e `PASS` +
  `EXIT:0`; inverted SELFTEST `FAIL: the inverted half-tank signal is 8, expected 0` + `EXIT:1`).
- Phase S (run 50164098912), a fresh bare altar at `[236, 101, 0]`, comparator `facing=west`,
  one dust, one lamp: `lp 0: dust ...power=0..., lamp ...lit=false`;
  `lp 5000: dust ...power=8..., lamp ...lit=true`; `lp 10000: dust ...power=15..., lamp
  ...lit=true`. The readouts before each read are `lp 0/10000`, `lp 5000/10000` and the
  10,000 one (`Mth.lerpDiscrete(fill, 0, 15)` = `floor(fill × 14) + (fill > 0)`).
- Package 0.2.10 built twice, `cmp`-identical: **101,626 B**, SHA-256
  `8198ee6f6b74ba7f8ce2ffc9086d188f66019b2fa0966d621437aa4da0d58ff7`; `check` exit 0,
  `fits --build 7ec3f5b` exit 0, `verify-sdk-package.py neovitae` 1/1, deployed by
  `gh-slice.sh mirror` (`package-deployed.txt`).
- The full record, the coverage table and the next slice are in `notes.md`.

## 0.2.12 (2026-12-18) — the reinforced twin rune family

Superseded record: this section is the current state; everything above is the history.

- Hosted (GitHub Actions, `test/github-actions-neovitae`,
  `ROUTE_DECISION backend=github kind=full override=--backend (route said sengi)`; single backend,
  no other ran): RED run **50265012458** (`fmt` `EXIT:0`; `unit` `EXIT:101` with exactly three
  `E0425`s for the new reinforced-capacity constants; e2e skipped by `needs: ladder`; an earlier
  fmt-red 50264236131 is kept in its mirror), green run **50279715731** (ladder **66 passed**,
  `fmt` `EXIT:0`, clippy `EXIT:0` 0 warnings, `BUILD_CMP=identical`, `CHECK_EXIT=0`,
  `FITS_EXIT=0`; e2e `PASS` + `EXIT:0`; inverted SELFTEST
  `FAIL: the inverted reinforced capacity tank is 26000, expected 10000` + `EXIT:1`).
- Phase U (run 50279715731): four reinforced capacity runes `0/26000 LP`; four reinforced
  augmented ones `0/17834`; four reinforced speed runes finish the 2,000 LP orb inside 100 ticks
  (`lp 2000/10000`, `neovitae:blood_orb_weak x1`) where the base ring needs 112; four reinforced
  self-sacrifice runes credit `360` LP from the same 2-health orb click; all eight twins register
  as blocks and items.
- Package 0.2.12 built twice, `cmp`-identical: **158,804 B**, SHA-256
  `cbd63aab57406116da2d39a1ab3c94f198adc759608cf9164067639568917804`; `check` exit 0,
  `fits --build 7ec3f5b` exit 0, `verify-sdk-package.py neovitae` 1/1, deployed by
  `gh-slice.sh mirror` (`package-deployed.txt`).
- The full record, the harness attempts, the coverage table and the next slice are in `notes.md`.

## 0.2.13 - the mage tier (hosted)

Superseded record: this section is the current state; everything above is the history.

- Hosted (GitHub Actions, `test/github-actions-neovitae`,
  `ROUTE_DECISION backend=github kind=full override=--backend (route said sengi)` at the green
  dispatch; single backend, no other ran): RED run **50295866421** (`fmt` `EXIT:0`; `unit`
  `EXIT:101`, 69 passed / 3 failed: the mage ring and optional-pillar tier reads 1 vs 2, the
  24-rune capacity 57,999 vs 58,000 - the f32 truncation; e2e skipped by `needs: ladder`; an
  earlier fmt-red 50295110153 is kept in its mirror), green run **50296723022** (ladder **72
  passed**, `fmt` `EXIT:0`, clippy `EXIT:0` 0 warnings, `BUILD_CMP=identical`, `CHECK_EXIT=0`,
  `FITS_EXIT=0`; e2e `PASS` + `EXIT:0`; inverted SELFTEST
  `FAIL: the inverted mage tier is 2, expected 0` + `EXIT:1`).
- Phase V (run 50296723022): the outer ring alone is tier 1 and the ghast tear drew nothing; the
  four capstones make tier 2; the tear then drew its 1,000 LP at 5 a tick and the craft
  completed; 24 capacity runes read `57999` LP; the optional pillar positions took stone bricks
  without breaking the tier.
- Package 0.2.13 built twice, `cmp`-identical: **162,785 B**, SHA-256
  `4450abfd52cd86c586a7c5bf9c4740a54e5fc461404053529ef45242797fcf5a`; `check` exit 0,
  `fits --build 7ec3f5b` exit 0, deployed by `gh-slice.sh mirror` (`package-deployed.txt`).
- The full record, the deviations, the coverage table and the next slice are in `notes.md`.

## 0.2.14 - the master tier (hosted)

Superseded record: this section is the current state; everything above is the history.

- Hosted (GitHub Actions, `test/github-actions-neovitae`,
  `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`; the first dispatch
  50304309057 was routed to Groundbox and sat queued 4 h 30 min with no runner, so it was
  cancelled): RED run **50368570930** (`fmt` `EXIT:0`; `unit` `EXIT:101` with `E0425` for
  `MASTER`/`CAPSTONE_T4` and `E0599` for `Valid::CapstoneT4`; e2e skipped by `needs: ladder`;
  an earlier fmt-red 50367711786 is kept in its mirror), green run **50369955156** (ladder
  **78 passed**, `fmt` `EXIT:0`, clippy `EXIT:0` 0 warnings, `BUILD_CMP=identical`,
  `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e `PASS` + `EXIT:0`; inverted SELFTEST
  `FAIL: the inverted master tier is 3, expected 0` + `EXIT:1`).
- Phase W (run 50369955156): the full ring (52 runes + 4 t3 + 4 t4 capstones) reads tier 3;
  52 capacity runes read `113999` LP; one missing `bloodstone_brick` capstone reads tier 2
  (`57999` LP with the mage's 24 positions); one missing `blood_stained_glass` capstone as well
  reads tier 1 (`18000` LP with the apprentice's 4).
- Package 0.2.14 built twice, `cmp`-identical: **166,870 B**, SHA-256
  `ea7bafd609d5c189dd298f3e9b063e6d9c689d13bdf750d68f4eb921dafdc72f`; `check` exit 0,
  `fits --build 7ec3f5b` exit 0, `verify-sdk-package.py neovitae` 1/1, deployed by
  `gh-slice.sh mirror` (`package-deployed.txt`).
- The full record, the deviations, the coverage table and the next slice are in `notes.md`.

## 0.2.16 - the transcendent tier (hosted)

Superseded record: this section is the current state; everything above is the history.

- Hosted (GitHub Actions, `test/github-actions-neovitae`, push-triggered `ubuntu-24.04` run
  **50451834773**, head `17aac99`; its red twin **50448557201** carried
  `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`): three fmt-only reds are
  kept in their mirrors (**50448116462** Groundbox, **50450433296** the first push twin) plus
  one dispatch that answered HTTP 403 (API rate limit) and created no run. RED run
  **50448557201** (a one-line counterfactual: `TIERS` without `TRANSCENDENT`): `fmt` `EXIT:0`;
  `unit` `EXIT:101`, **89 passed / 2 failed** (`the_transcendent_ring_is_tier_five` left 4
  right 5; `either_crystal_block_is_a_t6_capstone` left 4 right 5); e2e skipped by
  `needs: ladder`. Green run **50451834773**: ladder **91 passed**, `fmt` `EXIT:0`, clippy
  `EXIT:0` (0 warnings), `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e `PASS` +
  `EXIT:0`; inverted SELFTEST `FAIL: the inverted transcendent tier is 5, expected 0` +
  `EXIT:1` under `(selftest, must fail)`.
- Phase Y (run 50451834773): on one fresh altar at `[300, 101, 0]` the full ring (172 runes +
  t3/t4/t5/t6 capstones) reads tier 5 (`lp 0/10000`); 172 capacity runes read `354000` LP;
  one missing `crystal_cluster` capstone reads tier 4 (`210000` LP with the archmage's 100
  positions); one missing `hellforged_block` capstone as well reads tier 3 (`113999` LP with
  the master's 52).
- Package 0.2.16 built twice in the workflow, `cmp`-identical: **178,076 B**, SHA-256
  `964d8debce2f516e2f836fc62fcbdc1098d9b26e649e8cd3d47ec7b2c9426406`; `check` exit 0,
  `fits --build 7ec3f5b` exit 0, `verify-sdk-package.py neovitae` 1/1, deployed by
  `gh-slice.sh mirror` (`package-deployed.txt`).
- The full record, the deviations, the coverage table and the next slice are in `notes.md`.

## 0.2.17 - the bucket_life altar recipe (hosted)

Superseded record: this section is the current state; everything above is the history.

- Hosted (Groundbox managed runner via the same GitHub workflow,
  `test/github-actions-neovitae`, run **50460356265**,
  `ROUTE_DECISION backend=groundbox kind=full runner_label=groundbox-2vcpu-ubuntu-2404` -
  GitHub's circuit was open on a stalled queue, Cloudflare is ineligible for cargo/e2e, Sengi was
  credits-exhausted, Groundbox was ready). A fmt-only red **50459198376** (GitHub queued
  fallback; one `let recipe =` line rustfmt splits differently) is kept in its mirror. RED run
  **50460020426** (Groundbox; tests only): `fmt` `EXIT:0`; `unit` `EXIT:101`, **91 passed /
  1 failed** (`the_bucket_recipe_fills_a_bucket_for_a_thousand_lp`, panicked "the bucket recipe
  is carried"); e2e skipped by `needs: ladder`.
- Green run **50460356265**: ladder **92 passed**, `fmt` `EXIT:0`, clippy `EXIT:0` (0
  warnings), `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0`; e2e `PASS` + `EXIT:0`;
  inverted SELFTEST `FAIL: the inverted bucket craft is neovitae:essentia_vitae_bucket x1,
  expected empty` + `EXIT:1` under `(selftest, must fail)`.
- Phase Z (run 50460356265): a fresh tier-0 altar at `[310, 101, 6]` holding exactly 1,000 LP
  read `lp 1000/10000, slot empty`; an inserted `minecraft:bucket` became
  `neovitae:essentia_vitae_bucket x1` with `lp 0` after 200 ticks; the empty-hand take put it in
  the player's inventory (`slot empty`); using that crafted bucket on the altar returned the
  1,000 mB (`in 960, lp 40` where the output tank was sealed), and after 100 ticks
  `in 840, lp 160` - the input tank feeding the main tank. The differential is phase Q: the
  same bucket on a bare stone block stays in the hand and moves no fluid.
- Package 0.2.17 built twice in the workflow, `cmp`-identical: **178,454 B**, SHA-256
  `fcf162d01b086c4ec6889545b8d266a1a58b59f1b3f3b1dda7ee571ef47e368f`; `check` exit 0,
  `fits --build 7ec3f5b` exit 0, `verify-sdk-package.py neovitae` 1/1, deployed by
  `gh-slice.sh mirror` (`package-deployed.txt`).
- The full record, the deviations, the coverage table and the next slice are in `notes.md`.
