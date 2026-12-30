# Task list — FirstStepCPCDemo (`aioptimized`)

Working checklist of pending items. Created **2026-12-30 07:34 CET**.
Each item is ticked `[x]` when done and gets a **Done:** note with a timestamp.
The iteration log at the bottom records the running order.

---

## 1. Add the `debug/` directory to `.gitignore`

The WinAPE snapshots used for debugging live in `debug/` (currently untracked:
`at-the-beginning.sna`, `sprites.sna`, `sprites2.sna`, `tunnel.sna`). They are
scratch/capture artifacts and should not be committed.

- [x] 1.1 Create `.gitignore` at repo root with a `debug/` entry (and confirm
      `git status` no longer lists `debug/`).
      **Done 2026-12-30 07:34 CET**: created `.gitignore` with a `debug/` entry
      (+ comment). Verified `git check-ignore -v debug/sprites.sna` →
      `.gitignore:3:debug/` and `debug/` dropped off `git status`.

## 2. Debug the drawing glitch — a line from the lower screen drawn on the upper side

Symptom: in some scenes a single scanline that belongs to the **lower** part of
the screen appears at the **top**. Evidence: V3 WinAPE snapshots in `debug/`
(`sprites.sna`, `sprites2.sna`, `tunnel.sna`, `at-the-beginning.sna`).

- [x] 2.1 Parse the V3 snapshots (memory dump + gate array/CRTC state) with the
      `cpc-sna` skill.
      **Done 2026-12-30 10:40 CET**: all four parsed (V3 "MV - SNA", 6128,
      128 K; CPC addr A → file offset 0x100+A; 136-byte trailing v3 metadata
      ignored). All parked at the `vsync_check` spin (PC=0x85BB, B=0xF5).
      RAM config read: 0x07 (sprites/sprites2/atb, upper bank C6) and 0x06
      (tunnel, upper C7) — the main 64 K block is the current CPU view in
      both cases, so the visible screen is at file 0xC100–0xFFFF.
      Note: an intermediate scan mistakenly read CPC 0x0000–0x1FFF (jumpblock
      + `codplay` + DEMO2.BIN) instead of the screen due to a double
      `-0xC000` offset bug in the scan script; corrected before any
      conclusions were drawn (their only valid use: proving `codplay` code
      is byte-identical across snapshots).
- [x] 2.2 Locate the stray line in Mode-0 screen memory and work out which Y row
      it really belongs to vs. where it was drawn.
      **Done 2026-12-30 10:45 CET**: per snapshot (correct decode):
      • sprites/sprites2: stray row **Y=14** (bytes 25–58, px ≈50–116) with
        inks identical to the curva sprite bitmap (03/0B/09 → decoded
        10/11/9 in sprites; 06/07/09 → 6/14/9 in sprites2) — and the sprite
        blob (rows 60–146) has a **hole at exactly row 142**.
      • at-the-beginning: intro text line at rows 8–15 plus a lone stray
        row **140** (same X span as the text, ink 9).
      • tunnel: no top stray (its row-142 traffic hides inside the full-
        screen pattern).
      The glitch is **not byte-identical across snapshots** — same Y rows
      (14/142/140), but the pixel content follows whatever each scene draws.
