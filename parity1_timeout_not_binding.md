# The benchmark time budget does not bound wall clock

## Observation

`src/auto/benchmarks/selftest.sml:2377`, "dropWhile identity needs
nonempty-head membership", runs

    benchLib.run_goal (Time.fromSeconds 2) (Invoke (Fastforce, ...))

and asserts the goal is *not* solved.  On 2026-08-20 this single call
ran for over nine minutes at 100% CPU before being killed — a two-second
budget overrun by a factor of ~280.  The box was not saturated (load 8
on 32 cores), so this is not scheduler starvation.

A previous run wedged the same way at a *different* test, "take/drop
disjointness needs index normalization", which then passed on the next
run.  The position varies; the behaviour does not.

## Mechanism — hypothesis REFUTED 2026-08-20

The hypothesis was that `Timeout.apply`
(`src/portableML/poly/concurrent/Timeout.sml`) runs its payload under
the *caller's* thread attributes:

    Thread_Attributes.with_attributes orig_atts (fn _ => f x)

so a caller that defers interrupts would leave the timer's interrupt
undelivered until `f` finished, making the budget a post-hoc label.

**Ablated and refuted.**  `benchLib.run_goal` was changed to run the
payload under `Thread_Attributes.private_interrupts`, a runaway test was
added, and the wrapper was then commented out and rebuilt.  The test
passed *either way*: `Timeout.apply` already preempts an interruptible
payload here.  The wrapper was a no-op and has been reverted; only the
`within_budget` naming and its test were kept.

Also ruled out: an engine handler swallowing `Interrupt`.  Every blanket
`handle` in `classical`, `blast`, `clasimp`, `aesop`, `linarith`,
`rules` and `seeds` re-raises.

**Second hypothesis also refuted.**  The same runaway check was placed
immediately before the test that had wedged twice, to see whether an
earlier test leaves the thread unable to take an interrupt.  It passed
there as well.  Preemption works at the top of the suite and 180 tests
later; the thread is not being poisoned.

**Still unexplained, and not reproducible on demand.**  Three
consecutive full runs have since gone green without a wedge.

The leading remaining hypothesis, unverified: `Timeout.apply` arms an
`Event_Timer` request, and `Event_Timer` fires from a background
manager thread.  If that thread is starved or delayed — under GC
pressure, or with several Poly/ML processes competing — the request does
not fire, no interrupt is ever delivered, and the payload runs to
completion regardless of attributes.  That would explain the
non-determinism, the varying wedge position, and why every
interrupt-delivery explanation has failed: the interrupt was never sent.

Testing it means instrumenting the timer rather than the tactic.  A
mitigation that does not depend on diagnosing it is to have the search
engines poll a deadline themselves rather than rely on an external
interrupt, which is engine work and belongs to Phase D.  Until then this
stays an open operability defect: a wedged run is killed and re-run, and
"the suite is green" carries that caveat.

## Why this matters for the plan

- **§4 asks for time distributions.**  A distribution built from budgets
  that do not bind measures whatever the search happened to do, not what
  it was allowed to do.  Two runs of the same corpus can differ by
  minutes on a single goal.
- **It can stop the suite from finishing at all.**  Twice now a full
  green run has required killing a wedged process and retrying, which
  makes "the suite is green" a statement about luck.
- **It is the real content of the flaky-timing note.**  The earlier
  reading — "fixed 5s budgets fail under load, re-run rather than raise
  the budget" — treated a symptom.  Raising the budget would not help;
  the budget is not what is being exceeded.

## Resolved 2026-08-21 — the interrupt was answered with a refusal

Neither the timer nor the thread attributes were at fault, and no
option below was taken.  The root cause is in `linarithLib`.

