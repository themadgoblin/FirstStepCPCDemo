# DEMO-AI — source of "first step" (Zon@ Neutr@)

Source tree of **first step**, an Amstrad CPC 6128 demo by **Zon@ Neutr@**
(author handle MADGOBLIN), released March 2004 at **ifparty 2004** (3rd place,
combined demo — [pouët #14225](https://www.pouet.net/prod.php?which=14225),
[demezoo 78424](https://demozoo.org/productions/78424/)). Inside the sources
the demo is nicknamed **"DEMO OF THE DEATH — EX-SLIDESHOW DE LA MUERTE"** and
its internal codename was **"Candleholding"** (see
`docs/script demoCPC.doc`: *"ZN Neutr@ Presents... a new CPC demo, codename
Candleholding is my life!"*). Contributions from Silenci, Drumu, Humbert,
Belial and others are acknowledged in the source comments. The loader program
on the disks is called **ZONAN** (`ZONAN.BAS`).

This README documents the restructured directory layout, the old→new file
mapping, and the most important files. **No file was deleted**; everything was
moved. The only edits made to content were the `read "..."` directives in
`src/SOURCE09.ASM` (updated to the new include/scene paths — see
[Build notes](#build-notes)) and filename case normalization of the `.inc`
and `.sce` library files (the originals were mixed-case; the CPC/Windows
environment is case-insensitive, everything is now consistently lowercase to
match the directives).

---

## Directory structure

```
DEMO-AI/
├── README.md                  ← this file
├── docs/                      documentation & notes
├── src/                       assembly source code (see src/README.md for a
│   │                          per-file description of programs, includes & scenes)
│   ├── SOURCE02..09.ASM       versioned main demo sources (SOURCE09 = latest)
│   ├── SOURCEfor silenci.ASM  variant with Silenci's fire effect
│   ├── includes/              engine routine library (.inc, read by SOURCE09)
│   └── scenes/                scene sources (.sce, read by SOURCE09)
├── gfx/                       graphic assets
│   ├── 2d/                    Cameron logo screen + palettes (ex GRAFICO/)
│   └── 3d/                    3D models & converted vertex data (ex "3d objects/")
├── music/                     music data disks
│   ├── MUSICA2.DSK, MUSICA3.DSK   newest music disks (27-Mar-2004)
│   └── MUSICA/                older music disk versions (Feb 2004)
├── disks/                     built demo disk images (.DSK)
├── experiments/               standalone experiments & effect playgrounds
│   ├── tunel-vortex/          tunnel & vortex effect lab (ex "invento del tunel/")
│   ├── curvas/                curve-effect vertex frames (ex CURVAS/)
│   ├── megajoc/               PUTBLOCK.ASM experiment (ex MEgaJoc/)
│   ├── els2.inc.asm           standalone line-erase routine test
│   └── escenaFirecachonda.sce.asm  standalone fire-effect test
├── tests/                     early test scene prototypes (.sce)
└── backups/                   backups of sources and disks (ex BACKUPS/)
```

---

## The most important files

### `src/SOURCE09.ASM` — the final demo source (v0.82, 27-Mar-2004)

The most complete source of the demo (~37 KB). Its header comment block is a
dev diary from v0.1 to v0.82 and is the best historical record of the project.
It contains:

- **Memory map** (`equ` block): music player `codplay` at `&0100`, music data
  `muzak` at `&2000`, main code at `&8000`, logo at `&C000`, graphics at
  `&4000` (Cameron screen, Drumu gfx, tunnel textures `uptu/dotu/letu/ritu`,
  vortex). See also `docs/INFO.TXT`.
- **Disk loader**: uses ROM routines `cas_in_open/direct/close` (`&BC77/&BC83/
  &BC7A`) to load `PLAYLOW.BIN` (player), `DEMO2.BIN` (music), `GFX1.BIN`
  (logo), `GFX2.BIN` (Cameron), `UPTU/DOTU/LETU/RITU.BIN` (tunnel textures),
  `DRUMU.BIN` and `VORTEX.BIN`.
- **Scene sequencer**: `read "scenes/*.sce"` pulls in 14 scene routines
  (intro, starfield, curves, 3D, vortex, bouncing "saltitos", fire, tunnel;
  `escenasync` is commented out).
- **Data tables**: screen line-offset tables (`ypos`), palettes, tunnel/vortex
  pixel data, credits text.

### `src/SOURCEfor silenci.ASM`

Same lineage as SOURCE06–09, branched to integrate Silenci's fire effect
("silenci se esta peleando con el fuego"). Not wired into the final scene list.

### `src/SOURCE02.ASM` … `SOURCE08.ASM` — development history

Successive snapshots of the main program (Feb 25 → Mar 27, 2004), each with
the same version-history comment header grown by one entry. Kept unchanged as
historical reference. Note: **SOURCE05.ASM exists only in `backups/`**, and
`backups/SOURCE06.ASM` differs from the root one.

### `src/includes/` — the engine routine library

19 `.inc` files `read` by SOURCE09 (and earlier versions). Each is a small
Z80 routine or routine group, documented (in Spanish/Catalan-ish slang) in
`docs/funciones.txt` ("SUPERMANUAL ZONAN CPC DEMO ENGINE OF THE DEATH"):

| File | Purpose |
|---|---|
| `black.inc` | set whole palette (border/pens) via gate array |
| `els.inc` | fast line-erase routine (Erase Line Stack) |
| `fillscreen*.inc` | screen fill/copy between video banks (5 versions, `fillscreen22` is the one used) |
| `loadpal.inc` | load a 16-color palette (HL → palette+&F) |
| `memory.inc` | CPC gate-array memory/bank switching (banco00/01/02…) |
| `modo0.inc` | switch to mode 0 (disconnects ROMs) |
| `putletrita*.inc` | text writer + font (`putletrita2` is the one used) |
| `putpixel.inc` | putpixel + precomputed line-offset tables |
| `putsprite.inc` / `putspritealpha.inc` | sprite blitter, with/without alpha channel |
| `starfield.inc` | starfield effect (putdots/movestars) |
| `vbank.inc` | select video RAM bank (&4000 or &C000) |
| `vsync_check.inc` | vsync wait loop |
| `whiteborder.inc` | border hack ("chapuza para poner el borde en blanco") |

### `src/scenes/` — scene routines

17 scene sources. Those actually `read` by SOURCE09: `escena0`, `escenawait`,
`escenastarfi`, `escenacurva1/2/3`, `escena3d1/2`, `escenavortex`,
`escenavortex2`, `saltitos`, `escenafire`, `escenatunel` (`escenasync` is
commented out). Not wired into the final build (prototypes/variants):
`kk0`, `kk1` (early "bouncing dot" scenes), `escenafirecachonda` (fire
variant). Each scene follows the same template: vsync wait → player tick →
effect code → frame/second timer.

### `docs/`

- `funciones.txt` — the engine manual (one section per include file).
- `INFO.TXT` — memory-map scratch notes (player `&8000-&898A`, muzak `&9000`,
  code `&A000` in the earliest layout; sync on PSG channel 3). ISO-8859-1.
- `script demoCPC.doc` — Word 97-2003 storyboard: scene/effect/gfx-lyrics
  tables, splash & logo notes, credits ("astharoth, drumu, sole, silenci,
  xphere, madgoblin…"). Author: Humbert Simon Nabonne.

### `gfx/`

- `2d/` — the Cameron logo screen: source `Cameron.psd`, `Cameron.gif`,
  CPC exports `Cameron.cpc` / `CAMERON.BIN` (16 KB mode-0 screen), palettes
  `Cameron.pal` / `PALETA.RAW`.
- `3d/` — 3D models used by the 3D/vortex effects: `BALL`, `CUBO`, `ESPIRAL`,
  `TOROID`, `ZURULLO`, `mierdalaser2` in LightWave (`LWO`), ASE and 3DS
  formats, plus `.TXT` exports: `*1.TXT` files are ASE `*MESH_VERTEX` dumps,
  `*2/*3.TXT` are pre-converted `defb`/`data` vertex lists ready to paste into
  assembly.

### `experiments/tunel-vortex/` — the tunnel & vortex lab

The most self-contained sub-project ("invento del tunel" = "tunnel invention"):
`CODIGO/TUNEL.ASM` and `VORTEX/VORTEX.ASM` (standalone palette-cycling tunnel/
vortex experiments, org &8000), LightWave sources (`TUNEL.LWO/LWS`,
`VORTEX1-3.LWO`, `VORTEX.LWS`), rendered textures (`TUNEL3D.RAW/TGA`,
`VORTEX3D.*`, tunnel wall textures UP/DOWN/LEFT/RIGHT in `graficos
chikititos/`, plus CPC-ready `UPTU/DOTU/LETU/RITU.BIN` in
`graficos chikititos/binariosconheader/` — the exact files the demo loads),
and WinAPE snapshots (`TESTS.SNA`, `ooohhh_funciona.sna` — "ohh, it works!").
The final in-demo versions live in `src/scenes/escenatunel.sce` and
`escenavortex*.sce` instead.

### `music/` — music data disks

`MUSICA2.DSK` / `MUSICA3.DSK` (27-Mar-2004, newest) and `music/MUSICA/`
(older Feb copies). Contain the tunes and sound data for the demo player:
`KILLER.BIN` (player code), `DEMO.BIN`, songs `COOLTRY`, `MEGADIST`, `OOOPS`,
`RELSONG` (`.BIN` + `.SKS` pairs), samples (`BDLXS.SPL`, `SNLXS.SPL`),
`DIGIDRUM.BIN` (digi-drums, referenced as `digidrums` in SOURCE09),
`TCBSPRIT.BIN/.SKS`, plus `.BAK` files. The player/muzak layout matches
`docs/INFO.TXT` and the `codplay`/`muzak` equates.

### `disks/` — built demo images

| Image | Date | Contents (directory) |
|---|---|---|
| `backup slide02.dsk` | 14-Feb | ZONAN.BAS loader, DEMO.BIN, KILLER.BIN |
| `SLIDE03.DSK`, `Copia de slide03.dsk` | 26-Feb | + MAIN.BIN/.BAK, ZONAN.BAK |
| `SLIDE05.DSK` | 2-Mar | ZONAN.BAS, MAIN.BAK |
| `SLIDE07.DSK` | 27-Mar | **256-byte stub — incomplete/empty export** |
| `SLIDE08.DSK`, `FIRST.DSK` | 27-Mar | **official release disk** — byte-identical to `first.dsk` from the original `first_step.zip` (see note below) |

Naming note: SOURCE09 expects `PLAYLOW.BIN`/`DEMO2.BIN`/`GFX1.BIN`/
`GFX2.BIN`/`UPTU…RITU.BIN`. The early images (`backup slide02`, `SLIDE03`,
`SLIDE05`) only carry the older `DEMO.BIN`/`KILLER.BIN`/`MAIN.BIN` names, but
`SLIDE08.DSK`/`FIRST.DSK` carry the final SOURCE09 names — and that pair was
verified **byte-identical** (SHA-256
`15d22d9afd938e5921ae09ad293dc0ad1735dd008bd62362e3bec9eecc60048c`) against
`first.dsk` inside the official release archive `first_step.zip`
(`https://files.scene.org/get/mirrors/scenesp.org/2004/ifparty04/demo/first_step.zip`,
pouët [#14225](https://www.pouet.net/prod.php?which=14225), demozoo
[78424](https://demozoo.org/productions/78424/)). So the last-minute renames
did make it onto the released disk; only the earlier working snapshots
predate them.

### `tests/` and `backups/`

- `tests/` — early scene prototypes (ESCENA0, KK0/KK1, starfield, text
  writing, empty scene), kept as-is from the old `TESTS/` folder.
- `backups/` — old `BACKUPS/` folder: SOURCE02–06 snapshots (SOURCE05 only
  lives here), an old `fillscreen.inc`, and disk copies. Identical duplicates
  of files that also exist elsewhere were kept in both places (nothing was
  deleted).

---

## Old → new mapping

| Old path | New path |
|---|---|
| `SOURCE02..09.ASM`, `SOURCEfor silenci.ASM` | `src/` |
| `*.inc` (19 files, root) | `src/includes/` (lowercased) |
| `*.sce` (17 files, root) | `src/scenes/` (lowercased) |
| `GRAFICO/` | `gfx/2d/` |
| `3d objects/` | `gfx/3d/` |
| `INFO.TXT`, `script demoCPC.doc`, `MANUAL/funciones.txt` | `docs/` |
| `MUSICA2.DSK`, `MUSICA3.DSK` (root) | `music/` |
| `MUSICA/` | `music/MUSICA/` |
| `*.DSK`/`*.dsk` (root, non-music) | `disks/` |
| `CURVAS/` | `experiments/curvas/` |
| `MEgaJoc/` | `experiments/megajoc/` |
| `invento del tunel/` | `experiments/tunel-vortex/` (internals untouched) |
| `els2.inc.asm`, `escenaFirecachonda.sce.asm` | `experiments/` |
| `TESTS/` | `tests/` |
| `BACKUPS/` | `backups/` |

Known duplicates kept intentionally: `disks/SLIDE03.DSK` =
`backups/SLIDE03.DSK`; `disks/Copia de slide03.dsk` =
`backups/Copia de slide03.dsk`; `disks/backup slide02.dsk` =
`backups/backup slide02.dsk`; `disks/SLIDE05.DSK` ≠ `backups/SLIDE05.DSK`
(different dates); root-vs-`tests/` `KK1.SCE` and `ESCENA0.SCE` differ
(earlier/later prototypes).

---

## Build notes

- The project was assembled with a Z80 assembler supporting `org`, `run`,
  `equ`, `defb`, `.label` syntax and **`read "file"` includes** (the exact
  tool is not recorded in the repo). SOURCE09 is a single translation unit:
  it `read`s the includes, then the scenes, then holds the data tables.
- To rebuild, run the assembler **from inside `src/`** so the relative paths
  `includes/…` and `scenes/…` resolve. The directives in
  `src/SOURCE09.ASM` were updated for the new layout; the older
  `SOURCE02–08` and `SOURCEfor silenci` were left byte-identical and still
  reference the old flat layout (they are historical snapshots).
- The demo loads its binary assets from disk at runtime via the CPC ROM file
  routines; the expected filenames are defined in the `.playermus` …
  `.vortex` defb-name block of SOURCE09. The final `SLIDE08.DSK`/`FIRST.DSK`
  image is the verified official release disk and carries exactly these
  filenames (see [disks](#disks--built-demo-images) above); the earlier
  working snapshots still use the old `DEMO.BIN`/`KILLER.BIN`/`MAIN.BIN`
  names.
- Text files (`docs/INFO.TXT`, `docs/funciones.txt`, source comments) are
  ISO-8859-1 (Spanish), not UTF-8.
