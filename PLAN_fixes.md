# Plan: six engine fixes for the 15 red level-2 goals

Date: 2026-10-01.
Baseline: `6e63d7e83` on `isabelle-tactics` (working tree clean).
Status: Complete, 2026-10-03. All six engine fixes are integrated.
All 15 targets recover in all 12 final corpus repetitions, with no
accounting drift in the four families. The three required builds and
all 33 final selftest repetitions pass. The independent battery covers
1027 assigned goals and 1650 tactic/goal pairs; six faithful semantic
ablations and their complete corpus dependency matrix are verified.
The unchanged genparity module regenerated the primary PARITY.md, and
its assigned/additional counts agree with the independent battery.
The final comment review, owner report and 79-requirement closure audit
are complete. Evidence: fixes_perf/phase7-final-validation/closure.json;
report: REPORT_fixes.md. No required work remains.

The owner approved deferred construction after an open raw pass and
actual ablation dependencies plus independent semantic regressions on
2026-10-03. Shared-machine scheduling and reasonable timing variability
remain authoritative throughout. All 25 final advisory timing alerts
are disclosed; no quiet rerun or timing-only approval was required.
Historical blocks for quietness, strict timings or the now-resolved
architecture/ablation choices are superseded.
Prototype and measurements: `fixes_prototype/` beside this file.

Operational rule for every benchmark, build and test: start on the
shared machine with practical available capacity while the other two
jobs keep running. On this 32-core, 124 GB machine, start with 28 workers
and 24576 MB memory headroom, then adapt both to actual demand. Use the
remaining CPU and RAM immediately; these settings do not require 28
idle cores or reserve each process's maximum heap in advance.

Accept reasonable timing variability. No silent machine, stable load,
matching worker counts, narrow spread, statistical significance, zero
timing alerts or fixed percentage pass is required. Timing uncertainty
alone never requires permission, another collection, a phase delay or
a blocked goal. Record the finite planned samples and proceed, including
with disclosed inconclusive timing alerts. Completed baseline samples
remain valid; do not recollect them for cleaner timings. Preserve proof
validity, deterministic work budgets and measurement timer boundaries.

This policy governs launch, collection, comparison, phase acceptance
and final closure. Correctness failures and demonstrated material
implementation regressions require action; ordinary timing variation
and occupied cores do not. Historical timing blockers are superseded.

## 1. Objective and scope

At the baseline, level 2 is red: Sets 340/345 and List/map 541/551
against the solved sets the harness expects.  The 15 goals fail for six
independent engine reasons (section 3).  This plan fixes the six causes
in the engine, so that all four families are drift-free at level 2
again, without a confirmed material performance regression (section 4).

Success is an engine property.  Each fix is a mechanism stated without
reference to any corpus goal; the 15 goals are downstream evidence.

In scope: `src/auto/clasimp`, `src/auto/linarith`, `src/auto/rules`,
and a narrow opt-in extension of the child-first policy in
`src/simp/src` (`Traverse`, `simpLib`).  Their selftests and the two
contract documents (`clasimp/NORMALIZATION_CONTRACT.md`,
`RESOURCE_BUDGETS.md`).

Out of scope, and forbidden as a way to pass a gate:

- editing a corpus goal, recipe, fact list, detector, shortfall record,
  A6 pin, or the harness's exclusion rules;
- registering any of the 15 as a shortfall;
- a seed, rewrite or tactic that names a problem or only discharges one;
- returning to parent-first traversal (measured: recovers 13, loses 4);
- any edit under `examples/`.

`PARITY.md` is regenerated only at the end (Phase 7), by `genparity`.

## 2. Settled decisions (owner, 2026-10-01: all as recommended)

- **F1 -- left-reduced views of rewrite rules.**  Under child-first
  traversal a rewrite whose left-hand side has a reducible proper
  subterm can never fire.  Clasimp adds, for each such rewrite, a
  certified view whose left-hand side has its arguments in child-first
  normal form.  Ambient rules are reduced by the ambient set; a
  supplied rule is reduced by the ambient set and never reduces an
  ambient rule.  Views are cached, not recomputed per call.  Rejected:
  restating affected seeds by hand (does nothing for cited rules, and
  rots when the ambient set changes).
- **F2 -- eta contraction respects abstraction-consuming rules.**  The
  child-first traversal does not contract an abstraction argument at a
  (constant, argument position) where an installed rewrite's left-hand
  side has a generic abstraction `\v. P v`.  The predicate is passed in
  the traversal policy.  Rejected: re-encoding `Collect` in the corpus
  (re-signs A6 pins); recording two shortfalls.
- **F3 -- a slice pre-empts only where the engine can resume.**  In
  FORCE, a simplification step run by a search wrapper is atomic, so it
  is charged to the invocation budget and not to the engine's slice.
- **F4 -- linarith gates before it charges.**  Defect fix; no decision
  was needed.
- **F5 -- compatible partial type instances are joined.**  Completes
  D-D10: `goal_type_instances_with` also offers the maximal unions of
  compatible partial matches, bounded by the invocation budget.
- **F6 -- a supplied rewrite outranks its ambient converse.**  An
  ambient rewrite conjunct that takes a supplied rule's right-hand side
  straight back to its left-hand side is suspended for that invocation.
  This goes beyond Isabelle (where `simp add: foo[symmetric]` loops
  against `foo`).  Rejected: dropping `EL_restricted` from the ambient
  set; accepting the typed limit and recording a shortfall.

Settled decisions are not re-opened during implementation. If evidence
shows a decision cannot be met as stated, report under section 7.
Record timing alerts under section 4.3; recording an inconclusive alert
is sufficient. An alert does not require a separate approval or delay.

## 3. Evidence

### 3.1 Root causes

| # | Cause | Goals |
|---|---|---|
| F1 | rule LHS not in child-first normal form | `set_L988_ball_imageD`, `list_L8187_list_all_Cons_iff`, `list_L8195_list_ex_Cons_iff`, `map_L776_ran_map_of_zip`, `list_L3485_upt_conv_Cons`, `list_L3506_hd_upt`, `list_L3509_tl_upt` |
| F2 | eta turns `a IN (\x. P x)` into `a IN P`; `IN_ABS` is dead | `set_L70_CollectI`, `set_L73_CollectD` |
| F3 | 500-unit normalization slice < one simp step (1000-5000); the step restarts every round while tableau/depth burn the candidates | `set_L1952_pairwise_insert`, `set_L1967_pairwise_image`, `list_L3093_list_all2_conv_all_nth` |
| F4 | `memo_budgeted_with_arith.ask` charges `1 + |context|` candidates before `cache_check` (149,441 of 149,621 on a goal with no arithmetic) | `map_L730_ran_map_upd_Some` (also needs F3) |
| F5 | each partial type match is its own instance; the rest stays `%%gen_tyvar%%` | `list_L2810_zip_map2` |
| F6 | cited `HD l = EL 0 l` against ambient `EL_restricted` (`EL 0 = HD`) | `list_L2412_hd_drop_conv_nth` |