`clean_simpset` installs `linarithLib.linarith_solver` as an unsafe
solver, so it sits under *every* benchmark goal.  The cached channel
keeps a slot whose purpose is to carry a malformed instance's error
past RCACHE, and `cached_prove` consulted that slot for every
exception it caught.  An interrupt raised anywhere the slot had not
been filled came back out of `raise_recorded` as `decline ""`.  A
simplifier reads a decline as "side condition not provable" and
carries on, so the interrupt was consumed and the search continued.
That is why the budget looked non-binding, why the wedge position
varied (it depends on which goal's side conditions reach the solver
and in what order the slot fills), and why every
interrupt-*delivery* hypothesis failed: the interrupt was delivered
and then swallowed.

The fix lets `Portable.Interrupt` through both `cache_visible_procedure`
and `cached_prove` and never records one — an interrupt is a caller
asking the search to stop, not a diagnosis, so it never enters a slot
and is never what a slot replays.

Confirmed: `map_L899_map_add_subsumed1` and
`list_L7998_listrel_rtrancl_refl`, previously alive at 1795 s under a
5 s budget, both report `TIMEOUT` at 5.000 s.

Regression tests are in `src/auto/linarith/selftest.sml`.  An
unconditional interrupt does *not* exercise the bug — it is recorded
and correctly replayed — so the test interrupts only on atoms
mentioning one variable, sitting in a context component of its own:
RCACHE decides the goal's component first and declines, filling the
slot, and the interrupt then arrives with the slot occupied.  Ablated
both ways.

## Options considered and not taken

1. Leave it, re-run on wedge.  Cheapest, keeps the suite's greenness
   luck-dependent, and leaves §4's timings unsound.
2. Wrap the payload so it runs with asynchronous interrupts enabled
   rather than inheriting `orig_atts`.  Small, local to `run_goal`, but
   changes interrupt semantics for every benchmark tactic and risks
   leaving engine state inconsistent when a tactic is cut mid-step.
3. Enforce the bound outside the process: run the corpus in shards under
   an external wall-clock kill.  Sound, and it makes timings meaningful,
   but it is a harness change of some size.

None of the three was needed.  The fix is an engine change under §8
and commits separately from the measurement.

## The fix is not the whole story --- 2026-08-27

A whole-corpus level-2 selftest under a 12-hour external kill
(`--maxheap 30000`) reached **206** listmap goals; a 4-hour run of the
*same commit* reached **368**.  The longer run got less far.  Its last
log line is

    listmap: list_L3635_upto_empty ...

with no outcome, so it sat on that one goal for roughly nine hours.

`list_L3635_upto_empty` is not a hard goal that merely overran.  It
reports a clean `timeout` in three other runs of the same code --- the
4-hour selftest, the `genparity` report run, and the per-family
discovery log.  The budget lands three times out of four and vanishes
the fourth.  So the interrupt **delivery** is racy, and the RCACHE
slot-replay defect fixed above was one path to it, not the only one.

Two facts narrow the remaining path:

- it is not the linarith cache: `upto` goals do not go through
  `linarithLib`, and the confirmed fix above was verified on
  `map_L899_map_add_subsumed1` and `list_L7998_listrel_rtrancl_refl`,
  both of which still report `TIMEOUT` at their budget;
- the wedge position still varies between runs, which was the original
  signature and is unchanged by the fix.

Consequence for the harness, independent of the cause: **the
whole-corpus level-2 selftest is not a usable gate.**  A single wedge
anywhere in 1,070 goals costs the entire run, and the run is long
enough that one is likely.  The per-family sweep is what to run ---
`HOLBENCHFAMILY` plus `HOLBENCHNOBATTERY=1`, each family separately
bounded --- because a wedge then costs one family and names itself.
Note that `HOLBENCHFAMILY` also switches **off** the PARITY.md
comparison test (`selftest.sml:2221`), so that one still needs a full
run, or the `genparity` run that wrote the file.

Option 3 above ("run the corpus in shards under an external
wall-clock kill") is therefore no longer merely one option among
three: it is what the measurement already has to do to complete at
all.
