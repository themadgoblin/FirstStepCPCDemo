# AGENTS.md — guidance for LLM coding agents

This repository contains the **source code of `first step`**, an Amstrad CPC
(6128) demo by **Zon@ Neutr@** (author handle MADGOBLIN), a Spanish CPC scene
group. It was released in **March 2004** at **ifparty 2004**, where it placed
**3rd in the combined demo** compo. References:

- pouët.net: https://www.pouet.net/prod.php?which=14225
- demozoo: https://demozoo.org/productions/78424/
- Original release archive: `first_step.zip` (scenesp.org mirror,
  `2004/ifparty04/demo/`)

Inside the sources the demo is nicknamed **"DEMO OF THE DEATH — EX-SLIDESHOW
DE LA MUERTE"** and its internal codename was **"Candleholding"** (see
`docs/script demoCPC.doc` and the lyric `i am a candleholder` in
`docs/funciones.txt`). The disk loader is `ZONAN.BAS`.

The tree is a **source archive**: it holds the full version history
(`SOURCE02..09.ASM`), the engine library and scene files, pre-released disk
images, experiments and early prototypes. There is no build system, no tests,
and no CI. Treat it as a historical source archive: **preserve files, prefer
moving over deleting, and never "clean up" historical snapshots.**

## Read these first

- [`README.md`](README.md) — the full directory structure, old→new file
  mapping, what each top-level folder holds, disk-image inventory, known
  duplicates and inconsistencies, build notes.
- [`src/README.md`](src/README.md) — per-file documentation of every file in
  `src/`: main programs (`SOURCE02..09.ASM`), the `src/includes/` routine
  library and the `src/scenes/` scene files, including which source version
  reads which file.

Quick orientation:

| You want to… | Look at |
|---|---|
| understand the layout / find a file | `README.md` |
| understand an `.inc`, `.sce` or `SOURCE*.ASM` | `src/README.md` |
| know the memory map | `README.md` → Build notes, `docs/INFO.TXT` |
| know what the engine routines do | `docs/funciones.txt` (manual), `src/README.md` |
| know the demo's planned scenes/story | `docs/script demoCPC.doc` (Word 97-2003) |
| see the released build | `disks/*.DSK` (CPC disk images), pouet/demezoo links above |
| explore the tunnel/vortex R&D | `experiments/tunel-vortex/` |

## Project-specific rules and pitfalls

1. **Encodings**: all original text files (source comments, `docs/INFO.TXT`,
   `docs/funciones.txt`) are **ISO-8859-1 (Spanish)**, not UTF-8. Read/write
   them with the correct encoding or you will corrupt `ñ`/`á` characters.
2. **Filesystem**: the repo lives on a **case-insensitive 9p mount** (Windows
   drive). Case-only renames can silently no-op or behave oddly; verify with
   `ls`. Names under `src/includes/` and `src/scenes/` are intentionally all
   lowercase to match the `read` directives.
3. **`src/SOURCE09.ASM` is the only source wired to the new layout**: its
   `read "includes/…"` / `read "scenes/…"` directives resolve relative to
   `src/`. If you move or rename anything under `src/`, update those
   directives (29 of them). The older `SOURCE02..08` and
   `SOURCEfor silenci.ASM` are **byte-identical historical snapshots — do
   not edit them**, even to "fix" paths.
4. **The build needs an external Z80 assembler** (supports `org`, `run`,
   `equ`, `defb`, `read`, `.label` syntax; the exact tool is not recorded in
   the repo). You cannot assemble, run, or test anything here; do not
   invent build scripts that pretend otherwise.
5. **Binary formats**: `.DSK` = Amstrad CPC disk images (sector layout with
   a 32-byte-per-entry directory; filenames like `ZONAN.BAS`, `KILLER.BIN`
   are inside them); `.SNA` = WinAPE machine snapshots; `.LWO/.LWS/.ACT` =
   LightWave object/scene files; `.3DS/.ASE` = 3D model exports;
   `gfx/3d/*[23].TXT` = vertex data pre-converted for pasting into assembly.
6. **Nothing should be deleted.** Identical duplicates intentionally exist in
   `disks/` vs `backups/` (documented in `README.md`). If you must reorganize
   further, keep a mapping table like the one in `README.md`.
7. Comments in the original sources are informal, dated Spanish dev-diary
   rants. They are part of the archive's value — do not translate, sanitize,
   or "improve" them.
8. This file (`AGENTS.md`) is read by Pi and other agents automatically; if
   you also use Claude Code, note that it reads `CLAUDE.md` (newer versions
   also honor `AGENTS.md`).
9. **Never push until verified on an emulator** (rule set by the author,
   2026-12-30). The workflow is: implement → commit locally → the author
   assembles and runs the build in WinAPE → only then push. Local commits
   are fine; `git push` requires the author's explicit verification of
   exactly those changes. Exception: pure documentation/log commits may be
   pushed only if the author says so.