Ablation data: F4 alone recovers only `pairwise_image`; F3 alone
recovers three of the four F3/F4 goals; both recover all four.

### 3.2 What the prototype established

With all six mechanisms (crude versions) on a scratch build: all 15
solve; Sets, List/map, Classical and Linarith are drift-free at level 2
(no goal lost or gained); the `src/auto` and `src/simp/src` selftests
are green.  Details and reproduction: `fixes_prototype/README.md`.

### 3.3 What the prototype did not establish

The implementation differs from the prototype in ways that are **not
yet validated**; the level-2 accounting gate decides each:

1. Views of *every* ambient rewrite, instead of the prototype's
   goal-relevance filter (a heuristic).  The unfiltered derivation
   yields 52 views from 2363 conjuncts
   (`fixes_prototype/results/ambient_views_unfiltered.txt`); the
   prototype only ever installed those whose constants were in the goal.
2. Views that are stable under renaming of the rule's variables only
   (drops the AC-reordered arithmetic artefacts, about 30 of the 52).
3. View derivation through the traversal's own eta policy (the
   prototype's local copy would derive `x IN P <=> P x` from `IN_ABS`
   were it not for the filter).
4. Maximal type-instance joins only, in a fixed order.
5. Converse suspension by indexed lookup on one conjunct.
6. Everything cached.

Not run at all: `bin/build -F -t`, the battery, genparity.

### 3.4 Measured unit costs (scratch build, one run, indicative)

| Operation | Cost |
|---|---|
| `clasimp_ss` re-derivation after an `srw_ss` change (baseline) | 29 ms |
| trivial `AUTO_TAC`, per call (baseline / prototype) | 7 ms / 15 ms |
| `AUTO_TAC` on a `MEM` goal, per call (baseline / prototype) | 14 ms / 162 ms |
| view derivation over the whole ambient set (2363 conjuncts) | 640 ms |
| the same without ORDER/LINARITH fragments | 610 ms |
| re-deriving the 51 rules that have a view | 22 ms |
| views of 50 supplied rewrites | 6.5 ms |
| `ss ++ rewrites` of 52 views | 0.38 ms |
| enumerating a simpset's rewrites / diff by term set | 0.02 / 1.4 ms |
| `remove_ssfrags` or `filter_rewrites` (history replay) | 14 ms |
| net-based "is any proper subterm a redex" pre-test, whole set | 60 ms + net build |

Consequence: avoid repeated full ambient-set derivation on every
simplifier call or invocation. Assess the practical effect of a
from-scratch derivation under sections 4.3 and 5.5.4; the indicative
times above do not impose a maximum acceptable tactic-call duration.

## 4. Performance contract

Avoid confirmed, material slowdowns caused by the implementation.
Wall-clock measurements vary with scheduling, GC, caches and other
jobs. Completed, correct shared-machine runs are accepted by default,
including reasonable variation above the screening references below.
The prototype measurements (section 3.4: 2x to 12x per call,
List/map 17 min -> 55 min) motivated investigating added derivation
work. These historical ratios are not rejection thresholds for new
runs; assess any confirmed, consequential implementation cost under
section 4.3.

Owner instruction, reaffirmed 2026-10-03: use available cores and RAM alongside
other jobs and accept reasonable timing variability. This section
supersedes all previous exact numerical timing gates and quiet-machine
requirements, including those quoted in historical progress reports.
Correctness, exact goal accounting and deterministic resource-budget
tests remain mandatory; these are not wall-clock comparisons.
This policy applies to every phase, ablation, full build, battery and
final report. A later instruction to be "within P1-P6" means apply the
allowances and assess any alert under section 4.3; it never reinstates
an exact-time, quiet-machine or fixed-load gate.
The allowances below screen for possible regressions; they are not
hard acceptance limits. Normal shared-machine variability is acceptable
even when it exceeds an allowance, with the assessment recorded.
Launch authorized runs as soon as there is practical capacity alongside
the other two jobs. Do not wait for ideal benchmark conditions or ask
for renewed permission because timings vary or some cores are occupied.
If a runner default or linked instruction imposes stricter conditions,
override or adjust it to this policy before running. Such a conflict is
an implementation detail to fix, not a reason to block the goal.
No timing allowance in this plan is an automatic acceptance gate.
Accept normal variability and inconclusive shared-machine results with
their evidence recorded; only a confirmed, consequential slowdown caused
by the implementation requires a performance fix. Do not require a
successful quiet rerun, matching load, narrow spread or owner waiver
to continue or finish because of timing noise.
An elapsed-time increase alone does not establish a performance failure,
even across several samples collected under contention. For example,
a 40% increase against a 30% reference may be ordinary variability;
it does not require rejection, a rerun or owner approval. Investigate
when there is evidence of a consequential implementation cost, using
the recorded results first. Establish that cause before treating the
increase as a performance failure.

Apply these decisions at launch, phase acceptance and final closure:

| Observation | Required action |
|---|---|
| Other jobs running, some cores occupied | Launch independent work with available capacity and room for the other two jobs. |
| Different load, worker count, GC behavior or timing spread | Record it; accept completed measurements. |
| Timing above a screening reference | Record an advisory alert; continue unless evidence establishes a material implementation regression. |
| Timing attribution remains inconclusive | Disclose it and continue or complete; no waiver or quiet rerun is required. |
| Actual memory pressure or sustained interference with the other jobs | Reduce new starts or worker count; preserve completed samples. |
| Correctness failure or confirmed material implementation regression | Diagnose and fix the affected mechanism. |

These rules override stricter wording in historical plans, receipts,
linked benchmark instructions and runner defaults. A scheduler may wait
for genuine resource capacity, but never for clean timing conditions.

Benchmark automation must implement this distinction directly: timing
alerts alone produce a successful comparison with advisory output, not
a failing exit status, rejected collection or blocked next phase. No
downstream wrapper may require zero alerts, a timing-review sign-off or
a numeric threshold pass. Record an unexplained timing difference as
inconclusive and proceed unless separate evidence establishes a material
implementation regression. Correctness failures, incomplete required
measurements and deterministic work-budget failures remain actionable.

