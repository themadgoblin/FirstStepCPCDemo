# `src/` — assembly sources, includes and scenes

This document describes every file under `src/`: the main programs, the
`includes/` routine library and the `scenes/` scene files — what each one
does and where it is used.

## How the build works

The demo is a **single translation unit**: `SOURCE09.ASM` (or an earlier
`SOURCE0x.ASM`) is fed to the assembler and pulls everything else in with
`read "file"` directives — first the `includes/*.inc` routines, then the
`scenes/*.sce` scene routines, then its own data tables (palettes, vertex
lists, sprite data) follow at the end of the same file. The assembler used in
2004 supported `org`, `run`, `equ`, `defb`, `:` and `.label` syntax (the exact
tool is not recorded in the repo).

To rebuild, run the assembler **from inside `src/`** so the relative paths
`includes/…` and `scenes/…` resolve. Only `SOURCE09.ASM` has been updated for
the restructured layout; the older sources are byte-identical historical
snapshots that still reference the old flat layout (they would only assemble
with the includes/scenes back in the root folder).

The program itself does **not** embed the graphics: at runtime it loads binary
assets from disk via the CPC ROM file routines (`cas_in_open/direct/close`,
`&BC77/&BC83/&BC7A`). Expected filenames are defined in the `.playermus` …
`.vortex` block of SOURCE09: `PLAYLOW.BIN` (player → `&0100`), `DEMO2.BIN`
(music → `&2000`), `GFX1.BIN` (logo → `&C000`), `GFX2.BIN` (Cameron → `&4000`),
`UPTU/DOTU/LETU/RITU.BIN` (tunnel walls → `&4000-&7E80`), `DRUMU.BIN`,
`VORTEX.BIN`. The surviving disk images in `../disks/` contain the older
`PLAY.BIN`/`DEMO.BIN`/`KILLER.BIN` names instead (see root README).

Memory map (SOURCE09 `equ` block, confirmed by `docs/INFO.TXT`):

| Label | Address | Contents |
|---|---|---|
| `codplay` | `&0100` | music player code (loaded `PLAYLOW.BIN`) |
| `muzak` | `&2000` | music data (loaded `DEMO2.BIN`) |
| `gfxdrumu` / `cameron` / `uptu/dotu/letu/ritu` / `vortexmem` | `&4000` | gfx bank (Cameron screen, Drumu gfx, tunnel textures, vortex) |
| `maincode` | `&8000` | demo code (`org maincode`, `run maincode`) |
| `logomem` | `&C000` | logo screen (`GFX1.BIN`) |

Player channels for volume checks: `.vporta/.vportb/.vportc` =
`codplay+&70c/&75D/&7AE`; digi-drums at `codplay+&B`.

---

## Main programs (`src/*.ASM`)

All share the same dev-diary header comment (version history v0.1 → v0.82,
"DEMO OF THE DEATH EX-SLIDESHOW DE LA MUERTE BY MADGOBLIN / ZON@ NEUTR@").
Each entry below lists what that snapshot adds and what it `read`s.

| File | Date | Size | Status |
|---|---|---|---|
| `SOURCE02.ASM` | 25-Feb-2004 | 3.5 KB | earliest surviving source |
| `SOURCE03.ASM` | 26-Feb-2004 | 3.2 KB | history |
| `SOURCE04.ASM` | 26-Feb-2004 | 3.5 KB | history |
| *(SOURCE05.ASM)* | 02-Mar-2004 | 8.9 KB | **missing from `src/` — only copy in `../backups/`** |
| `SOURCE06.ASM` | 02-Mar-2004 | 11.7 KB | history (differs from `../backups/SOURCE06.ASM`) |
| `SOURCEfor silenci.ASM` | 02-Mar-2004 | 11.6 KB | fire-effect branch |
| `SOURCE07.ASM` | 26-Mar-2004 | 29.2 KB | history |
| `SOURCE08.ASM` | 27-Mar-2004 | 32.9 KB | history |
| `SOURCE09.ASM` | 27-Mar-2004 | 36.9 KB | **final / most complete source (v0.82)** |

