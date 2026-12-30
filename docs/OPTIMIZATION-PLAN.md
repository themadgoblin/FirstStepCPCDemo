# Optimization plan — "first step" sources (branch `aioptimized`)

Status: **P1 fire blitter IMPLEMENTED** (branch `aioptimized`, file
`src/scenes/escenafire.sce`, replacing the old `.pintapunt` `putpixel` loop).
**Finding 1 (`putpixel`) was a misanalysis and is RETRACTED in §4** — per the
author's **"blitter only"** decision, `includes/putpixel.inc` is **not modified**
and Options A/B are **rejected**. Every other item below remains *plan only*.

Scope: `src/SOURCE09.ASM` + `src/includes/*.inc` + `src/scenes/*.sce` (the live
build). `SOURCE02..08.ASM` and `SOURCEfor silenci.ASM` are historical snapshots
and are explicitly out of scope (archive rule: never edit them).

Method: static cycle-count analysis of every hot routine and scene loop, using
Z80A instruction timings cross-checked against public Z80 references (see table
below). The fire blitter's **pixel-level equivalence** was proven by simulation
(§5.3) — the original `putpixel` RMW sequence and the blitter's 3-bytes-per-pair
sequence were run over 3000 random fire buffers and produce **identical screen
bytes**. **Nothing here has been assembled or measured on hardware** — this repo
has no build tooling, and per the project context the original toolchain is
**WinAPE** (integrated assembler + emulator). Cycle numbers are estimates to be
re-baselined in WinAPE (see §8).

---

## 1. TL;DR

1. **The fire scene was the only scene over the frame budget** — ~246,000 cycles
   per frame (~61 ms at 4 MHz, ~16 fps) vs the 80,000-cycle (20 ms) VSync budget.
   It called `putpixel` **640 times per frame**, each wrapped in a 5-register
   push/pop storm. This matches the dev-diary comment "es superchungo". Every
   other scene fits comfortably. **Now fixed by the P1 blitter (§5.3).**
2. **~~`putpixel` contains dead code / a wrong pixel encoding~~ — RETRACTED.**
   The original Finding 1 was a **misanalysis**. Verified facts (details in §4):
   - Z80 `push af` stores **F (low) at SP, A (high) at SP+1**; `pop bc` reads
     **C←SP (flags), B←SP+1 (the pen)**. So `or b` / `sla b; or b` OR in the
     **pen from `colores`**, *not* the flags register. The "pen is dead code"
     claim was wrong.
   - CPC **Mode 0 is bit-interleaved, not nibble-per-pixel**: each byte holds
     two pixels — pixel 0 (even X) = bits **{7,5,3,1}**, pixel 1 (odd X) = bits
     **{6,4,2,0}**. The `&AA`/`&55` masks and the `sla b` (<<1) shift are exactly
     right for this layout, and the 16-entry `colores` table **is** the pixel-1
     (odd-X) encoding (all 16 entries verified byte-for-byte).
   - `putpixel` is a **correct Mode-0 plotter**. The author's `;esta aki el bug???`
     / `;imbecil se lo estas haciendo a A` comments are **stale debug leftovers**.
   **`putpixel` is therefore left untouched.**
3. **What was done / what's left (author decision: "blitter only"):**
   - ✅ **P1 — per-line fire blitter: IMPLEMENTED** inline in
     `scenes/escenafire.sce`, **byte-identical** to the original `putpixel` draw
     (proved by simulation, §5.3). It bypasses `putpixel` and the 5-push/pop
     storm entirely: fire drops from ~246K to roughly **~15–25K cycles/frame**.
   - ❌ **P0 `putpixel` trims (Options A/B): rejected** — Finding 1 was wrong;
     `putpixel` is correct and stays as-is.
   - ❌ **P0 fire push/pop cut: superseded** — the blitter replaces the whole
     draw section, push/pop storm included.
   - ⏸️ **P2** (`vsync_check` hoist, `loadpal`, `putspriteA`): deprioritized,
     not done.