Apply the same distinction inside selftests. A fixed elapsed-time
deadline or an expected ratio between preparation and tactic time is
not automatically a correctness gate. Scheduling pauses can alter both
measurements independently. Diagnose a timing-only assertion separately
from proof validity, termination and timer-boundary correctness; verify
those properties directly rather than requiring an arbitrary elapsed
ratio. Preserve the failure and its evidence, and continue independent
work. Do not dismiss a failed theorem, broken timeout mechanism or
incorrect timer boundary as variability. Any needed timing-test repair
must preserve these semantic checks and allow shared-machine execution.
At phase acceptance and final closure, a selftest failure caused solely
by an elapsed-time assertion follows this timing policy. It does not
become a correctness failure merely because the executable exits
nonzero. Record the assertion and directly verify the affected semantic
property before accepting the timing-only failure. If contention causes
a theorem attempt to time out, its proof outcome is unestablished,
not an engine failure: retry that affected check with adequate execution
time and headroom. Do not waive proof validity or deterministic budgets.

### 4.1 Baseline (Phase 0, before any engine edit)

Measured at `6e63d7e83` using the concurrent protocol. The existing raw
baseline is retained in `.agent-files/fixes_perf/baseline/`.

For every collection, build, selftest and final battery:

- Run on the shared machine; do not wait for other jobs to finish or
  require a low load average, idle cores, zero background activity or
  a particular timing spread. Leave the other two jobs untouched.
- Parallelize independent work using available CPU and memory. On this
  32-core, 124 GB machine, up to 28 workers is the established starting
  configuration when the other jobs are lightly loaded. Adjust worker
  count to their actual CPU use and available memory, leaving capacity
  for their observed demand and growth. Some occupied cores are not a
  reason to run serially or postpone the whole collection.
  Use practical parallelism across both independent runs and build
  workers, accounting for their combined demand. Neither 28 workers
  nor a fixed number of free cores is a prerequisite or a requirement.
  The aim is the greatest useful concurrency that leaves room for the
  other two jobs. Account for actual runnable CPU demand, not merely the
  presence or count of other processes; increase concurrency when there
  is room and reduce it when sustained contention affects those jobs.
  Use remaining capacity immediately when some cores are occupied;
  do not reserve an entire idle machine for a collection. Sharing cores
  through normal scheduling is acceptable. No exclusive CPU allocation,
  affinity, frequency setting or disabled background service is required.
  Do not subtract an entire job's nominal core allocation when its actual
  demand is lower, or serialize independent runs solely for cleaner times.
  Refill available worker slots as individual runs finish instead of
  waiting for an entire batch. The presence of a long-running measurement
  does not prevent other independent measurements from starting. Respect
  shared-output dependencies and the combined demand of nested build
  workers when doing so.
  Where repetitions otherwise share writable outputs, use isolated
  working/output directories when the harness supports them without
  changing its inputs. Serialize only the actual conflicting writes or
  dependent operations; do not use shared-machine timing noise as a
  reason to serialize independent work.
- Keep enough memory for the other jobs and avoid sustained swapping.
  Start with an available-memory reserve of 24576 MB; adjust it to the
  other jobs' observed needs rather than treating 24 GB as a fixed
  benchmark condition. Heap/RSS caps are per-process bounds, not
  reservations: do not multiply every
  process's maximum heap and require that much idle RAM before running.
  If headroom tightens, reduce active workers or pause new starts;
  resume when capacity returns without requiring a quiet machine.
  The reserve is a scheduling target, not a correctness or timing gate.
  Brief fluctuations around it do not by themselves invalidate samples
  or justify stopping every running job.
- Bound each run with a timeout, heap cap and RSS guard; record worker
  count, memory reserve and coexisting load. Use `--allow-concurrent`
  with the collector. Serialize only genuine dependencies or jobs that
  write the same artifacts. Do not edit measured sources during runs.
  The collector defaults to shared-machine mode. Foreign processes and
  timing spread are recorded without rejecting the measurement.
  A wall-clock timeout or memory guard bounds execution; neither is
  evidence of an engine regression by itself. Diagnose the interruption
  and adapt headroom or the outer runner limit before retrying. Keep
  the theorem workload and deterministic tactic work budgets unchanged.
  Set watchdog limits generously for concurrent execution. A watchdog
  is operational protection, not a required benchmark completion time;
  its fixed value must not silently reinstate a strict timing gate.
  An outer runner or observation timeout is not an engine cutoff. A
  live run continues through observation timeouts; follow its existing
  handle rather than starting a duplicate run. For a terminated run,
  keep its receipt and increase the operational limit when warranted.
  Do not derive watchdogs from a screening percentage or require every
  repetition to finish within the stored baseline's elapsed time. An
  operational interruption calls for diagnosis and adequate execution
  resources, not a conclusion that the engine became slower.
- Keep workload, inputs, timer boundaries and measurement counts
  comparable. Worker counts and background load need not match the
  baseline exactly; record differences and investigate them only when
  needed to explain a timing alert. Resource settings may adapt to
  capacity; a limit-hit run is rerun with adequate resources rather
  than used as a timing sample.
  An interrupted run remains in the raw record; its interruption does
  not invalidate completed measurements from the same collection.

The standard collection command is:

```sh
python3 .agent-files/fixes_perf/collect.py PHASE \
  --allow-concurrent --jobs 28 --reserve-mb 24576
```

Replace `PHASE` with the collection name. Adjust workers and reserve to
observed demand; these values are starting settings, not mandatory
conditions. Concurrent mode is the default; the explicit flag documents
that policy. Record actual settings and any contention in the report.
The completed baseline need
not be launched again to obtain quieter or more uniform timings.

- **M1 invocation floor.**  A probe script (extend
  `fixes_prototype/probes/derivecost.sml`) timing, over 100 calls each:
  trivial `AUTO_TAC`; `AUTO_TAC` on a list-membership goal;
  `FORCE_TAC`, `CLARSIMP_TAC` and `asm_full_simp` on small goals; each
  of those again with 50 supplied rewrites; and the explicit-simpset
  entry points (`CS_AUTO_TAC`, `asm_full_simp ss`) with a filtered
  simpset.  Five repetitions.
- **M2 first call.**  The first `AUTO_TAC` and the first `asm_full_simp`
  in a fresh process, after the benchmark libraries are loaded.  Five
  fresh processes.
- **M3 ambient change.**  `augment_srw_ss` with one rewrite, then the
  next `clasimp_ss ()` and the next tactic call; also with a fragment
  carrying a conversion.  Five repetitions.
- **M4 corpus, per goal.**  Level 2, one process per family
  (Sets, List/map, Classical, Linarith), `HOLBENCHNOBATTERY=1`,
  `HOLBENCHDIAGNOSTICS=<file>`: outcome, elapsed time and search
  statistics of every goal. Three repetitions; independent families
  and repetitions run concurrently when capacity permits.