- **`SOURCE02.ASM`** — first working skeleton: loads player at `&8000`, music
  at `&9000`, code at `&A000`, one gfx at `&4000`. Reads only the 5 basic
  includes (`black`, `modo0`, `vbank`, `loadpal`, `whiteborder`). No scenes.
- **`SOURCE03.ASM`** — adds the first scene: reads `escena0.sce`.
- **`SOURCE04.ASM`** — scene switching experiment: reads `kk0.sce` +
  `kk1.sce` (the early skeleton scenes).
- **`SOURCE06.ASM`** — big memory rework (player → `&0100`, music → `&2000`,
  code → `&8000` per the v0.61 comment) and first effect library: reads
  `starfield`, `putpixel`, `vsync_check`, `putletrita`, `putsprite`,
  `fillscreen` on top of the 5 basics. Scenes: `escena0`, `escenaWait`,
  `escenaFire`, `escenastarfi` (`kk1`, `escenastarfield` commented out).
- **`SOURCEfor silenci.ASM`** — branch made to integrate Silenci's fire
  effect ("silenci se esta peleando con el fuego"); same include set as
  SOURCE06 but with `starfield` commented out; reads `escenaFire`.
- **`SOURCE07.ASM`** — the "engine" version: swaps to `putletrita2`,
  `fillscreen22` and adds `putspritealpha`, `memory`, `els`. Scenes:
  `escena0`, `escenaWait`, `escenastarfi`, `escenacurva1`, `escena3d1/2`,
  `escenavortex`, `escenavortex2`, `saltitos` (`escenasync` commented out).
  Note: fire was dropped here (present only in 06/silenci).
- **`SOURCE08.ASM`** — adds `escenacurva2/3`, re-adds `escenafire` and adds
  `escenatunel` to the sequence.
- **`SOURCE09.ASM`** — **the final source**. Same reads as SOURCE08 (paths
  updated to `includes/…` and `scenes/…`), full disk loader for the final
  asset set (see table above), bank switching around loads (`banco00/01/02`),
  interrupt-vector fiddling (commented "beta code"), and all data tables
  (`palLogo`, `tunel1-3`, `randoms`, `curva1-3`, `objeto3d/2`, `pixelin`,
  `sprite2/3`, line-offset table `ypos`, palettes, credits text). The version
  diary ends at 2:40 AM: "no hemos dormido na, y la puta demo se acabó".

---

## `src/includes/` — routine library

19 files. "Used by" lists which main sources `read` them (S02…S09, Sil =
`SOURCEfor silenci.ASM`). Parameters come from `docs/funciones.txt` (the
"Supermanual") and the files' own comments. All source text is informal
Spanish (ISO-8859-1); "guarrada/chapuza" = hack.

### Basic system includes (read by every source version)

- **`black.inc`** — `.black`: writes all 17 gate-array pens to `&54`.
  Despite the name it turns the palette **white** (the manual admits it was
  changed from black "to finish the demo"); contains Silenci's "apaño cutre"
  extra write that also covers pen 0. Used as a screen-clear/palette reset.
- **`modo0.inc`** — `.modo0`: forces mode 0 and disconnects both ROMs
  ("this sucks… no se porque hago estas cosas"). Most scenes end up calling it
  commented-out.
- **`vbank.inc`** — `.videobank0` (use `&4000-&8000` as video memory) and
  `.videobank1` (use `&C000-&FFFF`): CRTC register writes via `&BC00/&BD00`.
  Called by the intro scenes and the tunnel/vortex scenes.
- **`loadpal.inc`** — `.loadpal`: load a full 16-colour palette from memory;
  HL must point to `palette+&F`, pens are set from `&F` down to 0. The workhorse
  of every palette-cycling effect (tunnel, vortex, curves, intro).
- **`whiteborder.inc`** — two border hacks: `.whiteborder` (border pen →
  white) and `.blackborder` (border → black). `blackborder` is called by
  `escenawait` and `escenasync`.

### Effects / drawing includes (from SOURCE06 on)