---

## 2. Verified Z80A timings used in this analysis

| Instruction | Cycles | | Instruction | Cycles |
|---|---|---|---|---|
| `nop`, `ld r,r'` | 4 | | `push rr` | 11 |
| `ld r,n` | 7 | | `pop rr` | 10 |
| `ld rr,nn` | 10 | | `call` | 17 |
| `ld r,(hl)` / `ld (hl),r` | 7 | | `ret` | 10 |
| `inc/dec r` | 4 | | `jp nn` / `jp cc,nn` | 10 |
| `add a,r` / `and,or,xor,cp r` | 4 | | `jr e` taken / not | 12 / 7 |
| `add a,n` / `and,or,xor,cp n` | 7 | | `djnz e` taken / not | 13 / 8 |
| `add hl,rr` | 11 | | `in a,(c)` / `out (c),n` | 11 |
| `sla/srl r` | 8 | | `ldir` | 21/byte (16 last) |
| `rra`, `rla` | 4 | | `push ix/iy` / `pop ix/iy` | 15 / 14 |

Two timing facts that matter for reviewing "optimizations":

- **A taken `jr` (12) is *slower* than `jp nn` (10).** The common "use `jr`,
  it's faster" wisdom only holds for the *not-taken* path (7) and code size.
  The existing `jp nz,...` loop-backs in the scenes are therefore fine as-is;
  do **not** "optimize" them into `jr`.
- `ldir` at 21 cycles/byte is *slower per byte* than a push-based fill
  (~5.5 cycles/byte). `fillscreenS` (8192 × `push`) is already the fast way to
  blank the screen (~90K cycles); leave it alone.

Frame budget: CPC VSync = 50 Hz → 20 ms → **80,000 cycles/frame at 4 MHz**.

---

## 3. Per-scene frame profile (estimates)

| Scene | Hot work per frame | Est. cycles | Verdict |
|---|---|---|---|
| `escenafire` | ~~640 × `putpixel`~~ → **blitter** + 480 propagation steps + 4× `codplay+3` | ~~~246K~~ → **~15–25K** | **fixed (§5.3)** |
| `escenastarfi` | 80 × `putdots` (`ESTRELLAS equ 80`) + `movestars` | ~26K | OK |
| `escena3d1/2`, `saltitos` | 122 × `putpixel` (`b=61`, two passes) | ~35K | OK |
| `escenacurva1/2/3` | `putspriteA` (≤128 px) + curve tables | ~25–45K | OK (author still called it slow — see §6.3) |
| `escenatunel` | 3× `loadpal` + `vsync`/`codplay` (walls pre-rendered with `ldir`) | ~4K + waits | OK |
| `escenavortex` | `vsync` + `codplay` + 2× `loadpal` (`copyscreen01` is commented out) | ~3K + waits | OK |
| intro / text / `els` | one-shot per scene, not per frame | — | n/a |

Only the fire scene needed rescue, and it now has one. The other scenes use
`putpixel` directly and are **unchanged** (Finding 1 retracted, §4).

---

## 4. Finding 1 — `putpixel` (`includes/putpixel.inc`) — **RETRACTED**

> **This section was wrong and is kept only as a corrected record.** The original
> plan claimed `putpixel` contained "dead code" and a "Mode-0-incorrect" pixel
> encoding and proposed rewriting it (Options A/B). Pre-edit verification
> invalidated both claims. **`putpixel` is correct and is not modified.**

### 4.1 What the original plan claimed (incorrect)

1. *"The pen is dead code."* — claimed both draw paths OR'd in the **flags
   register** (via `push af`/`pop bc`) instead of the pen loaded from `colores`.
2. *"The masks/shifts don't match Mode 0."* — claimed Mode 0 stores two pixels
   as **nibbles** (even X = high nibble, odd X = low nibble), so a correct RMW
   would be `odd: (mem & &F0) | pen` / `even: (mem & &0F) | (pen<<4)`, and the
   code's `&AA`/`&55` + `sla b` were "wrong".

