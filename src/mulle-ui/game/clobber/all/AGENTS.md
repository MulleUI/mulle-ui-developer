# MulleUI game

A MulleUI game executable (mulle-objc). Optimize a tight
edit → check → craft → look-at-a-frame loop. Measure progress in frames, not
compile success.

> Dispatched subagent? You only ran `mulle-sde init`; read this and set up
> yourself.

## First, once

```bash
mulle-sde sweatcoding on
```

Game work is not test-driven; this overrides `vibecoding on`. Genuine bugs
still get fixed. `mulle-sde howto` is the manual, `mulle-sde api` the API.
First `howto`/`api` call may craft deps and take minutes; that is one-time.

## Loop

1. Edit.
2. `mulle-sde check` — fast syntax/compile, no link.
3. `mulle-sde craft` — link.
4. Look at real frames:

   ```bash
   rm -f refresh-image*.png .mulle-refresh-image*-count
   mulle-sde run --mulleui-dump-frames 20,60,90,120
   ```

On a failed check/craft/run, read `mulle-sde log`; do not re-run to grep.
Avoid pipes (`| head`/`| grep`/`| tail`/`| tee`): they hide `$?` and truncate,
especially on `--timeout` runs where a stray child holds the pipe. Redirect to a
file once, then read/grep it: `mulle-sde craft >/tmp/craft.txt 2>&1`.

## Frames and replay

- Batch frames into one run; never re-run per frame.
- Dumps exit after the last selected frame. `--mulleui-frames N` is a separate
  bound; do not combine with `--mulleui-dump-frames`.
- `UIGame` tick mode is replay-safe; tick options are app args, after `--`:

  ```bash
  mulle-sde run -- --mulleui-dump-tick 120
  mulle-sde run -- --mulleui-dump-ticks 20,60,120 --replay
  ```

- Do not mix tick replay with `--mulleui-fast-forward` or
  `--mulleui-dump-frames`.
- Determinism: fixed seed, never `time(NULL)` on a reproducible path. No
  `rand()` from drawing (draw rate changes RNG use); seed one sim RNG, advance
  only in update.

## Read first

The howtos are the manual; do not guess flags or conventions. Dependency
howtos appear after a successful craft.

| About to ... | `mulle-sde howto cat` |
| --- | --- |
| game loop, drawing, collision, input | `MulleUIOS/coder/mulle-ui-game` |
| "nothing renders" | `MulleUIOS/debugger/mulle-ui-game` |
| frames, replay, rendering | `MulleUIPureWindow/debugger/mulle-ui-pure-window` |
| audio, voices, PCM | `MulleAudio/coder/mulle-audio` |
| scripted input, replay | `MulleUIApplication/coder/mulle-ui-event-replay` |
| crash / hang | `sde/debugger/debug-crashes` / `sde/debugger/debug-hangs` |

## Style and memory (mulle-objc)

3-space indent, no tabs. Allman braces. No space before `(` after a
keyword/function: `if( cond)`, `[self doIt: arg]`. `return( expr);` but plain
`return;`. Declare all locals at the top of the function (C89), one per line,
sorted; initialize only when required. Columnar-align declarations and
assignments. `case`/`goto` labels align with the block's opening brace.

Never `char buf[CONST]` for variable-size data: it cannot grow, so it truncates
or overflows.
- Temp strings/data: `mulle_buffer_do( buf) { ... }`.
- Temp array/scratch: `mulle_alloca_do( p, T, n) { ... }` (stack, grows to
  heap, auto-freed). No `malloc`/`free` for short-lived temporaries.
- Long-lived/caller-owned: `struct mulle_allocator *`.

## Prototype rule

Do not create a test project; do not run `mulle-sde test init`. The template
ships `--replay` and a headless `--selftest` as the receipt. `--selftest` drives
the real tick loop, checks movement/bounds/scoring/win/restart, prints
`GAME SELFTEST: PASS`, and exits. Use `--scenario default|goal|win|lose` to reach
a state; do not invent new flags. A selftest that prints PASS then waits is not
a passing gate.

## Finish

Verification starts only after implementation is frozen.

1. `mulle-sde check`
2. `mulle-sde craft`
3. `mulle-sde run --timeout 20 -- --selftest`
4. one `--replay` run with one dumped frame
5. inspect the newest frame(s); report and stop

No new tests/scenarios/features during final verification. One montage or
screenshot is enough; use pixel analysis only for a disputed visual claim.
Remove temporary instrumentation.

## Traps

- Factory-created `Game` is autoreleased: keep it in a retained owner
  (`@property( retain) Game *game;`). A `retain` property inside `Game` does not
  own the game.
- Audio voices are mixer slots, not players: create fixed voices once, reuse.
- Retained mode renders on a separate thread. Wayland/libdecor-looking crash?
  Try `UIWindowStyleMaskNonRetained`; `UIWindowStyleRetainedOnMainThread` probes.
- Overlay right after `UIWindowDefaultRenderViews`? Call `[context reset]` first,
  else view state scales the HUD.
- `drawInContext:` is clipped to the layer canvas; give oversize effects their
  own layer and position per frame.
- `viewWithFrame:` calls `initWithFrame:`, not `init`; seed per-view state there.
- Root/content view needs `UIViewAutoresizingScaleToFill` or
  `UIViewAutoresizingFlexibleSize` or retained setup asserts.
- `M_PI` unreliable; use `M_PIf`.
- Prefix generic forwarded properties (`alienType`, not `type`); view/layer types
  must match exactly, including signedness.
- Do not hand-edit generated build files (use `MulleTooler` for build-system
  changes).

## Before coding an API call

Check the exact signature; howtos describe usage, headers are ground truth.

```bash
mulle-sde api cat MulleCG
mulle-sde api apropos <keyword>
mulle-sde code search "<function>"
```