- **`putpixel.inc`** — `putpixel`: plot one pixel in mode 0; L=Y, H=X,
  A=color 0-15. Clobbers most registers (PUSH before calling). Also contains
  the precomputed odd/even line address tables `impar`/`par`. Used by every
  scene that draws dots (3D, saltitos, fire).
- **`vsync_check.inc`** — `.vsync_check`: poll gate-array port `&F5`
  (`in a,(c)` + `rra`) until a vsync occurs, then `ret`. The frame limiter.
  (Scenes `escena0`, `kk0`, `kk1` contain the same loop inlined instead.)
- **`starfield.inc`** — `putdots` + `movestars`: the starfield effect;
  100-star coordinate table included (`ESTRELLAS equ 80`), stars drawn in
  `&C000`. Read by S06-S09 (commented out in Sil). Used by `escenastarfi`.
- **`putletrita.inc`** — `putletrita`: text writer; L=Y, H=X, IY=text pointer;
  `&15` = carriage return, `&7B-&7E` map to punctuation, `&60` = end of text;
  does not wait for vsync (caller must). Also contains `putblockF` (a custom
  putblock — manual warns: don't call it unless you know what it does) and the
  font. Read by S06 + Sil.
- **`putletrita2.inc`** — v2 of the above: `putletrita` + `putblockF` +
  `putchar`. Read by S07-S09 (the version used for the credits/flames).
- **`putsprite.inc`** — `putsprite`: sprite blitter; L=Y, H=X, A=height in
  lines, DE=sprite pointer. Not fully parameterised (no pixels-per-line
  control). Contains its own `.putline` helper. Read by S06-S09 + Sil.
- **`putspritealpha.inc`** — `putspriteA`: sprite blit with alpha channel
  (color 0 = transparent); H=X, L=Y, IX=sprite. "Lento de cojones" (very
  slow). Read by S07-S09; used by the three curve scenes.
- **`fillscreen.inc`** — `fillscreen0/1` (fill `&4000`/`&C000` bank with the
  raw byte in A — *not* a pen number) and `copyscreen10/01` (bank-to-bank
  copy, marked "NO PROBADO" = untested). Read by S06 + Sil.
- **`fillscreen2.inc`, `fillscreen21.inc`, `fillscreen3.inc`** — successive
  optimisation attempts of the same four routines. **Not read by any
  surviving source** (kept for reference).
- **`fillscreen22.inc`** — the variant that made it into the demo: same four
  routines plus `fillscreenS`. Read by S07-S09.
- **`memory.inc`** — `banco00/01/02/03`: gate-array RAM configuration
  routines (map which physical 16K ranges are visible). S09 calls
  `banco00/01/02` around loading `GFX2.BIN`, `DRUMU.BIN` and the tunnel
  textures. Read by S07-S09.
- **`els.inc`** — `els`: "Erase Line Stack" fast line-erase; A=line number
  (of 25), DE=color byte to write. Header comments in Catalan. Read by
  S07-S09.

> Note: `../experiments/tunel-vortex/` contains its own standalone copies of
> `LOADPAL.INC` and `vsync_check.inc` for the tunnel/vortex experiments —
> those are *not* part of this library and are not `read` by any `src/` file.

---

## `src/scenes/` — scene routines

17 files, all following the same template (header comment "PROTOTIPO DE
ESCENA"): init (palette/video bank) → vsync wait → player tick
(`call codplay+3`, keeps the music playing during effects) → effect code →
`frames`/`seconds` timer (50 frames = 1 second). "Used by" lists the sources
that `read` them **uncommented**; commented-out reads are noted.

### Wired into the final demo (read by SOURCE09)

- **`escena0.sce`** — `.escena0`: **intro/title scene** and the template for
  all others: loads `palLogo` palette, white border, `videobank1`, starts the
  player, then loops on the 50-frame timer for a 4-second scene. Also read by
  S03, S06-S08, Sil.
- **`escenawait.sce`** — `.escenaWait`: inter-scene **waiting screen**
  (border white/black toggle, vsync loop, timer). Read by S06-S09 (as
  `escenaWait.sce` before the rename).
- **`escenastarfi.sce`** — `.escenaStarfi`: **starfield** scene; calls
  `putdots`/`movestars` from `starfield.inc`. Read by S06-S09.
- **`escenacurva1.sce`** — `escenacurva1:`: **curve effect** #1: draws
  vertex pairs from the `curva1` table (SOURCE09 data section, derived from
  `../experiments/curvas/`) as alpha sprites via `putspriteA`; frame counter
  (`c=89`) decrements per frame and restarts the table at the end. Read by
  S07-S09.
- **`escenacurva2.sce`** — `escenacurva2:`: same effect with the `curva2`
  table. Read by S08-S09.
- **`escenacurva3.sce`** — `escenacurva3:`: same effect with the `curva3`
  table. Read only by **SOURCE09** (newest addition).
- **`escena3d1.sce`** — `escena3d1:`: **3D wireframe** scene: plots the
  `objeto3d` vertex table (8 points × 8 frames) with `putpixel`. The model
  data comes from the conversions in `../gfx/3d/` (e.g. `BOLA2.TXT`). Read by
  S07-S09.
- **`escena3d2.sce`** — `escena3d2:`: same routine for the bigger model
  `objeto3d2` (61 points × 9 frames — the `ZURULLO` mesh). Read by S07-S09.
- **`escenavortex.sce`** — `.escenavortex`: **vortex** effect over the
  pre-rendered vortex texture (loaded at `&4000`): cycles its own four
  palettes `frame1-4` (defined at the bottom of this file) with `loadpal`,
  one per vsync, with `waitv` delays; 12 vsync waits per loop. Read by
  S07-S09.
- **`escenavortex2.sce`** — `.escenavortex2`: vortex variant with its own
  palettes `frame12/22/32/42` and `waitV2` label. Read by S07-S09.
- **`saltitos.sce`** — `saltitos:`: **"saltitos" (bouncing dots)**: plots the
  `pixelin` vertex pairs with `putpixel` (color 9) over a 7-frame loop. This
  is the "bouncing dot … nice dots" sequence mentioned in the disk credits.
  Read by S07-S09.
- **`escenafire.sce`** — **fire effect** (Silenci's contribution): classic
  fire algorithm with `punts equ 20`, `linies equ 8`, a `buffer`, the
  `randoms` table (SOURCE09 data) and `putpixel`; ticks the player 5× per
  loop. Read by S06 (`escenaFire.sce`), S08, S09 and Sil.
- **`escenatunel.sce`** — `.escenatunel`: **tunnel** effect over the
  pre-rendered tunnel-wall textures (`UPTU/DOTU/LETU/RITU.BIN` at `&4000`):
  cycles the `tunel1/2/3` palettes (SOURCE09 data) with `loadpal`, one per
  vsync; the `copyscreen01`/`whiteborder`/`videobank1` calls are commented
  out. Read by S08-S09. Final in-demo version of the
  `../experiments/tunel-vortex/` experiments.

### Commented out / never enabled in SOURCE09

- **`escenasync.sce`** — sync test scene: toggles border (`whiteborder` /
  `blackborder`) around vsync checks. Its `read` is commented out (`;;read`)
  in S07, S08 and S09 — the sync experiment was abandoned.

### Prototypes not wired into the later builds

- **`kk0.sce`** — `.escena0`: earliest **skeleton scene** (modo0, black
  palette, `videobank0`, loadpal, timer — effect section empty). Read only by
  **SOURCE04**. Identical copy in `../tests/`.
- **`kk1.sce`** — `.escena1`: skeleton scene with `palgfx1` palette and
  white border; the `src/` version has extra `beat2` palette-switch code
  (commented) that the `../tests/` copy lacks. Read only by **SOURCE04**
  (commented out in S06/Sil).

### Not read by any source

- **`escenafirecachonda.sce`** — fire-effect variant (`buffer equ &3000`
  instead of `&3500`, more vsync ticks). Never `read` by any surviving main
  source. Its standalone twin with `org`/`run` directives lives in
  `../experiments/escenaFirecachonda.sce.asm`.