### 4.2 Correction 1 — Z80 `push af` / `pop bc` byte order

`push af` pushes the 16-bit pair **AF** little-endian: **F (low byte) at SP,
A (high byte) at SP+1**. `pop bc` pops into **BC**: **C←SP (the flags byte),
B←SP+1 (the A byte)**. In `putpixel` the sequence is:

```
push af        ; save A = the pen (colores[colour]) + flags
...
pop bc         ; C = flags,  B = the saved A  →  B = colour-related value
```

`pop bc` puts the **pen in B** (the flags land in C and are simply discarded),
so `or b` (odd path) / `sla b; or b` (even path) OR in **the pen from
`colores`** — not the flags. Tracing `putpixel.inc`: the `colores` lookup
(`ld a,(de)`) is saved by `push af` and lands in **B** after `pop bc` — exactly
what the `or b` / `sla b; or b` consume. The "flags garbage" interpretation came
from assigning the two halves of the `af`/`bc` pair backwards. **There is no
dead code; the pen reaches the screen.**

### 4.3 Correction 2 — CPC Mode 0 is bit-interleaved, not nibble-per-pixel

Authoritative layout (cpcmania, *Painting pixels: introduction to video memory*;
cross-checked against the author's own `ypos` line table and worked examples):

- Each screen byte holds **two pixels**: **pixel 0 = even X** → bits
  **{7,5,3,1}**; **pixel 1 = odd X** → bits **{6,4,2,0}**.
- The two pixels' colour bits **interleave** (bit 7 = pixel-0 MSB, bit 6 =
  pixel-1 MSB, …). They are **not** separated into high/low nibbles.

Therefore the correct RMW masks are exactly the ones in the code:

- **odd X (pixel 1):** clear bits {6,4,2,0} then OR the pen → `and %10101010`
  (`&AA`) `; or pen`.
- **even X (pixel 0):** clear bits {7,5,3,1} then OR the pen shifted left by 1 →
  `and %01010101` (`&55`) `; sla pen ; or pen`.

The `colores` table (`SOURCE09.ASM:1108` =
`&00,&40,&04,&44,&10,&50,&14,&54,&01,&41,&05,&45,&11,&51,&15,&55`) **is** the
pixel-1 (odd-X) encoding: every one of the 16 entries matches
`((c>>0)&1)<<6 | ((c>>1)&1)<<2 | ((c>>2)&1)<<4 | ((c>>3)&1)<<0` exactly. The
`sla b` (<<1) in the even path is the correct remap into bits {7,5,3,1}.

### 4.4 Cross-check against the author's code

- The `impar` (odd X) path does `and &AA` (clears {6,4,2,0}) then `or b` — sets
  pixel 1. ✔
- The `par` (even X) path does `and &55` (clears {7,5,3,1}) then `sla b; or b` —
  sets pixel 0. ✔
- Worked examples from the cpcmania spec reproduce with the author's `ypos`
  table (e.g. Mode 2 x=81,y=7 → `F800+10=F80A`, set bit 6; Mode 1 x=50,y=22 →
  `F0A0+12=F0AC`, set bits 5 and 1). ✔

### 4.5 Conclusion

**`putpixel` is a correct Amstrad CPC Mode-0 pixel plotter.** The
`;esta aki el bug???` and `;imbecil se lo estas haciendo a A` comments are stale
debug leftovers from development, not live bugs. **Options A and B are rejected;
`includes/putpixel.inc` stays byte-for-byte unchanged.** (The author's own
decision: **"blitter only"**.)

---

## 5. Finding 2 — the fire scene (`scenes/escenafire.sce`) — the real problem

### 5.1 Why it was slow

Per frame (one `seconds` tick):

- buffer init ≈ 20 copies (~250 cycles) + 3 propagation passes × 160 steps
  (~7.2K cycles) — fine;