- **M5 selftests.**  Wall time of each `src/auto/*/selftest.exe`, of
  `src/simp/src/selftest.exe`, and of
  `bin/build -t --seq=tools/sequences/upto-auto`.  Three repetitions of
  the selftests; one of the sequence.

### 4.2 Correctness gates and timing screening references

Use comparable hardware and the same workloads, with the planned
repetition counts above; the shared machine is suitable while other
jobs run. Do not require identical scheduling, cache state, GC behavior,
worker count or background load between baseline and candidate runs.
For each comparison, `B` is the slowest stored baseline repetition of
that metric. The advisory reference is `B + max(relative allowance * B,
absolute allowance)`. Compare the new median to this reference; an isolated
slow repetition is not a failure. These are practical noise allowances,
not statistical confidence intervals or claims that timings are exact.
The repetition counts are finite sampling plans, not a requirement to
reach a target spread, confidence interval or stable machine load.
Apply the allowances to medians, not as deadlines for every repetition.
There is no required maximum variance, coefficient of variation or
agreement between individual baseline and candidate samples. Do not
exclude a completed sample merely because it ran alongside other jobs.
The percentages below are screening references, not upper bounds on
acceptable machine noise. Larger variations can be accepted under
section 4.3. Crossing a reference does not itself require more runs;
existing scheduling, GC or work-counter evidence may settle the alert.

| Check | Relative screening reference | Absolute screening reference |
|---|---:|---:|
| P1, M1 invocation probes | 30% | 1 ms per call (100 ms per 100 calls) |
| P1, M3 steps with B < 1 ms | 30% | 100 microseconds per step |
| P1, other M3 steps | 30% | 5 ms per step |
| P2, M2 first call | 30% | 10 ms |
| P3, M4 family sum | 25% | 1 s |
| P4, M4 individual solved goal | 50% | 100 ms |
| P6, M5 selftest or cached build | 30% | 5 s |

These wider references accommodate shared-machine measurements; they
still do not cap acceptable variability. They replace the earlier
10-25% references and microsecond-scale floors. Preserve old reports as
historical evidence and use the revised policy for new assessments.

- **P1/P2.** Normalize batch timings to the operation count when
  applying absolute allowances. Microsecond-scale setup measurements
  must not block on one or a few timer ticks.
- **P3.** As before, compare the sum of per-goal medians over goals
  solved at baseline to the largest baseline family sum plus its
  allowance. A family sum does not replace the per-goal assessment.
- **P4.** Every goal solved at baseline must still solve. A new timeout
  requires diagnosis: shared-machine resource contention is rerun with
  adequate headroom or an adjusted outer execution timeout. Repeated
  timeouts alone do not establish an engine regression; blocking needs
  evidence attributable to the implementation under adequate resources.
  Deterministic tactic work budgets and theorem inputs stay unchanged.
- **P5.** Every expected recovered goal must solve; report all times.
  The 3 s median reference (a tenth of the 30 s budget) is performance
  guidance, not a pass/fail deadline. A median above it is assessed
  under section 4.3; shared-machine variation alone does not block.
- **P6.** Compare median wall time after subtracting measured time of
  new checks, when available; otherwise report the total conservatively.
  Separate cached builds from rebuilding changed sources. The initial
  compile and mandatory full build must pass, but have no wall-time
  gate against a cached baseline build.
- **P7.** List and explain changes in work counters. An unexplained
  work change still requires investigation; it is not timing noise.

### 4.3 Assessing a timing alert

A value inside its reference needs no further timing review. A value
outside is a recorded alert, not a failed gate or a mandatory diagnostic
run. Assess a concrete performance concern using existing profiles,
traces, CPU/GC readings and work counters first. Continue independent
implementation while investigating; no perfectly silent rerun is needed.
High spread, an isolated slow sample or a different worker count is
acceptable. No maximum spread or minimum number of idle cores applies.
Do not require CPU time, GC time or work counters to match exactly as a
substitute for a wall-time gate. Use them to explain a concrete concern;
ordinary changes in scheduling and collection behavior remain acceptable.

Only a concrete concern about consequential implementation cost warrants
a targeted comparison; crossing a screening reference or being unable
to explain timing variability does not require one. If a comparison
would help resolve that concern, compare the affected workload on
unchanged baseline and changed sources in separate checkouts or
sequential builds, with adequate resource headroom. Use 3-5 fresh
samples per version when useful to establish attribution, alternating
order where practical; existing profiles or work counters may suffice.
Keep background
jobs running and record their load. Repeat only the affected measurements,
not the whole collection. Do not rerun until a lucky sample passes.
One targeted comparison batch is normally sufficient. If contention
still prevents attribution, record an inconclusive alert and continue;
do not repeat collections indefinitely to prove an absence of slowdown.
Additional runs need a concrete unresolved implementation concern or
new evidence, not merely a wide timing spread.

Classify and document the result:

- **Ordinary variability:** within the allowance, or an excess explained
  by contention, GC or setup variation. Existing evidence is sufficient;
  a targeted rerun is optional, not a condition of acceptance. Accept it
  and continue without asking again.
  No statistical significance test or confidence-interval target is
  required to accept these shared-machine measurements.
- **Inconclusive shared-machine timing:** retain the alert and its
  evidence and continue implementation. Review the recorded evidence at
  closure; no extra measurements are required solely to clear the alert.
  Completion may include a disclosed alert with inconclusive attribution;
  proving timing equality or eliminating background load is unnecessary.
  Environmental noise alone must not leave the goal blocked.
  A timing alert whose attribution remains inconclusive after the
  targeted comparison does not become a confirmed regression by default
  and does not require an owner waiver to continue or complete the plan.
- **Negligible absolute overhead:** report and accept a small measured
  setup cost when its effect on invocation, cold-call and throughput
  measurements is immaterial. A large percentage on a microsecond
  operation alone is not a material regression and needs no owner waiver.
- **Confirmed material regression:** a slowdown attributable to the
  change and consequential for calls or overall throughput, supported
  by implementation evidence or a targeted comparison with adequate
  resources. Repeated noisy elapsed times alone do not establish this.
  Increased CPU/work supports attribution, but repeatable elapsed cost
  also counts (for example, new blocking or I/O). Fix the mechanism and
  re-measure; if it cannot be fixed within scope, report under section 7.

All samples, old exact-limit reports and the immutable baseline remain
available. Record the new policy in revised reports; implement these
allowances and separate timing alerts from correctness failures in the
comparison tool. Do not change corpus inputs, timer boundaries or work
budgets to hide a regression, discard unfavorable samples, replace the
baseline with changed sources, or introduce relevance/size heuristics.

## 5. Phases

Order: cheapest and most independent first; F2 before F1 (view
derivation needs the eta policy); F1 before F6 (shares the rule index).
Each phase ends with correctness gates green and timing results assessed
under section 4, with no confirmed material regression, and an entry in
`.agent-files/PROGRESS_fixes.md` (diagnosis, change, evidence, numbers).
Each phase is one commit candidate; commit only when the owner asks.