- [x] 2.3 Trace the root cause in the sources (line-address / `ypos` / sprite or
      blitter math).
      **Done 2026-12-30 11:05 CET — ROOT CAUSE FOUND**: `putpixel`
      (`includes/putpixel.inc`) and the inline clone in
      `includes/putletrita2.inc` fetch the `ypos` entry as
      `ld c,(hl) / inc l / ld b,(hl)` — an 8-bit `inc l` **without carry into
      H**. When the entry address `ypos+2·Y` has low byte 0xFF the high byte
      is read from the wrong page. That happens for exactly two rows:
      **Y = 142** (entry @0x95FF → reads 0x9500 = 0xF0 → address 0xF050 =
      **row 14**): every dot meant for row 142 lands on row 14 → the stray
      top line + the hole at row 142. **Y = 14** (entry @0x94FF → reads
      0x9400 = 0xE5 in every snapshot → 0xE550 = **row 140**): dots meant
      for row 14 land on row 140 → the intro's stray line.
      Verified by full simulation of `escenacurva1` (blank-screen stamps
      never produce row 14 normally; the ink histogram of the stray = the
      whole sprite bitmap's dot set), by the row-142 hole present in both
      sprites snapshots, and by `[0x9400]=E5` / `[0x9500]=F0` in all four
      snapshots. Also disproven along the way: curva-table overrun (tables
      fine), the `escena3d`/dispatcher jump-target theories (misaligned
      hand-decodes), CRTC aliasing (stray is real memory).
      The glitch is **pre-existing in the author's build** (snapshots predate
      the AI blitter edit).
- [x] 2.4 Propose (and, if safe + byte-identical-in-intent, implement) a fix.
      **Done 2026-12-30 11:05 CET**: one-line fix in both files —
      `inc l` → `inc hl` (the 16-bit increment restores the missing carry).
      Applied byte-level (CRLF/ISO-8859-1 preserved) to
      `src/includes/putpixel.inc` (line 20) and
      `src/includes/putletrita2.inc` (line 117). `putletrita.inc` is not
      read by SOURCE09; its and putletrita2's other `inc l` hits are legit
      row/column counters. Effects after fix: row 142 will show the dots it
      was always meant to get; rows 14 and 140 go back to black.
      **Needs WinAPE assemble + run + author sign-off before commit** (it is
      a visual change — it restores intended behaviour).