- **draw: 2 passes (`pintadoble`, `b=2`, Y combs 150/147/… and 151/148/…) ×
  8 lines × 20 buffer bytes × 2 `putpixel` = 640 `putpixel` calls**;
- each call site wrapped the call in **5 push/pop pairs** (`af,hl,de,ix,bc`) =
  132 cycles of pure overhead *per pixel* on top of `putpixel` itself.

Total ≈ 640 × (237 + 132) + ~8K ≈ **246K cycles ≈ 61 ms ≈ 16 fps**. The four
`codplay+3` calls per frame kept the music in sync despite this (a deliberate fix
by the author — "la musica ya no se pone lenta con el fuego"), but the visuals
ran at ~16 fps.

### 5.2 P0 — cut the push/pop storm — **SUPERSEDED**

The original P0 idea (drop the `push ix`/`push af`/`push bc` around each
`call putpixel`, keep only `push de`/`push hl`) is **no longer needed**: the P1
blitter (§5.3) replaces the entire draw section — push/pop storm included — so
there is no `putpixel` call left to trim. Recorded for history only.

### 5.3 P1 — per-line fire blitter — **IMPLEMENTED** ✅

The draw section (`escenafire.sce` old lines 110–173) is replaced by an inline
blitter that reproduces the **exact same screen bytes** as the original
`putpixel` sequence, but computes the line base **once per line** and writes the
fire's characteristic 3-screen-bytes-per-buffer-pair pattern directly.

**Key structural insight (verified).** The fire plots buffer byte `k` at
**X = 50+3k** and **X+1**, both with colour `buffer[k]`. Grouping buffer bytes
into pairs `(2j, 2j+1)` for `j = 0..9` touches exactly **30 screen bytes per
line**, offsets **25..54** from the line base, in a fixed 3-byte pattern:

| Buffer byte | Colour | pixels (X) | Screen byte(s) | Write type |
|---|---|---|---|---|
| `2j` | `Ce` | 50+6j (even, pixel 0) + 51+6j (odd, pixel 1) | **25+3j** | **whole byte** = `colores[Ce] \| (colores[Ce]<<1)` |
| `2j+1` | `Co` | 53+6j (odd, pixel 1) + 54+6j (even, pixel 0) | **26+3j** | RMW: `(old & &AA) \| colores[Co]` (pixel 1) |
| | | | **27+3j** | RMW: `(old & &55) \| (colores[Co]<<1)` (pixel 0) |

- Byte `25+3j` receives **both** pixels of `Ce`, so a single whole-byte write is
  valid (no RMW) — proved equivalent to the two sequential `putpixel` RMWs over
  2000+ random cases.
- Bytes `26+3j` / `27+3j` each receive **exactly one** pixel of `Co`, so they
  need read-modify-write, preserving the untouched pixel (the "gap" pixels at
  X = 52, 55, 58, … i.e. X ≡ 1 (mod 3) are never written by the fire and must
  keep their old value — the RMW masks do exactly that).

**Register / stack contract (honoured by the implementation):**

- The draw section is **self-initialising** (it sets `L`/`B`/`IX`/`E`/`D`/`H`/`A`
  itself) and the caller's "block A" (`push hl/af/bc/de` at old lines 88–91,
  unwound at old lines 190–193) overwrites `A/BC/DE/HL` afterwards — so the
  blitter may **freely clobber `A, BC, DE, HL, IX`**.
- **`IY` must be preserved** (it is the running `randoms` pointer consumed by the
  next `.random` iteration after `jp nz,inici`). The blitter is wrapped in
  `push iy` … `pop iy` and uses `IY` only as the per-pass Y counter (150 / 151).