Common to every phase:

- Tests first: the regression test is written and seen to fail at the
  phase's starting point, then pass.  After the fix, ablate it (remove
  the mechanism at its one shared definition, confirm the test and the
  phase's goals go red, restore, confirm the marker is gone, re-run to
  green).
- Tests use fresh opaque constants and locally proved rules, never a
  corpus statement or name.  Successes go through `Tactical.VALID`;
  no theory, simpset or claset state is left behind.
- Verification: the edited directory's `selftest.exe`;
  `bin/build -t --seq=tools/sequences/upto-auto` (level 1 stays green
  throughout); level 2 per family; P1-P7. Correctness and exact goal
  accounting are gates; timing follows section 4's screening and
  acceptance policy, including timing-only assertions within selftests.
  "Green" here means semantic checks pass; an accepted timing-only
  assertion is disclosed rather than turned into a phase blocker.
  After any edit under
  `src/simp/src`: `bin/build -F -t` as well.
- Level-2 accounting is red until Phase 6.  The gate for an
  intermediate phase is exact: the drift set equals the previous drift
  set minus the goals the phase is expected to recover (below).  A goal
  outside the 15 that changes proof behaviour in either direction
  requires diagnosis. Contention-induced timeouts and resource guard
  interruptions are assessed and rerun under section 4, rather than
  immediately classified as engine regressions. A confirmed unexpected
  proof-behaviour change must be resolved before accepting the phase.
- Style: no tabs, no trailing whitespace, < 80 columns, Moscow-ML
  compatible SML, comments one compact sentence per non-obvious fact.
  `rules/` must not depend on `src/simp`.
- Never edit sources while a build or selftest of this tree is running.

Expected recovery (a prediction from ablations; the accounting is the
assertion):

| After phase | Recovered | Still red |
|---|---|---|
| 1 (F4) | `pairwise_image` | 14 |
| 2 (F3) | `pairwise_insert`, `list_all2_conv_all_nth`, `ran_map_upd_Some` | 11 |
| 3 (F5) | `zip_map2` | 10 |
| 4 (F2) | `CollectI`, `CollectD` | 8 |
| 5 (F1) | the seven F1 goals | 1 |
| 6 (F6) | `hd_drop_conv_nth` | 0 |

### 5.0 Phase 0 -- baseline and tooling

1. Confirm the baseline: level 2 reproduces exactly the 15-goal drift
   (5 in Sets, 10 in List/map); Classical and Linarith drift-free.
2. Write the M1-M3 probe script and a small script that turns the
   `HOLBENCHDIAGNOSTICS` files into a per-goal table and evaluates
   P3-P5 and P7 against the stored baseline.  Both live in
   `.agent-files/fixes_perf/`; neither is committed to the repository.
3. Record M1-M5 and the spread of the five M1 repetitions. Any spread
   is an observation, not a quiet-machine or repeat-until-stable gate.
   Apply section 4's shared-machine policy and timing allowances in
   every subsequent phase. Do not recollect the completed baseline
   solely because the owner has revised the acceptance policy.

No engine file changes in this phase.

### 5.1 Phase 1 -- F4: linarith gates before it charges

`src/auto/linarith/linarithLib.sml`, `memo_budgeted_with_arith`.
`ask` charges candidates and then consults the cache, whose
`cache_check` is the applicability gate; the unbudgeted
`cached_with_arith` gates first.  Make the budgeted path decline on
`not (cache_check tm)` before any charge, so both paths have one order:
gate, then charge, then work.

Tests (`linarith/selftest.sml`): on a term outside the arithmetic
fragment, in a context of many assumptions, the budgeted reducer
declines and the budget's candidate usage is unchanged (the order
fragment already behaves so; assert both).  On an arithmetic atom the
charge and the answer are as before.

Docs: `RESOURCE_BUDGETS.md`, linarith item -- charges follow the
applicability gate.

Performance: strictly less work; P1-P7 must still be measured.

### 5.2 Phase 2 -- F3: atomic simp steps are charged to the invocation

`src/auto/clasimp/clasimpLib.sml`, `force_search`.  The first-best and
depth engines build their claset with
`add_simp_wrapper_with (charge_normalization <slice>)`.  A wrapper's
simplification step cannot resume, so a slice smaller than the step
aborts it and the next turn starts it again; the doubling only helps
after the other engines have spent the candidate budget.

Change: the wrappers charge the invocation budget
(`charge_normalization budget`).  The slices keep pre-empting at the
checkpoints that can resume (heap selections, expansions, replay).
The invocation's normalization limit still bounds every step, and
`LimitReached` from it still ends the invocation with a typed cutoff.
Check for the same pattern at every other `searchBudget.child` site in
`src/auto` (grep; aesop and blast adapters) and report what is found;
fix only wrappers that run a non-resumable step against a slice.

Tests (`clasimp/selftest.sml`), with opaque predicates:

- a FORCE goal whose wrapper simplification costs more than the
  normalization slice of a small explicit schedule: solved, and the
  step runs once (count calls through the charge callback or a counting
  rewrite), where before it was restarted every round;
- a wrapper step that exceeds the *invocation* normalization limit
  still yields `LimitReached`, not a hang and not a plain failure;
- scheduler order and yields of the existing `forceScheduler` tests are
  unchanged.

Docs: `RESOURCE_BUDGETS.md`, FORCE paragraph and the "bounded child
turns" sentence -- a turn's slice covers resumable work; atomic steps
inside a turn charge the invocation only.

### 5.3 Phase 3 -- F5: joins of compatible partial type instances

`src/auto/rules/clasetLib.sml`, `goal_type_instances_with`.  Each site
match yields a partial type substitution and becomes an instance with
the unmatched variables freshened.  A use that needs two sites to agree
has no instance.

Change: after the existing instances, add the instances of the
**maximal** unions of pairwise-compatible partial substitutions
(compatible: equal residues on every shared redex).  Maximal unions
suffice: a variable no site binds matches nothing in the goal.

- Existing instances keep their order and are all retained; joins are
  appended in a deterministic order (by position of their first
  component, then the next).  A join equal to an existing instance is
  not repeated.
- Every compatibility test charges one candidate to the caller's
  `charge`; every admitted join charges as the existing instances do.
  The budget is the bound, as elsewhere; `LimitReached` propagates.
- No join when there is one partial substitution or none: the common
  path does no new work beyond a length test.