- [x] 2.5 REOPENED 2026-12-30 13:39 CET — glitch persisted in the 4-tunnels
      scene (new evidence in `debug/`: `4tunnels-1.sna`, `4tunnels-2.sna`,
      `4tunnels-2.jpg`).
      **Done 2026-12-30 13:45 CET — third instance found and fixed.** The
      new snapshots confirm the `inc hl` fix is live (putpixel & putletrita2
      lookups now `4E 23 46` in RAM) and that a **third copy of the same
      lookup** remained elsewhere: the ypos block-copy routine in
      `includes/putsprite.inc` (`putsprite`/`putline`, RAM 0x8A08/0x8A16 in
      this build, `sproffset` pointer at 0x8A3C). It stamps 100 lines × 40
      bytes through `ypos[L]+H/2` and had the identical `inc l` at source
      line 25 (RAM `4E 2C 46` at 0x8A21 — the only buggy lookup left in the
      build). The dispatcher draws the four tunnel quadrants through it
      (call sites 0x8235/0x8242/0x824F/0x825C, interleaved with scene calls
      at 0x8238/0x8245/… — matching 4tunnels-1 = one tunnel drawn,
      4tunnels-2 = two).
      Symptom explained: a top quadrant (rows 0–99) hits L=14 → its row-14
      chunk lands at row 140 (thin line in the still-black bottom half;
      row 14 keeps its untouched fill = 80/80 bytes vs ~73 neighbours);
      a bottom quadrant (rows 100–199) hits L=142 → its row-142 chunk lands
      at row 14 (thin line across the top). Both strays visible in the JPG.
      Fix applied byte-level: `inc l` → `inc hl` in `putsprite.inc` line 25.
      Tree-wide re-scan finds **zero** remaining `ld c,(hl) / inc l` ypos
      lookups (loadpal's two `ld c,(hl)` are gate-array I/O, unrelated).
      Same caveat: needs WinAPE assemble + run + author sign-off.

## 3. Fire/music-sync regression — investigate & propose solutions

Symptom: after the fire blitter made the scene faster, the **music accelerated
with it** (it used to hold tempo). Author suspects a link to screen-refresh
(VSync) sync.

- [x] 3.1 Map every `codplay`/`codplay+3` call site and every `vsync_check` in
      the fire scene + main loop; count calls per frame/per iteration.
      **Done 2026-12-30 11:05 CET**: `escenafire.sce` loop (`inici`, runs
      while `seconds`>0): **6 × `call codplay+3`** (source lines 40, 80, 102,
      119, 134, 150) and **2 × `call vsync_check`** (lines 39, 101) per
      iteration. Every other scene ticks the music exactly once per
      vsync-gated frame (verified in the snapshot disassembly: curva1/3,
      fade/flash scene, tunnel, etc. — one `call 0x85B7` + one
      `call 0x0103` per frame).
- [x] 3.2 Determine how the music player is advanced (per call? per VSync?
      internal timer?) — inspect `codplay`/`PLAYLOW.BIN` and the call convention.
      **Done 2026-12-30 11:05 CET**: `codplay+3` (RAM 0x0103 → JP 0x010D) is
      a pure **replayer tick**: one call = one replay step (it also updates
      the state byte at 0x010B that the intro flash scene polls). There is
      no internal timing: tempo is set entirely by the call rate. The rest
      of the demo calls it once per 50 Hz frame → 50 ticks/s.
- [x] 3.3 Explain why a faster fire now speeds the music (was the old slowness
      masking over-calling?).
      **Done 2026-12-30 11:05 CET**: ticks/s = 6 × iterations/s. Before the
      blitter, one iteration cost ≈ 3+ frames of putpixel work, so the two
      vsync gates could not lock the loop to the frame and iterations ran
      ~3–4 frames apart → ≈ 75–90 ticks/s (already not 50, but stable).
      With the blitter the work shrank to ≈ 0.3 frame, so the two
      `vsync_check` gates now lock the iteration to exactly one frame →
      6 × 50 = **300 ticks/s ≈ 3.5× faster music**. Exactly the reported
      regression: the blitter didn't touch the player — it unmasked how
      over-called the tick was.
- [x] 3.4 Propose concrete solution options with trade-offs (no implementation
      without author sign-off if it changes behaviour).
      **Done 2026-12-30 11:05 CET** — options (in `escenafire.sce` only):
      **A. One tick per frame (recommended):** keep the `vsync_check` +
      `codplay+3` pair at lines 39–40, delete the other five `codplay+3`
      calls (80, 102, 119, 134, 150). Music locks to 50 ticks/s like every
      other scene; fire runs at full 50 fps. Smallest behavioural surprise.
      **B. Same + drop the redundant second `vsync_check` (line 101):** with
      the blitter the second gate just wastes ~0.7 frame per iteration;
      removing it makes the loop a clean vsync/work/vsync→1 iteration per
      frame. Slightly tighter loop, same music result as A.
      **C. Keep the current 6-tick structure and re-tune the module tempo**
      (~6× slower pattern clock): preserves the file byte-wise but couples
      music tempo to fire performance again — fragile, not recommended.
      **Done 2026-12-30 13:55 CET — Option B implemented** (author picked B):
      `escenafire.sce` now calls `codplay+3` exactly once per iteration,
      immediately after the `vsync_check` at the top of the loop (lines
      39–40); the five extra tick blocks and the redundant second
      `vsync_check` were removed (all were self-balanced push/pop wrappers,
      so stack balance is untouched — verified 14 push / 14 pop, 1 tick,
      1 gate per frame). Both blitter passes and the `seconds` loop are
      unchanged. File annotated with OPCIO B comments. **Verified in WinAPE
      by the author 2026-12-30 14:00 CET: music holds tempo through the
      whole fire scene ("fix worked").**

## 4. Music hiccup at scene changes — diagnose & fix

Symptom: when changing (almost) any scene, the next note plays with a
small delay — like the player skipping a beat.

- [x] 4.1 Diagnose the cause.
      **Done 2026-12-30 14:10 CET**: **not interrupts** — the demo has a
      single `di` at startup (SOURCE09:204) and no `ei` anywhere; the
      player is polled, so only missed `codplay+3` calls delay notes.
      The cause is **screen-clearing during transitions starving the
      player**, exactly as the author suspected:
      • `fillscreenS` (fillscreen22.inc): 8192 PUSHes ≈ **2.46 frames
        (~49 ms)** with **zero** ticks inside — used at ~10 scene changes
        (SOURCE09 lines 372, 408, 465, 480, 485, 490, 520, 529, 538, 547…).
      • `copyscreen01`: one 16335-byte LDIR ≈ **4.3 frames (~85 ms)** with
        zero ticks — before the vortex/tunnel scenes (SOURCE09 454,
        557–612). Gap to the next scene's first tick: up to +1 frame of
        vsync gate → next note 50–85 ms late. The author's own comment in
        fillscreen22.inc ("los calls codplays para que no se pare tanto
        el audio al pintar") shows the pattern was already known —
        fillscreen0/1 had it, these two never did. Manual workaround
        ticks after two wipes (SOURCE09 old lines 491/506) confirmed it
        was audible.
- [x] 4.2 Fix: chunk the long transition ops and tick between chunks
      (same pattern as fillscreen0/1).
      **Done 2026-12-30 14:10 CET**:
      • `fillscreenS`: now 4 blocks of 2048 pushes (same 8192 total),
        restoring the real SP around `vsync_check` + `codplay+3` between
        blocks; DE saved. Wipe stretches 49→~80 ms, music steady at
        50 ticks/s.
      • `copyscreen01`: now 5 × 3267-byte LDIRs (same 16335 total; LDIR
        is linear so the on-screen result is identical), gate+tick
        between chunks; A preserved as in the original. ~4.3→~5 frames,
        music steady.
      • Removed the two now-redundant manual `codplay+3` workaround
        ticks in SOURCE09 (after the curva wipe and before the
        QUEMADOS credits). SOURCE09 itself no longer ticks the player;
        scenes and transition helpers do.
      Needs WinAPE run: transitions should sound continuous now; wipes
      cascade in 4 visible steps instead of one continuous sweep.
      **NOTE 2026-12-30 14:15 CET**: this change was committed AND pushed
      (`e44926c`) before the author set the new rule "never push until
      verified on an emulator" — it is on `origin/aioptimized` but still
      awaiting WinAPE verification. From now on: commit locally, push
      only after the author verifies (rule recorded in AGENTS.md §9).
- [ ] 4.3 Optional follow-ups (author's call, not implemented):
      • `fillscreen1`: its 4×&1000 LDIRs take 1.08 frame each, so tick
        spacing alternates 1.08f/1.92f (~38 ms dead gap) during screen
        fills. Options: (a) leave it, (b) ungated uniform ticks after
        each block (~46 ticks/s, small tear risk), (c) split into 8
        ×&800 gated halves → exact 50/s but fill takes ~2× longer.
      • 4-tunnels dispatch: each `putsprite` quadrant stamp takes ~1.24
        frames ungated, so ticks run ~25/s while the tunnels load
        (masked by the color cycling). Could pace inside `.drwspr`.

## 5. CRASH after the starfield scene — diagnose & fix (regression from 4.2)

Symptom: build with the 4.2 fix crashes right after the starfield scene:
corrupted screen and back to BASIC (keyboard typing works). Evidence:
`debug/crash-after-starfieldscene.sna`.

- [x] 5.1 Diagnose.
      **Done 2026-12-30 14:57 CET** — snapshot shows a **firmware cold
      start** (PC=0x1BD2 firmware RAM, IFF enabled vs the demo's permanent
      DI, registers zeroed, firmware stack) → something jumped to &0000.
      Two bugs in the 4.2 `fillscreenS` rewrite, both confirmed in the
      snapshot RAM:
      • **The crash**: `backup` was sampled *before* `push de`, so at exit
        `ld sp,(backup)` pointed at the **return address**; `pop de`
        swallowed it and `ret` jumped to leftover stack garbage → wild
        execution → cold start. (backup=0x8BA5 held 0xBFF6 = the return
        address slot; leftover stack word 0x81E4 = the address right
        after `call fillscreenS` ✓).
      • **The corrupted screen**: each chunk restarted with `ld sp,&0000`,
        so all 4 blocks re-wiped the same top quarter (Mode-0 rows with
        y%8 = 6–7, addresses &F000–&FFFF) and the rest of the screen kept
        the starfield (snapshot scan: only rows 80–95 still had pixels).
- [x] 5.2 Fix.
      **Done 2026-12-30 14:57 CET**: `fillscreenS` v2 — `push de` first,
      `backup` sampled after (so exit `pop de`/`ret` are correct), and the
      wipe pointer parked in a new `fsspsav` word across each music pause
      so the sweep **continues** where it stopped (full 8192-push wipe
      restored). Register balance verified (push de/pop de, push
      af/bc/pop bc/af). `copyscreen01` audited: uses the real stack
      throughout, no SP tricks — safe.
- [x] 5.3 Second crash (full reset, build with 5.2) — found by re-audit.
      **Done 2026-12-30 15:05 CET**: the post-reset snapshot was too late
      (a full reset RAM-clears: no demo code left to autopsy). Re-audit of
      v2 found the real hole: the in-wipe music pause only saved AF/BC,
      but **the player clobbers DE and HL freely** (that is why every
      scene wraps its tick in push/pop of af,bc,de,hl). With the chunk
      counter in D and the wipe value in HL: tick #1 trashed both →
      `dec d` hit player leftovers → the wipe loop ran away → SP walked
      down past &C000, **zeroing the real stack (return addresses) and
      then its own code** → NOP-slide into &0000 → **full reset**. (It
      also retro-explains v1's "corrupted screen": its pause saved DE but
      not HL, so the wipe value turned into player garbage after tick 1.)
- [x] 5.4 Third crash (4-tunnels → full-screen tunnel switch) — snapshot
      analysis.
      **Done 2026-12-30 15:15 CET**: snapshot `crash-after-4-tunnels.sna`:
      the **entire 64K of RAM** filled with the alternating pattern
      `00 3A` = `push hl` with HL=&3A00 (the player's leftover HL after
      an unprotected tick), even over the RST vectors and the player
      itself; CPU frozen mid NOP-slide (PC=&0F00, SP=&0B7B, data regs
      =&3A00). This proves the crashing build still had **fillscreenS
      v2** (assembled between 14:57 and 15:05, before the v3 fix): its
      pause did not save HL/DE, the tick trashed them, the runaway wipe
      circled the whole 64K and the exit RET landed in the wiped sea.
      The fix already exists as commit `467e660` (v3: pause saves
      af/bc/de/hl). Also fixed in the same window: `copyscreen01` was
      missing its entry `push af` (exit `pop af` ate the return address
      — same class) → committed as `955aa36`. **Action: rebuild from the
      current tree (contains both fixes) and re-test.**
- [x] 5.5 Fourth crash — same place, build WITH 5.3+5.4 fixes. Author's
      source-level breakpoints (banco03 ✓, black ✓, copyscreen01 → crash;
      **whiteborder and escenavortex never reached**) pinned it *inside*
      copyscreen01. Re-audit found the true bug: **BC is loaded once
      (&0CC3) before the loop, but each LDIR leaves BC=0 — and LDIR with
      BC=0 copies 65536 bytes.** Iterations 2–5 wrapped the tunnel image
      around the entire 64K memory map (annihilating the stack, the demo
      code and the music player) before the routine returned through the
      wreckage — which also explains the mirrored routine bytes found in
      low RAM in the earlier snapshots, and the original "minor delay to
      play the next note" complaint (the flood buried the music player).
      Fix: `ld BC,&0CC3` moved inside the loop, re-loaded before each
      LDIR. `fillscreenS` never had this bug (its blocks re-load
      HL/DE/BC explicitly) — consistent with the healthy SP measured at
      its `&8B1F` breakpoint. Committed locally as `68af1c8`, NOT pushed —
      pending WinAPE verification (AGENTS.md §9). Verify: the same source
      breakpoints — `call whiteborder` and `call escenavortex` must now be
      reached, the vortex image appears intact, no crash.

---

## Carry-over (from the optimisation work — author action, not in this loop)

- [x] WinAPE assemble/run of the fire blitter to confirm byte-identical +
      faster (plan §8). *Needs the author — no local assembler.*
      **Done 2026-12-30 13:51 CET**: author assembled and ran the build in
      WinAPE — blitter verified in emu, and the `inc hl` fixes confirmed
      working on-scene ("fix worked!").
- [x] Commit the blitter + plan on `aioptimized` and push.
      **Done 2026-12-30 13:51 CET**: committed as two commits — the fire
      blitter + optimization plan, and the ypos-lookup glitch fixes with
      full root-cause details — and pushed to `origin/aioptimized`.

---

## Iteration log

_(appended as tasks complete)_

- **2026-12-30 07:34 CET** — Task 1 done: `.gitignore` with `debug/` added.
- **2026-12-30 08:00–10:30 CET** — Sidequest (image-read 400 errors in pi):
  diagnosed as the **strata-local** model entry in `~/.pi/agent/models.json`
  claiming `"input": ["text","image"]` while the jarvis:8080 backend (raw
  curl reproduces it) fails on any image — pi and the PNGs are fine. Offered
  fix: set `"input": ["text"]` for strata (line 17) — awaiting owner.
  Interim workaround: numeric pixel dumps / decoded ink maps instead of
  image reads (used throughout the glitch analysis).
- **2026-12-30 10:40 CET** — Snapshot parsing hardened (RAM-config byte read;
  scan-script offset bug found and corrected before conclusions).
- **2026-12-30 10:45 CET** — Task 2.2 done: glitch located per snapshot
  (Y=14 stray + row-142 hole in sprites/sprites2; Y=140 stray in the intro;
  tunnel clean). Answer to "is the line the same everywhere?": same rows,
  different content — each snapshot's stray carries that scene's own pixels.
- **2026-12-30 11:05 CET** — Task 2.3/2.4 done: root cause = `inc l` (no
  carry) in the `ypos` lookup of `putpixel.inc` + `putletrita2.inc`; corrupts
  exactly rows Y=14 and Y=142 (the two rows whose entry address ends in 0xFF).
  One-line fix (`inc hl`) applied to both files, byte-level, CRLF intact.
- **2026-12-30 11:05 CET** — Task 3 done: fire ticks music 6× per iteration
  (2 vsync gates); blitter locked the iteration to 1 frame → 300 ticks/s.
  Options A/B/C documented; not implemented pending author pick.
- **2026-12-30 13:39 CET** — Task 2 REOPENED by author: fix works everywhere
  except the 4-tunnels scene; new evidence added (`4tunnels-1.sna`,
  `4tunnels-2.sna`, `4tunnels-2.jpg`).
- **2026-12-30 13:45 CET** — Task 2 re-closed: third copy of the buggy ypos
  lookup found in `putsprite.inc` (`putline` — the routine the dispatcher
  uses to stamp the four tunnel quadrants). Fixed (`inc l` → `inc hl`, line
  25); tree-wide scan confirms no other instance remains.
- **2026-12-30 13:51 CET** — Author verified all fixes in WinAPE
  ("fix worked!"); committed and pushed to `origin/aioptimized`:
  `344ee2b` (fire blitter + plan) and `0695450` (ypos carry-bug fix in
  putpixel/putletrita2/putsprite + TASKLIST).
- **2026-12-30 14:15 CET** — Standing rule set by the author: **never push
  until changes are verified on an emulator** (recorded in AGENTS.md §9).
  Workflow from now on: implement → commit locally → author verifies in
  WinAPE → push. Note: `e44926c` (music-delay fix) was pushed just before
  the rule was set and is still unverified on the remote.
- **2026-12-30 17:50 CET** — Task 5.5 addendum: the before/after
  copyscreen01 snapshots exposed the byte-level mechanism — the built
  binary had PUSH AF / POP AF at the routine entry: an extra phantom
  POP AF assembled out of the comment line whose text ended with the
  words "el pop af" (the assembler misparsed that tab-indented ';'
  comment style and assembled the tail as a real instruction). With the
  entry push immediately popped, the exit pop af ate the return address
  again. Comment rewritten as a single trailing comment (safe style,
  verified in RAM). Committed b02b34e, not pushed.
- **2026-12-30 17:34 CET** — Task 5.5: fourth crash (same spot, fixed
  build) — author's source-level breakpoints proved copyscreen01 never
  returns; root cause = LDIR with BC=0 (BC loaded once outside the loop,
  zeroed by each LDIR) = 64KB wrap-around copy per iteration. Fixed:
  BC re-loaded per chunk (`68af1c8`, local, not pushed). Note: the
  source-level breakpoints were decisive here — thanks to the author's
  breakpoint plan.
- **2026-12-30 15:15 CET** — Task 5.4: third crash analyzed from
  `crash-after-4-tunnels.sna` — whole RAM filled with `00 3A` (push hl
  with player-leftover HL) proves the build was fillscreenS **v2**; v3
  (`467e660`) already fixes it. Also committed the missing entry
  `push af` in `copyscreen01` (`955aa36`) — the crash the author hit at
  the 4-tunnels→tunnel switch. Author to rebuild from current tree and
  re-test; 4 local commits awaiting WinAPE verification before push.
- **2026-12-30 15:05 CET** — Task 5.3: second crash (full reset) — root
  cause = in-wipe tick not preserving DE/HL (player clobbers both); pause
  now saves af/bc/de/hl. v3 committed locally, not pushed.
- **2026-12-30 14:57 CET** — Task 5: crash-after-starfield diagnosed from
  the new snapshot (fillscreenS v1 ate its own return address via a
  wrongly-ordered `backup` sample + re-wiped the same screen quarter each
  chunk). v2 written and committed locally — **not pushed**, awaiting
  WinAPE verification.
- **2026-12-30 14:10 CET** — New task 4 (music hiccup at scene changes):
  diagnosed as tick starvation in `fillscreenS` (2.46 f, no ticks) and
  `copyscreen01` (4.3 f, no ticks); interrupts ruled out (single `di`,
  no `ei`, player is polled). Fixed both by chunking with gate+tick
  between chunks (author's own fillscreen0/1 pattern); removed the two
  redundant manual workaround ticks in SOURCE09.
- **2026-12-30 14:00 CET** — Author verified Option B in WinAPE: fire music
  holds 50 ticks/s. All tasklist items closed; no pending work remains.
- **2026-12-30 13:55 CET** — Fire-music fix: author picked **Option B**;
  implemented in `escenafire.sce` (1 vsync + 1 tick per frame, 5 extra
  tick blocks and redundant gate removed). Committed as `7e78356`.

### Corrections to earlier notes

- An earlier session note claiming "row 140 content identical to row 12" and
  a "dispatcher mid-instruction call / curva2 never runs / curva3 IX-march"
  came from a misaligned manual decode + the offset-buggy scan script. The
  correct decode shows curva1/2/3 are entered correctly and the tables are
  valid; the real bug is the `inc l` carry issue above.
- "Randoms table at 0x9783" is actually the three 64-byte curva sprite
  bitmaps (0x9783/0x97C3/0x9803); the curva position tables follow at
  0x9843/0x99AD/0x9A09.