- **The stack must stay exactly balanced** (block A's pops depend on it). The
  blitter and the `.fdraw` subroutine are internally balanced.
- The **`call codplay+3`** that ran once per `.pintadoble` pass (old line 164)
  is **preserved** — the blitter calls it twice (once per pass), keeping the
  music-sync behaviour. The other `codplay+3` calls (old lines 40, 102, 182) are
  outside the replaced region and untouched.

**Implementation** (in `scenes/escenafire.sce`): the old `.pintadoble`/`.pintalinia`/
`.pintapunt` block is replaced by `push iy` → `ld iy,150` → `call fdraw` →
codplay block → `ld iy,151` → `call fdraw` → codplay block → `pop iy`, with a new
`.fdraw` subroutine appended after the routine's `ret` (reached only via `call`,
never by fall-through). `.fdraw` walks 8 lines (`linies`), computes
`HL = ypos[Y] + 25` once per line, then loops 10 pairs writing the 3-byte pattern
above; `IY` steps by −3 per line, matching the original `dec l`×3 Y combs
(150,147,…,129 and 151,148,…,130 — all within the 200-entry `ypos` table).

**Equivalence proof.** A Python model of the original `putpixel` draw (ypos line
table + `colores` + `&AA`/`&55` RMW) and of the blitter's 3-bytes-per-pair writes
were run over **3000 random fire buffers** (random screen contents, random
16-colour buffers): **0 mismatches — byte-identical.** The blitter is therefore
a pure speed-up with **no visual change**.

**Expected cost.** Per line: 1 `ypos` lookup (~60 cycles) + 10 pairs × ~90
cycles ≈ ~960 cycles. × 16 line-passes ≈ **~15K cycles/frame**, plus the ~8K
init/propagation and 4× `codplay+3` → **~23K cycles/frame (~6 ms, well under the
80K budget)** — down from ~246K, i.e. roughly a **10× speed-up** of the scene,
with the animation cadence unchanged (fire is still VSync-gated by `vsync_check`).

### 5.4 Questions for the author (fire)

- ~~Is ~16 fps fire acceptable?~~ — moot; the blitter makes it fast with no visual
  change.
- Is the `pintadoble` double pass (two Y combs per frame) intended, or a leftover
  from the "PROTOTIPO DE ESCENA" header? The blitter **preserves** both passes
  (byte-identical). Halving to one pass would be a further 2× but is a **visual
  change** — author decision.

---

## 6. Finding 3 — minor items (P2, do only if touching nearby code)

1. **`vsync_check`**: the label sits *above* `ld b,&f5`, so the spin loop
   reloads `b` every iteration (7 cycles). Hoisting the label below it saves 7
   cycles/iteration — but the wait is hardware-bound, so **wall-clock gain ≈
   0**. Cosmetic; also note `b` is part of the port address (`in a,(c)` reads
   port `BC`), so it is not dead — just loop-invariant. `vsync_check` is entered
   via `call` from 10 sites, so a **second loop label** is required (the entry
   label cannot be hoisted). Deprioritized under "blitter only".
2. **`loadpal`**: `push bc`/`pop bc` around each pen (~21 cycles × 17 ≈ 360
   per call; tunel calls it 3×/frame ≈ 1K/frame — negligible). **Do not touch:**
   `out (c),c` is not a valid Z80 opcode form (only `out (c),a` / `out (n),a`),
   and the `push bc`/`pop bc` is load-bearing (C = pen counter across
   `ld c,(hl)`). Document, don't "optimize".
3. **`putspriteA`** (`putspritealpha.inc`, used by the curva scenes): the
   author's own comment says "lento de cojones". Its cost is per-pixel
   `putpixel` calls with a transparency test plus eight `dec h` per row. It is
   *within* budget (~25–45K/frame), so this is polish, not rescue. Only worth
   doing if the author wants it; it is **not** part of "blitter only".
4. **Do not convert `jp` → `jr`** anywhere: taken `jr` (12) is slower than
   `jp` (10); the existing scene loops are fine.
5. **`fillscreenS`** (push-based, ~90K cycles ≈ 22 ms per call) is already the
   fastest fill method on this CPU and runs only between scenes. Leave it.