Tests (`rules/selftest.sml`): a fact with three type variables and two
goal sites binding disjoint variables gets the joined instance; two
sites with conflicting bindings do not join; three mutually compatible
sites give one maximal join, not seven unions; bound-variable renaming
of the fact gives the same instances; a tiny budget yields the typed
limit.  The observable order of the pre-existing instances is asserted
unchanged.

Docs: `RESOURCE_BUDGETS.md` (literal fact insertion item);
`NORMALIZATION_CONTRACT.md` "fact and rule views" row.

### 5.4 Phase 4 -- F2: eta policy

Files: `src/simp/src/Traverse.{sig,sml}`, `simpLib.{sig,sml}`,
`src/simp/src/selftest.sml`, `src/auto/clasimp/clasimpLib.sml`,
`clasimp/selftest.sml`.

1. `Traverse`: the child-first policy carries a record instead of a
   bare callback:
   `ChildFirst of {charge : unit -> unit,
   keep_abstraction : term -> bool}`.
   `eta_argument` takes the predicate and leaves the abstraction
   argument of an application alone when the predicate holds for that
   application (in addition to the existing exclusion of the logical
   binders).  No global state.  `ParentFirst` is untouched, so ordinary
   HOL4 simplification is byte-for-byte as before.
2. `simpLib`: `SIMP_CONV_CHILD_FIRST`,
   `GEN_GLOBAL_SIMP_TAC_CHILD_FIRST` and the child-first `gen_simp_tac`
   variant take the record.  Keep a one-line constructor for callers
   that only charge.  These entry points have no users outside
   `src/simp/src` and `src/auto/clasimp` (checked by `git grep`).
3. `clasimp`: the predicate is derived from the rewrites in force --
   the working simpset's and the supplied ones.  A position is a pair
   (constant, argument index) such that some rewrite conjunct's
   left-hand side contains that constant applied with, at that index,
   an abstraction `\v. P v` whose body is a pattern variable of the
   rule applied to the bound variable alone.  The predicate is a set
   lookup on the application's head constant and arity; it is consulted
   only where the argument is an abstraction.
   Use kernel constant identities, since a restored context may reuse
   a qualified name for a different constant.
   The position set of the ambient simpset is part of the cached
   derived value (section 5.5.3); the supplied rewrites' positions are
   computed once per invocation by a syntactic scan.  One policy value
   is built per invocation and shared by every child-first call of that
   invocation, including view derivation in Phase 5.

Honest scope: in today's ambient set the criterion selects exactly one
position, the second argument of `bool$IN`, from `IN_ABS`.  The test
suite therefore also exercises a second, unrelated client.

Tests:

- `src/simp/src/selftest.sml`: with a predicate keeping a fresh
  constant's argument, the abstraction survives and a rule with the
  generic abstraction fires; with the constant predicate `false` the
  existing child-first tests give their current results; logical
  binders are unaffected either way.
- `clasimp/selftest.sml`: for a fresh constant `c` and a locally proved
  rule `c (\v. P v) x = ...`, `asm_full_simp` rewrites an instance whose
  abstraction is an eta-redex; without the rule installed the argument
  is contracted exactly as today; `x IN (\y. P y)` normalises to `P x`
  and an already contracted `x IN P` is left alone.

Docs: `Traverse.sig` and `simpLib.sig` comments;
`NORMALIZATION_CONTRACT.md` -- first row of the pass table and the
"approved D2 API" paragraph (the abstraction policy now has a
rule-derived exception).

Gates: as common, plus `bin/build -F -t` (the simplifier changed).

### 5.5 Phase 5 -- F1: left-reduced views

#### 5.5.1 Definition

For a rewrite conjunct `prem ==> (l = r)` (after `SPEC_ALL`), with
`prem` assumed, let `l'` be `l` with its arguments eta-contracted per
the invocation's policy and each argument (or the body, where `l` is an
abstraction) replaced by its child-first normal form under the
*ambient* simpset in force, using the same traversal policy as the goal
traversal.  The root is never rewritten.  The view is the theorem
`prem ==> (l' = r)`, proved from the rule and the normalisation
theorem.  There is no view when any of these holds:

- `l'` is alpha-equivalent to `l` (nothing to do) or to `r`;
- the child-first normal form of `r` is alpha-equivalent to `l'` (the
  rule is already joinable; the view would close a cycle);
- the view is not stable under renaming of the rule's variables: derive
  it a second time with the variables renamed in the opposite order and
  require the same result up to that renaming (ordered rewriting makes
  a "view" a property of the variable names, not of the rule);
- the derivation reaches its own normalization limit, or the result has
  hypotheses.

The original rule always stays installed.  A view carries its source's
theorem name, so every by-name mechanism (`Excl`, exclusion history)
removes the two together.

#### 5.5.2 Which simpset reduces what

- An ambient rule's view is derived against the ambient simpset the
  invocation is given -- after whatever the caller removed from it.
  The benchmark harness filters the simpset before calling the tactic,
  so rule A1 holds by construction: a view exists only for a rewrite
  that is still present, and no view is derived with a removed rewrite.
- A supplied rule's view is derived against the same ambient simpset,
  not against the other supplied rules, and supplied rules never reduce
  an ambient rule (reducing by them regressed
  `list_L5008_Ball_set_replicate`: it revived an ambient rule the
  supplied one leaves dead).
- Both derivations use the same effective abstraction policy: surviving
  ambient positions plus supplied positions. Adding a supplied consumer
  can change ambient views without adding a supplied reducer. Cache that
  adjustment separately from the original ambient table, including the
  policy after any converse suspension.
- `clasimp_ss ()` itself is unchanged and contains no views; ordinary
  HOL4 simplification with it behaves as before.  Views exist only in
  the working simpset of a clasimp invocation.

#### 5.5.3 Caching -- required structure

Nothing below may be recomputed per simplifier call.

1. **Ambient view table**, a value derived with the stateful simpset
   through `BasicProvers.make_simpset_derived_value`. The hook passes
   the fixed initialization seed, so a bounded memo in clasimp must
   retain previous tables and locate one by simpset/source identity.
   Per rewrite conjunct: the view, if any; the rejection reason when
   absent; the terms visited while normalizing its LHS, RHS, premises
   and renamed counterpart (its footprint); its abstraction positions
   (Phase 4). Plus an index from head constant to the conjuncts whose
   inputs or footprints contain that head. Use kernel identities.