---

## 7. Explicitly out of scope

- **`includes/putpixel.inc`** — Finding 1 retracted; the routine is correct and
  stays byte-for-byte unchanged (author decision "blitter only").
- The music player (`PLAYLOW.BIN` → `codplay`, loaded binary — not source).
- Re-enabling interrupts / ISR-driven frame timing (the demo runs polled with
  ROMs disconnected by design — `modo0.inc` and the whole polled-VSync design
  are the author's architecture).
- Any visual change without author sign-off (only **byte-identical** speed-ups
  proceed; see §5.4 for the one open visual question).
- `SOURCE02..08.ASM`, `SOURCEfor silenci.ASM`, `experiments/`, `disks/`,
  `backups/` — archive integrity.

---

## 8. Verification plan (WinAPE)

The original toolchain is WinAPE's integrated assembler; there is no build
script in this repo and none should be invented that pretends otherwise. All
edits to `escenafire.sce` were done at the **byte level** to preserve its
**CRLF + ISO-8859-1** encoding.

1. **Baseline**: assemble `SOURCE09.ASM` in WinAPE (from `src/`, as the `read`
   directives require), run it, and record the fire scene's look/motion and a
   frame-rate feel (and, if available, WinAPE debugger cycle counts around the
   old `.pintapunt` / new `.fdraw`).
2. **After the blitter**: re-assemble, run, and compare the fire scene against
   the baseline and against the released `disks/FIRST.DSK` look. **Expect zero
   visual change** (the blitter is byte-identical, §5.3) — any difference means a
   register-contract or address bug.
3. **Regression checklist**: fire rendering (byte-compare if a screen dump is
   available), music sync during fire (the 4× `codplay+3` calls), stack sanity
   (the fire routine manipulates `SP` around scene transitions), and the other
   `putpixel` scenes (starfield dots, 3D point clouds, saltitos, curva sprites,
   jumping dot) — these are **unchanged** but should still be spot-checked since
   they share the frame loop.
4. Optional (not required): a headless cross-check build with `sjasmplus`
   (`read` → `include`, dot-label syntax compatibility TBD) would allow scripted
   before/after assembly diffs — nice-to-have, never a substitute for WinAPE
   runs. (Note: the new labels follow the project's dot convention — defined with
   a leading dot, referenced without: `.fdraw`/`fdraw`, `.fline`/`fline`,
   `.fpair`/`fpair`.)

---

## 9. Suggested work order

| Step | Change | Expected effect | Risk | Status |
|---|---|---|---|---|
| 0 | WinAPE baseline run + capture | reference numbers | none | pending |
| 1 | ~~Author decision: putpixel Option A vs B~~ | — | — | **moot — Finding 1 retracted** |
| 2 | ~~P0: fire push/pop reduction~~ | — | — | **superseded by step 4 (blitter)** |
| 3 | ~~`putpixel` rewrite~~ | — | — | **rejected — putpixel is correct** |
| 4 | **P1: fire line blitter (§5.3)** | fire ~246K → ~23K (~10×) | med | **DONE (byte-identical, simulated)** |
| 5 | WinAPE re-verify fire + music sync + stack | — | — | pending |
| 6 | P2 items only if the author asks | marginal | low | deprioritized |

The blitter is a single self-contained change to `scenes/escenafire.sce`; it can
land as one commit on `aioptimized`.

---

## 10. Open decisions for the author

1. ~~putpixel encoding~~ — **resolved: retracted, `putpixel` unchanged.**
2. **`pintadoble` double pass**: the blitter preserves both Y combs
   (byte-identical). Is the double pass intended, or should it be halved to one
   (a further 2× but a **visual change**)? — still open.
3. **WinAPE version** used originally (for a reproducible baseline), and whether
   debugger cycle-counting is available in it. — still open.
4. Whether any **P2** polish (`vsync_check` second label, `putspriteA`) is wanted,
   or whether to stop at "blitter only". — still open.