2. **Incremental update** when the ambient simpset changes: align the
   new rewrite list with the previous one (a pointer walk; the history
   is append-mostly).  For added rewrites: derive their own entries,
   and re-derive only the entries whose inputs or footprint
   contains the head constant of an added left-hand side.  For removed
   rewrites: an entry whose indexed pre-test proves no reducer can touch
   a proper argument can stay when its traversal policy is unchanged.
   An attempted normalization that leaves the LHS unchanged is not
   that proof: failed conditional work can become successful after a
   blocking reducer is removed. Retain that rejection separately.
   A missing view rejected for
   joinability, renaming instability or a derivation limit can become
   valid after removal; re-derive affected rejected entries as well as
   accepted views. A removed reducer matters when its left-hand side
   matches a term in the entry's footprint. Changes to abstraction
   positions also invalidate affected entries, or force a rebuild.
   A fragment that adds a keyless conversion, a decision
   procedure, a congruence or an AC pair forces a full rebuild; a keyed
   conversion is treated like a rewrite on its key.
   Existing opaque decision procedures receive added raw rewrites as
   context. Changed priming can affect answers without a matching head
   in the visited terms; conservatively rebuild for such context changes
   unless their complete dependencies can be observed. A from-scratch
   comparison must verify this case too. Do not remove the procedures
   or assume that their query head captures their context dependencies.
   The footprint needs every term visited, including unchanged terms
   and failed conditional attempts. Observing only successful rewrite
   theorems is insufficient. If the charge callback cannot supply the
   terms, add a traversal observer or conservatively retain a complete
   dependency inventory; correctness takes precedence over reuse.
3. **Working simpset.**  The cached decision base
   (`clasimp_decision_base`) gains the views as one named fragment, so
   the default path of the public tactics pays nothing per invocation.
   `budgeted_decisions ss` for an explicit simpset first tests pointer
   equality with the derived simpset and takes the cached base (today
   it replays the history every time); otherwise it derives the table
   for that simpset from the cached one by the same alignment and
   update rules, memoised on the simpset's identity.
4. **Supplied rewrites.**  Views and abstraction positions of the
   supplied theorems are computed once per invocation, where the
   argument list is bound, and handed to every nested consumer
   (mutual fixpoint, search wrappers, cascade, transport).  Marker
   theorems (`Excl`, `SF`, `Cong`, ...) are skipped.  A bounded memo
   keyed on the table generation, theorem identity and effective
   abstraction-position policy avoids re-deriving the same citation
   under the same policy; another supplied rule can change that policy.
   A memo hit replays the recorded normalization charge, so budget usage
   does not depend on cache state. Bind the original compiled occurrences
   before an initial simplification pass and retain them in every nested
   consumer. Deferred views attach to those occurrences without adding
   fresh original rules or reviving an exhausted Once/Ntimes allowance.
5. Derivation of a supplied rule's view charges the invocation's
   normalization budget through the shared callback.  The ambient
   table is simpset derivation, like `derive_clasimp_ss`, and is not
   charged to an invocation.

Exactness test (mandatory, in `clasimp/selftest.sml`): over a scripted
sequence of simpset edits (add a reducing rule, add an unrelated rule,
remove a rule, add a conversion, filter by predicate), the incremental
table equals a from-scratch derivation after every step. Include removal
that turns a joinable rejection into a valid view, and addition that
makes an accepted view joinable through an initially unchanged RHS.

#### 5.5.4 The from-scratch derivation -- main performance risk

Deriving the table with no previous value costs about 0.6 s in the
prototype's form (section 3.4), and a pre-test does not make it free.
An eager implementation pays this once per process, on the first clasimp
call. These indicative timings motivate checking the added work and its
practical effect; neither 0.6 s nor P2's reference is an automatic gate.
Treat added cold cost as material only with attribution and consequential
impact under section 4.3; ordinary timing variation is accepted.

Work this first within the phase, before anything is built on the
table:

1. Implement the derivation with an indexed pre-test (derive only rules
   with a proper subterm some reducer can touch) and with the
   simplifier set-up hoisted out of the per-rule loop.  Measure M2.
2. Assess M2 under section 4.3. Proceed when there is no confirmed
   material regression, including when an allowance is exceeded by
   ordinary variability or the timing evidence remains inconclusive.
3. If a material cold-call regression is confirmed, report the numbers
   before committing to the table architecture, together with
   these options, which are the owner's to choose between: (a) accept a
   stated one-time cost per process; (b) persist the table for the
   shipped ambient set at build time and update it incrementally at
   load; (c) derive the ambient table only when an invocation leaves
   work open, as the existing claset rule-view transport does.  Do not
   pick one silently and do not fall back to a relevance filter. This
   decision concerns confirmed added cost, not ordinary timing noise.

Experiment, 2026-10-02: the indexed, prepared implementation retains
the complete ambient set and produces 39 certified candidates with
267527 normalization charges in every run. Five fresh controls and
five eager candidates per entry ran concurrently on the shared machine.
Median AUTO cold time is 26.915 ms control versus 815.393 ms candidate;
median asm time is 17.482 ms versus 801.575 ms. Added derivation costs
about 0.79 s per process, consistently across all ten candidate runs.
This is measured added work, not a quietness/spread acceptance issue.
The owner approved option (c) on 2026-10-03: derive the ambient table only
when an invocation leaves work open. Public tactics preserve completed raw
proofs and continue residual goals with views under the same invocation
budget, context and remaining Once/Ntimes quotas. The qualified candidate
is now integrated; final-tree verification remains required. Raw samples, source hashes and assessment are in
`.agent-files/fixes_perf/phase5-prepared/cold-cost-assessment.json`.

#### 5.5.5 Tests

`clasimp/selftest.sml`, all with fresh constants and local theorems:

- a rule whose guard is rewritten by another installed rule fires
  through its view (the bounded-quantifier shape), and does not fire
  with views ablated;
- a supplied rule whose left-hand side contains an eta-expanded
  argument fires on the contracted term;
- a supplied rule whose left-hand side an *ambient* rule reduces gets a
  view; an ambient rule whose left-hand side only a *supplied* rule
  reduces gets none;
- `Excl` of the source removes the view; a simpset from which the
  source was filtered has no view of it and no view derived with it;
- no view for: a rule with a normal left-hand side; a joinable rule; an
  AC-reordering artefact (renaming-unstable); `IN_ABS`-like rules whose
  abstraction the policy keeps;
- conditional rules: the premises are assumed during derivation and
  re-attached to the view;
- cyclic or expanding ambient rules: derivation stops at its limit and
  yields no view, without affecting the invocation;
- budget determinism: the same invocation charges the same amount with
  a cold and a warm memo;
- the exactness test of 5.5.3.

`src/simp/src/selftest.sml` if a traversal observer is added.

#### 5.5.6 Documentation

`NORMALIZATION_CONTRACT.md`: a new row in the pass table (rewrite
views: input, traversal, consumers); contract item 2 gains "a rewrite
is offered in the form its left-hand side takes under child-first
normalisation"; the "fact and rule views" row cross-references it.
`RESOURCE_BUDGETS.md`: what view derivation charges and what it does
not.  Signature comments for anything exported.

Gates: as common; `bin/build -F -t` if `src/simp/src` changed.  This
phase is the one most likely to move goals outside the 15 (section
3.3, items 1-3): read the whole per-goal table, not only the drift
line.

### 5.6 Phase 6 -- F6: supplied rewrite outranks its ambient converse

`src/auto/clasimp/clasimpLib.sml`.  Rule: for a supplied rewrite
conjunct `l = r`, an unconditional ambient rewrite conjunct `c` is its
converse when one parallel application of `c` to `r`
(`ONCE_DEPTH_CONV (REWR_CONV c)`) gives a term alpha-equivalent to `l`.
A converse is suspended for the invocation; the other conjuncts of its
theorem stay, under the same name; its views go with it and views
derived with it are re-derived (the removal rule of 5.5.3).

- Candidates come from a conservative native LHS term net, retaining
  variable and abstraction patterns and filtering incompatible root
  types. Shared RHS subtree inventories prune only branches where a
  source cannot match. The exact predicate remains the kernel's one
  parallel rewrite; detection does no work when nothing is supplied. Results are memoised with the supplied rule's views, using
  the same theorem-identity/policy key and charge replay. Detection keys
  the input table generation; views key the post-suspension generation,
  since another supplied converse can remove their ambient reducer.
  Supplied conditions remain attached; only ambient converses must be
  unconditional.
  Before a first pass, cache that native inventory independently of the
  view table so detection does not force view construction. This staged
  detector keys its native inventory generation; the late view stage
  retains its suspensions, compiled originals and invocation callback
  without repeating detection. This supports each construction option in
  section 5.5.4 without choosing public view placement prematurely.
- Only an invocation that actually has a converse rebuilds its working
  simpset; that invocation would otherwise run to its normalization
  limit, so this is not a cost on any working path. Measure in M1 an
  invocation with 50 supplied rewrites and no converse. Report P1 as
  advisory timing evidence under section 4; no numerical timing pass is
  required. Verify directly that the working simpset is not rebuilt when
  no converse is present.
- Longer cycles are untouched: contract item 7's typed limit remains
  the outcome.  State that boundary in the contract.
- No warning to the user; a `clasimp` trace line at level 1 names the
  suspended conjunct.

Tests: `GSYM` of an installed rewrite, supplied, now terminates and
rewrites with the supplied orientation, where before it reached the
limit; a multi-conjunct ambient theorem loses only the offending
conjunct; a conditional ambient rewrite is not suspended; a two-step
cycle still ends in the typed limit; the suspension does not outlive
the invocation (the next call with no arguments sees the ambient rule);
`Excl` of the ambient rule plus the supplied converse behaves as
before.

Docs: `NORMALIZATION_CONTRACT.md` items 2 (the precedence, stated) and
7 (what remains a typed limit).

### 5.7 Phase 7 -- closure

1. All correctness gates and timing assessments on the final tree:
   `upto-auto` with selftests,
   `bin/build -F -t`, level 2 per family with the battery, P1-P7.
   Level 2 must report no drift for all four families. Classify timing
   alerts using section 4.3 and include accepted variability in the
   report. Timing alerts need not all disappear or fall below their
   screening thresholds. Disclose inconclusive environment-only alerts;
   concrete evidence of a material regression must be
   resolved before completion. Full builds and the battery use the
   shared-machine resource policy in section 4.1.
   The same policy applies to timing assertions inside the battery and
   selftests: report accepted timing-only failures with the direct
   semantic verification; no elapsed deadline or ratio is a substitute
   for correctness. A completed collection needs no quieter rerun.
   Finish timing assessment from the recorded finite sample set. Neither
   an advisory alert nor inability to attribute shared-machine noise
   creates an extra closure gate; do not require additional repetitions,
   a timing sign-off or an owner's variability waiver.
2. Ablate each of the six mechanisms once more on the final tree and
   confirm its independent fresh semantic regression goes red; restore
   and verify it goes green. Record the full corpus dependency matrix,
   including overlap, compensation and observations outside the 15.
   The complete implementation must recover all 15 and preserve the
   remaining corpus accounting. The phase table records cumulative
   recovery, not an exclusive final dependency partition. This criterion
   was approved by the owner on 2026-10-03 after the faithful combined-engine
   ablations demonstrated overlapping dependencies.
3. `h4pedant` on the edited *directories*; `git diff --stat
   origin/develop -- examples/` is empty.
4. Regenerate `PARITY.md` with `genparity` (bounded: timeout, heap cap,
   RSS guard; several hours) and check its counts against the per-family
   runs.  Update `GENERALIZATION_EVIDENCE.md` if it cites the affected
   mechanisms.
5. Re-read every comment and document sentence that mentions slices,
   eta contraction, fact views, type instances or cyclic rules for
   statements this work made false (normalise whitespace before
   grepping).
6. Report to the owner: per-phase numbers, the final performance table
   against baseline, anything outside the 15 that was examined.

## 6. Invariants

1. Every success reconstructs a kernel theorem; views and suspended
   rules are ordinary theorems and simpset edits, nothing is trusted.
2. Ordinary HOL4 simplification (`ParentFirst`, `srw_ss`, `clasimp_ss`
   used with `SIMP_TAC`) is unchanged.
3. No mechanism reads a goal's name, a corpus identifier, or a specific
   library theorem.  `IN_ABS` and `EL_restricted` appear in tests'
   motivation only, never in engine code.
4. Removing a rewrite removes everything derived from it.
5. Budget usage of an invocation is a function of the invocation, not
   of cache state or of earlier invocations.
6. Observable claset behaviour is preserved: `rules_of` contents and
   order, wrapper lists, candidate-query sequences, existing warnings.
7. Bound-variable and pattern-variable renaming of a rule changes
   neither its views nor its type instances.

## 7. Stop conditions

Stop the affected work and report to the owner, with the evidence, when:

- a confirmed material performance regression cannot be fixed within
  scope (section 4.3), including actual added cold cost for the view
  table (section 5.5.4); a timing alert alone is not a stop condition;
- a goal outside the 15 is lost at level 2, or one is gained (a gain is
  a harness failure until its record is removed, and must first be
  shown not to come from a leak); diagnose shared-machine timeouts
  under section 4 before declaring a goal lost;
- a selftest outside the edited directories has a confirmed correctness
  failure; a contention-induced interruption is rerun under section 4;
- a fix seems to need a change this plan puts out of scope (section 1);
- a settled decision turns out not to be implementable as stated.

Pre-existing correctness failures must still be identified and reported.
Continue authorized independent work while an affected decision or fix
is pending; reporting a concern does not itself block the entire goal.
Wall-clock variability, background jobs, occupied cores, unequal worker
counts and timing spread alone are never reasons to block this plan.
